import 'package:fit_wear/core/error/result.dart';
import 'package:fit_wear/features/auth/domain/models/app_user.dart';
import 'package:fit_wear/features/auth/domain/repositories/auth_repository.dart';
import 'package:fit_wear/features/profile/domain/models/profile_models.dart';

/// The member's own profile. Every change returns the updated member and is
/// pushed to [AuthRepository] so every screen sees it.
abstract interface class ProfileRepository {
  Future<Result<AppUser>> updateProfile({String? name, String? bio, int? cityId, bool clearCity});
  Future<Result<AppUser>> uploadAvatar(String filePath);
  Future<Result<AppUser>> removeAvatar();

  Future<Result<List<UserSize>>> sizes();
  Future<Result<List<UserSize>>> replaceSizes(List<({int sizeValueId, String audience})> sizes);

  Future<Result<List<Address>>> addresses();
  Future<Result<Address>> createAddress(AddressDraft draft, {required String idempotencyKey});
  Future<Result<Address>> updateAddress(String id, AddressDraft draft);
  Future<Result<void>> deleteAddress(String id);

  Future<Result<LegalDocument>> legalDocument(String slug);
  Future<Result<AppUser>> acceptDocuments(List<LegalDocument> documents);

  Future<Result<OtpSent>> sendPhoneCode(String phone);
  Future<Result<AppUser>> verifyPhone(String phone, String code);

  Future<Result<void>> deleteAccount({String? password});
  Future<Result<DataExport>> requestExport();
  Future<Result<DataExport?>> latestExport();
}
