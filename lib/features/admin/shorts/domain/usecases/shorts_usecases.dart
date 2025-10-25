import '../entities/shorts_entity.dart';
import '../repositories/shorts_repository.dart';

class ShortUseCases {
  final ShortRepository repository;

  ShortUseCases(this.repository);

  Future<List<ShortEntity>> getShorts() async {
    return await repository.getShorts();
  }

  Future<ShortEntity> getShortById(String id) async {
    return await repository.getShortById(id);
  }

  Future<ShortEntity> createShort(ShortEntity short) async {
    return await repository.createShort(short);
  }

  Future<ShortEntity> updateShort(ShortEntity short) async {
    return await repository.updateShort(short);
  }

  Future<bool> deleteShort(String id) async {
    return await repository.deleteShort(id);
  }
}
