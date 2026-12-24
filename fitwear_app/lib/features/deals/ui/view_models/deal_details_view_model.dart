import 'dart:async';

import 'package:equatable/equatable.dart';
import 'package:fit_wear/core/error/failure.dart';
import 'package:fit_wear/core/error/result.dart';
import 'package:fit_wear/core/realtime/realtime_client.dart';
import 'package:fit_wear/core/utils/load_status.dart';
import 'package:fit_wear/features/deals/domain/models/deal_models.dart';
import 'package:fit_wear/features/deals/domain/repositories/deals_repository.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

/// A finished action the View confirms with a snackbar.
enum DealActionDone {
  accepted,
  declined,
  cancelled,
  scheduled,
  shipped,
  received,
  reviewed,
  disputed,
  disputeWithdrawn,
}

/// One deal, the action in progress, and what just happened.
class DealDetailsState extends Equatable {
  const DealDetailsState({
    this.status = LoadStatus.loading,
    this.deal,
    this.failure,
    this.busy,
    this.actionFailure,
    this.done,
    this.checkout,
    this.effectId = 0,
  });

  final LoadStatus status;
  final Deal? deal;
  final Failure? failure;

  /// The action running now; its button shows a loader and the others are disabled.
  final DealAction? busy;

  /// One-off results for the View, told apart by [effectId].
  final Failure? actionFailure;
  final DealActionDone? done;

  /// Set once: the View opens it in an in-app browser tab.
  final CheckoutLink? checkout;
  final int effectId;

  DealDetailsState copyWith({
    LoadStatus? status,
    Deal? deal,
    Failure? failure,
    DealAction? busy,
    bool clearBusy = false,
    Failure? actionFailure,
    DealActionDone? done,
    CheckoutLink? checkout,
    bool newEffect = false,
  }) => DealDetailsState(
    status: status ?? this.status,
    deal: deal ?? this.deal,
    failure: failure,
    busy: clearBusy ? null : (busy ?? this.busy),
    // Effects stay until the next one; the View reacts to effectId changes only.
    actionFailure: newEffect ? actionFailure : this.actionFailure,
    done: newEffect ? done : this.done,
    checkout: newEffect ? checkout : null,
    effectId: newEffect ? effectId + 1 : effectId,
  );

  @override
  List<Object?> get props => [status, deal, failure, busy, actionFailure, done, checkout, effectId];
}

/// S31 deal details: terms, timeline and exactly the buttons the server allows.
class DealDetailsViewModel extends Cubit<DealDetailsState> {
  DealDetailsViewModel(this._deals, this._realtime, this.dealId, {String? myUserId})
    : super(const DealDetailsState()) {
    if (myUserId != null) {
      // The other member acted: reload so buttons and timeline stay true.
      _subscription = _realtime.channel('users.$myUserId').listen((event) {
        if (event.name == 'deal.updated' && event.data['deal_id'] == dealId && state.busy == null) {
          unawaited(load(quietly: true));
        }
      });
    }
  }

  final DealsRepository _deals;
  final RealtimeClient _realtime;
  final String dealId;
  StreamSubscription<RealtimeEvent>? _subscription;

  Future<void> load({bool quietly = false}) async {
    if (!quietly) {
      emit(state.copyWith(status: state.deal == null ? LoadStatus.loading : state.status));
    }
    final result = await _deals.get(dealId);
    if (isClosed) return;
    switch (result) {
      case Ok(:final value):
        emit(state.copyWith(status: LoadStatus.ready, deal: value));
      case Err(:final failure):
        if (state.deal == null) emit(state.copyWith(status: LoadStatus.failure, failure: failure));
    }
  }

  Future<void> accept() =>
      _run(DealAction.accept, () => _deals.accept(dealId), DealActionDone.accepted);

  Future<void> decline() =>
      _run(DealAction.decline, () => _deals.decline(dealId), DealActionDone.declined);

  Future<void> cancel({String? reason}) => _run(
    DealAction.cancel,
    () => _deals.cancel(dealId, reason: reason),
    DealActionDone.cancelled,
  );

  Future<void> arrange({required DeliveryMethod delivery, PaymentMethod? payment, String? note}) =>
      _run(
        DealAction.arrange,
        () => _deals.arrange(dealId, delivery: delivery, payment: payment, note: note),
        DealActionDone.scheduled,
      );

  Future<void> markShipped() =>
      _run(DealAction.markShipped, () => _deals.markShipped(dealId), DealActionDone.shipped);

  Future<void> confirmReceived() => _run(
    DealAction.confirmReceived,
    () => _deals.confirmReceived(dealId),
    DealActionDone.received,
  );

  /// Gets a checkout link for the payer; the View opens it.
  Future<void> pay() async {
    if (state.busy != null) return;
    emit(state.copyWith(busy: DealAction.pay));
    final result = await _deals.pay(dealId);
    if (isClosed) return;
    switch (result) {
      case Ok(:final value):
        emit(state.copyWith(clearBusy: true, checkout: value, newEffect: true));
      case Err(:final failure):
        emit(state.copyWith(clearBusy: true, actionFailure: failure, newEffect: true));
    }
  }

  Future<void> openDispute({required DisputeReason reason, String? details}) => _run(
    DealAction.dispute,
    () => _deals.openDispute(dealId, reason: reason, details: details),
    DealActionDone.disputed,
  );

  Future<void> withdrawDispute() => _run(
    DealAction.withdrawDispute,
    () => _deals.withdrawDispute(dealId),
    DealActionDone.disputeWithdrawn,
  );

  Future<void> review({required int rating, String? comment}) async {
    if (state.busy != null) return;
    emit(state.copyWith(busy: DealAction.review));
    final result = await _deals.review(dealId, rating: rating, comment: comment);
    if (isClosed) return;
    switch (result) {
      case Ok():
        emit(state.copyWith(clearBusy: true, done: DealActionDone.reviewed, newEffect: true));
        await load(quietly: true);
      case Err(:final failure):
        emit(state.copyWith(clearBusy: true, actionFailure: failure, newEffect: true));
    }
  }

  /// One action at a time; a second tap while one runs is ignored.
  Future<void> _run(
    DealAction action,
    Future<Result<Deal>> Function() call,
    DealActionDone done,
  ) async {
    if (state.busy != null) return;
    emit(state.copyWith(busy: action));
    final result = await call();
    if (isClosed) return;
    switch (result) {
      case Ok(:final value):
        emit(state.copyWith(deal: value, clearBusy: true, done: done, newEffect: true));
      case Err(:final failure):
        emit(state.copyWith(clearBusy: true, actionFailure: failure, newEffect: true));
        // The deal may have moved on (the other member acted first): show the truth.
        await load(quietly: true);
    }
  }

  @override
  Future<void> close() async {
    await _subscription?.cancel();
    await super.close();
  }
}
