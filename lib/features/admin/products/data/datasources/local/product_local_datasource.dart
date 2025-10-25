import 'package:hive/hive.dart';
import '../../../../../../core/network/proto_buffer_wrapper.dart';
import '../../../../../../core/storage/local/hive_manager.dart';
import '../../../../../../core/utils/proto_serializer.dart';
import '../../models/product_model.dart';
import '../../../../../../../generated/protos/product.pb.dart';

abstract class ProductLocalDataSource {
  Future<List<ProductModel>> getCachedProducts();
  Future<void> cacheProducts(List<ProductModel> products);
  Future<void> clearCachedProducts();
  bool hasCachedData();
}

class ProductLocalDataSourceImpl implements ProductLocalDataSource {
  @override
  Future<List<ProductModel>> getCachedProducts() async {
    try {
      

      if (!hasCachedData()) {
        
        return [];
      }

      // Get binary data from Hive
      final wrapper = await HiveManager.getSingleEntity<ProtoBufferWrapper>(
        HiveManager.productsBoxName,
            (data) => ProtoBufferWrapper.fromJson(data),
      );

      if (wrapper == null) {
        
        return [];
      }

      // Use generic deserializer to extract products
      final products = ProtoSerializer.deserializeList<Product, ProductListResponse>(
        wrapper,
        ProductListResponse.fromBuffer,
            (container) => container.products,
      );

      // Convert to models
      final result = products.map((pb) => ProductModel.fromProto(pb)).toList();
      
      return result;
    } catch (e) {
      
      return [];
    }
  }

  @override
  Future<void> cacheProducts(List<ProductModel> products) async {
    try {
      

      // Convert models to proto messages
      final protoList = products.map((product) => product.toProto()).toList();

      // Create container message
      final listResponse = ProductListResponse();
      listResponse.products.addAll(protoList);

      // Create wrapper with binary data
      final wrapper = ProtoBufferWrapper(listResponse.writeToBuffer());

      // Save as single entity (more efficient than individual entities)
      await HiveManager.saveSingleEntity(
        HiveManager.productsBoxName,
        wrapper,
            (wrapper) => wrapper.toJson(),
      );

      
    } catch (e) {
      
      rethrow;
    }
  }

  @override
  Future<void> clearCachedProducts() async {
    try {
      await HiveManager.clearBox(HiveManager.productsBoxName);
      
    } catch (e) {
      
    }
  }

  @override
  bool hasCachedData() {
    return HiveManager.hasData(HiveManager.productsBoxName) &&
        HiveManager.isDataValid(HiveManager.productsBoxName);
  }
}