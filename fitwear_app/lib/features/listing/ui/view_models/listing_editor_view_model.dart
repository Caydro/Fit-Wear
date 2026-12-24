import 'dart:async';

import 'package:dio/dio.dart';
import 'package:equatable/equatable.dart';
import 'package:fit_wear/core/config/app_constants.dart';
import 'package:fit_wear/core/error/failure.dart';
import 'package:fit_wear/core/error/result.dart';
import 'package:fit_wear/core/network/resilience/concurrency_limiter.dart';
import 'package:fit_wear/core/network/resilience/debouncer.dart';
import 'package:fit_wear/core/utils/idempotency_key.dart';
import 'package:fit_wear/core/utils/load_status.dart';
import 'package:fit_wear/features/catalog/domain/models/catalog_models.dart';
import 'package:fit_wear/features/catalog/domain/repositories/catalog_repository.dart';
import 'package:fit_wear/features/listing/domain/models/listing_draft.dart';
import 'package:fit_wear/features/listing/domain/models/listing_models.dart';
import 'package:fit_wear/features/listing/domain/repositories/listing_repository.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

/// The steps of adding an item, in order.
enum EditorStep { photos, details, size, deal, location, review }

/// Which step owns a field the server reports as missing or invalid.
EditorStep stepForField(String field) => switch (field) {
  'photos' || 'photo' => EditorStep.photos,
  'size_value_id' => EditorStep.size,
  'deal_type' || 'price_minor' => EditorStep.deal,
  'location' ||
  'latitude' ||
  'longitude' ||
  'delivery' ||
  'shipping_paid_by' => EditorStep.location,
  _ => EditorStep.details,
};

/// The item being written: step, photos, problems and saving.
class ListingEditorState extends Equatable {
  const ListingEditorState({
    this.loadStatus = LoadStatus.loading,
    this.loadFailure,
    this.lookups,
    this.draft = const ListingDraft(),
    this.step = EditorStep.photos,
    this.isEditingLiveItem = false,
    this.isSaving = false,
    this.saveFailure,
    this.fieldErrors = const {},
    this.showStepErrors = false,
    this.isPublishing = false,
    this.blocker,
    this.published,
    this.savedChanges = false,
    this.feePreview,
    this.brandSuggestions = const [],
    this.isSearchingBrands = false,
  });

  final LoadStatus loadStatus;
  final Failure? loadFailure;
  final ListingLookups? lookups;
  final ListingDraft draft;
  final EditorStep step;

  /// Editing a listing that is already live: "Save changes" instead of "Publish".
  final bool isEditingLiveItem;
  final bool isSaving;
  final Failure? saveFailure;

  /// Server field errors (field -> message), shown on the right step.
  final Map<String, String> fieldErrors;
  final bool showStepErrors;
  final bool isPublishing;
  final PublishBlocker? blocker;

  /// Set once publishing succeeded.
  final ItemDetails? published;

  /// Set once "Save changes" on a live listing succeeded.
  final bool savedChanges;
  final FeePreview? feePreview;
  final List<BrandOption> brandSuggestions;
  final bool isSearchingBrands;

  bool get isUploadingPhotos => draft.photos.any((p) => p.state == PhotoUploadState.uploading);
  bool get hasFailedPhotos => draft.photos.any((p) => p.state == PhotoUploadState.failed);
  int get uploadedPhotoCount => draft.photos.where((p) => p.isUploaded).length;
  bool get canAddPhotos => draft.photos.length < ListingConfig.maxPhotos;

  CategoryNode? get type => lookups?.typeById(draft.categoryId);

  List<SizeSystem> get allowedSizeSystems {
    final codes = type?.sizeSystems ?? const [];
    final kids = const {'girls', 'boys', 'baby'}.contains(draft.audience);
    return [
      for (final system in lookups?.sizeSystems ?? const <SizeSystem>[])
        if (codes.contains(system.code) && (system.code != 'kids_age' || kids)) system,
    ];
  }

