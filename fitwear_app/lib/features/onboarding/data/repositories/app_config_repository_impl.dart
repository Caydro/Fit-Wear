import 'dart:convert';

import 'package:fit_wear/core/config/app_constants.dart';
import 'package:fit_wear/core/error/error_mapper.dart';
import 'package:fit_wear/core/error/result.dart';
import 'package:fit_wear/core/storage/key_value_store.dart';
import 'package:fit_wear/features/onboarding/data/models/app_config_dto.dart';
import 'package:fit_wear/features/onboarding/data/services/config_api_service.dart';
import 'package:fit_wear/features/onboarding/domain/models/app_config.dart';
import 'package:fit_wear/features/onboarding/domain/repositories/app_config_repository.dart';
import 'package:injectable/injectable.dart';

/// Loads the settings at startup and falls back to the last saved copy.
@LazySingleton(as: AppConfigRepository)
class AppConfigRepositoryImpl with RepositoryGuard implements AppConfigRepository {
  AppConfigRepositoryImpl(
    this._service,
    this._store,
    this.errorMapper, {
    @ignoreParam DateTime Function()? clock,
  }) : _now = clock ?? DateTime.now;

  static const _cacheKey = 'config.cache';

  final ConfigApiService _service;
  final KeyValueStore _store;
  final DateTime Function() _now;

  @override
  final ErrorMapper errorMapper;

  AppConfig? _current;

  @override
  AppConfig? get current => _current;

  @override
  Future<Result<AppConfig>> load() async {
    final fresh = await guard(() async {
      final raw = await _service.fetchConfig();
      final config = AppConfigDto.fromJson(raw).toDomain();
      await _store.setString(
        _cacheKey,
        jsonEncode({'saved_at': _now().toIso8601String(), 'data': raw}),
      );
      return config;
    });

    switch (fresh) {
      case Ok(:final value):
        _current = value;
        return fresh;
      case Err():
        final cached = _readCache();
        if (cached == null) return fresh;
        _current = cached;
        return Ok(cached);
    }
  }

  AppConfig? _readCache() {
    final raw = _store.getString(_cacheKey);
    if (raw == null) return null;
    try {
      final json = jsonDecode(raw) as Map<String, dynamic>;
      final savedAt = DateTime.parse(json['saved_at'] as String);
      if (_now().difference(savedAt) > StartupConfig.configCacheMaxAge) return null;
      return AppConfigDto.fromJson(json['data'] as Map<String, dynamic>).toDomain();
    } on Object {
      // A corrupt cache is ignored rather than blocking startup.
      return null;
    }
  }
}
