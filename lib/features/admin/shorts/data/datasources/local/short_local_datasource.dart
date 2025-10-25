import '../../../../../../core/network/proto_buffer_wrapper.dart';
import '../../../../../../core/storage/local/hive_manager.dart';
import '../../../../../../core/utils/proto_serializer.dart';
import '../../models/shorts_model.dart';
import '../../../../../../../generated/protos/short.pb.dart';

abstract class ShortLocalDataSource {
  Future<List<ShortModel>> getCachedShorts();
  Future<void> cacheShorts(List<ShortModel> shorts);
  Future<void> clearCachedShorts();
  bool hasCachedData();
}

class ShortLocalDataSourceImpl implements ShortLocalDataSource {
  @override
  Future<List<ShortModel>> getCachedShorts() async {
    try {
      

      if (!hasCachedData()) {
        
        return [];
      }

      // Get binary data from Hive
      final wrapper = await HiveManager.getSingleEntity<ProtoBufferWrapper>(
        HiveManager.shortsBoxName,
            (data) => ProtoBufferWrapper.fromJson(data),
      );

      if (wrapper == null) {
        
        return [];
      }

      // Use generic deserializer to extract shorts
      final shorts = ProtoSerializer.deserializeList<Short, ShortListResponse>(
        wrapper,
        ShortListResponse.fromBuffer,
            (container) => container.shorts,
      );

      // Convert to models
      final result = shorts.map((pb) => ShortModel.fromProto(pb)).toList();
      
      return result;
    } catch (e) {
      
      return [];
    }
  }

  @override
  Future<void> cacheShorts(List<ShortModel> shorts) async {
    try {
      

      // Convert models to proto messages
      final protoList = shorts.map((short) => short.toProto()).toList();

      // Create container message
      final listResponse = ShortListResponse();
      listResponse.shorts.addAll(protoList);

      // Create wrapper with binary data
      final wrapper = ProtoBufferWrapper(listResponse.writeToBuffer());

      // Save as single entity
      await HiveManager.saveSingleEntity(
        HiveManager.shortsBoxName,
        wrapper,
            (wrapper) => wrapper.toJson(),
      );

      
    } catch (e) {
      
      rethrow;
    }
  }

  @override
  Future<void> clearCachedShorts() async {
    try {
      await HiveManager.clearBox(HiveManager.shortsBoxName);
      
    } catch (e) {
      
    }
  }

  @override
  bool hasCachedData() {
    return HiveManager.hasData(HiveManager.shortsBoxName) &&
        HiveManager.isDataValid(HiveManager.shortsBoxName);
  }

  static Future<ShortLocalDataSourceImpl> create() async {
    return ShortLocalDataSourceImpl();
  }
}