import 'package:fit_wear/core/l10n/l10n.dart';
import 'package:fit_wear/core/theme/app_tokens.dart';
import 'package:fit_wear/features/listing/domain/models/listing_models.dart';
import 'package:fit_wear/features/listing/ui/view_models/listing_editor_view_model.dart';
import 'package:fit_wear/features/listing/ui/widgets/editor/editor_common.dart';
import 'package:fit_wear/features/location/domain/models/location_models.dart';
import 'package:fit_wear/features/profile/domain/models/profile_models.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

/// Step 5: where the item is (saved place or map) and how it can be handed over.
class LocationStep extends StatelessWidget {
  const LocationStep({required this.savedPlaces, required this.pickOnMap, super.key});

  final List<Address> savedPlaces;

  /// Opens the map picker near the given point; returns the chosen place.
  final Future<PickedLocation?> Function(GeoPoint? near) pickOnMap;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final state = context.watch<ListingEditorViewModel>().state;
    final viewModel = context.read<ListingEditorViewModel>();
    final draft = state.draft;
    String? error(String field) => editorFieldError(l10n, state, EditorStep.location, field);

    return ListView(
      padding: const EdgeInsets.all(AppSpacing.md),
      children: [
        EditorSection(
          title: l10n.itemLocationTitle,
          hint: l10n.itemLocationPrivacy,
          error: error('location'),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              for (final place in savedPlaces)
                ChoiceCard(
                  icon: place.isDefault ? Icons.home_rounded : Icons.place_outlined,
                  title: place.label,
                  subtitle: [place.area, place.city?.name].whereType<String>().join(', '),
                  selected: draft.latitude == place.latitude && draft.longitude == place.longitude,
                  onTap: () => viewModel.update(
                    (d) => d.copyWith(
                      latitude: place.latitude,
                      longitude: place.longitude,
                      area: place.area ?? place.city?.name,
                      cityName: place.city?.name,
                    ),
                  ),
                ),
              OutlinedButton.icon(
                icon: const Icon(Icons.map_outlined),
                label: Text(
                  draft.hasLocation &&
                          !savedPlaces.any(
                            (p) => p.latitude == draft.latitude && p.longitude == draft.longitude,
                          )
                      ? (draft.area ?? l10n.selectedPoint)
                      : l10n.pickOnMap,
                ),
                onPressed: () async {
                  final picked = await pickOnMap(
                    draft.hasLocation ? GeoPoint(draft.latitude!, draft.longitude!) : null,
                  );
                  if (picked == null) return;
                  viewModel.update(
                    (d) => d.copyWith(
                      latitude: picked.point.latitude,
                      longitude: picked.point.longitude,
                      area: picked.label,
                      cityName: picked.city?.name,
                    ),
                  );
                },
              ),
            ],
          ),
        ),
        EditorSection(
          title: l10n.deliveryTitle,
          error: error('delivery'),
          child: Column(
            children: [
              CheckboxListTile(
                contentPadding: EdgeInsets.zero,
                controlAffinity: ListTileControlAffinity.leading,
                title: Text(l10n.deliveryMeetup),
                subtitle: Text(l10n.deliveryMeetupHelp),
                value: draft.deliveryMeetup,
                onChanged: (v) => viewModel.update((d) => d.copyWith(deliveryMeetup: v ?? false)),
              ),
              CheckboxListTile(
                contentPadding: EdgeInsets.zero,
                controlAffinity: ListTileControlAffinity.leading,
                title: Text(l10n.deliveryShipping),
                value: draft.deliveryShipping,
                onChanged: (v) => viewModel.update((d) => d.copyWith(deliveryShipping: v ?? false)),
              ),
            ],
          ),
        ),
        if (draft.deliveryShipping)
          EditorSection(
            title: l10n.shippingPaidByTitle,
            error: error('shipping_paid_by'),
            child: SegmentedButton<ShippingPayer>(
              emptySelectionAllowed: true,
              segments: [
                ButtonSegment(value: ShippingPayer.buyer, label: Text(l10n.shippingBuyerPays)),
                ButtonSegment(value: ShippingPayer.seller, label: Text(l10n.shippingSellerPays)),
              ],
              selected: {?draft.shippingPaidBy},
              onSelectionChanged: (value) {
                if (value.isNotEmpty) {
                  viewModel.update((d) => d.copyWith(shippingPaidBy: value.first));
                }
              },
            ),
          ),
      ],
    );
  }
}
