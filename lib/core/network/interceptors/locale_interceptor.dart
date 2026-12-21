import 'package:dio/dio.dart';

/// Sends the app language so the API answers in Arabic or English.
class LocaleInterceptor extends Interceptor {
  LocaleInterceptor(this._languageCode);

  final String Function() _languageCode;

  @override
  void onRequest(RequestOptions options, RequestInterceptorHandler handler) {
    options.headers['Accept-Language'] = _languageCode();
    options.headers['Accept'] = 'application/json';
    handler.next(options);
  }
}
