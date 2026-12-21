import 'dart:convert';
import 'dart:typed_data';

import 'package:dio/dio.dart';

typedef FakeHandler = Future<FakeReply> Function(RequestOptions options);

class FakeReply {
  const FakeReply(this.statusCode, [this.body = const {}, this.headers = const {}]);

  final int statusCode;
  final Object body;
  final Map<String, List<String>> headers;
}

/// Answers Dio requests in tests without a network; records every request.
class FakeHttpAdapter implements HttpClientAdapter {
  FakeHttpAdapter(this.handler);

  final FakeHandler handler;
  final List<RequestOptions> requests = [];

  @override
  Future<ResponseBody> fetch(
    RequestOptions options,
    Stream<Uint8List>? requestStream,
    Future<void>? cancelFuture,
  ) async {
    requests.add(options);
    final reply = await handler(options);
    return ResponseBody.fromString(
      jsonEncode(reply.body),
      reply.statusCode,
      headers: {
        Headers.contentTypeHeader: [Headers.jsonContentType],
        ...reply.headers,
      },
    );
  }

  @override
  void close({bool force = false}) {}
}

Map<String, Object?> envelope(Object? data) => {'success': true, 'message': 'OK', 'data': data};
