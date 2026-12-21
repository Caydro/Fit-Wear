import 'package:equatable/equatable.dart';
import 'package:fit_wear/features/auth/domain/models/app_user.dart';

class SizeValue extends Equatable {
  const SizeValue({required this.id, required this.value, required this.label, this.conversions});

  final int id;
  final String value;
  final String label;

  /// Approximate UK/US equivalents for adult shoe sizes.
  final Map<String, num>? conversions;

  @override
  List<Object?> get props => [id, value, label, conversions];
}

class SizeSystem extends Equatable {
  const SizeSystem({
    required this.id,
    required this.code,
    required this.name,
    required this.values,
  });

  final int id;
  final String code;
  final String name;
  final List<SizeValue> values;

  @override
  List<Object?> get props => [id, code, name, values];
}

typedef City = CityRef;