  /// Local problems on a step (field -> problem key), mirroring the API rules.
  Map<String, String> problemsFor(EditorStep step) {
    final d = draft;
    final problems = <String, String>{};
    switch (step) {
      case EditorStep.photos:
        if (uploadedPhotoCount == 0) problems['photos'] = 'photo_required';
        if (isUploadingPhotos) problems['photos'] = 'photos_uploading';
      case EditorStep.details:
        final title = d.title.trim().length;
        if (title < 5 || title > 80) problems['title'] = 'title_length';
        if (d.audience == null) problems['audience'] = 'required';
        if (d.categoryId == null) {
          problems['category_id'] = 'required';
        } else if (d.audience != null && !(type?.audiences.contains(d.audience) ?? true)) {
          problems['category_id'] = 'audience_mismatch';
        }
        if (d.condition == null) problems['condition'] = 'required';
      case EditorStep.size:
        final systems = allowedSizeSystems;
        if ((type?.sizeSystems.isNotEmpty ?? false) &&
            !systems.any((s) => s.values.any((v) => v.id == d.sizeValueId))) {
          problems['size_value_id'] = 'required';
        }
      case EditorStep.deal:
        if (d.dealType == null) {
          problems['deal_type'] = 'required';
        } else if (d.dealType!.needsPrice && d.priceMinor == null) {
          problems['price_minor'] = 'required';
        }
      case EditorStep.location:
        if (!d.hasLocation) problems['location'] = 'required';
        if (!d.deliveryMeetup && !d.deliveryShipping) {
          problems['delivery'] = 'required';
        } else if (d.deliveryShipping && d.shippingPaidBy == null) {
          problems['shipping_paid_by'] = 'required';
        }
      case EditorStep.review:
        for (final s in EditorStep.values.where((s) => s != EditorStep.review)) {
          problems.addAll(problemsFor(s));
        }
    }
    return problems;
  }

  ListingEditorState copyWith({
    LoadStatus? loadStatus,
    Failure? loadFailure,
    ListingLookups? lookups,
    ListingDraft? draft,
    EditorStep? step,
    bool? isEditingLiveItem,
    bool? isSaving,
    Failure? saveFailure,
    Map<String, String>? fieldErrors,
    bool? showStepErrors,
    bool? isPublishing,
    PublishBlocker? blocker,
    ItemDetails? published,
    bool? savedChanges,
    FeePreview? feePreview,
    bool clearFeePreview = false,
    List<BrandOption>? brandSuggestions,
    bool? isSearchingBrands,
  }) => ListingEditorState(
    loadStatus: loadStatus ?? this.loadStatus,
    loadFailure: loadFailure ?? this.loadFailure,
    lookups: lookups ?? this.lookups,
    draft: draft ?? this.draft,
    step: step ?? this.step,
    isEditingLiveItem: isEditingLiveItem ?? this.isEditingLiveItem,
    isSaving: isSaving ?? this.isSaving,
    saveFailure: saveFailure,
    fieldErrors: fieldErrors ?? this.fieldErrors,
    showStepErrors: showStepErrors ?? this.showStepErrors,
    isPublishing: isPublishing ?? this.isPublishing,
    blocker: blocker,
    published: published ?? this.published,
    savedChanges: savedChanges ?? false,
    feePreview: clearFeePreview ? null : (feePreview ?? this.feePreview),
    brandSuggestions: brandSuggestions ?? this.brandSuggestions,
    isSearchingBrands: isSearchingBrands ?? this.isSearchingBrands,
  );

  @override
  List<Object?> get props => [
    loadStatus,
    loadFailure,
    lookups,
    draft,
    step,
    isEditingLiveItem,
    isSaving,
    saveFailure,
    fieldErrors,
    showStepErrors,
    isPublishing,
    blocker,
    published,
    savedChanges,
    feePreview,
    brandSuggestions,
    isSearchingBrands,
  ];
}

/// S19: the add/edit item wizard (photos -> details -> size -> deal -> location
/// -> review). A new listing is saved on the device after every change; the
/// server copy is created with the first photo and updated on each "Next".
class ListingEditorViewModel extends Cubit<ListingEditorState> {
  ListingEditorViewModel(this._listings, this._catalog, this._drafts)
    : super(const ListingEditorState());

  final ListingRepository _listings;
  final CatalogRepository _catalog;
  final ListingDraftStore _drafts;

