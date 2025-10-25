import 'package:equatable/equatable.dart';

class ContentEntity extends Equatable {
  final String id;
  final String type;
  final String titleEn;
  final String titleNp;
  final String contentEn;
  final String contentNp;
  final String createdAt;
  final String updatedAt;

  const ContentEntity({
    required this.id,
    required this.type,
    required this.titleEn,
    required this.titleNp,
    required this.contentEn,
    required this.contentNp,
    this.createdAt = '',
    this.updatedAt = '',
  });

  @override
  List<Object?> get props => [
    id,
    type,
    titleEn,
    titleNp,
    contentEn,
    contentNp,
    createdAt,
    updatedAt,
  ];

  ContentEntity copyWith({
    String? id,
    String? type,
    String? titleEn,
    String? titleNp,
    String? contentEn,
    String? contentNp,
    String? createdAt,
    String? updatedAt,
  }) {
    return ContentEntity(
      id: id ?? this.id,
      type: type ?? this.type,
      titleEn: titleEn ?? this.titleEn,
      titleNp: titleNp ?? this.titleNp,
      contentEn: contentEn ?? this.contentEn,
      contentNp: contentNp ?? this.contentNp,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }
}