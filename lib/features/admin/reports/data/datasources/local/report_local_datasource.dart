import 'dart:typed_data';
import 'package:hive/hive.dart';
import '../../../../../../core/network/proto_buffer_wrapper.dart';
import '../../../../../../core/storage/converters/entity_converters.dart';
import '../../../../../../core/storage/local/hive_manager.dart';
import '../../models/report_model.dart';
import '../../../../../../../generated/protos/report.pb.dart' as proto;

abstract class ReportLocalDataSource {
  Future<ReportModel?> getCachedReport(String cacheKey);

  Future<void> cacheReport(ReportModel report, String cacheKey);

  Future<void> clearCachedReports();

  bool hasCachedReport(String cacheKey);

  String generateCacheKey({String? startDate, String? endDate, String? period});
}

class ReportLocalDataSourceImpl implements ReportLocalDataSource {
  @override
  Future<ReportModel?> getCachedReport(String cacheKey) async {
    try {
      

      if (!hasCachedReport(cacheKey)) {
        
        return null;
      }

      // Get from the reports box using the cache key
      try {
        final reportsBox = Hive.box(HiveManager.reportsBoxName);
        final reportData = reportsBox.get(cacheKey);

        if (reportData != null) {
          // Check if it's a ProtoBufferWrapper
          if (reportData is Map) {
            // Convert dynamic map to Map<String, dynamic>
            final dataMap = Map<String, dynamic>.from(reportData);

            if (dataMap.containsKey('proto_data')) {
              // It's a ProtoBufferWrapper
              try {
                final wrapper = ProtoBufferWrapper.fromJson(dataMap);
                final protoReport = proto.Report.fromBuffer(wrapper.data);
                
                return ReportModel.fromProto(protoReport);
              } catch (e) {
                
                // Fall through to try regular map parsing
              }
            }

            // It's a regular map, use Entity Converters
            try {
              final report = EntityConverters.mapToReport(dataMap);
              
              return ReportModel.fromEntity(report);
            } catch (e) {
              
            }
          }
        }
      } catch (e) {
        
      }

      return null;
    } catch (e) {
      
      return null;
    }
  }

  @override
  Future<void> cacheReport(ReportModel report, String cacheKey) async {
    try {
      

      // Save in the reports box using the cache key
      final reportsBox = Hive.box(HiveManager.reportsBoxName);

      // First approach: Use Entity Converters
      try {
        final reportMap = EntityConverters.reportToMap(report);
        await reportsBox.put(cacheKey, reportMap);

        // Update timestamp
        await HiveManager.saveTimestamp(cacheKey);

        
        return;
      } catch (e) {
        
        // Fall back to Protocol Buffer approach
      }

      // Second approach: Use Protocol Buffers
      try {
        final protoReport = report.toProto();
        final wrapper = ProtoBufferWrapper(protoReport.writeToBuffer());
        await reportsBox.put(cacheKey, wrapper.toJson());

        // Update timestamp
        await HiveManager.saveTimestamp(cacheKey);

        
      } catch (e) {
        
        rethrow;
      }
    } catch (e) {
      
      rethrow;
    }
  }

  @override
  Future<void> clearCachedReports() async {
    try {
      // Clear the main reports box
      await HiveManager.clearBox(HiveManager.reportsBoxName);
      

      // Also clear timestamps for report keys
      final timestampBox = Hive.box(HiveManager.timestampsBoxName);
      final allKeys = timestampBox.keys.toList();

      for (final key in allKeys) {
        if (key is String && key.startsWith('report_')) {
          await timestampBox.delete(key);
          
        }
      }
    } catch (e) {
      
    }
  }

  @override
  bool hasCachedReport(String cacheKey) {
    try {
      final reportsBox = Hive.box(HiveManager.reportsBoxName);
      final hasReport = reportsBox.containsKey(cacheKey);
      final isValid = HiveManager.isDataValid(cacheKey);

      return hasReport && isValid;
    } catch (e) {
      
      return false;
    }
  }

  @override
  String generateCacheKey({
    String? startDate,
    String? endDate,
    String? period,
  }) {
    final periodStr = period ?? 'default';
    if (period == 'custom' && startDate != null && endDate != null) {
      return 'report_${periodStr}_${startDate}_${endDate}';
    }
    return 'report_$periodStr';
  }
}