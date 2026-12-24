import 'package:equatable/equatable.dart';
import 'package:fit_wear/core/error/failure.dart';
import 'package:fit_wear/core/error/result.dart';
import 'package:fit_wear/core/utils/load_status.dart';
import 'package:fit_wear/features/listing/domain/models/listing_models.dart';
import 'package:fit_wear/features/listing/domain/repositories/listing_repository.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

/// A member's public profile.
class SellerProfileState extends Equatable {
  const SellerProfileState({this.status = LoadStatus.loading, this.seller, this.failure});

  final LoadStatus status;
  final SellerSummary? seller;
  final Failure? failure;

  @override
  List<Object?> get props => [status, seller, failure];
}

/// S24 header: the seller's public card.
class SellerProfileViewModel extends Cubit<SellerProfileState> {
  SellerProfileViewModel(this._listings, this.sellerId) : super(const SellerProfileState());

  final ListingRepository _listings;
  final String sellerId;

  Future<void> load() async {
    emit(const SellerProfileState());
    final result = await _listings.seller(sellerId);
    if (isClosed) return;
    emit(switch (result) {
      Ok(:final value) => SellerProfileState(status: LoadStatus.ready, seller: value),
      Err(:final failure) => SellerProfileState(status: LoadStatus.failure, failure: failure),
    });
  }
}
