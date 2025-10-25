import '../entities/content_entity.dart';

abstract class ContentRepository {
  Future<ContentEntity> getContent(String type, {bool forceRefresh = false});

  Future<bool> updateContent(ContentEntity content);

  Future<List<ContentEntity>> getAllContents();
}