  final _autosave = Debouncer(ListingConfig.autosaveDelay);
  final _feeDebouncer = Debouncer(ListingConfig.feePreviewDebounce);
  final _brandDebouncer = Debouncer(UiConfig.searchDebounce);
  final _uploads = ConcurrencyLimiter(2);
  final Map<String, CancelToken> _uploadTokens = {};
  final String _createKey = newIdempotencyKey();
  Future<String?>? _creatingServerDraft;
  CancelToken? _feeToken;
  CancelToken? _brandToken;
  int _photoSeq = 0;

  /// Loads lookups, then the listing to edit ([itemId]) or the saved new draft.
  Future<void> start({String? itemId}) async {
    emit(state.copyWith(loadStatus: LoadStatus.loading));
    final lookups = await _catalog.listingLookups();
    if (isClosed) return;
    if (lookups case Err(:final failure)) {
      emit(state.copyWith(loadStatus: LoadStatus.failure, loadFailure: failure));
      return;
    }
    var draft = const ListingDraft();
    var live = false;
    if (itemId != null) {
      final item = await _listings.item(itemId);
      if (isClosed) return;
      switch (item) {
        case Ok(:final value):
          draft = ListingDraft.fromDetails(value);
          live = value.status != ItemStatus.draft;
        case Err(:final failure):
          emit(state.copyWith(loadStatus: LoadStatus.failure, loadFailure: failure));
          return;
      }
    } else {
      draft = _drafts.load() ?? const ListingDraft();
    }
    emit(
      state.copyWith(
        loadStatus: LoadStatus.ready,
        lookups: lookups.valueOrNull,
        draft: draft,
        isEditingLiveItem: live,
        step: draft.photos.isEmpty ? EditorStep.photos : EditorStep.details,
      ),
    );
    if (draft.priceMinor != null) _requestFeePreview(draft.priceMinor!);
  }

  /// Every field change goes through here.
  void update(ListingDraft Function(ListingDraft draft) change) {
    final next = change(state.draft);
    if (next == state.draft) return;
    final priceChanged = next.priceMinor != state.draft.priceMinor;
    emit(state.copyWith(draft: next));
    _scheduleLocalSave();
    if (priceChanged) {
      next.priceMinor == null
          ? emit(state.copyWith(clearFeePreview: true))
          : _requestFeePreview(next.priceMinor!);
    }
  }

  void typeSelected(CategoryNode type) => update((d) {
    final keepSize =
        state.lookups?.sizeById(d.sizeValueId) != null &&
        state
            .allowedSizeSystemsFor(type, d.audience)
            .any((s) => s.values.any((v) => v.id == d.sizeValueId));
    return d.copyWith(categoryId: type.id, clearSize: !keepSize);
  });

  // ------------------------------------------------------------- photos

  Future<void> addPhotos(List<String> paths) async {
    final room = ListingConfig.maxPhotos - state.draft.photos.length;
    final added = [
      for (final path in paths.take(room))
        DraftPhoto(
          key: 'local${_photoSeq++}',
          localPath: path,
          state: PhotoUploadState.uploading,
          progress: 0,
        ),
    ];
    if (added.isEmpty) return;
    update((d) => d.copyWith(photos: [...d.photos, ...added]));
    await Future.wait(added.map(_upload));
  }

  Future<void> retryPhoto(String key) async {
    final photo = state.draft.photos.where((p) => p.key == key).firstOrNull;
    if (photo == null || photo.state != PhotoUploadState.failed) return;
    _replacePhoto(key, (p) => p.copyWith(state: PhotoUploadState.uploading, progress: 0));
    await _upload(photo);
  }

  Future<void> removePhoto(String key) async {
    final photo = state.draft.photos.where((p) => p.key == key).firstOrNull;
    if (photo == null) return;
    _uploadTokens.remove(key)?.cancel();
    update((d) => d.copyWith(photos: d.photos.where((p) => p.key != key).toList()));
    final serverId = state.draft.serverId;
    if (photo.remote != null && serverId != null) {
      final result = await _listings.deletePhoto(serverId, photo.remote!.id);
      if (isClosed) return;
      if (result case Err(:final failure)) {
        // Put it back: the server still has it (e.g. last photo of a live listing).
        update((d) => d.copyWith(photos: [...d.photos, photo]));
        emit(state.copyWith(saveFailure: failure));
      }
    }
  }

