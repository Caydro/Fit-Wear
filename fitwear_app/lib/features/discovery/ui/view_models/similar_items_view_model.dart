import 'package:equatable/equatable.dart';
import 'package:fit_wear/core/error/result.dart';
import 'package:fit_wear/core/utils/load_status.dart';
import 'package:fit_wear/features/discovery/domain/repositories/discovery_repository.dart';
import 'package:fit_wear/features/listing/domain/models/listing_models.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

/// Items like the one being looked at.
class SimilarItemsState extends Equatable {
  const SimilarItemsState({this.status = LoadStatus.loading, this.items = const []});

  final LoadStatus status;
  final List<ItemCard> items;

  @override
  List<Object?> get props => [status, items];
}

/// "Similar items nearby" under an item. Optional content: hidden on failure or when empty.
class SimilarItemsViewModel extends Cubit<SimilarItemsState> {
  SimilarItemsViewModel(this._discovery, this.itemId) : super(const SimilarItemsState());

  final DiscoveryRepository _discovery;
  final String itemId;

  Future<void> load() async {
    final result = await _discovery.similar(itemId);
    if (isClosed) return;
    emit(switch (result) {
      Ok(:final value) => SimilarItemsState(status: LoadStatus.ready, items: value),
      Err() => const SimilarItemsState(status: LoadStatus.failure),
    });
  }
}
