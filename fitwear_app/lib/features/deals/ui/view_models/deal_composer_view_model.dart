import 'package:equatable/equatable.dart';
import 'package:fit_wear/core/error/failure.dart';
import 'package:fit_wear/core/error/result.dart';
import 'package:fit_wear/core/utils/idempotency_key.dart';
import 'package:fit_wear/core/utils/load_status.dart';
import 'package:fit_wear/features/deals/domain/models/deal_models.dart';
import 'package:fit_wear/features/deals/domain/repositories/deals_repository.dart';
import 'package:fit_wear/features/listing/domain/models/listing_models.dart';
import 'package:fit_wear/features/listing/domain/repositories/listing_repository.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

/// Why the form can't be sent yet; the View shows a message per problem.
enum ComposerProblem { amountMissing, amountTooHigh, itemsMissing, tooManyItems, payerMissing }

/// The offer form: chosen items, amounts and what is still missing.
class DealComposerState extends Equatable {
  const DealComposerState({
    required this.kind,
    this.status = LoadStatus.loading,
    this.item,
    this.myItems = const [],
    this.selectedIds = const [],
    this.amountMinor,
    this.topUpMinor,
    this.topUpPayer,
    this.message = '',
    this.failure,
    this.isSubmitting = false,
    this.submitFailure,
    this.showProblems = false,
    this.result,
  });

  final DealKind kind;
  final LoadStatus status;

  /// The item asked for.
  final ItemCard? item;

  /// The member's own live items, for an exchange.
  final List<ItemCard> myItems;
  final List<String> selectedIds;
  final int? amountMinor;
  final int? topUpMinor;
  final DealParty? topUpPayer;
  final String message;
  final Failure? failure;
  final bool isSubmitting;
  final Failure? submitFailure;

  /// Problems show only after a first attempt to send.
  final bool showProblems;

  /// Set once sent: the View leaves with it.
  final Deal? result;

  static const maxExchangeItems = 5;

  Set<ComposerProblem> get problems {
    final price = item?.price?.amountMinor;
    return {
      if (kind == DealKind.offer && (amountMinor == null || amountMinor! < 1))
        ComposerProblem.amountMissing,
      if (kind == DealKind.offer && price != null && (amountMinor ?? 0) > price)
        ComposerProblem.amountTooHigh,
      if (kind == DealKind.exchange && selectedIds.isEmpty) ComposerProblem.itemsMissing,
      if (kind == DealKind.exchange && selectedIds.length > maxExchangeItems)
        ComposerProblem.tooManyItems,
      if (kind == DealKind.exchange && (topUpMinor ?? 0) > 0 && topUpPayer == null)
        ComposerProblem.payerMissing,
    };
  }

  DealComposerState copyWith({
    LoadStatus? status,
    ItemCard? item,
    List<ItemCard>? myItems,
    List<String>? selectedIds,
    int? amountMinor,
    bool clearAmount = false,
    int? topUpMinor,
    bool clearTopUp = false,
    DealParty? topUpPayer,
    String? message,
    Failure? failure,
    bool? isSubmitting,
    Failure? submitFailure,
    bool? showProblems,
    Deal? result,
  }) => DealComposerState(
    kind: kind,
    status: status ?? this.status,
    item: item ?? this.item,
    myItems: myItems ?? this.myItems,
    selectedIds: selectedIds ?? this.selectedIds,
    amountMinor: clearAmount ? null : (amountMinor ?? this.amountMinor),
    topUpMinor: clearTopUp ? null : (topUpMinor ?? this.topUpMinor),
    topUpPayer: topUpPayer ?? this.topUpPayer,
    message: message ?? this.message,
    failure: failure,
    isSubmitting: isSubmitting ?? this.isSubmitting,
    submitFailure: submitFailure,
    showProblems: showProblems ?? this.showProblems,
    result: result ?? this.result,
  );

  @override
  List<Object?> get props => [
    kind,
    status,
    item,
    myItems,
    selectedIds,
    amountMinor,
    topUpMinor,
    topUpPayer,
    message,
    failure,
    isSubmitting,
    submitFailure,
    showProblems,
    result,
  ];
}

