import 'package:fit_wear/core/l10n/l10n.dart';
import 'package:fit_wear/core/router/app_router.dart';
import 'package:fit_wear/core/theme/app_tokens.dart';
import 'package:fit_wear/core/widgets/adaptive.dart';
import 'package:fit_wear/core/widgets/app_button.dart';
import 'package:fit_wear/core/widgets/app_text_field.dart';
import 'package:fit_wear/features/auth/ui/view_models/form_status.dart';
import 'package:fit_wear/features/auth/ui/widgets/auth_layout.dart';
import 'package:fit_wear/features/location/domain/models/location_models.dart';
import 'package:fit_wear/features/profile/ui/view_models/address_edit_view_model.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

/// Add or edit a saved place: label, point on the map, optional details.
class AddressEditView extends StatelessWidget {
  const AddressEditView({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final viewModel = context.read<AddressEditViewModel>();
    final labels = [l10n.placeHome, l10n.placeWork];
    return BlocConsumer<AddressEditViewModel, AddressEditState>(
      listenWhen: (previous, current) =>
          current.status == FormStatus.success && previous.status != current.status,
      listener: (context, state) => context.pop(true),
      builder: (context, state) {
        final location = state.location;
        return Scaffold(
          appBar: AppBar(title: Text(viewModel.existing == null ? l10n.addPlace : l10n.editPlace)),
          body: SafeArea(
            child: ListView(
              padding: context.pagePadding(AppSpacing.lg),
              children: [
                Wrap(
                  spacing: AppSpacing.xs,
                  children: [
                    for (final label in labels)
                      ChoiceChip(
                        label: Text(label),
                        selected: state.label == label,
                        onSelected: (_) => viewModel.labelChanged(label),
                      ),
                  ],
                ),
                const SizedBox(height: AppSpacing.sm),
                AppTextField(
                  key: ValueKey(labels.contains(state.label)),
                  label: l10n.placeName,
                  initialValue: state.label,
                  onChanged: viewModel.labelChanged,
                  maxLength: 40,
                  errorText: state.showErrors && !state.labelValid ? l10n.fieldRequired : null,
                ),
                const SizedBox(height: AppSpacing.sm),
                Text(l10n.locationLabel, style: context.textStyles.labelLarge),
                const SizedBox(height: AppSpacing.xs),
                Card(
                  child: ListTile(
                    leading: Icon(Icons.map_outlined, color: context.colors.primary),
                    title: Text(location?.label ?? l10n.pickOnMap),
                    subtitle: location?.address == null ? null : Text(location!.address!),
                    trailing: const Icon(Icons.chevron_right_rounded),
                    onTap: () async {
                      final picked = await LocationPickerRoute(
                        lat: location?.point.latitude,
                        lng: location?.point.longitude,
                      ).push<PickedLocation>(context);
                      if (picked != null) viewModel.locationPicked(picked);
                    },
                  ),
                ),
                if (state.showErrors && location == null) InlineError(l10n.pickOnMapRequired),
                const SizedBox(height: AppSpacing.md),
                AppTextField(
                  label: l10n.addressDetails,
                  hint: l10n.addressDetailsHint,
                  initialValue: state.addressLine,
                  onChanged: viewModel.addressLineChanged,
                  maxLength: 200,
                ),
                SwitchListTile(
                  contentPadding: EdgeInsets.zero,
                  title: Text(l10n.makeDefault),
                  value: state.isDefault,
                  onChanged: viewModel.defaultChanged,
                ),
                const SizedBox(height: AppSpacing.xs),
                Text(
                  l10n.placePrivacyNote,
                  style: context.textStyles.bodySmall?.copyWith(
                    color: context.colors.onSurfaceVariant,
                  ),
                ),
                if (state.failure != null) InlineError(state.failure!.localizedMessage(l10n)),
                const SizedBox(height: AppSpacing.lg),
                AppButton(label: l10n.save, isLoading: state.isSaving, onPressed: viewModel.save),
              ],
            ),
          ),
        );
      },
    );
  }
}
