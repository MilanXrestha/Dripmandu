import 'package:protobuf/protobuf.dart';

/// Wraps a successful Protocol Buffers response with type information, status code, and headers.
class ProtoResponse<T extends GeneratedMessage> {
  /// The deserialized protobuf message of type [T].
  final T message;

  /// The HTTP status code of the response.
  final int statusCode;

  /// The response headers as a map of header names to lists of values.
  final Map<String, List<String>> headers;

  ProtoResponse({
    required this.message,
    required this.statusCode,
    this.headers = const {},
  });

  /// Indicates whether the response was successful (status code 200-299).
  bool get isSuccess => statusCode >= 200 && statusCode < 300;

  /// Retrieves the first value for a given header name, or null if not found.
  String? getHeader(String name) {
    final values = headers[name];
    return values?.isNotEmpty == true ? values!.first : null;
  }
}

/// Represents an error response when Protocol Buffers parsing fails.
class ProtoErrorResponse {
  /// The error message describing the failure.
  final String message;

  /// The HTTP status code of the response.
  final int statusCode;

  /// The response headers as a map of header names to lists of values.
  final Map<String, List<String>> headers;

  /// The raw response data, if available.
  final dynamic rawData;

  ProtoErrorResponse({
    required this.message,
    required this.statusCode,
    this.headers = const {},
    this.rawData,
  });
}