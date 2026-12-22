import 'dart:async';

import 'package:fit_wear/core/l10n/l10n.dart';
import 'package:fit_wear/core/services/image_picker_service.dart';
import 'package:fit_wear/core/theme/app_tokens.dart';
import 'package:fit_wear/core/widgets/adaptive.dart';
import 'package:fit_wear/core/widgets/app_button.dart';
import 'package:fit_wear/core/widgets/app_text_field.dart';
import 'package:fit_wear/core/widgets/avatar.dart';
import 'package:fit_wear/core/widgets/fw_loader.dart';
import 'package:fit_wear/features/auth/domain/models/app_user.dart';
import 'package:fit_wear/features/auth/ui/view_models/form_status.dart';
import 'package:fit_wear/features/auth/ui/widgets/auth_layout.dart';
import 'package:fit_wear/features/profile/ui/view_models/edit_profile_view_model.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

/// S45: edit name, bio, city and photo.
class EditProfileView extends StatelessWidget {
  const EditProfileView({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final viewModel = context.read<EditProfileViewModel>();
    return BlocConsumer<EditProfileViewModel, EditProfileState>(
      listenWhen: (previous, current) =>
          previous.status != current.status ||
          (current.failure != null && previous.failure != current.failure),
      listener: (context, state) {
        if (state.status == FormStatus.success) {
          ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(l10n.profileSaved)));
          context.pop();
        } else if (state.failure != null && state.status != FormStatus.failure) {
          ScaffoldMessenger.of(context)
              .showSnackBar(SnackBar(content: Text(state.failure!.localizedMessage(l10n))));
        }
      },
      builder: (context, state) => Scaffold(
        appBar: AppBar(title: Text(l10n.editProfile)),
        body: SafeArea(
          child: ListView(
            padding: context.pagePadding(AppSpacing.lg),
            children: [
              Center(
                child: Stack(
                  alignment: Alignment.center,
                  children: [
                    Avatar(size: 112, url: state.user.avatarUrl, name: state.name),
                    if (state.isUploadingAvatar) const FwLoader(),
                  ],
                ),
              ),
              const SizedBox(height: AppSpacing.sm),
              Center(
                child: TextButton.icon(
                  icon: const Icon(Icons.photo_camera_outlined),
                  label: Text(l10n.changePhoto),
                  onPressed: state.isUploadingAvatar
                      ? null
                      : () => _photoSheet(context, state.user.avatarUrl != null),
                ),
              ),
              const SizedBox(height: AppSpacing.lg),
              AppTextField(
                label: l10n.nameLabel,
                initialValue: state.name,
                onChanged: viewModel.nameChanged,
                maxLength: 80,
                autofillHints: const [AutofillHints.name],
                errorText:
                    state.serverError('name') ??
                    (state.showErrors && !state.nameValid ? l10n.nameTooShort : null),
              ),
              const SizedBox(height: AppSpacing.sm),
              AppTextField(
                label: l10n.bioLabel,
                hint: l10n.bioHint,
                initialValue: state.bio,
                onChanged: viewModel.bioChanged,
                maxLength: EditProfileState.maxBio,
                maxLines: 4,
                errorText: state.serverError('bio'),
              ),
              const SizedBox(height: AppSpacing.sm),
              Text(l10n.cityLabel, style: context.textStyles.labelLarge),
              const SizedBox(height: AppSpacing.xs),
              DropdownMenu<CityRef?>(
                expandedInsets: EdgeInsets.zero,
                initialSelection: state.cities
                    .where((city) => city.id == state.city?.id)
                    .firstOrNull,
                hintText: l10n.chooseCityTitle,
                enableFilter: true,
                requestFocusOnTap: true,
                onSelected: viewModel.cityChanged,
                dropdownMenuEntries: [
                  for (final city in state.cities) DropdownMenuEntry(value: city, label: city.name),
                ],
              ),
              if (state.failure != null && state.status == FormStatus.failure)
                InlineError(state.failure!.localizedMessage(l10n)),
              const SizedBox(height: AppSpacing.xl),
              AppButton(
                label: l10n.save,
                isLoading: state.isSaving,
                onPressed: state.hasChanges ? viewModel.save : null,
              ),
            ],
          ),
        ),
      ),
    );
  }

  Future<void> _photoSheet(BuildContext context, bool hasPhoto) async {
    final l10n = context.l10n;
    final viewModel = context.read<EditProfileViewModel>();
    await showModalBottomSheet<void>(
      context: context,
      builder: (sheetContext) => SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            ListTile(
              leading: const Icon(Icons.photo_camera_outlined),
              title: Text(l10n.takePhoto),
              onTap: () {
                Navigator.pop(sheetContext);
                unawaited(viewModel.changeAvatar(ImageSourceKind.camera));
              },
            ),
            ListTile(
              leading: const Icon(Icons.photo_library_outlined),
              title: Text(l10n.chooseFromGallery),
              onTap: () {
                Navigator.pop(sheetContext);
                unawaited(viewModel.changeAvatar(ImageSourceKind.gallery));
              },
            ),
            if (hasPhoto)
              ListTile(
                leading: Icon(Icons.delete_outline_rounded, color: context.colors.error),
                title: Text(l10n.removePhoto),
                onTap: () {
                  Navigator.pop(sheetContext);
                  unawaited(viewModel.removeAvatar());
                },
              ),
          ],
        ),
      ),
    );
  }
}
