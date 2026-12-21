import 'dart:async';

import 'package:dio/dio.dart';
import 'package:fit_wear/core/error/failure.dart';
import 'package:fit_wear/core/error/result.dart';
import 'package:fit_wear/core/pagination/paged_list_view_model.dart';
import 'package:fit_wear/core/utils/load_status.dart';
import 'package:flutter_test/flutter_test.dart';

class _Numbers extends PagedListViewModel<int> {
  _Numbers(this.fetch);

  final Future<Result<CursorPage<int>>> Function(String? cursor) fetch;
  int calls = 0;

  @override
  Future<Result<CursorPage<int>>> fetchPage(String? cursor, CancelToken cancelToken) {
    calls++;
    return fetch(cursor);
  }

  @override
  Object idOf(int item) => item;
}

void main() {
  test('loads pages, drops duplicates and stops at the end', () async {
    final vm = _Numbers(
      (cursor) async => cursor == null
          ? const Ok(CursorPage(items: [1, 2, 3], nextCursor: 'c2'))
          : const Ok(CursorPage(items: [3, 4])),
    );
    await vm.refresh();
    await vm.loadMore();
    await vm.loadMore();

    expect(vm.state.items, [1, 2, 3, 4]);
    expect(vm.state.hasMore, isFalse);
    expect(vm.calls, 2);
    await vm.close();
  });

  test('never fetches the next page twice at once', () async {
    final gate = Completer<Result<CursorPage<int>>>();
    final vm = _Numbers(
      (cursor) => cursor == null
          ? Future.syncValue(const Ok(CursorPage(items: [1], nextCursor: 'c')))
          : gate.future,
    );
    await vm.refresh();

    final a = vm.loadMore();
    final b = vm.loadMore();
    gate.complete(const Ok(CursorPage(items: [2])));
    await Future.wait([a, b]);

    expect(vm.calls, 2);
    expect(vm.state.items, [1, 2]);
    await vm.close();
  });

  test('a page that arrives after a refresh is ignored', () async {
    final slow = Completer<Result<CursorPage<int>>>();
    var first = true;
    final vm = _Numbers((cursor) {
      if (cursor != null) return slow.future;
      final page = first
          ? const CursorPage(items: [1], nextCursor: 'c')
          : const CursorPage(items: [9]);
      first = false;
      return Future.syncValue(Ok(page));
    });
    await vm.refresh();
    final stale = vm.loadMore();
    await vm.refresh();
    slow.complete(const Ok(CursorPage(items: [2])));
    await stale;

    expect(vm.state.items, [9]);
    await vm.close();
  });

  test('a failed next page keeps the list and offers a retry', () async {
    final vm = _Numbers(
      (cursor) async => cursor == null
          ? const Ok(CursorPage(items: [1], nextCursor: 'c'))
          : const Err(NetworkFailure()),
    );
    await vm.refresh();
    await vm.loadMore();

    expect(vm.state.status, LoadStatus.ready);
    expect(vm.state.items, [1]);
    expect(vm.state.loadMoreFailure, isA<NetworkFailure>());
    await vm.close();
  });
}
