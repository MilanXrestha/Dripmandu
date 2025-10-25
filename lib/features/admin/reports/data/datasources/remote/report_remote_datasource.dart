import 'package:dio/dio.dart';
import '../../../../../../core/constants/api_constants.dart';
import '../../../../../../core/error/exceptions.dart';
import '../../../../../../core/network/proto_api_client.dart';
import '../../models/report_model.dart';
import '../../../../../../../generated/protos/report.pb.dart' as proto;

abstract class ReportRemoteDataSource {
  Future<ReportModel> getReports({
    String? startDate,
    String? endDate,
    String? period,
  });
}

class ReportRemoteDataSourceImpl implements ReportRemoteDataSource {
  final Dio dio;
  late final ProtoApiClient _protoClient;

  ReportRemoteDataSourceImpl({required this.dio}) {
    _protoClient = ProtoApiClient(dio: dio);
  }

  @override
  Future<ReportModel> getReports({
    String? startDate,
    String? endDate,
    String? period,
  }) async {
    try {
      final queryParams = <String, dynamic>{};
      if (startDate != null) queryParams['start_date'] = startDate;
      if (endDate != null) queryParams['end_date'] = endDate;
      if (period != null) queryParams['period'] = period;

      

      // Check if the client supports Protocol Buffers
      if (dio.options.headers['Accept'] == 'application/x-protobuf') {
        try {
          // Try Protocol Buffer request
          final response = await _protoClient.getProto<proto.Report>(
            '${ApiConstants.baseUrl}${ApiConstants.reports}',
            proto.Report.fromBuffer,
            queryParameters: queryParams,
          );

          
          return ReportModel.fromProto(response.message);
        } catch (e) {
          
        }
      }

      // Fallback to JSON
      final response = await dio.get(
        '${ApiConstants.baseUrl}${ApiConstants.reports}',
        queryParameters: queryParams,
      );

      if (response.statusCode == 200) {
        return ReportModel.fromJson(response.data);
      } else {
        throw ServerException(message: 'Failed to fetch reports');
      }
    } on DioException catch (e) {
      throw ServerException(message: e.message ?? 'Failed to fetch reports');
    } catch (e) {
      throw ServerException(message: e.toString());
    }
  }
}