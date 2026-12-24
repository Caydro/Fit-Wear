import 'dart:convert';

import 'package:fit_wear/core/storage/key_value_store.dart';
import 'package:fit_wear/features/auth/data/models/app_user_dto.dart';
import 'package:fit_wear/features/auth/domain/models/app_user.dart';
import 'package:fit_wear/features/onboarding/domain/repositories/onboarding_repository.dart';
import 'package:injectable/injectable.dart';

/// Remembers on the phone that the tour was seen, and the home city.
@LazySingleton(as: OnboardingRepository)
class OnboardingRepositoryImpl implements OnboardingRepository {
  OnboardingRepositoryImpl(this._store);

  static const _completedKey = 'onboarding.completed';
  static const _cityKey = 'onboarding.home_city';

  final KeyValueStore _store;

  @override
  bool get isCompleted => _store.getString(_completedKey) == 'true';

  @override
  Future<void> complete() => _store.setString(_completedKey, 'true');

  @override
  CityRef? get homeCity {
    final raw = _store.getString(_cityKey);
    if (raw == null) return null;
    try {
      return CityDto.fromJson(jsonDecode(raw) as Map<String, dynamic>).toDomain();
    } on Object {
      return null;
    }
  }

  @override
  Future<void> setHomeCity(CityRef city) =>
      _store.setString(_cityKey, jsonEncode(CityDto.fromDomain(city).toJson()));
}
