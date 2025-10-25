// This is a generated file - do not edit.
//
// Generated from category.proto.

// @dart = 3.3

// ignore_for_file: annotate_overrides, camel_case_types, comment_references
// ignore_for_file: constant_identifier_names
// ignore_for_file: curly_braces_in_flow_control_structures
// ignore_for_file: deprecated_member_use_from_same_package, library_prefixes
// ignore_for_file: non_constant_identifier_names

import 'dart:core' as $core;

import 'package:protobuf/protobuf.dart' as $pb;

export 'package:protobuf/protobuf.dart' show GeneratedMessageGenericExtensions;

class Category extends $pb.GeneratedMessage {
  factory Category({
    $core.String? id,
    $core.String? nameEn,
    $core.String? nameNp,
    $core.String? descriptionEn,
    $core.String? descriptionNp,
    $core.String? imageUrl,
    $core.int? productCount,
    $core.String? createdAt,
    $core.String? updatedAt,
  }) {
    final result = create();
    if (id != null) result.id = id;
    if (nameEn != null) result.nameEn = nameEn;
    if (nameNp != null) result.nameNp = nameNp;
    if (descriptionEn != null) result.descriptionEn = descriptionEn;
    if (descriptionNp != null) result.descriptionNp = descriptionNp;
    if (imageUrl != null) result.imageUrl = imageUrl;
    if (productCount != null) result.productCount = productCount;
    if (createdAt != null) result.createdAt = createdAt;
    if (updatedAt != null) result.updatedAt = updatedAt;
    return result;
  }

  Category._();

  factory Category.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      create()..mergeFromBuffer(data, registry);
  factory Category.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      create()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'Category',
      package: const $pb.PackageName(_omitMessageNames ? '' : 'quickcart'),
      createEmptyInstance: create)
    ..aOS(1, _omitFieldNames ? '' : 'id')
    ..aOS(2, _omitFieldNames ? '' : 'nameEn')
    ..aOS(3, _omitFieldNames ? '' : 'nameNp')
    ..aOS(4, _omitFieldNames ? '' : 'descriptionEn')
    ..aOS(5, _omitFieldNames ? '' : 'descriptionNp')
    ..aOS(6, _omitFieldNames ? '' : 'imageUrl')
    ..a<$core.int>(7, _omitFieldNames ? '' : 'productCount', $pb.PbFieldType.O3)
    ..aOS(8, _omitFieldNames ? '' : 'createdAt')
    ..aOS(9, _omitFieldNames ? '' : 'updatedAt')
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  Category clone() => Category()..mergeFromMessage(this);
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  Category copyWith(void Function(Category) updates) =>
      super.copyWith((message) => updates(message as Category)) as Category;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  static Category create() => Category._();
  @$core.override
  Category createEmptyInstance() => create();
  static $pb.PbList<Category> createRepeated() => $pb.PbList<Category>();
  @$core.pragma('dart2js:noInline')
  static Category getDefault() =>
      _defaultInstance ??= $pb.GeneratedMessage.$_defaultFor<Category>(create);
  static Category? _defaultInstance;

  @$pb.TagNumber(1)
  $core.String get id => $_getSZ(0);
  @$pb.TagNumber(1)
  set id($core.String value) => $_setString(0, value);
  @$pb.TagNumber(1)
  $core.bool hasId() => $_has(0);
  @$pb.TagNumber(1)
  void clearId() => $_clearField(1);

  @$pb.TagNumber(2)
  $core.String get nameEn => $_getSZ(1);
  @$pb.TagNumber(2)
  set nameEn($core.String value) => $_setString(1, value);
  @$pb.TagNumber(2)
  $core.bool hasNameEn() => $_has(1);
  @$pb.TagNumber(2)
  void clearNameEn() => $_clearField(2);

  @$pb.TagNumber(3)
  $core.String get nameNp => $_getSZ(2);
  @$pb.TagNumber(3)
  set nameNp($core.String value) => $_setString(2, value);
  @$pb.TagNumber(3)
  $core.bool hasNameNp() => $_has(2);
  @$pb.TagNumber(3)
  void clearNameNp() => $_clearField(3);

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
  $core.String get imageUrl => $_getSZ(5);
  @$pb.TagNumber(6)
  set imageUrl($core.String value) => $_setString(5, value);
  @$pb.TagNumber(6)
  $core.bool hasImageUrl() => $_has(5);
  @$pb.TagNumber(6)
  void clearImageUrl() => $_clearField(6);

  @$pb.TagNumber(7)
  $core.int get productCount => $_getIZ(6);
  @$pb.TagNumber(7)
  set productCount($core.int value) => $_setSignedInt32(6, value);
  @$pb.TagNumber(7)
  $core.bool hasProductCount() => $_has(6);
  @$pb.TagNumber(7)
  void clearProductCount() => $_clearField(7);

  @$pb.TagNumber(8)
  $core.String get createdAt => $_getSZ(7);
  @$pb.TagNumber(8)
  set createdAt($core.String value) => $_setString(7, value);
  @$pb.TagNumber(8)
  $core.bool hasCreatedAt() => $_has(7);
  @$pb.TagNumber(8)
  void clearCreatedAt() => $_clearField(8);

  @$pb.TagNumber(9)
  $core.String get updatedAt => $_getSZ(8);
  @$pb.TagNumber(9)
  set updatedAt($core.String value) => $_setString(8, value);
  @$pb.TagNumber(9)
  $core.bool hasUpdatedAt() => $_has(8);
  @$pb.TagNumber(9)
  void clearUpdatedAt() => $_clearField(9);
}

class CategoryListResponse extends $pb.GeneratedMessage {
  factory CategoryListResponse({
    $core.Iterable<Category>? categories,
  }) {
    final result = create();
    if (categories != null) result.categories.addAll(categories);
    return result;
  }

  CategoryListResponse._();

  factory CategoryListResponse.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      create()..mergeFromBuffer(data, registry);
  factory CategoryListResponse.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      create()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'CategoryListResponse',
      package: const $pb.PackageName(_omitMessageNames ? '' : 'quickcart'),
      createEmptyInstance: create)
    ..pc<Category>(1, _omitFieldNames ? '' : 'categories', $pb.PbFieldType.PM,
        subBuilder: Category.create)
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  CategoryListResponse clone() =>
      CategoryListResponse()..mergeFromMessage(this);
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  CategoryListResponse copyWith(void Function(CategoryListResponse) updates) =>
      super.copyWith((message) => updates(message as CategoryListResponse))
          as CategoryListResponse;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  static CategoryListResponse create() => CategoryListResponse._();
  @$core.override
  CategoryListResponse createEmptyInstance() => create();
  static $pb.PbList<CategoryListResponse> createRepeated() =>
      $pb.PbList<CategoryListResponse>();
  @$core.pragma('dart2js:noInline')
  static CategoryListResponse getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<CategoryListResponse>(create);
  static CategoryListResponse? _defaultInstance;

  @$pb.TagNumber(1)
  $pb.PbList<Category> get categories => $_getList(0);
}

const $core.bool _omitFieldNames =
    $core.bool.fromEnvironment('protobuf.omit_field_names');
const $core.bool _omitMessageNames =
    $core.bool.fromEnvironment('protobuf.omit_message_names');
