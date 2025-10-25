// This is a generated file - do not edit.
//
// Generated from short.proto.

// @dart = 3.3

// ignore_for_file: annotate_overrides, camel_case_types, comment_references
// ignore_for_file: constant_identifier_names
// ignore_for_file: curly_braces_in_flow_control_structures
// ignore_for_file: deprecated_member_use_from_same_package, library_prefixes
// ignore_for_file: non_constant_identifier_names

import 'dart:core' as $core;

import 'package:protobuf/protobuf.dart' as $pb;

export 'package:protobuf/protobuf.dart' show GeneratedMessageGenericExtensions;

class Short extends $pb.GeneratedMessage {
  factory Short({
    $core.String? id,
    $core.String? titleEn,
    $core.String? titleNp,
    $core.String? descriptionEn,
    $core.String? descriptionNp,
    $core.String? title,
    $core.String? description,
    $core.String? videoUrl,
    $core.String? thumbnailUrl,
    $core.int? viewCount,
    $core.int? likeCount,
    $core.String? createdAt,
    $core.String? updatedAt,
    $core.String? productId,
    $core.String? productName,
    $core.double? price,
    $core.double? discountPrice,
    $core.String? productImage,
    $core.bool? userLiked,
  }) {
    final result = create();
    if (id != null) result.id = id;
    if (titleEn != null) result.titleEn = titleEn;
    if (titleNp != null) result.titleNp = titleNp;
    if (descriptionEn != null) result.descriptionEn = descriptionEn;
    if (descriptionNp != null) result.descriptionNp = descriptionNp;
    if (title != null) result.title = title;
    if (description != null) result.description = description;
    if (videoUrl != null) result.videoUrl = videoUrl;
    if (thumbnailUrl != null) result.thumbnailUrl = thumbnailUrl;
    if (viewCount != null) result.viewCount = viewCount;
    if (likeCount != null) result.likeCount = likeCount;
    if (createdAt != null) result.createdAt = createdAt;
    if (updatedAt != null) result.updatedAt = updatedAt;
    if (productId != null) result.productId = productId;
    if (productName != null) result.productName = productName;
    if (price != null) result.price = price;
    if (discountPrice != null) result.discountPrice = discountPrice;
    if (productImage != null) result.productImage = productImage;
    if (userLiked != null) result.userLiked = userLiked;
    return result;
  }

  Short._();

