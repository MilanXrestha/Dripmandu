// This is a generated file - do not edit.
//
// Generated from banner.proto.

// @dart = 3.3

// ignore_for_file: annotate_overrides, camel_case_types, comment_references
// ignore_for_file: constant_identifier_names
// ignore_for_file: curly_braces_in_flow_control_structures
// ignore_for_file: deprecated_member_use_from_same_package, library_prefixes
// ignore_for_file: non_constant_identifier_names

import 'dart:core' as $core;

import 'package:protobuf/protobuf.dart' as $pb;

export 'package:protobuf/protobuf.dart' show GeneratedMessageGenericExtensions;

class Banner extends $pb.GeneratedMessage {
  factory Banner({
    $core.String? id,
    $core.String? titleEn,
    $core.String? titleNp,
    $core.String? subtitleEn,
    $core.String? subtitleNp,
    $core.String? imageUrl,
    $core.String? actionLink,
    $core.int? displayOrder,
    $core.bool? isActive,
    $core.String? createdAt,
    $core.String? updatedAt,
  }) {
    final result = create();
    if (id != null) result.id = id;
    if (titleEn != null) result.titleEn = titleEn;
    if (titleNp != null) result.titleNp = titleNp;
    if (subtitleEn != null) result.subtitleEn = subtitleEn;
    if (subtitleNp != null) result.subtitleNp = subtitleNp;
    if (imageUrl != null) result.imageUrl = imageUrl;
    if (actionLink != null) result.actionLink = actionLink;
    if (displayOrder != null) result.displayOrder = displayOrder;
    if (isActive != null) result.isActive = isActive;
    if (createdAt != null) result.createdAt = createdAt;
    if (updatedAt != null) result.updatedAt = updatedAt;
    return result;
  }

  Banner._();

