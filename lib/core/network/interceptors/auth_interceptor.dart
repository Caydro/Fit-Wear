import 'package:dio/dio.dart';
import 'package:fit_wear/core/auth/token_refresher.dart';
import 'package:fit_wear/core/auth/token_store.dart';

/// Adds the bearer token, refreshes it shortly before it expires, and on a 401
/// refreshes once (shared by all concurrent requests) and replays the request.
class AuthInterceptor extends Interceptor {
  AuthInterceptor({
    required this._tokenStore,
    required this._refresher,
    required this._dio,
    DateTime Function()? clock,
  }) : _now = clock ?? DateTime.now;

  /// Set on a request that should go out without a token (sign-in endpoints).
  static const skipAuthKey = 'skip_auth';
  static const _replayedKey = 'auth_replayed';
  static const _refreshMargin = Duration(seconds: 30);

  final TokenStore _tokenStore;
  final TokenRefresher _refresher;
  final Dio _dio;
  final DateTime Function() _now;

  @override
  Future<void> onRequest(RequestOptions options, RequestInterceptorHandler handler) async {
    if (options.extra[skipAuthKey] == true) return handler.next(options);

    var tokens = await _tokenStore.read();
    if (tokens != null && tokens.expiresWithin(_refreshMargin, _now())) {
      final outcome = await _refresher.refresh();
      tokens = outcome is Refreshed ? outcome.tokens : await _tokenStore.read();
    }
    if (tokens != null) {
      options.headers['Authorization'] = 'Bearer ${tokens.accessToken}';
    }
    handler.next(options);
  }

  @override
  Future<void> onError(DioException err, ErrorInterceptorHandler handler) async {
    final options = err.requestOptions;
    final isUnauthorized = err.response?.statusCode == 401;
    final canReplay = options.extra[skipAuthKey] != true && options.extra[_replayedKey] != true;

    if (!isUnauthorized || !canReplay || !options.headers.containsKey('Authorization')) {
      return handler.next(err);
    }

    final outcome = await _refresher.refresh();
    if (outcome is! Refreshed) return handler.next(err);

    options
      ..headers['Authorization'] = 'Bearer ${outcome.tokens.accessToken}'
      ..extra[_replayedKey] = true;
    try {
      handler.resolve(await _dio.fetch<dynamic>(options));
    } on DioException catch (replayError) {
      handler.next(replayError);
    }
  }
}