  factory Short.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      create()..mergeFromBuffer(data, registry);
  factory Short.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      create()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'Short',
      package: const $pb.PackageName(_omitMessageNames ? '' : 'quickcart'),
      createEmptyInstance: create)
    ..aOS(1, _omitFieldNames ? '' : 'id')
    ..aOS(2, _omitFieldNames ? '' : 'titleEn')
    ..aOS(3, _omitFieldNames ? '' : 'titleNp')
    ..aOS(4, _omitFieldNames ? '' : 'descriptionEn')
    ..aOS(5, _omitFieldNames ? '' : 'descriptionNp')
    ..aOS(6, _omitFieldNames ? '' : 'title')
    ..aOS(7, _omitFieldNames ? '' : 'description')
    ..aOS(8, _omitFieldNames ? '' : 'videoUrl')
    ..aOS(9, _omitFieldNames ? '' : 'thumbnailUrl')
    ..a<$core.int>(10, _omitFieldNames ? '' : 'viewCount', $pb.PbFieldType.O3)
    ..a<$core.int>(11, _omitFieldNames ? '' : 'likeCount', $pb.PbFieldType.O3)
    ..aOS(12, _omitFieldNames ? '' : 'createdAt')
    ..aOS(13, _omitFieldNames ? '' : 'updatedAt')
    ..aOS(14, _omitFieldNames ? '' : 'productId')
    ..aOS(15, _omitFieldNames ? '' : 'productName')
    ..a<$core.double>(16, _omitFieldNames ? '' : 'price', $pb.PbFieldType.OD)
    ..a<$core.double>(
        17, _omitFieldNames ? '' : 'discountPrice', $pb.PbFieldType.OD)
    ..aOS(18, _omitFieldNames ? '' : 'productImage')
    ..aOB(19, _omitFieldNames ? '' : 'userLiked')
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  Short clone() => Short()..mergeFromMessage(this);
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  Short copyWith(void Function(Short) updates) =>
      super.copyWith((message) => updates(message as Short)) as Short;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  static Short create() => Short._();
  @$core.override
  Short createEmptyInstance() => create();
  static $pb.PbList<Short> createRepeated() => $pb.PbList<Short>();
  @$core.pragma('dart2js:noInline')
  static Short getDefault() =>
      _defaultInstance ??= $pb.GeneratedMessage.$_defaultFor<Short>(create);
  static Short? _defaultInstance;

  @$pb.TagNumber(1)
  $core.String get id => $_getSZ(0);
  @$pb.TagNumber(1)
  set id($core.String value) => $_setString(0, value);
  @$pb.TagNumber(1)
  $core.bool hasId() => $_has(0);
  @$pb.TagNumber(1)
  void clearId() => $_clearField(1);

  @$pb.TagNumber(2)
  $core.String get titleEn => $_getSZ(1);
  @$pb.TagNumber(2)
  set titleEn($core.String value) => $_setString(1, value);
  @$pb.TagNumber(2)
  $core.bool hasTitleEn() => $_has(1);
  @$pb.TagNumber(2)
  void clearTitleEn() => $_clearField(2);

  @$pb.TagNumber(3)
  $core.String get titleNp => $_getSZ(2);
  @$pb.TagNumber(3)
  set titleNp($core.String value) => $_setString(2, value);
  @$pb.TagNumber(3)
  $core.bool hasTitleNp() => $_has(2);
  @$pb.TagNumber(3)
  void clearTitleNp() => $_clearField(3);

  @$pb.TagNumber(4)
  $core.String get descriptionEn => $_getSZ(3);
  @$pb.TagNumber(4)
  set descriptionEn($core.String value) => $_setString(3, value);
  @$pb.TagNumber(4)
  $core.bool hasDescriptionEn() => $_has(3);
  @$pb.TagNumber(4)
  void clearDescriptionEn() => $_clearField(4);

  @$pb.TagNumber(5)
  $core.String get descriptionNp => $_getSZ(4);
  @$pb.TagNumber(5)
  set descriptionNp($core.String value) => $_setString(4, value);
  @$pb.TagNumber(5)
  $core.bool hasDescriptionNp() => $_has(4);
  @$pb.TagNumber(5)
  void clearDescriptionNp() => $_clearField(5);

  @$pb.TagNumber(6)
  $core.String get title => $_getSZ(5);
  @$pb.TagNumber(6)
  set title($core.String value) => $_setString(5, value);
  @$pb.TagNumber(6)
  $core.bool hasTitle() => $_has(5);
  @$pb.TagNumber(6)
  void clearTitle() => $_clearField(6);

  @$pb.TagNumber(7)
  $core.String get description => $_getSZ(6);
  @$pb.TagNumber(7)
  set description($core.String value) => $_setString(6, value);
  @$pb.TagNumber(7)
  $core.bool hasDescription() => $_has(6);
  @$pb.TagNumber(7)
  void clearDescription() => $_clearField(7);

  @$pb.TagNumber(8)
  $core.String get videoUrl => $_getSZ(7);
  @$pb.TagNumber(8)
  set videoUrl($core.String value) => $_setString(7, value);
  @$pb.TagNumber(8)
  $core.bool hasVideoUrl() => $_has(7);
  @$pb.TagNumber(8)
  void clearVideoUrl() => $_clearField(8);

  @$pb.TagNumber(9)
  $core.String get thumbnailUrl => $_getSZ(8);
  @$pb.TagNumber(9)
  set thumbnailUrl($core.String value) => $_setString(8, value);
  @$pb.TagNumber(9)
  $core.bool hasThumbnailUrl() => $_has(8);
  @$pb.TagNumber(9)
  void clearThumbnailUrl() => $_clearField(9);

  @$pb.TagNumber(10)
  $core.int get viewCount => $_getIZ(9);
  @$pb.TagNumber(10)
  set viewCount($core.int value) => $_setSignedInt32(9, value);
  @$pb.TagNumber(10)
  $core.bool hasViewCount() => $_has(9);
  @$pb.TagNumber(10)
  void clearViewCount() => $_clearField(10);

  @$pb.TagNumber(11)
  $core.int get likeCount => $_getIZ(10);
  @$pb.TagNumber(11)
  set likeCount($core.int value) => $_setSignedInt32(10, value);
  @$pb.TagNumber(11)
  $core.bool hasLikeCount() => $_has(10);
  @$pb.TagNumber(11)
  void clearLikeCount() => $_clearField(11);

  @$pb.TagNumber(12)
  $core.String get createdAt => $_getSZ(11);
  @$pb.TagNumber(12)
  set createdAt($core.String value) => $_setString(11, value);
  @$pb.TagNumber(12)
  $core.bool hasCreatedAt() => $_has(11);
  @$pb.TagNumber(12)
  void clearCreatedAt() => $_clearField(12);

  @$pb.TagNumber(13)
  $core.String get updatedAt => $_getSZ(12);
  @$pb.TagNumber(13)
  set updatedAt($core.String value) => $_setString(12, value);
  @$pb.TagNumber(13)
  $core.bool hasUpdatedAt() => $_has(12);
  @$pb.TagNumber(13)
  void clearUpdatedAt() => $_clearField(13);

  @$pb.TagNumber(14)
  $core.String get productId => $_getSZ(13);
  @$pb.TagNumber(14)
  set productId($core.String value) => $_setString(13, value);
  @$pb.TagNumber(14)
  $core.bool hasProductId() => $_has(13);
  @$pb.TagNumber(14)
  void clearProductId() => $_clearField(14);

  @$pb.TagNumber(15)
  $core.String get productName => $_getSZ(14);
  @$pb.TagNumber(15)
  set productName($core.String value) => $_setString(14, value);
  @$pb.TagNumber(15)
  $core.bool hasProductName() => $_has(14);
  @$pb.TagNumber(15)
  void clearProductName() => $_clearField(15);

  @$pb.TagNumber(16)
  $core.double get price => $_getN(15);
  @$pb.TagNumber(16)
  set price($core.double value) => $_setDouble(15, value);
  @$pb.TagNumber(16)
  $core.bool hasPrice() => $_has(15);
  @$pb.TagNumber(16)
  void clearPrice() => $_clearField(16);

  @$pb.TagNumber(17)
  $core.double get discountPrice => $_getN(16);
  @$pb.TagNumber(17)
  set discountPrice($core.double value) => $_setDouble(16, value);
  @$pb.TagNumber(17)
  $core.bool hasDiscountPrice() => $_has(16);
  @$pb.TagNumber(17)
  void clearDiscountPrice() => $_clearField(17);

  @$pb.TagNumber(18)
  $core.String get productImage => $_getSZ(17);
  @$pb.TagNumber(18)
  set productImage($core.String value) => $_setString(17, value);
  @$pb.TagNumber(18)
  $core.bool hasProductImage() => $_has(17);
  @$pb.TagNumber(18)
  void clearProductImage() => $_clearField(18);

  @$pb.TagNumber(19)
  $core.bool get userLiked => $_getBF(18);
  @$pb.TagNumber(19)
  set userLiked($core.bool value) => $_setBool(18, value);
  @$pb.TagNumber(19)
  $core.bool hasUserLiked() => $_has(18);
  @$pb.TagNumber(19)
  void clearUserLiked() => $_clearField(19);
}

