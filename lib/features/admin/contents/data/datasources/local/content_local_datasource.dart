import 'package:hive/hive.dart';

import '../../../../../../core/network/proto_buffer_wrapper.dart';
import '../../../../../../core/storage/local/hive_manager.dart';
import '../../../../../../core/utils/proto_serializer.dart';
import '../../models/content_model.dart';
import '../../../../../../../generated/protos/content.pb.dart';

abstract class ContentLocalDataSource {
  Future<ContentModel?> getCachedContent(String type);

  Future<void> cacheContent(ContentModel content);

  Future<void> clearCachedContent(String type);

  bool hasValidCachedData(String type);

  Future<Map<String, ContentModel>> getAllCachedContent();
}

class ContentLocalDataSourceImpl implements ContentLocalDataSource {
  // Store all content items in a single protobuf container
  static const String _contentContainerKey = 'all_content_items';

  @override
  Future<ContentModel?> getCachedContent(String type) async {
    try {
      print(
        '🔄 Retrieving cached content for type: $type using Protocol Buffers',
      );

      // Get all cached content
      final allContent = await getAllCachedContent();

      // Find the specific content type
      if (allContent.containsKey(type)) {
        
        return allContent[type];
      }

      
      return null;
    } catch (e) {
      
      return null;
    }
  }

  @override
  Future<void> cacheContent(ContentModel content) async {
    try {
      print(
        '🔄 Caching content of type: ${content.type} with Protocol Buffers',
      );

      // Get all existing cached content
      final allContent = await getAllCachedContent();

      // Update or add the content
      allContent[content.type] = content;

      // Create a list of all content items
      final contentList = allContent.values.toList();

      // Convert models to proto messages
      final protoList = contentList.map((c) => c.toProto()).toList();

      // Create container message (we'll need to create a ContentListResponse proto)
      // For now, we'll store them individually in Hive
      await _saveAllContent(allContent);

      print(
        'Successfully cached content of type: ${content.type} with Protocol Buffers',
      );
    } catch (e) {
      
      rethrow;
    }
  }

  @override
  Future<void> clearCachedContent(String type) async {
    try {
      // Get all cached content
      final allContent = await getAllCachedContent();

      // Remove the specific type
      allContent.remove(type);

      // Save the updated content
      await _saveAllContent(allContent);

      
    } catch (e) {
      
    }
  }

  @override
  bool hasValidCachedData(String type) {
    // Check if the content box has data and is valid
    return HiveManager.hasData(HiveManager.contentBoxName) &&
        HiveManager.isDataValid(HiveManager.contentBoxName);
  }

  @override
  Future<Map<String, ContentModel>> getAllCachedContent() async {
    try {
      final Map<String, ContentModel> contentMap = {};

      // Get all entities from the content box
      final entities = await HiveManager.getEntities<Map<String, dynamic>>(
        HiveManager.contentBoxName,
        (data) => data,
      );

      // Convert each entity to ContentModel
      for (var entity in entities) {
        try {
          // Check if it's a wrapped proto buffer
          if (entity.containsKey('proto_data')) {
            final wrapper = ProtoBufferWrapper.fromJson(entity);
            final content = ProtoSerializer.deserializeMessage<Content>(
              wrapper,
              Content.fromBuffer,
            );
            if (content != null) {
              final model = ContentModel.fromProto(content);
              contentMap[model.type] = model;
            }
          } else {
            // Regular JSON format
            final model = ContentModel.fromJson(entity);
            contentMap[model.type] = model;
          }
        } catch (e) {
          
        }
      }

      return contentMap;
    } catch (e) {
      
      return {};
    }
  }

  // Helper method to save all content
  Future<void> _saveAllContent(Map<String, ContentModel> contentMap) async {
    try {
      // Clear existing data
      await HiveManager.clearBox(HiveManager.contentBoxName);

      // Save each content item
      for (var content in contentMap.values) {
        final protoContent = content.toProto();
        final wrapper = ProtoBufferWrapper(protoContent.writeToBuffer());

        // Add the content to the box
        final box = Hive.box(HiveManager.contentBoxName);
        await box.add(wrapper.toJson());
      }

      // Update timestamp
      await HiveManager.saveTimestamp(HiveManager.contentBoxName);
    } catch (e) {
      
      rethrow;
    }
  }
}
