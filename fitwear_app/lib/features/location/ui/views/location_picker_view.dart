import 'dart:async';

import 'package:fit_wear/core/config/app_constants.dart';
import 'package:fit_wear/core/l10n/l10n.dart';
import 'package:fit_wear/core/theme/app_tokens.dart';
import 'package:fit_wear/core/widgets/app_button.dart';
import 'package:fit_wear/core/widgets/fw_loader.dart';
import 'package:fit_wear/features/location/domain/models/location_models.dart';
import 'package:fit_wear/features/location/ui/view_models/location_picker_view_model.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'package:material_ui/material_ui.dart';

/// S21: move the map under the pin, search a place, or use your location.
/// Returns the chosen [PickedLocation] when popped.
class LocationPickerView extends StatefulWidget {
  const LocationPickerView({super.key});

  @override
  State<LocationPickerView> createState() => _LocationPickerViewState();
}

class _LocationPickerViewState extends State<LocationPickerView> {
  final _mapController = Completer<GoogleMapController>();
  late LatLng _center;
  final _searchController = TextEditingController();

  @override
  void initState() {
    super.initState();
    final start = context.read<LocationPickerViewModel>().state.center;
    _center = LatLng(start.latitude, start.longitude);
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  Future<void> _animateTo(GeoPoint point) async {
    final controller = await _mapController.future;
    await controller.animateCamera(
      CameraUpdate.newLatLngZoom(LatLng(point.latitude, point.longitude), MapConfig.pickerZoom),
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final viewModel = context.read<LocationPickerViewModel>();
    return BlocConsumer<LocationPickerViewModel, LocationPickerState>(
      listenWhen: (previous, current) =>
          previous.cameraMoveId != current.cameraMoveId ||
          (current.locationAccess != null && previous.locationAccess != current.locationAccess),
      listener: (context, state) {
        if (state.locationAccess != null) {
          _showAccessMessage(context, state.locationAccess!);
        } else if (state.cameraTarget != null) {
          _searchController.clear();
          FocusScope.of(context).unfocus();
          unawaited(_animateTo(state.cameraTarget!));
        }
      },
      builder: (context, state) => Scaffold(
        appBar: AppBar(title: Text(l10n.pickLocationTitle)),
        body: Stack(
          children: [
            GoogleMap(
              initialCameraPosition: CameraPosition(target: _center, zoom: MapConfig.pickerZoom),
              onMapCreated: _mapController.complete,
              onCameraMove: (position) => _center = position.target,
              onCameraIdle: () =>
                  viewModel.cameraIdle(GeoPoint(_center.latitude, _center.longitude)),
              myLocationButtonEnabled: false,
              zoomControlsEnabled: false,
              mapToolbarEnabled: false,
            ),
            // Fixed pin in the middle; its tip marks the chosen point.
            IgnorePointer(
              child: Center(
                child: Padding(
                  padding: const EdgeInsets.only(bottom: AppSizes.minTapTarget),
                  child: Icon(
                    Icons.location_on_rounded,
                    size: AppSizes.minTapTarget,
                    color: context.colors.primary,
                  ),
                ),
              ),
            ),
            PositionedDirectional(
              top: AppSpacing.sm,
              start: AppSpacing.md,
              end: AppSpacing.md,
              child: _SearchPanel(controller: _searchController, state: state),
            ),
            PositionedDirectional(bottom: 0, start: 0, end: 0, child: _BottomPanel(state: state)),
          ],
        ),
      ),
    );
  }

  void _showAccessMessage(BuildContext context, LocationAccess access) {
    final l10n = context.l10n;
    final viewModel = context.read<LocationPickerViewModel>();
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          access == LocationAccess.serviceDisabled ? l10n.locationServiceOff : l10n.locationDenied,
        ),
        action: access == LocationAccess.deniedForever
            ? SnackBarAction(label: l10n.openSettings, onPressed: viewModel.openSettings)
            : null,
      ),
    );
  }
}

class _SearchPanel extends StatelessWidget {
  const _SearchPanel({required this.controller, required this.state});

  final TextEditingController controller;
  final LocationPickerState state;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final viewModel = context.read<LocationPickerViewModel>();
    final showList = state.query.trim().length >= 2;
    return Material(
      color: context.colors.surfaceContainerLowest,
      elevation: 2,
      borderRadius: BorderRadius.circular(AppRadii.card),
      clipBehavior: Clip.antiAlias,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          TextField(
            controller: controller,
            onChanged: viewModel.queryChanged,
            textInputAction: TextInputAction.search,
            decoration: InputDecoration(
              hintText: l10n.searchPlaces,
              prefixIcon: const Icon(Icons.search_rounded),
              suffixIcon: state.isSearching
                  ? const Padding(padding: EdgeInsets.all(AppSpacing.sm), child: FwLoader.small())
                  : null,
              border: InputBorder.none,
              enabledBorder: InputBorder.none,
              focusedBorder: InputBorder.none,
              filled: false,
            ),
          ),
          if (showList && state.searchFailure != null)
            ListTile(
              leading: const Icon(Icons.error_outline_rounded),
              title: Text(state.searchFailure!.localizedMessage(l10n)),
            ),
          if (showList &&
              !state.isSearching &&
              state.searchFailure == null &&
              state.suggestions.isEmpty)
            ListTile(title: Text(l10n.noPlacesFound)),
          if (showList)
            ConstrainedBox(
              constraints: const BoxConstraints(maxHeight: 280),
              child: ListView(
                shrinkWrap: true,
                children: [
                  for (final suggestion in state.suggestions)
                    ListTile(
                      leading: const Icon(Icons.place_outlined),
                      title: Text(suggestion.title),
                      subtitle: suggestion.subtitle == null ? null : Text(suggestion.subtitle!),
                      onTap: () => viewModel.selectSuggestion(suggestion),
                    ),
                ],
              ),
            ),
        ],
      ),
    );
  }
}

class _BottomPanel extends StatelessWidget {
  const _BottomPanel({required this.state});

  final LocationPickerState state;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final viewModel = context.read<LocationPickerViewModel>();
    final picked = state.picked;
    final title = state.isDescribing ? l10n.findingPlace : (picked?.label ?? l10n.selectedPoint);
    return Material(
      color: context.colors.surface,
      elevation: 8,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(AppRadii.sheet)),
      ),
      child: SafeArea(
        top: false,
        child: Padding(
          padding: const EdgeInsets.all(AppSpacing.lg),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Semantics(
                liveRegion: true,
                child: Text(title, style: context.textStyles.titleMedium),
              ),
              if (!state.isDescribing && picked?.address != null)
                Text(
                  picked!.address!,
                  style: context.textStyles.bodySmall?.copyWith(
                    color: context.colors.onSurfaceVariant,
                  ),
                ),
              const SizedBox(height: AppSpacing.md),
              AppButton(
                label: l10n.useMyLocation,
                icon: Icons.my_location_rounded,
                variant: AppButtonVariant.secondary,
                isLoading: state.isLocating,
                onPressed: viewModel.useMyLocation,
              ),
              const SizedBox(height: AppSpacing.sm),
              AppButton(
                label: l10n.confirmLocation,
                onPressed: state.isDescribing ? null : () => context.pop(state.result),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