  /// Drag to reorder; the first photo is the cover.
  Future<void> movePhoto(int from, int to) async {
    final photos = [...state.draft.photos];
    if (from < 0 || from >= photos.length) return;
    final moved = photos.removeAt(from);
    photos.insert(to.clamp(0, photos.length), moved);
    update((d) => d.copyWith(photos: photos));
    await _syncPhotoOrder();
  }

  Future<void> _upload(DraftPhoto photo) => _uploads.run(() async {
    final serverId = await _ensureServerDraft();
    if (isClosed) return;
    if (serverId == null) {
      _replacePhoto(photo.key, (p) => p.copyWith(state: PhotoUploadState.failed));
      return;
    }
    final token = _uploadTokens[photo.key] = CancelToken();
    final result = await _listings.uploadPhoto(
      serverId,
      photo.localPath!,
      cancelToken: token,
      onProgress: (progress) {
        if (!isClosed) _replacePhoto(photo.key, (p) => p.copyWith(progress: progress));
      },
    );
    _uploadTokens.remove(photo.key);
    if (isClosed || token.isCancelled) return;
    switch (result) {
      case Ok(:final value):
        _replacePhoto(
          photo.key,
          (p) => p.copyWith(remote: value, state: PhotoUploadState.uploaded, progress: 1),
        );
        await _syncPhotoOrder();
      case Err(:final failure):
        _replacePhoto(photo.key, (p) => p.copyWith(state: PhotoUploadState.failed));
        emit(state.copyWith(saveFailure: failure));
    }
  });

  Future<void> _syncPhotoOrder() async {
    final serverId = state.draft.serverId;
    final photos = state.draft.photos;
    if (serverId == null || photos.isEmpty || photos.any((p) => !p.isUploaded)) return;
    await _listings.reorderPhotos(serverId, [for (final p in photos) p.remote!.id]);
  }

  void _replacePhoto(String key, DraftPhoto Function(DraftPhoto photo) change) => update(
    (d) => d.copyWith(
      photos: [
        for (final p in d.photos)
          if (p.key == key) change(p) else p,
      ],
    ),
  );

  /// Creates the server draft once, even when several photos start uploading together.
  Future<String?> _ensureServerDraft() async {
    final existing = state.draft.serverId;
    if (existing != null) return existing;
    return await (_creatingServerDraft ??= () async {
      final result = await _listings.createDraft(state.draft, idempotencyKey: _createKey);
      if (isClosed) return null;
      switch (result) {
        case Ok(:final value):
          update((d) => d.copyWith(serverId: value.id));
          return value.id;
        case Err(:final failure):
          _creatingServerDraft = null;
          emit(state.copyWith(saveFailure: failure));
          return null;
      }
    }());
  }

  // ------------------------------------------------------------- steps

  void goTo(EditorStep step) => emit(state.copyWith(step: step, showStepErrors: false));

  void back() {
    if (state.step.index == 0) return;
    goTo(EditorStep.values[state.step.index - 1]);
  }

  /// Validates the step locally, saves to the server, then moves on.
  Future<void> next() async {
    if (state.isSaving || state.step == EditorStep.review) return;
    if (state.problemsFor(state.step).isNotEmpty) {
      emit(state.copyWith(showStepErrors: true));
      return;
    }
    // A live listing can only be saved complete, so its steps are saved at the end.
    if (!state.isEditingLiveItem && !await _saveToServer()) return;
    if (isClosed) return;
    goTo(EditorStep.values[state.step.index + 1]);
  }

  Future<bool> _saveToServer() async {
    final serverId = await _ensureServerDraft();
    if (isClosed || serverId == null) return false;
    emit(state.copyWith(isSaving: true));
    final result = await _listings.save(serverId, state.draft);
    if (isClosed) return false;
    switch (result) {
      case Ok():
        emit(state.copyWith(isSaving: false, fieldErrors: const {}));
        return true;
      case Err(:final ValidationFailure failure):
        _showFieldErrors(failure);
        emit(state.copyWith(isSaving: false));
        return false;
      case Err(:final failure):
        emit(state.copyWith(isSaving: false, saveFailure: failure));
        return false;
    }
  }

  // ------------------------------------------------------------- publish

