import 'package:equatable/equatable.dart';
import 'package:fit_wear/core/error/failure.dart';
import 'package:fit_wear/core/error/result.dart';
import 'package:fit_wear/core/utils/load_status.dart';
import 'package:fit_wear/features/profile/domain/models/profile_models.dart';
import 'package:fit_wear/features/profile/domain/repositories/profile_repository.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:injectable/injectable.dart';

/// The saved places and the one being changed.
class AddressesState extends Equatable {
  const AddressesState({
    this.status = LoadStatus.loading,
    this.addresses = const [],
    this.failure,
    this.actionFailure,
    this.busyId,
  });

  final LoadStatus status;
  final List<Address> addresses;
  final Failure? failure;

  /// Failure of a delete / make-default action, shown as a snackbar.
  final Failure? actionFailure;
  final String? busyId;

  static const maxAddresses = 10;

  bool get canAdd => addresses.length < maxAddresses;

  @override
  List<Object?> get props => [status, addresses, failure, actionFailure, busyId];
}

/// Saved places (Home, Work...).
@injectable
class AddressesViewModel extends Cubit<AddressesState> {
  AddressesViewModel(this._profile) : super(const AddressesState());

  final ProfileRepository _profile;

  Future<void> load() async {
    emit(AddressesState(addresses: state.addresses));
    final result = await _profile.addresses();
    if (isClosed) return;
    switch (result) {
      case Ok(:final value):
        emit(AddressesState(status: LoadStatus.ready, addresses: value));
      case Err(:final failure):
        emit(AddressesState(status: LoadStatus.failure, failure: failure));
    }
  }

  Future<void> delete(Address address) =>
      _act(address.id, () => _profile.deleteAddress(address.id));

  Future<void> makeDefault(Address address) => _act(
    address.id,
    () => _profile.updateAddress(
      address.id,
      AddressDraft(
        label: address.label,
        latitude: address.latitude,
        longitude: address.longitude,
        area: address.area,
        addressLine: address.addressLine,
        isDefault: true,
      ),
    ),
  );

  Future<void> _act(String id, Future<Result<Object?>> Function() action) async {
    if (state.busyId != null) return;
    emit(AddressesState(status: state.status, addresses: state.addresses, busyId: id));
    final result = await action();
    if (isClosed) return;
    if (result case Err(:final failure)) {
      emit(
        AddressesState(status: state.status, addresses: state.addresses, actionFailure: failure),
      );
      return;
    }
    await load();
  }
}
