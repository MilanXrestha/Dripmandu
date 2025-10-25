import 'package:dio/dio.dart';
import '../../../../../../core/constants/api_constants.dart';
import '../../../../../../core/error/exceptions.dart';
import '../../../../../../core/network/proto_api_client.dart';
import '../../models/content_model.dart';
import '../../../../../../../generated/protos/content.pb.dart';

abstract class ContentRemoteDataSource {
  Future<ContentModel> getContent(String type);
  Future<bool> updateContent(ContentModel content);
}

class ContentRemoteDataSourceImpl implements ContentRemoteDataSource {
  final Dio dio;
  late final ProtoApiClient _protoClient;

  ContentRemoteDataSourceImpl({required this.dio}) {
    _protoClient = ProtoApiClient(dio: dio);
  }

  @override
  Future<ContentModel> getContent(String type) async {
    try {
      

      final url = '${ApiConstants.baseUrl}/api/content/$type';

      final response = await _protoClient.getProto<Content>(
        url,
        Content.fromBuffer,
      );

      
      return ContentModel.fromProto(response.message);
    } catch (e) {
      

      // Fallback to JSON format if protobuf fails
      
      try {
        final response = await dio.get(
          '${ApiConstants.baseUrl}/api/content/$type',
        );

        if (response.statusCode == 200) {
          return ContentModel.fromJson(response.data);
        } else {
          throw ServerException(message: 'Failed to fetch content');
        }
      } catch (fallbackError) {
        throw ServerException(message: fallbackError.toString());
      }
    }
  }

  @override
  Future<bool> updateContent(ContentModel content) async {
    try {
      

      final url = '${ApiConstants.baseUrl}/api/content/${content.type}';
      final protoContent = content.toProto();

      final response = await _protoClient.putProto<Content, Content>(
        url,
        protoContent,
        Content.fromBuffer,
      );

      
      return true;
    } catch (e) {
      

      // Fallback to JSON
      try {
        final response = await dio.put(
          '${ApiConstants.baseUrl}/api/content/${content.type}',
          data: content.toJson(),
        );

        return response.statusCode == 200;
      } catch (fallbackError) {
        throw ServerException(message: fallbackError.toString());
      }
    }
  }
}