import 'package:equatable/equatable.dart';

/// Represents a category entity in the domain layer.
///
/// This class defines the structure for a category, including its properties
/// and methods for creating copies and comparing instances. It extends [Equatable]
/// to enable value-based equality checks.
class CategoryEntity extends Equatable {
  /// Unique identifier for the category.
  final String id;

  /// Category name in English.
  final String nameEn;

  /// Category name in Nepali.
  final String nameNp;

  /// Category description in English (optional).
  final String descriptionEn;

  /// Category description in Nepali (optional).
  final String descriptionNp;

  /// URL of the category image (optional).
  final String imageUrl;

  /// Number of products associated with the category (optional).
  final int productCount;

  /// Timestamp when the category was created (optional).
  final String createdAt;

  /// Timestamp when the category was last updated (optional).
  final String updatedAt;

  /// Constructor for creating a [CategoryEntity] instance.
  const CategoryEntity({
    required this.id,
    required this.nameEn,
    required this.nameNp,
    this.descriptionEn = '',
    this.descriptionNp = '',
    this.imageUrl = '',
    this.productCount = 0,
    this.createdAt = '',
    this.updatedAt = '',
  });

  /// Factory constructor for creating an empty [CategoryEntity] instance.
  factory CategoryEntity.empty() => const CategoryEntity(
    id: '',
    nameEn: '',
    nameNp: '',
    descriptionEn: '',
    descriptionNp: '',
    imageUrl: '',
    productCount: 0,
    createdAt: '',
    updatedAt: '',
  );

  /// Creates a copy of the current [CategoryEntity] with optional updated fields.
  CategoryEntity copyWith({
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
    return CategoryEntity(
      id: id ?? this.id,
      nameEn: nameEn ?? this.nameEn,
      nameNp: nameNp ?? this.nameNp,
      descriptionEn: descriptionEn ?? this.descriptionEn,
      descriptionNp: descriptionNp ?? this.descriptionNp,
      imageUrl: imageUrl ?? this.imageUrl,
      productCount: productCount ?? this.productCount,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }

  /// Defines the properties used for equality comparison.
  @override
  List<Object?> get props => [
    id,
    nameEn,
    nameNp,
    descriptionEn,
    descriptionNp,
    imageUrl,
    productCount,
    createdAt,
    updatedAt,
  ];
}