class ShortListResponse extends $pb.GeneratedMessage {
  factory ShortListResponse({
    $core.Iterable<Short>? shorts,
    $core.int? total,
    $core.int? page,
    $core.int? pages,
  }) {
    final result = create();
    if (shorts != null) result.shorts.addAll(shorts);
    if (total != null) result.total = total;
    if (page != null) result.page = page;
    if (pages != null) result.pages = pages;
    return result;
  }

  ShortListResponse._();

  factory ShortListResponse.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      create()..mergeFromBuffer(data, registry);
  factory ShortListResponse.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      create()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'ShortListResponse',
      package: const $pb.PackageName(_omitMessageNames ? '' : 'quickcart'),
      createEmptyInstance: create)
    ..pc<Short>(1, _omitFieldNames ? '' : 'shorts', $pb.PbFieldType.PM,
        subBuilder: Short.create)
    ..a<$core.int>(2, _omitFieldNames ? '' : 'total', $pb.PbFieldType.O3)
    ..a<$core.int>(3, _omitFieldNames ? '' : 'page', $pb.PbFieldType.O3)
    ..a<$core.int>(4, _omitFieldNames ? '' : 'pages', $pb.PbFieldType.O3)
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  ShortListResponse clone() => ShortListResponse()..mergeFromMessage(this);
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  ShortListResponse copyWith(void Function(ShortListResponse) updates) =>
      super.copyWith((message) => updates(message as ShortListResponse))
          as ShortListResponse;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  static ShortListResponse create() => ShortListResponse._();
  @$core.override
  ShortListResponse createEmptyInstance() => create();
  static $pb.PbList<ShortListResponse> createRepeated() =>
      $pb.PbList<ShortListResponse>();
  @$core.pragma('dart2js:noInline')
  static ShortListResponse getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<ShortListResponse>(create);
  static ShortListResponse? _defaultInstance;

  @$pb.TagNumber(1)
  $pb.PbList<Short> get shorts => $_getList(0);

  @$pb.TagNumber(2)
  $core.int get total => $_getIZ(1);
  @$pb.TagNumber(2)
  set total($core.int value) => $_setSignedInt32(1, value);
  @$pb.TagNumber(2)
  $core.bool hasTotal() => $_has(1);
  @$pb.TagNumber(2)
  void clearTotal() => $_clearField(2);

  @$pb.TagNumber(3)
  $core.int get page => $_getIZ(2);
  @$pb.TagNumber(3)
  set page($core.int value) => $_setSignedInt32(2, value);
  @$pb.TagNumber(3)
  $core.bool hasPage() => $_has(2);
  @$pb.TagNumber(3)
  void clearPage() => $_clearField(3);

  @$pb.TagNumber(4)
  $core.int get pages => $_getIZ(3);
  @$pb.TagNumber(4)
  set pages($core.int value) => $_setSignedInt32(3, value);
  @$pb.TagNumber(4)
  $core.bool hasPages() => $_has(3);
  @$pb.TagNumber(4)
  void clearPages() => $_clearField(4);
}

