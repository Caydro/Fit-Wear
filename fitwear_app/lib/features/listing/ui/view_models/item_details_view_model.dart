import 'package:dio/dio.dart';
import 'package:equatable/equatable.dart';
import 'package:fit_wear/core/error/failure.dart';
import 'package:fit_wear/core/error/result.dart';
import 'package:fit_wear/core/utils/load_status.dart';
import 'package:fit_wear/features/listing/domain/models/listing_models.dart';
import 'package:fit_wear/features/listing/domain/repositories/listing_repository.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

/// What an owner can do on their item's page.
enum ItemAction { pause, resume, delete }

/// One item and the action in progress.
class ItemDetailsState extends Equatable {
  const ItemDetailsState({
    this.status = LoadStatus.loading,
    this.item,
    this.failure,
    this.busyAction,
    this.actionFailure,
    this.deleted = false,
  });

  final LoadStatus status;
  final ItemDetails? item;
  final Failure? failure;
  final ItemAction? busyAction;
  final Failure? actionFailure;
  final bool deleted;

  @override
  List<Object?> get props => [status, item, failure, busyAction, actionFailure, deleted];
}

/// S22: one listing. Owners can pause, resume and delete it here.
class ItemDetailsViewModel extends Cubit<ItemDetailsState> {
  ItemDetailsViewModel(this._listings, this.itemId) : super(const ItemDetailsState());

  final ListingRepository _listings;
  final String itemId;
  CancelToken? _token;

  Future<void> load() async {
    _token?.cancel();
    final token = _token = CancelToken();
    emit(
      ItemDetailsState(
        item: state.item,
        status: state.item == null ? LoadStatus.loading : LoadStatus.ready,
      ),
    );
    final result = await _listings.item(itemId, cancelToken: token);
    if (isClosed || token.isCancelled) return;
    emit(switch (result) {
      Ok(:final value) => ItemDetailsState(status: LoadStatus.ready, item: value),
      Err(:final failure) => ItemDetailsState(status: LoadStatus.failure, failure: failure),
    });
  }

  Future<void> run(ItemAction action) async {
    if (state.busyAction != null || state.item == null) return;
    emit(ItemDetailsState(status: state.status, item: state.item, busyAction: action));
    final Result<Object?> result = switch (action) {
      ItemAction.pause => await _listings.setPaused(itemId, paused: true),
      ItemAction.resume => await _listings.setPaused(itemId, paused: false),
      ItemAction.delete => await _listings.delete(itemId),
    };
    if (isClosed) return;
    switch (result) {
      case Ok(:final value):
        emit(
          ItemDetailsState(
            status: LoadStatus.ready,
            item: value is ItemDetails ? value : state.item,
            deleted: action == ItemAction.delete,
          ),
        );
      case Err(:final failure):
        emit(ItemDetailsState(status: state.status, item: state.item, actionFailure: failure));
    }
  }

  @override
  Future<void> close() async {
    _token?.cancel();
    await super.close();
  }
}
