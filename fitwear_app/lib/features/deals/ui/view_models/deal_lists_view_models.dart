import 'dart:async';

import 'package:dio/dio.dart';
import 'package:fit_wear/core/error/result.dart';
import 'package:fit_wear/core/pagination/paged_list_view_model.dart';
import 'package:fit_wear/core/realtime/realtime_client.dart';
import 'package:fit_wear/features/deals/domain/models/deal_models.dart';
import 'package:fit_wear/features/deals/domain/repositories/deals_repository.dart';

/// My offers: buying or selling, open or finished. Live updates reload the list quietly.
class DealsListViewModel extends PagedListViewModel<Deal> {
  DealsListViewModel(
    this._deals,
    RealtimeClient realtime, {
    required this.role,
    this.open = true,
    String? myUserId,
  }) {
    if (myUserId != null) {
      _subscription = realtime
          .channel('users.$myUserId')
          .where((e) => e.name == 'deal.updated')
          .listen((_) {
            unawaited(reloadQuietly());
          });
    }
  }

  final DealsRepository _deals;
  final DealsRoleFilter role;
  final bool open;
  StreamSubscription<RealtimeEvent>? _subscription;

  @override
  Future<Result<CursorPage<Deal>>> fetchPage(String? cursor, CancelToken cancelToken) =>
      _deals.list(role: role, open: open, cursor: cursor, cancelToken: cancelToken);

  @override
  Object idOf(Deal item) => item.id;

  @override
  Future<void> close() async {
    await _subscription?.cancel();
    await super.close();
  }
}

/// A member's reviews on their profile.
class ReviewsViewModel extends PagedListViewModel<Review> {
  ReviewsViewModel(this._deals, this.userId);

  final DealsRepository _deals;
  final String userId;

  @override
  Future<Result<CursorPage<Review>>> fetchPage(String? cursor, CancelToken cancelToken) =>
      _deals.userReviews(userId, cursor, cancelToken: cancelToken);

  @override
  Object idOf(Review item) => item.id;
}
