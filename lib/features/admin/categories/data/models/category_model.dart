import '../../../../../generated/protos/category.pb.dart';
import '../../domain/entities/category_entity.dart';

/// Represents a category model that extends [CategoryEntity] with additional
/// support for Protocol Buffers serialization and deserialization.
class CategoryModel extends CategoryEntity {
  /// The protobuffer representation of the category, if available.
  final Category? protoCategory;

  const CategoryModel({
    required super.id,
    required super.nameEn,
    required super.nameNp,
    super.descriptionEn,
    super.descriptionNp,
    super.imageUrl,
    super.productCount,
    super.createdAt,
    super.updatedAt,
    this.protoCategory,
  });

  /// Creates a [CategoryModel] from a JSON map, handling snake_case field names.
  factory CategoryModel.fromJson(Map<String, dynamic> json) {
    // Convert id to string regardless of whether it's an int or string.
    final String id = json['id'] != null ? json['id'].toString() : '';

    // Create a protobuf message for consistency.
    final pb = Category();
    pb.id = id;
    pb.nameEn = json['name_en'] ?? '';
    pb.nameNp = json['name_np'] ?? '';
    pb.descriptionEn = json['description_en'] ?? '';
    pb.descriptionNp = json['description_np'] ?? '';
    pb.imageUrl = json['image_url'] ?? '';
    pb.productCount = json['product_count'] ?? 0;
    pb.createdAt = json['created_at'] ?? '';
    pb.updatedAt = json['updated_at'] ?? '';

    return CategoryModel(
      id: id,
      nameEn: json['name_en'] ?? '',
      nameNp: json['name_np'] ?? '',
      descriptionEn: json['description_en'] ?? '',
      descriptionNp: json['description_np'] ?? '',
      imageUrl: json['image_url'] ?? '',
      productCount: json['product_count'] ?? 0,
      createdAt: json['created_at'] ?? '',
      updatedAt: json['updated_at'] ?? '',
      protoCategory: pb,
    );
  }

  /// Creates a [CategoryModel] from a protobuffer [Category].
  factory CategoryModel.fromProto(Category pb) {
    return CategoryModel(
      id: pb.id,
      nameEn: pb.nameEn,
      nameNp: pb.nameNp,
      descriptionEn: pb.descriptionEn,
      descriptionNp: pb.descriptionNp,
      imageUrl: pb.imageUrl,
      productCount: pb.productCount,
      createdAt: pb.createdAt,
      updatedAt: pb.updatedAt,
      protoCategory: pb,
    );
  }

  /// Converts the category to its protobuffer representation.
  Category toProto() {
    if (protoCategory != null) return protoCategory!;

    final pb = Category();
    pb.id = id;
    pb.nameEn = nameEn;
    pb.nameNp = nameNp;
    pb.descriptionEn = descriptionEn;
    pb.descriptionNp = descriptionNp;
    pb.imageUrl = imageUrl;
    pb.productCount = productCount;
    pb.createdAt = createdAt;
    pb.updatedAt = updatedAt;

    return pb;
  }

  /// Converts the category to a JSON map with snake_case field names for API compatibility.
  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name_en': nameEn,
      'name_np': nameNp,
      'description_en': descriptionEn,
      'description_np': descriptionNp,
      'image_url': imageUrl,
      'product_count': productCount,
      'created_at': createdAt,
      'updated_at': updatedAt,
    };
  }

  /// Creates a copy of the category with optional updated fields.
  CategoryModel copyWith({
    String? id,
    String? nameEn,
    String? nameNp,
    String? descriptionEn,
    String? descriptionNp,
    String? imageUrl,
    int? productCount,
    String? createdAt,
    String? updatedAt,
  }) {
    return CategoryModel(
      id: id ?? this.id,
      nameEn: nameEn ?? this.nameEn,
      nameNp: nameNp ?? this.nameNp,
      descriptionEn: descriptionEn ?? this.descriptionEn,
      descriptionNp: descriptionNp ?? this.descriptionNp,
      imageUrl: imageUrl ?? this.imageUrl,
      productCount: productCount ?? this.productCount,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      protoCategory: protoCategory,
    );
  }

  /// Creates a [CategoryModel] from a [CategoryEntity].
  factory CategoryModel.fromEntity(CategoryEntity entity) {
    return CategoryModel(
      id: entity.id,
      nameEn: entity.nameEn,
      nameNp: entity.nameNp,
      descriptionEn: entity.descriptionEn,
      descriptionNp: entity.descriptionNp,
      imageUrl: entity.imageUrl,
      productCount: entity.productCount,
      createdAt: entity.createdAt,
      updatedAt: entity.updatedAt,
    );
  }
}
