import 'dart:async';

import 'package:fit_wear/core/config/app_constants.dart';
import 'package:fit_wear/core/l10n/l10n.dart';
import 'package:fit_wear/core/theme/app_tokens.dart';
import 'package:fit_wear/core/widgets/adaptive.dart';
import 'package:fit_wear/core/widgets/fw_loader.dart';
import 'package:fit_wear/core/widgets/network_photo.dart';
import 'package:fit_wear/features/discovery/domain/models/discovery_models.dart';
import 'package:fit_wear/features/discovery/ui/view_models/map_search_view_model.dart';
import 'package:fit_wear/features/listing/ui/widgets/listing_labels.dart';
import 'package:fit_wear/features/location/domain/models/location_models.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'package:material_ui/material_ui.dart';

/// S13 map of nearby items. Pins cluster when zoomed out and sit on approximate points.
class MapSearchView extends StatefulWidget {
  const MapSearchView({required this.onOpenItem, super.key});

  final void Function(BuildContext context, String itemId) onOpenItem;

  @override
  State<MapSearchView> createState() => _MapSearchViewState();
}

class _MapSearchViewState extends State<MapSearchView> {
  static const _clusterId = ClusterManagerId('items');
  static const _clusters = ClusterManager(clusterManagerId: _clusterId);
  GoogleMapController? _controller;

  Future<void> _cameraIdle() async {
    final controller = _controller;
    if (controller == null) return;
    final bounds = await controller.getVisibleRegion();
    if (!mounted) return;
    context.read<MapSearchViewModel>().cameraIdle(
      GeoPoint(bounds.southwest.latitude, bounds.southwest.longitude),
      GeoPoint(bounds.northeast.latitude, bounds.northeast.longitude),
    );
  }

  @override
  void dispose() {
    _controller?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final viewModel = context.read<MapSearchViewModel>();
    return Scaffold(
      appBar: AppBar(title: Text(l10n.mapView)),
      body: BlocConsumer<MapSearchViewModel, MapSearchState>(
        listenWhen: (a, b) => b.failure != null && a.failure != b.failure,
        listener: (context, state) => ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(l10n.mapLoadFailed),
            action: SnackBarAction(
              label: l10n.retry,
              onPressed: () => unawaited(viewModel.retry()),
            ),
          ),
        ),
        builder: (context, state) {
          final center = state.center;
          if (center == null) return const Center(child: FwLoader());
          return Stack(
            children: [
              GoogleMap(
                initialCameraPosition: CameraPosition(
                  target: LatLng(center.latitude, center.longitude),
                  zoom: MapConfig.browseZoom,
                ),
                myLocationButtonEnabled: false,
                mapToolbarEnabled: false,
                clusterManagers: {_clusters},
                markers: {
                  for (final marker in state.markers)
                    Marker(
                      markerId: MarkerId(marker.id),
                      clusterManagerId: _clusterId,
                      position: LatLng(marker.point.latitude, marker.point.longitude),
                      icon: BitmapDescriptor.defaultMarkerWithHue(BitmapDescriptor.hueRose),
                      onTap: () => viewModel.select(marker),
                    ),
                },
                onMapCreated: (controller) {
                  _controller = controller;
                  unawaited(_cameraIdle());
                },
                onCameraIdle: () => unawaited(_cameraIdle()),
                onTap: (_) => viewModel.select(null),
              ),
              PositionedDirectional(
                top: AppSpacing.sm,
                start: AppSpacing.md,
                end: AppSpacing.md,
                child: CenteredContent(
                  maxWidth: Breakpoints.narrowContentWidth,
                  child: _Banner(
                    text: state.markers.isEmpty && !state.isRefreshing
                        ? l10n.mapEmptyHere
                        : l10n.mapApproximate,
                    busy: state.isRefreshing,
                  ),
                ),
              ),
              if (state.selected != null)
                PositionedDirectional(
                  bottom: AppSpacing.md,
                  start: AppSpacing.md,
                  end: AppSpacing.md,
                  child: SafeArea(
                    child: CenteredContent(
                      maxWidth: Breakpoints.narrowContentWidth,
                      child: _SelectedCard(
                        marker: state.selected!,
                        onTap: () => widget.onOpenItem(context, state.selected!.id),
                      ),
                    ),
                  ),
                ),
            ],
          );
        },
      ),
    );
  }
}

/// The note at the top of the map: pins are approximate, or nothing here.
class _Banner extends StatelessWidget {
  const _Banner({required this.text, required this.busy});

  final String text;
  final bool busy;

  @override
  Widget build(BuildContext context) => Material(
    color: context.colors.surface.withValues(alpha: 0.95),
    borderRadius: BorderRadius.circular(AppRadii.pill),
    child: Padding(
      padding: const EdgeInsets.symmetric(horizontal: AppSpacing.md, vertical: AppSpacing.xs),
      child: Row(
        children: [
          Expanded(child: Text(text, style: context.textStyles.labelMedium)),
          if (busy) const FwLoader(size: AppSizes.loaderSmall),
        ],
      ),
    ),
  );
}

/// The item whose pin was tapped.
class _SelectedCard extends StatelessWidget {
  const _SelectedCard({required this.marker, required this.onTap});

  final MapMarkerItem marker;
  final VoidCallback onTap;

  static const double _thumb = 72;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final language = Localizations.localeOf(context).languageCode;
    final price = priceLabel(l10n, language, marker.dealType, marker.price);
    return Material(
      color: context.colors.surface,
      elevation: 3,
      borderRadius: BorderRadius.circular(AppRadii.card),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(AppSpacing.sm),
          child: Row(
            children: [
              ClipRRect(
                borderRadius: BorderRadius.circular(AppRadii.input),
                child: SizedBox.square(
                  dimension: _thumb,
                  child: NetworkPhoto(url: marker.coverUrl, decodeWidth: _thumb),
                ),
              ),
              const SizedBox(width: AppSpacing.sm),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      marker.title ?? l10n.untitledItem,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: context.textStyles.titleSmall,
                    ),
                    if (price.isNotEmpty) Text(price, style: context.textStyles.bodyMedium),
                  ],
                ),
              ),
              const Icon(Icons.chevron_right_rounded),
            ],
          ),
        ),
      ),
    );
  }
}