class LikeResponse extends $pb.GeneratedMessage {
  factory LikeResponse({
    $core.bool? liked,
    $core.int? likeCount,
  }) {
    final result = create();
    if (liked != null) result.liked = liked;
    if (likeCount != null) result.likeCount = likeCount;
    return result;
  }

  LikeResponse._();

  factory LikeResponse.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      create()..mergeFromBuffer(data, registry);
  factory LikeResponse.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      create()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'LikeResponse',
      package: const $pb.PackageName(_omitMessageNames ? '' : 'quickcart'),
      createEmptyInstance: create)
    ..aOB(1, _omitFieldNames ? '' : 'liked')
    ..a<$core.int>(2, _omitFieldNames ? '' : 'likeCount', $pb.PbFieldType.O3)
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  LikeResponse clone() => LikeResponse()..mergeFromMessage(this);
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  LikeResponse copyWith(void Function(LikeResponse) updates) =>
      super.copyWith((message) => updates(message as LikeResponse))
          as LikeResponse;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  static LikeResponse create() => LikeResponse._();
  @$core.override
  LikeResponse createEmptyInstance() => create();
  static $pb.PbList<LikeResponse> createRepeated() =>
      $pb.PbList<LikeResponse>();
  @$core.pragma('dart2js:noInline')
  static LikeResponse getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<LikeResponse>(create);
  static LikeResponse? _defaultInstance;

  @$pb.TagNumber(1)
  $core.bool get liked => $_getBF(0);
  @$pb.TagNumber(1)
  set liked($core.bool value) => $_setBool(0, value);
  @$pb.TagNumber(1)
  $core.bool hasLiked() => $_has(0);
  @$pb.TagNumber(1)
  void clearLiked() => $_clearField(1);

  @$pb.TagNumber(2)
  $core.int get likeCount => $_getIZ(1);
  @$pb.TagNumber(2)
  set likeCount($core.int value) => $_setSignedInt32(1, value);
  @$pb.TagNumber(2)
  $core.bool hasLikeCount() => $_has(1);
  @$pb.TagNumber(2)
  void clearLikeCount() => $_clearField(2);
}

const $core.bool _omitFieldNames =
    $core.bool.fromEnvironment('protobuf.omit_field_names');
const $core.bool _omitMessageNames =
    $core.bool.fromEnvironment('protobuf.omit_message_names');
