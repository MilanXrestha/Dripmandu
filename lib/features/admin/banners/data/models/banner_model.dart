import '../../../../../generated/protos/banner.pb.dart';
import '../../domain/entities/banner_entity.dart';

/// Data model for banner that extends domain entity and handles Protocol Buffer conversion.
class BannerModel extends BannerEntity {
  /// Optional Protocol Buffer representation for efficient serialization.
  final Banner? protoBanner;

  const BannerModel({
    required super.id,
    required super.titleEn,
    required super.titleNp,
    super.subtitleEn,
    super.subtitleNp,
    required super.imageUrl,
    super.actionLink,
    super.displayOrder,
    super.isActive,
    super.createdAt,
    super.updatedAt,
    this.protoBanner,
  });

  /// Creates a BannerModel from Protocol Buffer message.
  factory BannerModel.fromProto(Banner pb) {
    return BannerModel(
      id: pb.id,
      titleEn: pb.titleEn,
      titleNp: pb.titleNp,
      subtitleEn: pb.subtitleEn,
      subtitleNp: pb.subtitleNp,
      imageUrl: pb.imageUrl,
      actionLink: pb.actionLink,
      displayOrder: pb.displayOrder,
      isActive: pb.isActive,
      createdAt: pb.createdAt,
      updatedAt: pb.updatedAt,
      protoBanner: pb,
    );
  }

  /// Creates a BannerModel from JSON.
  /// Handles both full structure and simplified /active endpoint response.
  factory BannerModel.fromJson(Map<String, dynamic> json) {
    // Check if this is from the /active endpoint (simplified structure)
    final bool isActiveEndpoint =
        json.containsKey('title') && !json.containsKey('title_en');

    if (isActiveEndpoint) {
      // Handle /active endpoint response with simplified structure
      final title = json['title'] ?? '';
      final subtitle = json['subtitle'] ?? '';

      final pb = Banner();
      pb.id = json['id']?.toString() ?? '';
      pb.titleEn = title;
      pb.titleNp = title;
      pb.subtitleEn = subtitle;
      pb.subtitleNp = subtitle;
      pb.imageUrl = json['image_url'] ?? '';
      pb.actionLink = json['action_link'] ?? '';
      pb.displayOrder = json['display_order'] ?? 0;
      pb.isActive = true;
      pb.createdAt = '';
      pb.updatedAt = '';

      return BannerModel.fromProto(pb);
    } else {
      // Handle full banner structure with language-specific fields
      final pb = Banner();
      pb.id = json['id']?.toString() ?? '';
      pb.titleEn = json['title_en'] ?? json['titleEn'] ?? '';
      pb.titleNp = json['title_np'] ?? json['titleNp'] ?? '';
      pb.subtitleEn = json['subtitle_en'] ?? json['subtitleEn'] ?? '';
      pb.subtitleNp = json['subtitle_np'] ?? json['subtitleNp'] ?? '';
      pb.imageUrl = json['image_url'] ?? json['imageUrl'] ?? '';
      pb.actionLink = json['action_link'] ?? json['actionLink'] ?? '';
      pb.displayOrder = json['display_order'] ?? json['displayOrder'] ?? 0;
      pb.isActive = json['is_active'] ?? json['isActive'] ?? true;
      pb.createdAt = json['created_at'] ?? json['createdAt'] ?? '';
      pb.updatedAt = json['updated_at'] ?? json['updatedAt'] ?? '';

      return BannerModel.fromProto(pb);
    }
  }

  /// Converts the model to JSON with snake_case keys.
  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'title_en': titleEn,
      'title_np': titleNp,
      'subtitle_en': subtitleEn,
      'subtitle_np': subtitleNp,
      'image_url': imageUrl,
      'action_link': actionLink,
      'display_order': displayOrder,
      'is_active': isActive,
    };
  }

  /// Converts the model to Protocol Buffer message.
  /// Returns cached protoBanner if available.
  Banner toProto() {
    if (protoBanner != null) return protoBanner!;

    final pb = Banner();
    pb.id = id;
    pb.titleEn = titleEn;
    pb.titleNp = titleNp;
    pb.subtitleEn = subtitleEn;
    pb.subtitleNp = subtitleNp;
    pb.imageUrl = imageUrl;
    pb.actionLink = actionLink;
    pb.displayOrder = displayOrder;
    pb.isActive = isActive;
    pb.createdAt = createdAt;
    pb.updatedAt = updatedAt;

    return pb;
  }

  /// Creates a BannerModel from domain entity.
  factory BannerModel.fromEntity(BannerEntity entity) {
    final pb = Banner();
    pb.id = entity.id;
    pb.titleEn = entity.titleEn;
    pb.titleNp = entity.titleNp;
    pb.subtitleEn = entity.subtitleEn;
    pb.subtitleNp = entity.subtitleNp;
    pb.imageUrl = entity.imageUrl;
    pb.actionLink = entity.actionLink;
    pb.displayOrder = entity.displayOrder;
    pb.isActive = entity.isActive;
    pb.createdAt = entity.createdAt;
    pb.updatedAt = entity.updatedAt;

    return BannerModel(
      id: entity.id,
      titleEn: entity.titleEn,
      titleNp: entity.titleNp,
      subtitleEn: entity.subtitleEn,
      subtitleNp: entity.subtitleNp,
      imageUrl: entity.imageUrl,
      actionLink: entity.actionLink,
      displayOrder: entity.displayOrder,
      isActive: entity.isActive,
      createdAt: entity.createdAt,
      updatedAt: entity.updatedAt,
      protoBanner: pb,
    );
  }
}
