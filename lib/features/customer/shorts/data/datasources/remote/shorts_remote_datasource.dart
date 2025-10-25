import 'package:dio/dio.dart';
import '../../../../../../core/constants/api_constants.dart';
import '../../../../../../core/error/exceptions.dart';
import '../../../../../../core/network/proto_api_client.dart';
import '../../../../../../generated/protos/short.pb.dart';
import '../../models/customer_short_model.dart';

/// Contract for remote shorts data operations
/// Handles API communication and protobuf parsing
abstract class ShortsRemoteDataSource {
  /// Fetches paginated list of shorts from server
  Future<List<CustomerShortModel>> getShorts({int limit = 50, int offset = 0});

  /// Retrieves a specific short by ID
  Future<CustomerShortModel> getShortById(String id);

  /// Toggles like status for a short
  Future<bool> likeShort(String id);

  /// Increments view count for analytics
  Future<bool> incrementViewCount(String id);
}

/// Implementation using Dio HTTP client with Protocol Buffers support
/// Falls back to JSON parsing if protobuf fails
class ShortsRemoteDataSourceImpl implements ShortsRemoteDataSource {
  final Dio dio;
  late final ProtoApiClient _protoClient;

  ShortsRemoteDataSourceImpl({required this.dio}) {
    _protoClient = ProtoApiClient(dio: dio);
  }

  @override
  Future<List<CustomerShortModel>> getShorts({
    int limit = 50,
    int offset = 0,
  }) async {
    try {
      final url =
          '${ApiConstants.baseUrl}${ApiConstants.shorts}?limit=$limit&offset=$offset';

      // Attempt protobuf parsing first for better performance
      final response = await _protoClient.getProto<ShortListResponse>(
        url,
        ShortListResponse.fromBuffer,
      );

      return response.message.shorts
          .map((pb) => CustomerShortModel.fromProto(pb))
          .toList();
    } catch (e) {
      // Fallback to JSON parsing if protobuf fails
      try {
        final response = await dio.get(
          '${ApiConstants.baseUrl}${ApiConstants.shorts}',
          queryParameters: {'limit': limit, 'offset': offset},
        );

        final List<dynamic> shortsList = response.data is Map
            ? (response.data['shorts'] ?? response.data['data'] ?? [])
            : response.data;

        return shortsList
            .map((json) => CustomerShortModel.fromJson(json))
            .toList();
      } catch (fallbackError) {
        throw ServerException(message: fallbackError.toString());
      }
    }
  }

  @override
  Future<CustomerShortModel> getShortById(String id) async {
    try {
      final url = '${ApiConstants.baseUrl}${ApiConstants.shorts}/$id';

      // Attempt protobuf parsing
      final response = await _protoClient.getProto<Short>(
        url,
        Short.fromBuffer,
      );

      return CustomerShortModel.fromProto(response.message);
    } catch (e) {
      // Fallback to JSON parsing
      try {
        final response = await dio.get(
          '${ApiConstants.baseUrl}${ApiConstants.shorts}/$id',
        );

        final data = response.data is Map && response.data.containsKey('data')
            ? response.data['data']
            : response.data;

        return CustomerShortModel.fromJson(data);
      } catch (fallbackError) {
        throw ServerException(message: fallbackError.toString());
      }
    }
  }

  @override
  Future<bool> likeShort(String id) async {
    try {
      final url = '${ApiConstants.baseUrl}${ApiConstants.shorts}/$id/like';
      final response = await dio.post(url);
      return response.statusCode == 200;
    } catch (e) {
      throw ServerException(message: e.toString());
    }
  }

  @override
  Future<bool> incrementViewCount(String id) async {
    try {
      final url = '${ApiConstants.baseUrl}${ApiConstants.shorts}/$id/view';
      final response = await dio.post(url);
      return response.statusCode == 200;
    } catch (e) {
      // View count is non-critical, fail silently
      return false;
    }
  }
}
