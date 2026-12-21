import 'dart:async';

import 'package:fit_wear/core/l10n/l10n.dart';
import 'package:fit_wear/core/services/image_picker_service.dart';
import 'package:fit_wear/core/theme/app_tokens.dart';
import 'package:fit_wear/core/utils/load_status.dart';
import 'package:fit_wear/core/widgets/app_button.dart';
import 'package:fit_wear/core/widgets/fw_loader.dart';
import 'package:fit_wear/core/widgets/state_views.dart';
import 'package:fit_wear/features/listing/domain/models/listing_models.dart';
import 'package:fit_wear/features/listing/ui/view_models/listing_editor_view_model.dart';
import 'package:fit_wear/features/listing/ui/widgets/editor/deal_step.dart';
import 'package:fit_wear/features/listing/ui/widgets/editor/details_step.dart';
import 'package:fit_wear/features/listing/ui/widgets/editor/location_step.dart';
import 'package:fit_wear/features/listing/ui/widgets/editor/photos_step.dart';
import 'package:fit_wear/features/listing/ui/widgets/editor/review_step.dart';
import 'package:fit_wear/features/listing/ui/widgets/editor/size_step.dart';
import 'package:fit_wear/features/location/domain/models/location_models.dart';
import 'package:fit_wear/features/profile/domain/models/profile_models.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

/// S19: add or edit an item, in six short steps.
class ListingEditorView extends StatelessWidget {
  const ListingEditorView({
    required this.picker,
    required this.savedPlaces,
    required this.pickOnMap,
    required this.currency,
    required this.onPublished,
    required this.onSavedChanges,
    required this.onBlocked,
    super.key,
  });

