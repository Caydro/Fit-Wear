import 'package:equatable/equatable.dart';
import 'package:fit_wear/features/auth/domain/models/app_user.dart';

/// A saved place. Its exact point is only ever shown to its owner.
class Address extends Equatable {
  const Address({
    required this.id,
    required this.label,
    required this.latitude,
    required this.longitude,
    required this.isDefault,
    this.area,
    this.addressLine,
    this.city,
  });

  final String id;
  final String label;
  final double latitude;
  final double longitude;
  final String? area;
  final String? addressLine;
  final CityRef? city;
  final bool isDefault;

  @override
  List<Object?> get props => [id, label, latitude, longitude, area, addressLine, city, isDefault];
}

/// What the member is saving: a new place or changes to one.
class AddressDraft extends Equatable {
  const AddressDraft({
    required this.label,
    required this.latitude,
    required this.longitude,
    this.area,
    this.addressLine,
    this.isDefault = false,
  });

  final String label;
  final double latitude;
  final double longitude;
  final String? area;
  final String? addressLine;
  final bool isDefault;

  Map<String, dynamic> toJson() => {
    'label': label,
    'latitude': latitude,
    'longitude': longitude,
    'area': area,
    'address_line': addressLine,
    'is_default': isDefault,
  };

  @override
  List<Object?> get props => [label, latitude, longitude, area, addressLine, isDefault];
}

/// A size the member wears, and for whom.
class UserSize extends Equatable {
  const UserSize({
    required this.sizeValueId,
    required this.sizeSystem,
    required this.value,
    required this.label,
    required this.audience,
  });

  final int sizeValueId;
  final String sizeSystem;
  final String value;
  final String label;
  final String audience;

  @override
  List<Object?> get props => [sizeValueId, sizeSystem, value, label, audience];
}

/// A legal text in the app's language, with its version.
class LegalDocument extends Equatable {
  const LegalDocument({
    required this.slug,
    required this.version,
    required this.title,
    required this.body,
  });

  final String slug;
  final int version;
  final String title;
  final String body;

  @override
  List<Object?> get props => [slug, version, title, body];
}

/// Whether the copy of the member's data is ready.
enum DataExportState { pending, ready, failed }

/// A copy of the member's data, requested before leaving or out of interest.
class DataExport extends Equatable {
  const DataExport({required this.state, this.downloadUrl, this.expiresAt});

  final DataExportState state;
  final String? downloadUrl;
  final DateTime? expiresAt;

  @override
  List<Object?> get props => [state, downloadUrl, expiresAt];
}

/// The names of the legal documents in links and the API.
abstract final class LegalSlugs {
  static const terms = 'terms';
  static const privacy = 'privacy';
  static const prohibitedItems = 'prohibited-items';
}

/// Who clothes are for, in the order shown.
abstract final class Audiences {
  static const all = ['women', 'men', 'unisex', 'girls', 'boys', 'baby'];
}