  Future<void> publish() async {
    if (state.isPublishing) return;
    final problems = state.problemsFor(EditorStep.review);
    if (problems.isNotEmpty) {
      emit(state.copyWith(step: stepForField(problems.keys.first), showStepErrors: true));
      return;
    }
    emit(state.copyWith(isPublishing: true));
    final saved = await _saveToServer();
    if (isClosed) return;
    if (!saved) {
      emit(state.copyWith(isPublishing: false));
      return;
    }
    if (state.isEditingLiveItem) {
      emit(state.copyWith(isPublishing: false, savedChanges: true));
      return;
    }
    final result = await _listings.publish(state.draft.serverId!);
    if (isClosed) return;
    switch (result) {
      case Ok(:final value):
        _autosave.cancel();
        await _drafts.clear();
        if (isClosed) return;
        emit(state.copyWith(isPublishing: false, published: value));
      case Err(failure: ForbiddenFailure(code: 'phone_unverified')):
        emit(state.copyWith(isPublishing: false, blocker: PublishBlocker.phoneUnverified));
      case Err(failure: ForbiddenFailure(code: 'terms_required')):
        emit(state.copyWith(isPublishing: false, blocker: PublishBlocker.termsRequired));
      case Err(:final ValidationFailure failure):
        _showFieldErrors(failure);
        emit(state.copyWith(isPublishing: false));
      case Err(:final failure):
        emit(state.copyWith(isPublishing: false, saveFailure: failure));
    }
  }

  void _showFieldErrors(ValidationFailure failure) {
    final errors = {
      for (final entry in failure.fieldErrors.entries)
        if (entry.value.isNotEmpty) entry.key: entry.value.first,
    };
    emit(
      state.copyWith(
        fieldErrors: errors,
        showStepErrors: true,
        step: errors.isEmpty ? state.step : stepForField(errors.keys.first),
      ),
    );
  }

  /// Throws the saved new-listing draft away and starts over.
  Future<void> discardDraft() async {
    final serverId = state.draft.serverId;
    _autosave.cancel();
    await _drafts.clear();
    if (serverId != null && !state.isEditingLiveItem) await _listings.delete(serverId);
    if (isClosed) return;
    emit(
      state.copyWith(draft: const ListingDraft(), step: EditorStep.photos, fieldErrors: const {}),
    );
  }

  // ------------------------------------------------------------- helpers

  void searchBrands(String query) {
    _brandToken?.cancel();
    if (query.trim().length < 2) {
      _brandDebouncer.cancel();
      emit(state.copyWith(brandSuggestions: const [], isSearchingBrands: false));
      return;
    }
    emit(state.copyWith(isSearchingBrands: true));
    _brandDebouncer(() async {
      final token = _brandToken = CancelToken();
      final result = await _catalog.searchBrands(query.trim(), cancelToken: token);
      if (isClosed || token.isCancelled) return;
      emit(
        state.copyWith(isSearchingBrands: false, brandSuggestions: result.valueOrNull ?? const []),
      );
    });
  }

  void _requestFeePreview(int priceMinor) {
    _feeToken?.cancel();
    _feeDebouncer(() async {
      final token = _feeToken = CancelToken();
      final result = await _listings.feePreview(priceMinor, cancelToken: token);
      if (isClosed || token.isCancelled || state.draft.priceMinor != priceMinor) return;
      if (result case Ok(:final value)) emit(state.copyWith(feePreview: value));
    });
  }

  void _scheduleLocalSave() {
    if (state.isEditingLiveItem) return;
    _autosave(() => unawaited(_drafts.save(state.draft)));
  }

  @override
  Future<void> close() async {
    // Save immediately on exit so the last keystrokes are kept.
    if (!state.isEditingLiveItem && state.published == null && !state.draft.isEmpty) {
      await _drafts.save(state.draft);
    }
    _autosave.dispose();
    _feeDebouncer.dispose();
    _brandDebouncer.dispose();
    _feeToken?.cancel();
    _brandToken?.cancel();
    for (final token in _uploadTokens.values) {
      token.cancel();
    }
    await super.close();
  }
}

/// The size systems that suit a kind of clothing; ages only for children.
extension on ListingEditorState {
  List<SizeSystem> allowedSizeSystemsFor(CategoryNode type, String? audience) {
    final kids = const {'girls', 'boys', 'baby'}.contains(audience);
    return [
      for (final system in lookups?.sizeSystems ?? const <SizeSystem>[])
        if (type.sizeSystems.contains(system.code) && (system.code != 'kids_age' || kids)) system,
    ];
  }
}
