import '../entities/shorts_entity.dart';

abstract class ShortRepository {
  Future<List<ShortEntity>> getShorts();

  Future<ShortEntity> getShortById(String id);

  Future<ShortEntity> createShort(ShortEntity short);

  Future<ShortEntity> updateShort(ShortEntity short);

  Future<bool> deleteShort(String id);
}
