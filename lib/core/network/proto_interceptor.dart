import 'package:dio/dio.dart';
import 'package:protobuf/protobuf.dart';
import '../utils/proto_serializer.dart';

/// Intercepts HTTP requests and responses to handle Protocol Buffers (protobuf) serialization
/// and deserialization, setting appropriate headers and response types.
class ProtoInterceptor extends Interceptor {
  /// Modifies outgoing requests to handle protobuf data and set headers.
  @override
  void onRequest(RequestOptions options, RequestInterceptorHandler handler) {
    if (options.data is GeneratedMessage) {
      final message = options.data as GeneratedMessage;
      options.data = message.writeToBuffer();
      options.headers['Content-Type'] = 'application/x-protobuf';
      options.headers['Accept'] = 'application/x-protobuf';
      options.responseType = ResponseType.bytes;
    } else if (options.headers.containsKey('Accept') &&
        options.headers['Accept'] == 'application/x-protobuf') {
      options.responseType = ResponseType.bytes;
    }

    super.onRequest(options, handler);
  }

  /// Processes incoming responses to validate protobuf data.
  @override
  void onResponse(Response response, ResponseInterceptorHandler handler) {
    final contentType = response.headers.value('content-type') ?? '';
    if (contentType.contains('application/x-protobuf') && response.data is! List<int>) {
      // Handle non-binary response for protobuf content type
    }

    super.onResponse(response, handler);
  }

  /// Handles errors during protobuf requests, checking for protobuf error responses.
  @override
  void onError(DioException err, ErrorInterceptorHandler handler) {
    if (err.requestOptions.headers.containsKey('Accept') &&
        err.requestOptions.headers['Accept'] == 'application/x-protobuf' &&
        err.response?.data is List<int> &&
        err.response?.headers.value('content-type')?.contains('application/x-protobuf') == true) {
      // Handle protobuf error response
    }

    super.onError(err, handler);
  }
}