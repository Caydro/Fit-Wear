import 'dart:developer' as developer;

import 'package:dio/dio.dart';

/// Debug-only request log. Secrets and personal details (sign-in, contact, bank, exact place,
/// messages) are redacted. Added to Dio only when kDebugMode is true.
class RedactingLogInterceptor extends Interceptor {
  /// Request fields never written to the log.
  static const _sensitiveKeys = {
    'authorization',
    'password',
    'password_confirmation',
    'access_token',
    'refresh_token',
    'code',
    'phone',
    'email',
    'token',
    'id_token',
    'name',
    'account_name',
    'iban',
    'wallet_phone',
    'latitude',
    'longitude',
    'address_line',
    'body',
    'message',
  };

  @override
  void onRequest(RequestOptions options, RequestInterceptorHandler handler) {
    developer.log(
      '-> ${options.method} ${options.uri.path} ${_redact(options.data)}',
      name: 'HTTP',
    );
    handler.next(options);
  }

  @override
  void onResponse(Response<dynamic> response, ResponseInterceptorHandler handler) {
    developer.log('<- ${response.statusCode} ${response.requestOptions.uri.path}', name: 'HTTP');
    handler.next(response);
  }

  @override
  void onError(DioException err, ErrorInterceptorHandler handler) {
    developer.log(
      'x ${err.response?.statusCode ?? err.type.name} ${err.requestOptions.uri.path}',
      name: 'HTTP',
    );
    handler.next(err);
  }

  static Object? _redact(Object? data) {
    if (data is Map) {
      return {
        for (final entry in data.entries)
          entry.key: _sensitiveKeys.contains('${entry.key}'.toLowerCase())
              ? '***'
              : _redact(entry.value),
      };
    }
    return data;
  }
}
