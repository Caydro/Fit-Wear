/// The `data`, `meta` and `message` of a successful API envelope.
class ApiResponse {
  const ApiResponse({required this.data, this.meta, this.message});

  factory ApiResponse.fromEnvelope(Object? body) {
    if (body is! Map<String, dynamic> || body['success'] != true) {
      throw const FormatException('Unexpected API envelope');
    }
    return ApiResponse(
      data: body['data'],
      meta: body['meta'] as Map<String, dynamic>?,
      message: body['message'] as String?,
    );
  }

  final Object? data;
  final Map<String, dynamic>? meta;
  final String? message;

  Map<String, dynamic> get dataAsMap => data! as Map<String, dynamic>;

  List<Map<String, dynamic>> get dataAsList =>
      (data! as List<dynamic>).cast<Map<String, dynamic>>();
}
