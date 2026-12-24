import 'dart:async';
import 'dart:io';

import 'package:fit_wear/core/config/app_constants.dart';
import 'package:fit_wear/core/l10n/l10n.dart';
import 'package:fit_wear/core/services/image_picker_service.dart';
import 'package:fit_wear/core/theme/app_tokens.dart';
import 'package:fit_wear/core/widgets/adaptive.dart';
import 'package:fit_wear/core/widgets/network_photo.dart';
import 'package:fit_wear/features/listing/domain/models/listing_draft.dart';
import 'package:fit_wear/features/listing/ui/view_models/listing_editor_view_model.dart';
import 'package:fit_wear/features/listing/ui/widgets/editor/editor_common.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

/// Step 1: up to 10 photos. Long-press and drag to reorder; the first is the cover.
class PhotosStep extends StatelessWidget {
  const PhotosStep({required this.picker, super.key});

  final ImagePickerService picker;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final state = context.watch<ListingEditorViewModel>().state;
    final viewModel = context.read<ListingEditorViewModel>();
    final photos = state.draft.photos;
    return ListView(
      padding: context.pagePadding(),
      children: [
        EditorSection(
          title: l10n.photosTitle,
          hint: l10n.photosHint(ListingConfig.maxPhotos),
          error: editorFieldError(l10n, state, EditorStep.photos, 'photos'),
          child: SizedBox(
            height: 200,
            child: ReorderableListView.builder(
              scrollDirection: Axis.horizontal,
              buildDefaultDragHandles: false,
              itemCount: photos.length,
              onReorderItem: viewModel.movePhoto,
              footer: state.canAddPhotos
                  ? _AddTile(onTap: () => _pick(context, viewModel, state))
                  : null,
              itemBuilder: (context, index) => ReorderableDelayedDragStartListener(
                key: ValueKey(photos[index].key),
                index: index,
                child: _PhotoTile(
                  photo: photos[index],
                  isCover: index == 0,
                  onRemove: () => viewModel.removePhoto(photos[index].key),
                  onRetry: () => viewModel.retryPhoto(photos[index].key),
                ),
              ),
            ),
          ),
        ),
        Text(
          l10n.photoTips,
          style: context.textStyles.bodySmall?.copyWith(color: context.colors.onSurfaceVariant),
        ),
      ],
    );
  }

  Future<void> _pick(
    BuildContext context,
    ListingEditorViewModel viewModel,
    ListingEditorState state,
  ) async {
    final l10n = context.l10n;
    final source = await showModalBottomSheet<ImageSourceKind>(
      context: context,
      builder: (sheet) => SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            ListTile(
              leading: const Icon(Icons.photo_camera_outlined),
              title: Text(l10n.takePhoto),
              onTap: () => Navigator.pop(sheet, ImageSourceKind.camera),
            ),
            ListTile(
              leading: const Icon(Icons.photo_library_outlined),
              title: Text(l10n.chooseFromGallery),
              onTap: () => Navigator.pop(sheet, ImageSourceKind.gallery),
            ),
          ],
        ),
      ),
    );
    if (source == null) return;
    final room = ListingConfig.maxPhotos - state.draft.photos.length;
    final paths = source == ImageSourceKind.camera
        ? [?await picker.pick(ImageSourceKind.camera)]
        : await picker.pickMany(limit: room);
    unawaited(viewModel.addPhotos(paths));
  }
}

/// Adds a photo.
class _AddTile extends StatelessWidget {
  const _AddTile({required this.onTap});

  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsetsDirectional.only(end: AppSpacing.sm),
    child: AspectRatio(
      aspectRatio: 4 / 5,
      child: Material(
        color: context.colors.primaryContainer,
        borderRadius: BorderRadius.circular(AppRadii.card),
        child: InkWell(
          borderRadius: BorderRadius.circular(AppRadii.card),
          onTap: onTap,
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(Icons.add_a_photo_outlined, color: context.colors.onPrimaryContainer, size: 32),
              const SizedBox(height: AppSpacing.xs),
              Text(context.l10n.addPhotos, style: context.textStyles.labelLarge),
            ],
          ),
        ),
      ),
    ),
  );
}

/// One photo with its upload state; can be moved or removed.
class _PhotoTile extends StatelessWidget {
  const _PhotoTile({
    required this.photo,
    required this.isCover,
    required this.onRemove,
    required this.onRetry,
  });

  final DraftPhoto photo;
  final bool isCover;
  final VoidCallback onRemove;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final colors = context.colors;
    final image = photo.localPath != null && File(photo.localPath!).existsSync()
        ? Image.file(File(photo.localPath!), fit: BoxFit.cover, cacheWidth: 400)
        : NetworkPhoto(url: photo.remote?.thumbUrl, decodeWidth: 160);
    return Padding(
      padding: const EdgeInsetsDirectional.only(end: AppSpacing.sm),
      child: AspectRatio(
        aspectRatio: 4 / 5,
        child: ClipRRect(
          borderRadius: BorderRadius.circular(AppRadii.card),
          child: Stack(
            fit: StackFit.expand,
            children: [
              image,
              if (photo.state == PhotoUploadState.uploading)
                ColoredBox(
                  color: Colors.black38,
                  child: Center(
                    child: CircularProgressIndicator(
                      value: photo.progress > 0 ? photo.progress : null,
                      color: colors.onPrimary,
                      semanticsLabel: l10n.uploadingPhoto,
                    ),
                  ),
                ),
              if (photo.state == PhotoUploadState.failed)
                ColoredBox(
                  color: Colors.black54,
                  child: Center(
                    child: TextButton.icon(
                      style: TextButton.styleFrom(foregroundColor: Colors.white),
                      onPressed: onRetry,
                      icon: const Icon(Icons.refresh_rounded),
                      label: Text(l10n.retry),
                    ),
                  ),
                ),
              if (isCover)
                PositionedDirectional(
                  bottom: AppSpacing.xs,
                  start: AppSpacing.xs,
                  child: DecoratedBox(
                    decoration: BoxDecoration(
                      color: colors.primary,
                      borderRadius: BorderRadius.circular(AppRadii.pill),
                    ),
                    child: Padding(
                      padding: const EdgeInsets.symmetric(horizontal: AppSpacing.xs, vertical: 2),
                      child: Text(
                        l10n.coverPhoto,
                        style: context.textStyles.labelSmall?.copyWith(color: colors.onPrimary),
                      ),
                    ),
                  ),
                ),
              PositionedDirectional(
                top: 0,
                end: 0,
                child: IconButton(
                  tooltip: l10n.removePhoto,
                  onPressed: onRemove,
                  icon: const CircleAvatar(radius: 14, child: Icon(Icons.close_rounded, size: 16)),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
