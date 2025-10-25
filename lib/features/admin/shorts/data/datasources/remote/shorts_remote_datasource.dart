import 'package:dio/dio.dart';
import '../../../../../../core/constants/api_constants.dart';
import '../../../../../../core/error/exceptions.dart';
import '../../../../../../core/network/proto_api_client.dart';
import '../../models/shorts_model.dart';
import '../../../../../../../generated/protos/short.pb.dart';

abstract class ShortRemoteDataSource {
  Future<List<ShortModel>> getShorts({int? limit, int? offset});
  Future<ShortModel> getShortById(String id);
  Future<ShortModel> createShort(ShortModel short);
  Future<ShortModel> updateShort(ShortModel short);
  Future<bool> deleteShort(String id);
  Future<bool> incrementViewCount(String id);
  Future<bool> toggleLike(String id);
}

class ShortRemoteDataSourceImpl implements ShortRemoteDataSource {
  final Dio dio;
  late final ProtoApiClient _protoClient;

  ShortRemoteDataSourceImpl({required this.dio}) {
    _protoClient = ProtoApiClient(dio: dio);
  }

  @override
  Future<List<ShortModel>> getShorts({int? limit, int? offset}) async {
    try {
      

      // Build URL with query parameters
      var url = '${ApiConstants.baseUrl}${ApiConstants.shorts}';
      final queryParams = <String, dynamic>{};

      if (limit != null) queryParams['limit'] = limit;
      if (offset != null) queryParams['offset'] = offset;

      if (queryParams.isNotEmpty) {
        final queryString = queryParams.entries
            .map((e) => '${e.key}=${e.value}')
            .join('&');
        url = '$url?$queryString';
      }

      final response = await _protoClient.getProto<ShortListResponse>(
        url,
        ShortListResponse.fromBuffer,
      );

      final shorts = response.message.shorts.map((pb) =>
          ShortModel.fromProto(pb)
      ).toList();

      
      return shorts;
    } catch (e) {
      

      // Fallback to JSON format if protobuf fails
      
      try {
        // Build URL with query parameters
        var url = '${ApiConstants.baseUrl}${ApiConstants.shorts}';
        final queryParams = <String, dynamic>{};

        if (limit != null) queryParams['limit'] = limit;
        if (offset != null) queryParams['offset'] = offset;

        final response = await dio.get(url, queryParameters: queryParams);

        if (response.statusCode == 200) {
          List<dynamic> shortsList;

          if (response.data is List) {
            shortsList = response.data;
          } else if (response.data is Map) {
            if (response.data.containsKey('shorts')) {
              shortsList = response.data['shorts'];
            } else if (response.data.containsKey('data')) {
              shortsList = response.data['data'];
            } else if (response.data.containsKey('results')) {
              shortsList = response.data['results'];
            } else {
              return [ShortModel.fromJson(response.data)];
            }
          } else {
            return [];
          }

          final shorts = shortsList.map((json) => ShortModel.fromJson(json)).toList();
          
          return shorts;
        } else {
          throw ServerException(message: 'Failed to fetch shorts');
        }
      } catch (fallbackError) {
        
        throw ServerException(message: fallbackError.toString());
      }
    }
  }

  @override
  Future<ShortModel> getShortById(String id) async {
    try {
      

      final url = '${ApiConstants.baseUrl}${ApiConstants.shorts}/$id';

      final response = await _protoClient.getProto<Short>(
        url,
        Short.fromBuffer,
      );

      return ShortModel.fromProto(response.message);
    } catch (e) {
      

      // Fallback to JSON
      try {
        final response = await dio.get(
          '${ApiConstants.baseUrl}${ApiConstants.shorts}/$id',
        );

        if (response.statusCode == 200) {
          final data = response.data is Map && response.data.containsKey('data')
              ? response.data['data']
              : response.data;
          return ShortModel.fromJson(data);
        } else {
          throw ServerException(message: 'Failed to fetch short');
        }
      } catch (fallbackError) {
        throw ServerException(message: fallbackError.toString());
      }
    }
  }

  @override
  Future<ShortModel> createShort(ShortModel short) async {
    try {
      

      final url = '${ApiConstants.baseUrl}${ApiConstants.shorts}';
      final protoShort = short.toProto();

      final response = await _protoClient.postProto<Short, Short>(
        url,
        protoShort,
        Short.fromBuffer,
      );

      
      return ShortModel.fromProto(response.message);
    } catch (e) {
      

      // Fallback to JSON
      try {
        final response = await dio.post(
          '${ApiConstants.baseUrl}${ApiConstants.shorts}',
          data: short.toJson(),
        );

        if (response.statusCode == 201 || response.statusCode == 200) {
          final responseData = response.data is Map && response.data.containsKey('data')
              ? response.data['data']
              : response.data;
          return ShortModel.fromJson(responseData);
        } else {
          throw ServerException(message: 'Failed to create short');
        }
      } catch (fallbackError) {
        throw ServerException(message: fallbackError.toString());
      }
    }
  }

  @override
  Future<ShortModel> updateShort(ShortModel short) async {
    try {
      

      final url = '${ApiConstants.baseUrl}${ApiConstants.shorts}/${short.id}';
      final protoShort = short.toProto();

      final response = await _protoClient.putProto<Short, Short>(
        url,
        protoShort,
        Short.fromBuffer,
      );

      
      return ShortModel.fromProto(response.message);
    } catch (e) {
      

      // Fallback to JSON
      try {
        final response = await dio.put(
          '${ApiConstants.baseUrl}${ApiConstants.shorts}/${short.id}',
          data: short.toJson(),
        );

        if (response.statusCode == 200) {
          final responseData = response.data is Map && response.data.containsKey('data')
              ? response.data['data']
              : response.data;
          return ShortModel.fromJson(responseData);
        } else {
          throw ServerException(message: 'Failed to update short');
        }
      } catch (fallbackError) {
        throw ServerException(message: fallbackError.toString());
      }
    }
  }

  @override
  Future<bool> deleteShort(String id) async {
    try {
      

      final url = '${ApiConstants.baseUrl}${ApiConstants.shorts}/$id';

      final success = await _protoClient.deleteProto(url);

      
      return success;
    } catch (e) {
      

      // Fallback to JSON
      try {
        final response = await dio.delete(
          '${ApiConstants.baseUrl}${ApiConstants.shorts}/$id',
        );

        return response.statusCode == 200 || response.statusCode == 204;
      } catch (fallbackError) {
        throw ServerException(message: fallbackError.toString());
      }
    }
  }

  @override
  Future<bool> incrementViewCount(String id) async {
    try {
      

      final url = '${ApiConstants.baseUrl}${ApiConstants.shorts}/$id/view';

      final response = await dio.post(url);

      return response.statusCode == 200;
    } catch (e) {
      
      throw ServerException(message: e.toString());
    }
  }

  @override
  Future<bool> toggleLike(String id) async {
    try {
      

      final url = '${ApiConstants.baseUrl}${ApiConstants.shorts}/$id/like';

      final response = await dio.post(url);

      if (response.statusCode == 200) {
        final result = response.data is Map && response.data.containsKey('liked')
            ? response.data['liked'] as bool
            : false;
        return result;
      } else {
        return false;
      }
    } catch (e) {
      
      throw ServerException(message: e.toString());
    }
  }
}