import 'package:dio/dio.dart';
import 'package:fit_wear/core/auth/auth_tokens.dart';
import 'package:fit_wear/core/auth/token_store.dart';
import 'package:fit_wear/core/network/resilience/single_flight.dart';
import 'package:injectable/injectable.dart';

/// What came of asking the server for new tokens.
sealed class RefreshOutcome {
  const RefreshOutcome();
}

/// New tokens arrived and are stored.
final class Refreshed extends RefreshOutcome {
  const Refreshed(this.tokens);
  final AuthTokens tokens;
}

/// The server rejected the refresh token: the session is over.
final class RefreshRejected extends RefreshOutcome {
  const RefreshRejected();
}

/// Network or server trouble: keep the session and let the request fail.
final class RefreshFailed extends RefreshOutcome {
  const RefreshFailed();
}

/// Exchanges the refresh token for new tokens. Concurrent callers share one
/// request (single-flight), so ten parallel 401s cause one refresh.
@lazySingleton
class TokenRefresher {
  TokenRefresher(@Named('refreshDio') this._dio, this._tokenStore, this._singleFlight);

  static const refreshPath = '/auth/refresh';

  final Dio _dio;
  final TokenStore _tokenStore;
  final SingleFlight _singleFlight;

  Future<RefreshOutcome> refresh() => _singleFlight.run('auth.refresh', _refresh);

  Future<RefreshOutcome> _refresh() async {
    final current = await _tokenStore.read();
    if (current == null) return const RefreshRejected();
    try {
      final response = await _dio.post<Map<String, dynamic>>(
        refreshPath,
        data: {'refresh_token': current.refreshToken},
      );
      final data = response.data?['data'] as Map<String, dynamic>?;
      final tokens = AuthTokens.fromJson(data!['tokens'] as Map<String, dynamic>);
      await _tokenStore.save(tokens);
      return Refreshed(tokens);
    } on DioException catch (error) {
      final status = error.response?.statusCode;
      if (status == 401 || status == 403 || status == 422) {
        await _tokenStore.expireSession();
        return const RefreshRejected();
      }
      return const RefreshFailed();
    }
  }
}
