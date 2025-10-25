import '../../../../../../../generated/protos/content.pb.dart';
import '../../domain/entities/content_entity.dart';

class ContentModel extends ContentEntity {
  final Content? protoContent;

  const ContentModel({
    required super.id,
    required super.type,
    required super.titleEn,
    required super.titleNp,
    required super.contentEn,
    required super.contentNp,
    super.createdAt,
    super.updatedAt,
    this.protoContent,
  });

  factory ContentModel.fromProto(Content pb) {
    return ContentModel(
      id: pb.id,
      type: pb.type,
      titleEn: pb.titleEn,
      titleNp: pb.titleNp,
      contentEn: pb.contentEn,
      contentNp: pb.contentNp,
      createdAt: pb.createdAt,
      updatedAt: pb.updatedAt,
      protoContent: pb,
    );
  }

  factory ContentModel.fromJson(Map<String, dynamic> json) {
    // Create protobuf object
    final pb = Content();
    pb.id = json['id']?.toString() ?? '';
    pb.type = json['type'] ?? '';
    pb.titleEn = json['title_en'] ?? json['title'] ?? '';
    pb.titleNp = json['title_np'] ?? '';
    pb.title = json['title'] ?? json['title_en'] ?? '';
    pb.contentEn = json['content_en'] ?? json['content'] ?? '';
    pb.contentNp = json['content_np'] ?? '';
    pb.content = json['content'] ?? json['content_en'] ?? '';
    pb.createdAt = json['created_at'] ?? '';
    pb.updatedAt = json['updated_at'] ?? '';

    return ContentModel(
      id: pb.id,
      type: pb.type,
      titleEn: pb.titleEn,
      titleNp: pb.titleNp,
      contentEn: pb.contentEn,
      contentNp: pb.contentNp,
      createdAt: pb.createdAt,
      updatedAt: pb.updatedAt,
      protoContent: pb,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'type': type,
      'title_en': titleEn,
      'title_np': titleNp,
      'content_en': contentEn,
      'content_np': contentNp,
      'created_at': createdAt,
      'updated_at': updatedAt,
    };
  }

  Content toProto() {
    if (protoContent != null) return protoContent!;

    final pb = Content();
    pb.id = id;
    pb.type = type;
    pb.titleEn = titleEn;
    pb.titleNp = titleNp;
    pb.title = titleEn; // Use English title as default title
    pb.contentEn = contentEn;
    pb.contentNp = contentNp;
    pb.content = contentEn; // Use English content as default content
    pb.createdAt = createdAt;
    pb.updatedAt = updatedAt;

    return pb;
  }

  factory ContentModel.fromEntity(ContentEntity entity) {
    final pb = Content();
    pb.id = entity.id;
    pb.type = entity.type;
    pb.titleEn = entity.titleEn;
    pb.titleNp = entity.titleNp;
    pb.title = entity.titleEn;
    pb.contentEn = entity.contentEn;
    pb.contentNp = entity.contentNp;
    pb.content = entity.contentEn;
    pb.createdAt = entity.createdAt;
    pb.updatedAt = entity.updatedAt;

    return ContentModel(
      id: entity.id,
      type: entity.type,
      titleEn: entity.titleEn,
      titleNp: entity.titleNp,
      contentEn: entity.contentEn,
      contentNp: entity.contentNp,
      createdAt: entity.createdAt,
      updatedAt: entity.updatedAt,
      protoContent: pb,
    );
  }
}
