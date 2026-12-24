import 'package:equatable/equatable.dart';
import 'package:fit_wear/features/auth/domain/models/app_user.dart';

/// One size, e.g. "M" or "EU 42".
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

/// A way of sizing (letters, EU numbers, shoe sizes) and its values.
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

/// A city members can choose as home.
typedef City = CityRef;

/// A top-level category with its types (two levels).
class CategoryNode extends Equatable {
  const CategoryNode({
    required this.id,
    required this.slug,
    required this.name,
    required this.audiences,
    required this.sizeSystems,
    this.children = const [],
  });

  final int id;
  final String slug;
  final String name;
  final List<String> audiences;

  /// Size system codes the type accepts (empty for parents).
  final List<String> sizeSystems;
  final List<CategoryNode> children;

  @override
  List<Object?> get props => [id, slug, name, audiences, sizeSystems, children];
}

/// Material or tag.
class LookupOption extends Equatable {
  const LookupOption({required this.id, required this.slug, required this.name, this.group});

  final int id;
  final String slug;
  final String name;
  final String? group;

  @override
  List<Object?> get props => [id, slug, name, group];
}

/// A colour with the shade to show.
class ColorOption extends Equatable {
  const ColorOption({required this.id, required this.slug, required this.name, required this.hex});

  final int id;
  final String slug;
  final String name;
  final String hex;

  @override
  List<Object?> get props => [id, slug, name, hex];
}

/// A brand; [isLocal] marks Egyptian ones.
class BrandOption extends Equatable {
  const BrandOption({required this.id, required this.name, required this.isLocal});

  final int id;
  final String name;
  final bool isLocal;

  @override
  List<Object?> get props => [id, name, isLocal];
}

/// Everything the listing form needs at once.
class ListingLookups extends Equatable {
  const ListingLookups({
    required this.categories,
    required this.materials,
    required this.colors,
    required this.tags,
    required this.sizeSystems,
  });

  final List<CategoryNode> categories;
  final List<LookupOption> materials;
  final List<ColorOption> colors;
  final List<LookupOption> tags;
  final List<SizeSystem> sizeSystems;

  CategoryNode? typeById(int? id) {
    if (id == null) return null;
    for (final parent in categories) {
      for (final child in parent.children) {
        if (child.id == id) return child;
      }
    }
    return null;
  }

  CategoryNode? parentOf(int? typeId) {
    if (typeId == null) return null;
    for (final parent in categories) {
      if (parent.children.any((child) => child.id == typeId)) return parent;
    }
    return null;
  }

  SizeValue? sizeById(int? id) {
    if (id == null) return null;
    for (final system in sizeSystems) {
      for (final value in system.values) {
        if (value.id == id) return value;
      }
    }
    return null;
  }

  @override
  List<Object?> get props => [categories, materials, colors, tags, sizeSystems];
}
