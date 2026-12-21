# How to add a feature (MVVM)

Example: a "brands" list. Data flows Service -> Repository -> ViewModel -> View; events flow back.

1. **Folder**: `lib/features/brands/{data/{services,models,repositories},domain/{models,repositories},ui/{view_models,views,widgets}}`.
2. **Service** (`data/services/brands_api_service.dart`): thin calls to `ApiClient`, returns raw maps. Annotate `@lazySingleton`.
3. **DTO** (`data/models/brand_dto.dart`): `@JsonSerializable(fieldRename: FieldRename.snake, createToJson: false)` with `toDomain()`. Run `dart run build_runner build`.
4. **Domain model** (`domain/models/brand.dart`): immutable, `Equatable`. No JSON here.
5. **Repository contract** (`domain/repositories/brands_repository.dart`): returns `Future<Result<T>>`.
6. **Repository** (`data/repositories/brands_repository_impl.dart`): `@LazySingleton(as: BrandsRepository)`, `with RepositoryGuard`, wrap calls in `guard(() async => ...)`. Cache here if useful.
7. **ViewModel** (`ui/view_models/brands_view_model.dart` + `brands_state.dart`): `Cubit<BrandsState>`, `@injectable`. Rules: guard against double runs, `if (isClosed) return;` after every await, cancel tokens in `close()`, no `BuildContext`, no navigation.
8. **View** (`ui/views/brands_view.dart`): renders state with `BlocBuilder`/`BlocSelector`; one-off effects with `BlocListener`. Handle loading, empty, error (`ErrorView`), success. Strings from `context.l10n`, colours from the theme, sizes from `AppSpacing`/`AppRadii`.
9. **Route** (`core/router/app_router.dart`): add a `@TypedGoRoute` class whose `build` creates the ViewModel with `BlocProvider(create: (_) => getIt<BrandsViewModel>()..load())`. Run build_runner.
10. **Strings**: add keys to both `app_en.arb` and `app_ar.arb`, then `flutter gen-l10n`.
11. **Tests**: repository (fake service), ViewModel (`blocTest` + `mocktail`), View states (widget tests with `pumpApp`).
12. **Check**: `dart format lib test`, `flutter analyze` (zero issues), `flutter test`.

Lists: use cursor pagination (`next_cursor`, `has_more`), `ListView.builder`/slivers, and the pagination guards described in the skill notes (no double fetch, ignore stale pages, dedupe by id).
