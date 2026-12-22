import 'package:fit_wear/core/config/app_constants.dart';
import 'package:fit_wear/core/l10n/l10n.dart';
import 'package:fit_wear/core/theme/app_tokens.dart';
import 'package:fit_wear/core/widgets/adaptive.dart';
import 'package:fit_wear/core/widgets/app_button.dart';
import 'package:fit_wear/features/chat/domain/models/chat_models.dart';
import 'package:fit_wear/features/chat/ui/widgets/meeting_place_widgets.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'package:material_ui/material_ui.dart';

/// A meeting place on the map, with directions in Google Maps.
class MeetingPlaceView extends StatelessWidget {
  const MeetingPlaceView({required this.place, required this.onDirections, super.key});

  final MeetingPlace place;
  final ValueChanged<Uri> onDirections;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final target = LatLng(place.point.latitude, place.point.longitude);
    final address = place.name == null ? null : place.address;
    return Scaffold(
      appBar: AppBar(title: Text(l10n.meetingPlace)),
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Expanded(
            child: GoogleMap(
              initialCameraPosition: CameraPosition(target: target, zoom: MapConfig.pickerZoom),
              markers: {Marker(markerId: MarkerId(place.id), position: target)},
              myLocationButtonEnabled: false,
              zoomControlsEnabled: false,
              mapToolbarEnabled: false,
            ),
          ),
          SafeArea(
            top: false,
            child: Padding(
              padding: EdgeInsets.symmetric(
                horizontal: context.pageGutter(AppSpacing.lg),
                vertical: AppSpacing.md,
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Text(meetingPlaceName(l10n, place), style: context.textStyles.titleMedium),
                  if (address != null) Text(address, style: context.textStyles.bodySmall),
                  const SizedBox(height: AppSpacing.xs),
                  Text(l10n.meetingSafety, style: context.textStyles.bodySmall),
                  const SizedBox(height: AppSpacing.md),
                  AppButton(
                    label: l10n.meetingDirections,
                    icon: Icons.directions_rounded,
                    onPressed: () => onDirections(place.directionsUri),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
