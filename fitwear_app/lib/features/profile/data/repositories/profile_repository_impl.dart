import 'package:fit_wear/core/error/error_mapper.dart';
import 'package:fit_wear/core/error/result.dart';
import 'package:fit_wear/features/auth/data/models/app_user_dto.dart';
import 'package:fit_wear/features/auth/domain/models/app_user.dart';
import 'package:fit_wear/features/auth/domain/repositories/auth_repository.dart';
import 'package:fit_wear/features/profile/data/services/profile_api_service.dart';
import 'package:fit_wear/features/profile/domain/models/profile_models.dart';
import 'package:fit_wear/features/profile/domain/repositories/profile_repository.dart';
import 'package:injectable/injectable.dart';

/// The member's own details through the API.
@LazySingleton(as: ProfileRepository)
class ProfileRepositoryImpl with RepositoryGuard implements ProfileRepository {
  ProfileRepositoryImpl(this._api, this._auth, this.errorMapper);

  final ProfileApiService _api;
  final AuthRepository _auth;

  @override
  final ErrorMapper errorMapper;

  Future<Result<AppUser>> _userCall(Future<Map<String, dynamic>> Function() call) =>
      guard(() async {
        final user = AppUserDto.fromJson(await call()).toDomain();
        await _auth.updateUser(user);
        return user;
      });

  @override
  Future<Result<AppUser>> updateProfile({
    String? name,
    String? bio,
    int? cityId,
    bool clearCity = false,
  }) => _userCall(
    () => _api.updateProfile({
      'name': ?name,
      'bio': ?bio,
      if (cityId != null || clearCity) 'city_id': cityId,
    }),
  );

  @override
  Future<Result<AppUser>> uploadAvatar(String filePath) =>
      _userCall(() => _api.uploadAvatar(filePath));

  @override
  Future<Result<AppUser>> removeAvatar() => _userCall(_api.deleteAvatar);

  @override
  Future<Result<List<UserSize>>> sizes() =>
      guard(() async => (await _api.sizes()).map(_size).toList());

  @override
  Future<Result<List<UserSize>>> replaceSizes(List<({int sizeValueId, String audience})> sizes) =>
      guard(
        () async => (await _api.replaceSizes([
          for (final size in sizes) {'size_value_id': size.sizeValueId, 'audience': size.audience},
        ])).map(_size).toList(),
      );

  @override
  Future<Result<List<Address>>> addresses() =>
      guard(() async => (await _api.addresses()).map(_address).toList());

  @override
  Future<Result<Address>> createAddress(AddressDraft draft, {required String idempotencyKey}) =>
      guard(() async => _address(await _api.createAddress(draft.toJson(), idempotencyKey)));

  @override
  Future<Result<Address>> updateAddress(String id, AddressDraft draft) =>
      guard(() async => _address(await _api.updateAddress(id, draft.toJson())));

  @override
  Future<Result<void>> deleteAddress(String id) => guard(() => _api.deleteAddress(id));

  @override
  Future<Result<LegalDocument>> legalDocument(String slug) => guard(() async {
    final json = await _api.legal(slug);
    return LegalDocument(
      slug: json['slug'] as String,
      version: (json['version'] as num).toInt(),
      title: json['title'] as String,
      body: json['body'] as String,
    );
  });

  @override
  Future<Result<AppUser>> acceptDocuments(List<LegalDocument> documents) => _userCall(
    () => _api.acceptConsents([
      for (final document in documents) {'slug': document.slug, 'version': document.version},
    ]),
  );

  @override
  Future<Result<OtpSent>> sendPhoneCode(String phone) => guard(() async {
    final data = await _api.sendPhoneCode(phone);
    return OtpSent(
      expiresIn: Duration(seconds: (data['expires_in'] as num).toInt()),
      resendIn: Duration(seconds: (data['resend_in'] as num).toInt()),
    );
  });

  @override
  Future<Result<AppUser>> verifyPhone(String phone, String code) =>
      _userCall(() => _api.verifyPhone(phone, code));

  @override
  Future<Result<void>> deleteAccount({String? password}) => guard(() async {
    await _api.deleteAccount(password: password);
    await _auth.signOut();
  });

  @override
  Future<Result<DataExport>> requestExport() =>
      guard(() async => _export(await _api.requestExport()));

  @override
  Future<Result<DataExport?>> latestExport() => guard(() async {
    final json = await _api.export();
    return json == null ? null : _export(json);
  });

  static UserSize _size(Map<String, dynamic> json) => UserSize(
    sizeValueId: (json['size_value_id'] as num).toInt(),
    sizeSystem: json['size_system'] as String,
    value: json['value'] as String,
    label: json['label'] as String,
    audience: json['audience'] as String,
  );

  static Address _address(Map<String, dynamic> json) => Address(
    id: json['id'] as String,
    label: json['label'] as String,
    latitude: (json['latitude'] as num).toDouble(),
    longitude: (json['longitude'] as num).toDouble(),
    area: json['area'] as String?,
    addressLine: json['address_line'] as String?,
    city: json['city'] == null
        ? null
        : CityDto.fromJson(json['city'] as Map<String, dynamic>).toDomain(),
    isDefault: json['is_default'] as bool,
  );

  static DataExport _export(Map<String, dynamic> json) => DataExport(
    state: DataExportState.values.byName(json['status'] as String),
    downloadUrl: json['download_url'] as String?,
    expiresAt: json['expires_at'] == null ? null : DateTime.parse(json['expires_at'] as String),
  );
}