  final ImagePickerService picker;
  final Future<List<Address>> savedPlaces;
  final Future<PickedLocation?> Function(BuildContext context, GeoPoint? near) pickOnMap;
  final String currency;
  final void Function(BuildContext context, ItemDetails item) onPublished;
  final void Function(BuildContext context) onSavedChanges;
  final void Function(BuildContext context, PublishBlocker blocker) onBlocked;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final viewModel = context.read<ListingEditorViewModel>();
    return BlocConsumer<ListingEditorViewModel, ListingEditorState>(
      listenWhen: (previous, current) =>
          (current.published != null && previous.published == null) ||
          (current.savedChanges && !previous.savedChanges) ||
          (current.blocker != null && previous.blocker != current.blocker) ||
          (current.saveFailure != null && previous.saveFailure != current.saveFailure),
      listener: (context, state) {
        if (state.published != null) {
          onPublished(context, state.published!);
        } else if (state.savedChanges) {
          onSavedChanges(context);
        } else if (state.blocker != null) {
          onBlocked(context, state.blocker!);
        } else if (state.saveFailure != null) {
          ScaffoldMessenger.of(context)
              .showSnackBar(SnackBar(content: Text(state.saveFailure!.localizedMessage(l10n))));
        }
      },
      builder: (context, state) {
        final title = state.isEditingLiveItem ? l10n.editItem : l10n.addItemTitle;
        if (state.loadStatus == LoadStatus.loading) {
          return Scaffold(
            appBar: AppBar(title: Text(title)),
            body: const FwLoadingView(),
          );
        }
        if (state.loadStatus == LoadStatus.failure) {
          return Scaffold(
            appBar: AppBar(title: Text(title)),
            body: ErrorView(
              failure: state.loadFailure!,
              onRetry: () => viewModel.start(itemId: state.draft.serverId),
            ),
          );
        }
        final index = state.step.index;
        final total = EditorStep.values.length;
        return PopScope(
          canPop: index == 0,
          onPopInvokedWithResult: (didPop, _) {
            if (!didPop) viewModel.back();
          },
          child: Scaffold(
            appBar: AppBar(
              title: Text(title),
              actions: [
                if (!state.isEditingLiveItem && !state.draft.isEmpty)
                  IconButton(
                    tooltip: l10n.discardDraft,
                    icon: const Icon(Icons.delete_outline_rounded),
                    onPressed: () => _confirmDiscard(context, viewModel),
                  ),
              ],
              bottom: PreferredSize(
                preferredSize: const Size.fromHeight(AppSpacing.xxl),
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(
                    AppSpacing.md,
                    0,
                    AppSpacing.md,
                    AppSpacing.xs,
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Semantics(
                        liveRegion: true,
                        child: Text(
                          l10n.stepOf(index + 1, total, _stepName(l10n, state.step)),
                          style: context.textStyles.labelLarge,
                        ),
                      ),
                      const SizedBox(height: AppSpacing.xs),
                      LinearProgressIndicator(
                        value: (index + 1) / total,
                        borderRadius: BorderRadius.circular(AppRadii.pill),
                      ),
                    ],
                  ),
                ),
              ),
            ),
            body: SafeArea(
              bottom: false,
              child: AnimatedSwitcher(
                duration: MediaQuery.disableAnimationsOf(context)
                    ? Duration.zero
                    : AppMotion.medium,
                child: KeyedSubtree(
                  key: ValueKey(state.step),
                  child: switch (state.step) {
                    EditorStep.photos => PhotosStep(picker: picker),
                    EditorStep.details => const DetailsStep(),
                    EditorStep.size => const SizeStep(),
                    EditorStep.deal => DealStep(currency: currency),
                    EditorStep.location => FutureBuilder<List<Address>>(
                      future: savedPlaces,
                      builder: (context, snapshot) => LocationStep(
                        savedPlaces: snapshot.data ?? const [],
                        pickOnMap: (near) => pickOnMap(context, near),
                      ),
                    ),
                    EditorStep.review => ReviewStep(currency: currency),
                  },
                ),
              ),
            ),
            bottomNavigationBar: SafeArea(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(
                  AppSpacing.md,
                  AppSpacing.xs,
                  AppSpacing.md,
                  AppSpacing.sm,
                ),
                child: Row(
                  children: [
                    if (index > 0) ...[
                      Expanded(
                        child: AppButton(
                          label: l10n.back,
                          variant: AppButtonVariant.secondary,
                          onPressed: viewModel.back,
                        ),
                      ),
                      const SizedBox(width: AppSpacing.sm),
                    ],
                    Expanded(
                      flex: 2,
                      child: state.step == EditorStep.review
                          ? AppButton(
                              label: state.isEditingLiveItem ? l10n.saveChanges : l10n.publish,
                              isLoading: state.isPublishing,
                              onPressed: viewModel.publish,
                            )
                          : AppButton(
                              label: l10n.next,
                              isLoading: state.isSaving,
                              onPressed: state.isUploadingPhotos && state.step == EditorStep.photos
                                  ? null
                                  : viewModel.next,
                            ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        );
      },
    );
  }

  static String _stepName(AppLocalizations l10n, EditorStep step) => switch (step) {
    EditorStep.photos => l10n.photosTitle,
    EditorStep.details => l10n.stepDetails,
    EditorStep.size => l10n.sizeTitle,
    EditorStep.deal => l10n.dealTitle,
    EditorStep.location => l10n.stepLocation,
    EditorStep.review => l10n.stepReview,
  };

  Future<void> _confirmDiscard(BuildContext context, ListingEditorViewModel viewModel) async {
    final l10n = context.l10n;
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialog) => AlertDialog(
        title: Text(l10n.discardDraftTitle),
        content: Text(l10n.discardDraftBody),
        actions: [
          TextButton(onPressed: () => Navigator.pop(dialog, false), child: Text(l10n.cancel)),
          TextButton(onPressed: () => Navigator.pop(dialog, true), child: Text(l10n.discard)),
        ],
      ),
    );
    if (confirmed ?? false) unawaited(viewModel.discardDraft());
  }
}