  factory Banner.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      create()..mergeFromBuffer(data, registry);
  factory Banner.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      create()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'Banner',
      package: const $pb.PackageName(_omitMessageNames ? '' : 'quickcart'),
      createEmptyInstance: create)
    ..aOS(1, _omitFieldNames ? '' : 'id')
    ..aOS(2, _omitFieldNames ? '' : 'titleEn')
    ..aOS(3, _omitFieldNames ? '' : 'titleNp')
    ..aOS(4, _omitFieldNames ? '' : 'subtitleEn')
    ..aOS(5, _omitFieldNames ? '' : 'subtitleNp')
    ..aOS(6, _omitFieldNames ? '' : 'imageUrl')
    ..aOS(7, _omitFieldNames ? '' : 'actionLink')
    ..a<$core.int>(8, _omitFieldNames ? '' : 'displayOrder', $pb.PbFieldType.O3)
    ..aOB(9, _omitFieldNames ? '' : 'isActive')
    ..aOS(10, _omitFieldNames ? '' : 'createdAt')
    ..aOS(11, _omitFieldNames ? '' : 'updatedAt')
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  Banner clone() => Banner()..mergeFromMessage(this);
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  Banner copyWith(void Function(Banner) updates) =>
      super.copyWith((message) => updates(message as Banner)) as Banner;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  static Banner create() => Banner._();
  @$core.override
  Banner createEmptyInstance() => create();
  static $pb.PbList<Banner> createRepeated() => $pb.PbList<Banner>();
  @$core.pragma('dart2js:noInline')
  static Banner getDefault() =>
      _defaultInstance ??= $pb.GeneratedMessage.$_defaultFor<Banner>(create);
  static Banner? _defaultInstance;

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
  $core.String get subtitleEn => $_getSZ(3);
  @$pb.TagNumber(4)
  set subtitleEn($core.String value) => $_setString(3, value);
  @$pb.TagNumber(4)
  $core.bool hasSubtitleEn() => $_has(3);
  @$pb.TagNumber(4)
  void clearSubtitleEn() => $_clearField(4);

  @$pb.TagNumber(5)
  $core.String get subtitleNp => $_getSZ(4);
  @$pb.TagNumber(5)
  set subtitleNp($core.String value) => $_setString(4, value);
  @$pb.TagNumber(5)
  $core.bool hasSubtitleNp() => $_has(4);
  @$pb.TagNumber(5)
  void clearSubtitleNp() => $_clearField(5);

  @$pb.TagNumber(6)
  $core.String get imageUrl => $_getSZ(5);
  @$pb.TagNumber(6)
  set imageUrl($core.String value) => $_setString(5, value);
  @$pb.TagNumber(6)
  $core.bool hasImageUrl() => $_has(5);
  @$pb.TagNumber(6)
  void clearImageUrl() => $_clearField(6);

  @$pb.TagNumber(7)
  $core.String get actionLink => $_getSZ(6);
  @$pb.TagNumber(7)
  set actionLink($core.String value) => $_setString(6, value);
  @$pb.TagNumber(7)
  $core.bool hasActionLink() => $_has(6);
  @$pb.TagNumber(7)
  void clearActionLink() => $_clearField(7);

  @$pb.TagNumber(8)
  $core.int get displayOrder => $_getIZ(7);
  @$pb.TagNumber(8)
  set displayOrder($core.int value) => $_setSignedInt32(7, value);
  @$pb.TagNumber(8)
  $core.bool hasDisplayOrder() => $_has(7);
  @$pb.TagNumber(8)
  void clearDisplayOrder() => $_clearField(8);

  @$pb.TagNumber(9)
  $core.bool get isActive => $_getBF(8);
  @$pb.TagNumber(9)
  set isActive($core.bool value) => $_setBool(8, value);
  @$pb.TagNumber(9)
  $core.bool hasIsActive() => $_has(8);
  @$pb.TagNumber(9)
  void clearIsActive() => $_clearField(9);

  @$pb.TagNumber(10)
  $core.String get createdAt => $_getSZ(9);
  @$pb.TagNumber(10)
  set createdAt($core.String value) => $_setString(9, value);
  @$pb.TagNumber(10)
  $core.bool hasCreatedAt() => $_has(9);
  @$pb.TagNumber(10)
  void clearCreatedAt() => $_clearField(10);

  @$pb.TagNumber(11)
  $core.String get updatedAt => $_getSZ(10);
  @$pb.TagNumber(11)
  set updatedAt($core.String value) => $_setString(10, value);
  @$pb.TagNumber(11)
  $core.bool hasUpdatedAt() => $_has(10);
  @$pb.TagNumber(11)
  void clearUpdatedAt() => $_clearField(11);
}

class BannerListResponse extends $pb.GeneratedMessage {
  factory BannerListResponse({
    $core.Iterable<Banner>? banners,
  }) {
    final result = create();
    if (banners != null) result.banners.addAll(banners);
    return result;
  }

  BannerListResponse._();

  factory BannerListResponse.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      create()..mergeFromBuffer(data, registry);
  factory BannerListResponse.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      create()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'BannerListResponse',
      package: const $pb.PackageName(_omitMessageNames ? '' : 'quickcart'),
      createEmptyInstance: create)
    ..pc<Banner>(1, _omitFieldNames ? '' : 'banners', $pb.PbFieldType.PM,
        subBuilder: Banner.create)
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  BannerListResponse clone() => BannerListResponse()..mergeFromMessage(this);
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  BannerListResponse copyWith(void Function(BannerListResponse) updates) =>
      super.copyWith((message) => updates(message as BannerListResponse))
          as BannerListResponse;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  static BannerListResponse create() => BannerListResponse._();
  @$core.override
  BannerListResponse createEmptyInstance() => create();
  static $pb.PbList<BannerListResponse> createRepeated() =>
      $pb.PbList<BannerListResponse>();
  @$core.pragma('dart2js:noInline')
  static BannerListResponse getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<BannerListResponse>(create);
  static BannerListResponse? _defaultInstance;

  @$pb.TagNumber(1)
  $pb.PbList<Banner> get banners => $_getList(0);
}

