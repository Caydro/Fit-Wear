import 'package:fit_wear/features/discovery/ui/widgets/favorite_heart_button.dart';
import 'package:fit_wear/features/listing/domain/models/listing_models.dart';
import 'package:fit_wear/features/listing/ui/widgets/item_card_tile.dart';
import 'package:material_ui/material_ui.dart';

/// An item card with the favourites heart, for every discovery list.
class DiscoveryItemTile extends StatelessWidget {
  const DiscoveryItemTile({required this.item, required this.onTap, super.key});

  final ItemCard item;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => ItemCardTile(
    item: item,
    onTap: onTap,
    favorite: FavoriteHeartButton(itemId: item.id, serverValue: item.isFavorite, onCard: true),
  );
}