/// S30 make an offer, buy, propose an exchange, ask for a free item, or counter.
class DealComposerViewModel extends Cubit<DealComposerState> {
  DealComposerViewModel(
    this._deals,
    this._listings, {
    required this.itemId,
    required DealKind kind,
    this.counterOf,
  }) : super(DealComposerState(kind: counterOf?.kind ?? kind));

  final DealsRepository _deals;
  final ListingRepository _listings;
  final String itemId;

  /// Set when countering an existing deal: the form starts with its terms.
  final Deal? counterOf;

  /// Reused across retries so a lost response can't create two deals.
  final String _idempotencyKey = newIdempotencyKey();

  bool get isCounter => counterOf != null;

  Future<void> load() async {
    emit(state.copyWith(status: LoadStatus.loading));
    final counter = counterOf;
    var item = counter?.item;
    if (item == null) {
      final result = await _listings.item(itemId);
      if (isClosed) return;
      switch (result) {
        case Ok(:final value):
          item = ItemCard(
            id: value.id,
            status: value.status,
            title: value.title,
            coverUrl: value.photos.isEmpty ? null : value.photos.first.thumbUrl,
            dealType: value.dealType,
            price: value.price,
            sizeLabel: value.sizeLabel,
            area: value.area,
            city: value.city,
          );
        case Err(:final failure):
          emit(state.copyWith(status: LoadStatus.failure, failure: failure));
          return;
      }
    }

    var mine = const <ItemCard>[];
    // Countering sellers can't change the buyer's items list, only what they ask for.
    final pickItems =
        state.kind == DealKind.exchange && (counter == null || counter.myRole == DealRole.buyer);
    if (pickItems) {
      final result = await _listings.myItems(MyItemsTab.active, null);
      if (isClosed) return;
      mine = result.valueOrNull?.items ?? const [];
    }

    emit(
      state.copyWith(
        status: LoadStatus.ready,
        item: item,
        myItems: [...mine, ...?counter?.offeredItems.where((o) => mine.every((m) => m.id != o.id))],
        selectedIds: counter?.offeredItems.map((i) => i.id).toList(),
        amountMinor:
            counter?.amount?.amountMinor ??
            (state.kind == DealKind.purchase ? item.price?.amountMinor : null),
        topUpMinor: counter?.topUp?.amountMinor,
        topUpPayer: counter?.topUpPayer,
      ),
    );
  }

  void setAmount(int? minor) =>
      emit(minor == null ? state.copyWith(clearAmount: true) : state.copyWith(amountMinor: minor));

  void setTopUp(int? minor) => emit(
    minor == null || minor == 0
        ? state.copyWith(clearTopUp: true)
        : state.copyWith(topUpMinor: minor),
  );

  void setTopUpPayer(DealParty payer) => emit(state.copyWith(topUpPayer: payer));

  void setMessage(String message) => emit(state.copyWith(message: message));

  void toggleItem(String id) {
    final selected = [...state.selectedIds];
    if (!selected.remove(id)) {
      if (selected.length >= DealComposerState.maxExchangeItems) return;
      selected.add(id);
    }
    emit(state.copyWith(selectedIds: selected));
  }

  Future<void> submit() async {
    if (state.isSubmitting || state.result != null) return;
    if (state.problems.isNotEmpty) {
      emit(state.copyWith(showProblems: true));
      return;
    }
    emit(state.copyWith(isSubmitting: true));
    final terms = DealTerms(
      kind: state.kind,
      amountMinor: state.kind == DealKind.offer ? state.amountMinor : null,
      offeredItemIds: state.kind == DealKind.exchange ? state.selectedIds : const [],
      topUpMinor: state.kind == DealKind.exchange ? state.topUpMinor : null,
      topUpPayer: state.kind == DealKind.exchange && (state.topUpMinor ?? 0) > 0
          ? state.topUpPayer
          : null,
      message: state.message,
    );
    final counter = counterOf;
    final result = counter == null
        ? await _deals.open(itemId, terms, idempotencyKey: _idempotencyKey)
        : await _deals.counter(counter.id, terms);
    if (isClosed) return;
    switch (result) {
      case Ok(:final value):
        emit(state.copyWith(isSubmitting: false, result: value));
      case Err(:final failure):
        emit(state.copyWith(isSubmitting: false, submitFailure: failure));
    }
  }
}
