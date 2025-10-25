import 'package:dio/dio.dart';
import 'package:protobuf/protobuf.dart';
import 'proto_response.dart';
import '../error/exceptions.dart';

/// Handles HTTP requests with Protocol Buffers (protobuf) serialization and deserialization.
class ProtoApiClient {
  /// The Dio instance used for making HTTP requests.
  final Dio dio;

  ProtoApiClient({required this.dio});

  /// Sends a GET request expecting a protobuf response.
  /// [fromBuffer] is used to deserialize the response into type [T].
  Future<ProtoResponse<T>> getProto<T extends GeneratedMessage>(
    String path,
    T Function(List<int>) fromBuffer, {
    Map<String, dynamic>? queryParameters,
    Options? options,
    CancelToken? cancelToken,
  }) async {
    try {
      final requestOptions = options ?? Options();
      requestOptions.headers = requestOptions.headers ?? {};
      requestOptions.headers!['Accept'] = 'application/x-protobuf';
      requestOptions.responseType = ResponseType.bytes;

      final response = await dio.get(
        path,
        queryParameters: queryParameters,
        options: requestOptions,
        cancelToken: cancelToken,
      );

      if (response.statusCode! >= 200 && response.statusCode! < 300) {
        if (response.data is List<int>) {
          try {
            final T message = fromBuffer(response.data);
            return ProtoResponse<T>(
              message: message,
              statusCode: response.statusCode!,
              headers: response.headers.map,
            );
          } catch (e) {
            throw ServerException(
              message: 'Failed to parse protobuf response: $e',
            );
          }
        } else {
          throw ServerException(
            message:
                'Expected binary response but got ${response.data.runtimeType}',
          );
        }
      } else {
        throw ServerException(
          message: 'Failed with status code ${response.statusCode}',
        );
      }
    } on DioException catch (e) {
      throw ServerException(message: e.message ?? 'Network error');
    }
  }

  /// Sends a POST request with a protobuf body and expects a protobuf response.
  /// [requestMessage] is the protobuf message to send, and [fromBuffer] deserializes the response into type [R].
  Future<ProtoResponse<R>>
  postProto<T extends GeneratedMessage, R extends GeneratedMessage>(
    String path,
    T requestMessage,
    R Function(List<int>) fromBuffer, {
    Options? options,
    CancelToken? cancelToken,
    void Function(int, int)? onSendProgress,
  }) async {
    try {
      final requestOptions = options ?? Options();
      requestOptions.headers = requestOptions.headers ?? {};
      requestOptions.headers!['Content-Type'] = 'application/x-protobuf';
      requestOptions.headers!['Accept'] = 'application/x-protobuf';
      requestOptions.responseType = ResponseType.bytes;

      final response = await dio.post(
        path,
        data: requestMessage.writeToBuffer(),
        options: requestOptions,
        cancelToken: cancelToken,
        onSendProgress: onSendProgress,
      );

      if (response.statusCode! >= 200 && response.statusCode! < 300) {
        if (response.data is List<int>) {
          try {
            final R message = fromBuffer(response.data);
            return ProtoResponse<R>(
              message: message,
              statusCode: response.statusCode!,
              headers: response.headers.map,
            );
          } catch (e) {
            throw ServerException(
              message: 'Failed to parse protobuf response: $e',
            );
          }
        } else {
          throw ServerException(
            message:
                'Expected binary response but got ${response.data.runtimeType}',
          );
        }
      } else {
        throw ServerException(
          message: 'Failed with status code ${response.statusCode}',
        );
      }
    } on DioException catch (e) {
      throw ServerException(message: e.message ?? 'Network error');
    }
  }

  /// Sends a PUT request with a protobuf body and expects a protobuf response.
  /// [requestMessage] is the protobuf message to send, and [fromBuffer] deserializes the response into type [R].
  Future<ProtoResponse<R>>
  putProto<T extends GeneratedMessage, R extends GeneratedMessage>(
    String path,
    T requestMessage,
    R Function(List<int>) fromBuffer, {
    Options? options,
    CancelToken? cancelToken,
  }) async {
    try {
      final requestOptions = options ?? Options();
      requestOptions.headers = requestOptions.headers ?? {};
      requestOptions.headers!['Content-Type'] = 'application/x-protobuf';
      requestOptions.headers!['Accept'] = 'application/x-protobuf';
      requestOptions.responseType = ResponseType.bytes;

      final response = await dio.put(
        path,
        data: requestMessage.writeToBuffer(),
        options: requestOptions,
        cancelToken: cancelToken,
      );

      if (response.statusCode! >= 200 && response.statusCode! < 300) {
        if (response.data is List<int>) {
          try {
            final R message = fromBuffer(response.data);
            return ProtoResponse<R>(
              message: message,
              statusCode: response.statusCode!,
              headers: response.headers.map,
            );
          } catch (e) {
            throw ServerException(
              message: 'Failed to parse protobuf response: $e',
            );
          }
        } else {
          throw ServerException(
            message:
                'Expected binary response but got ${response.data.runtimeType}',
          );
        }
      } else {
        throw ServerException(
          message: 'Failed with status code ${response.statusCode}',
        );
      }
    } on DioException catch (e) {
      throw ServerException(message: e.message ?? 'Network error');
    }
  }

  /// Sends a DELETE request and returns true if the request is successful.
  Future<bool> deleteProto(
    String path, {
    Options? options,
    CancelToken? cancelToken,
  }) async {
    try {
      final requestOptions = options ?? Options();
      requestOptions.headers = requestOptions.headers ?? {};
      requestOptions.headers!['Accept'] = 'application/x-protobuf';

      final response = await dio.delete(
        path,
        options: requestOptions,
        cancelToken: cancelToken,
      );

      return response.statusCode! >= 200 && response.statusCode! < 300;
    } on DioException catch (e) {
      throw ServerException(message: e.message ?? 'Network error');
    }
  }
}