class BannerResponse extends $pb.GeneratedMessage {
  factory BannerResponse({
    $core.String? id,
    $core.String? title,
    $core.String? subtitle,
    $core.String? imageUrl,
    $core.String? actionLink,
    $core.int? displayOrder,
  }) {
    final result = create();
    if (id != null) result.id = id;
    if (title != null) result.title = title;
    if (subtitle != null) result.subtitle = subtitle;
    if (imageUrl != null) result.imageUrl = imageUrl;
    if (actionLink != null) result.actionLink = actionLink;
    if (displayOrder != null) result.displayOrder = displayOrder;
    return result;
  }

  BannerResponse._();

  factory BannerResponse.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      create()..mergeFromBuffer(data, registry);
  factory BannerResponse.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      create()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'BannerResponse',
      package: const $pb.PackageName(_omitMessageNames ? '' : 'quickcart'),
      createEmptyInstance: create)
    ..aOS(1, _omitFieldNames ? '' : 'id')
    ..aOS(2, _omitFieldNames ? '' : 'title')
    ..aOS(3, _omitFieldNames ? '' : 'subtitle')
    ..aOS(4, _omitFieldNames ? '' : 'imageUrl')
    ..aOS(5, _omitFieldNames ? '' : 'actionLink')
    ..a<$core.int>(6, _omitFieldNames ? '' : 'displayOrder', $pb.PbFieldType.O3)
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  BannerResponse clone() => BannerResponse()..mergeFromMessage(this);
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  BannerResponse copyWith(void Function(BannerResponse) updates) =>
      super.copyWith((message) => updates(message as BannerResponse))
          as BannerResponse;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  static BannerResponse create() => BannerResponse._();
  @$core.override
  BannerResponse createEmptyInstance() => create();
  static $pb.PbList<BannerResponse> createRepeated() =>
      $pb.PbList<BannerResponse>();
  @$core.pragma('dart2js:noInline')
  static BannerResponse getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<BannerResponse>(create);
  static BannerResponse? _defaultInstance;

  @$pb.TagNumber(1)
  $core.String get id => $_getSZ(0);
  @$pb.TagNumber(1)
  set id($core.String value) => $_setString(0, value);
  @$pb.TagNumber(1)
  $core.bool hasId() => $_has(0);
  @$pb.TagNumber(1)
  void clearId() => $_clearField(1);

  @$pb.TagNumber(2)
  $core.String get title => $_getSZ(1);
  @$pb.TagNumber(2)
  set title($core.String value) => $_setString(1, value);
  @$pb.TagNumber(2)
  $core.bool hasTitle() => $_has(1);
  @$pb.TagNumber(2)
  void clearTitle() => $_clearField(2);

  @$pb.TagNumber(3)
  $core.String get subtitle => $_getSZ(2);
  @$pb.TagNumber(3)
  set subtitle($core.String value) => $_setString(2, value);
  @$pb.TagNumber(3)
  $core.bool hasSubtitle() => $_has(2);
  @$pb.TagNumber(3)
  void clearSubtitle() => $_clearField(3);

  @$pb.TagNumber(4)
  $core.String get imageUrl => $_getSZ(3);
  @$pb.TagNumber(4)
  set imageUrl($core.String value) => $_setString(3, value);
  @$pb.TagNumber(4)
  $core.bool hasImageUrl() => $_has(3);
  @$pb.TagNumber(4)
  void clearImageUrl() => $_clearField(4);

  @$pb.TagNumber(5)
  $core.String get actionLink => $_getSZ(4);
  @$pb.TagNumber(5)
  set actionLink($core.String value) => $_setString(4, value);
  @$pb.TagNumber(5)
  $core.bool hasActionLink() => $_has(4);
  @$pb.TagNumber(5)
  void clearActionLink() => $_clearField(5);

  @$pb.TagNumber(6)
  $core.int get displayOrder => $_getIZ(5);
  @$pb.TagNumber(6)
  set displayOrder($core.int value) => $_setSignedInt32(5, value);
  @$pb.TagNumber(6)
  $core.bool hasDisplayOrder() => $_has(5);
  @$pb.TagNumber(6)
  void clearDisplayOrder() => $_clearField(6);
}

const $core.bool _omitFieldNames =
    $core.bool.fromEnvironment('protobuf.omit_field_names');
const $core.bool _omitMessageNames =
    $core.bool.fromEnvironment('protobuf.omit_message_names');
