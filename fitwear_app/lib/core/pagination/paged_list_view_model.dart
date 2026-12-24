import 'package:dio/dio.dart';
import 'package:equatable/equatable.dart';
import 'package:fit_wear/core/error/failure.dart';
import 'package:fit_wear/core/error/result.dart';
import 'package:fit_wear/core/utils/load_status.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

/// One page of a cursor-paginated list.
class CursorPage<T> {
  const CursorPage({required this.items, this.nextCursor});

  final List<T> items;
  final String? nextCursor;
}

/// One long list: what is loaded, whether there is more, and what went wrong.
class PagedState<T> extends Equatable {
  const PagedState({
    this.status = LoadStatus.loading,
    this.items = const [],
    this.nextCursor,
    this.hasMore = true,
    this.isLoadingMore = false,
    this.failure,
    this.loadMoreFailure,
  });

  final LoadStatus status;
  final List<T> items;
  final String? nextCursor;
  final bool hasMore;
  final bool isLoadingMore;
  final Failure? failure;
  final Failure? loadMoreFailure;

  bool get isEmpty => status == LoadStatus.ready && items.isEmpty;

  @override
  List<Object?> get props => [
    status,
    items,
    nextCursor,
    hasMore,
    isLoadingMore,
    failure,
    loadMoreFailure,
  ];
}

/// Base ViewModel for any cursor-paginated list: refresh, load more, and the
/// guards every list needs (no double fetch, stale pages ignored after a
/// refresh, duplicates dropped by id).
abstract class PagedListViewModel<T> extends Cubit<PagedState<T>> {
  PagedListViewModel() : super(PagedState<T>());

  CancelToken? _cancelToken;
  int _generation = 0;

  Future<Result<CursorPage<T>>> fetchPage(String? cursor, CancelToken cancelToken);

  /// Stable id used to drop duplicates when pages overlap.
  Object idOf(T item);

  Future<void> refresh() async {
    _cancelToken?.cancel();
    final token = _cancelToken = CancelToken();
    final generation = ++_generation;
    emit(PagedState<T>(items: state.items));
    final result = await fetchPage(null, token);
    if (isClosed || generation != _generation) return;
    switch (result) {
      case Ok(value: final page):
        emit(
          PagedState<T>(
            status: LoadStatus.ready,
            items: page.items,
            nextCursor: page.nextCursor,
            hasMore: page.nextCursor != null,
          ),
        );
      case Err(failure: CancelledFailure()):
        break;
      case Err(:final failure):
        emit(PagedState<T>(status: LoadStatus.failure, failure: failure));
    }
  }

  /// Fetches the first page again without showing a loader (live updates).
  /// Keeps what is on screen if it fails.
  Future<void> reloadQuietly() async {
    if (state.status != LoadStatus.ready) {
      await refresh();
      return;
    }
    final generation = ++_generation;
    final result = await fetchPage(null, _cancelToken ?? CancelToken());
    if (isClosed || generation != _generation) return;
    if (result case Ok(value: final page)) {
      emit(
        PagedState<T>(
          status: LoadStatus.ready,
          items: page.items,
          nextCursor: page.nextCursor,
          hasMore: page.nextCursor != null,
        ),
      );
    }
  }

  /// Replaces matching items in place (an item changed elsewhere).
  void replaceWhere(bool Function(T item) test, T replacement) => emit(
    _copy(state, items: state.items.map((item) => test(item) ? replacement : item).toList()),
  );

  Future<void> loadMore() async {
    final current = state;
    if (current.status != LoadStatus.ready || current.isLoadingMore || !current.hasMore) return;
    final generation = _generation;
    emit(_copy(current, isLoadingMore: true));
    final result = await fetchPage(current.nextCursor, _cancelToken ?? CancelToken());
    if (isClosed || generation != _generation) return;
    switch (result) {
      case Ok(value: final page):
        final seen = current.items.map(idOf).toSet();
        emit(
          PagedState<T>(
            status: LoadStatus.ready,
            items: [...current.items, ...page.items.where((item) => seen.add(idOf(item)))],
            nextCursor: page.nextCursor,
            hasMore: page.nextCursor != null,
          ),
        );
      case Err(:final failure):
        emit(_copy(current, loadMoreFailure: failure));
    }
  }

  /// Removes an item locally (after delete) without a reload.
  void removeWhere(bool Function(T item) test) =>
      emit(_copy(state, items: state.items.where((item) => !test(item)).toList()));

  PagedState<T> _copy(
    PagedState<T> s, {
    List<T>? items,
    bool isLoadingMore = false,
    Failure? loadMoreFailure,
  }) => PagedState<T>(
    status: s.status,
    items: items ?? s.items,
    nextCursor: s.nextCursor,
    hasMore: s.hasMore,
    isLoadingMore: isLoadingMore,
    failure: s.failure,
    loadMoreFailure: loadMoreFailure,
  );

  @override
  Future<void> close() async {
    _cancelToken?.cancel();
    await super.close();
  }
}
