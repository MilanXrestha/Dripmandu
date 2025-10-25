import 'package:equatable/equatable.dart';

/// Domain entity representing a promotional banner with multi-language support.
class BannerEntity extends Equatable {
  final String id;
  final String titleEn;
  final String titleNp;
  final String subtitleEn;
  final String subtitleNp;
  final String imageUrl;
  final String actionLink;
  final int displayOrder;
  final bool isActive;
  final String createdAt;
  final String updatedAt;

  const BannerEntity({
    required this.id,
    required this.titleEn,
    required this.titleNp,
    this.subtitleEn = '',
    this.subtitleNp = '',
    this.imageUrl = '',
    this.actionLink = '',
    this.displayOrder = 0,
    this.isActive = true,
    this.createdAt = '',
    this.updatedAt = '',
  });

  /// Creates an empty banner entity with default values.
  factory BannerEntity.empty() => const BannerEntity(
    id: '',
    titleEn: '',
    titleNp: '',
    subtitleEn: '',
    subtitleNp: '',
    imageUrl: '',
    actionLink: '',
    displayOrder: 0,
    isActive: true,
    createdAt: '',
    updatedAt: '',
  );

  /// Creates a copy of this entity with specified fields replaced.
  BannerEntity copyWith({
    String? id,
    String? titleEn,
    String? titleNp,
    String? subtitleEn,
    String? subtitleNp,
    String? imageUrl,
    String? actionLink,
    int? displayOrder,
    bool? isActive,
    String? createdAt,
    String? updatedAt,
  }) {
    return BannerEntity(
      id: id ?? this.id,
      titleEn: titleEn ?? this.titleEn,
      titleNp: titleNp ?? this.titleNp,
      subtitleEn: subtitleEn ?? this.subtitleEn,
      subtitleNp: subtitleNp ?? this.subtitleNp,
      imageUrl: imageUrl ?? this.imageUrl,
      actionLink: actionLink ?? this.actionLink,
      displayOrder: displayOrder ?? this.displayOrder,
      isActive: isActive ?? this.isActive,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }

  /// Equatable props for value comparison.
  @override
  List<Object?> get props => [
    id,
    titleEn,
    titleNp,
    subtitleEn,
    subtitleNp,
    imageUrl,
    actionLink,
    displayOrder,
    isActive,
    createdAt,
    updatedAt,
  ];
}
