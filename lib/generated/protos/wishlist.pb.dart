// This is a generated file - do not edit.
//
// Generated from wishlist.proto.

// @dart = 3.3

// ignore_for_file: annotate_overrides, camel_case_types, comment_references
// ignore_for_file: constant_identifier_names
// ignore_for_file: curly_braces_in_flow_control_structures
// ignore_for_file: deprecated_member_use_from_same_package, library_prefixes
// ignore_for_file: non_constant_identifier_names

import 'dart:core' as $core;

import 'package:protobuf/protobuf.dart' as $pb;

export 'package:protobuf/protobuf.dart' show GeneratedMessageGenericExtensions;

class WishlistItem extends $pb.GeneratedMessage {
  factory WishlistItem({
    $core.String? id,
    $core.String? productId,
    $core.String? name,
    $core.double? price,
    $core.double? discountPrice,
    $core.String? imageUrl,
  }) {
    final result = create();
    if (id != null) result.id = id;
    if (productId != null) result.productId = productId;
    if (name != null) result.name = name;
    if (price != null) result.price = price;
    if (discountPrice != null) result.discountPrice = discountPrice;
    if (imageUrl != null) result.imageUrl = imageUrl;
    return result;
  }

  WishlistItem._();

  factory WishlistItem.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      create()..mergeFromBuffer(data, registry);
  factory WishlistItem.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      create()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'WishlistItem',
      package: const $pb.PackageName(_omitMessageNames ? '' : 'quickcart'),
      createEmptyInstance: create)
    ..aOS(1, _omitFieldNames ? '' : 'id')
    ..aOS(2, _omitFieldNames ? '' : 'productId')
    ..aOS(3, _omitFieldNames ? '' : 'name')
    ..a<$core.double>(4, _omitFieldNames ? '' : 'price', $pb.PbFieldType.OD)
    ..a<$core.double>(
        5, _omitFieldNames ? '' : 'discountPrice', $pb.PbFieldType.OD)
    ..aOS(6, _omitFieldNames ? '' : 'imageUrl')
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  WishlistItem clone() => WishlistItem()..mergeFromMessage(this);
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  WishlistItem copyWith(void Function(WishlistItem) updates) =>
      super.copyWith((message) => updates(message as WishlistItem))
          as WishlistItem;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  static WishlistItem create() => WishlistItem._();
  @$core.override
  WishlistItem createEmptyInstance() => create();
  static $pb.PbList<WishlistItem> createRepeated() =>
      $pb.PbList<WishlistItem>();
  @$core.pragma('dart2js:noInline')
  static WishlistItem getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<WishlistItem>(create);
  static WishlistItem? _defaultInstance;

  @$pb.TagNumber(1)
  $core.String get id => $_getSZ(0);
  @$pb.TagNumber(1)
  set id($core.String value) => $_setString(0, value);
  @$pb.TagNumber(1)
  $core.bool hasId() => $_has(0);
  @$pb.TagNumber(1)
  void clearId() => $_clearField(1);

  @$pb.TagNumber(2)
  $core.String get productId => $_getSZ(1);
  @$pb.TagNumber(2)
  set productId($core.String value) => $_setString(1, value);
  @$pb.TagNumber(2)
  $core.bool hasProductId() => $_has(1);
  @$pb.TagNumber(2)
  void clearProductId() => $_clearField(2);

  @$pb.TagNumber(3)
  $core.String get name => $_getSZ(2);
  @$pb.TagNumber(3)
  set name($core.String value) => $_setString(2, value);
  @$pb.TagNumber(3)
  $core.bool hasName() => $_has(2);
  @$pb.TagNumber(3)
  void clearName() => $_clearField(3);

  @$pb.TagNumber(4)
  $core.double get price => $_getN(3);
  @$pb.TagNumber(4)
  set price($core.double value) => $_setDouble(3, value);
  @$pb.TagNumber(4)
  $core.bool hasPrice() => $_has(3);
  @$pb.TagNumber(4)
  void clearPrice() => $_clearField(4);

  @$pb.TagNumber(5)
  $core.double get discountPrice => $_getN(4);
  @$pb.TagNumber(5)
  set discountPrice($core.double value) => $_setDouble(4, value);
  @$pb.TagNumber(5)
  $core.bool hasDiscountPrice() => $_has(4);
  @$pb.TagNumber(5)
  void clearDiscountPrice() => $_clearField(5);

  @$pb.TagNumber(6)
  $core.String get imageUrl => $_getSZ(5);
  @$pb.TagNumber(6)
  set imageUrl($core.String value) => $_setString(5, value);
  @$pb.TagNumber(6)
  $core.bool hasImageUrl() => $_has(5);
  @$pb.TagNumber(6)
  void clearImageUrl() => $_clearField(6);
}

class Wishlist extends $pb.GeneratedMessage {
  factory Wishlist({
    $core.String? id,
    $core.String? userId,
    $core.Iterable<WishlistItem>? items,
    $core.int? itemCount,
  }) {
    final result = create();
    if (id != null) result.id = id;
    if (userId != null) result.userId = userId;
    if (items != null) result.items.addAll(items);
    if (itemCount != null) result.itemCount = itemCount;
    return result;
  }

  Wishlist._();

  factory Wishlist.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      create()..mergeFromBuffer(data, registry);
  factory Wishlist.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      create()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'Wishlist',
      package: const $pb.PackageName(_omitMessageNames ? '' : 'quickcart'),
      createEmptyInstance: create)
    ..aOS(1, _omitFieldNames ? '' : 'id')
    ..aOS(2, _omitFieldNames ? '' : 'userId')
    ..pc<WishlistItem>(3, _omitFieldNames ? '' : 'items', $pb.PbFieldType.PM,
        subBuilder: WishlistItem.create)
    ..a<$core.int>(4, _omitFieldNames ? '' : 'itemCount', $pb.PbFieldType.O3)
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  Wishlist clone() => Wishlist()..mergeFromMessage(this);
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  Wishlist copyWith(void Function(Wishlist) updates) =>
      super.copyWith((message) => updates(message as Wishlist)) as Wishlist;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  static Wishlist create() => Wishlist._();
  @$core.override
  Wishlist createEmptyInstance() => create();
  static $pb.PbList<Wishlist> createRepeated() => $pb.PbList<Wishlist>();
  @$core.pragma('dart2js:noInline')
  static Wishlist getDefault() =>
      _defaultInstance ??= $pb.GeneratedMessage.$_defaultFor<Wishlist>(create);
  static Wishlist? _defaultInstance;

  @$pb.TagNumber(1)
  $core.String get id => $_getSZ(0);
  @$pb.TagNumber(1)
  set id($core.String value) => $_setString(0, value);
  @$pb.TagNumber(1)
  $core.bool hasId() => $_has(0);
  @$pb.TagNumber(1)
  void clearId() => $_clearField(1);

  @$pb.TagNumber(2)
  $core.String get userId => $_getSZ(1);
  @$pb.TagNumber(2)
  set userId($core.String value) => $_setString(1, value);
  @$pb.TagNumber(2)
  $core.bool hasUserId() => $_has(1);
  @$pb.TagNumber(2)
  void clearUserId() => $_clearField(2);

  @$pb.TagNumber(3)
  $pb.PbList<WishlistItem> get items => $_getList(2);

  @$pb.TagNumber(4)
  $core.int get itemCount => $_getIZ(3);
  @$pb.TagNumber(4)
  set itemCount($core.int value) => $_setSignedInt32(3, value);
  @$pb.TagNumber(4)
  $core.bool hasItemCount() => $_has(3);
  @$pb.TagNumber(4)
  void clearItemCount() => $_clearField(4);
}

class AddToWishlistRequest extends $pb.GeneratedMessage {
  factory AddToWishlistRequest({
    $core.String? productId,
  }) {
    final result = create();
    if (productId != null) result.productId = productId;
    return result;
  }

  AddToWishlistRequest._();

  factory AddToWishlistRequest.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      create()..mergeFromBuffer(data, registry);
  factory AddToWishlistRequest.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      create()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'AddToWishlistRequest',
      package: const $pb.PackageName(_omitMessageNames ? '' : 'quickcart'),
      createEmptyInstance: create)
    ..aOS(1, _omitFieldNames ? '' : 'productId')
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  AddToWishlistRequest clone() =>
      AddToWishlistRequest()..mergeFromMessage(this);
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  AddToWishlistRequest copyWith(void Function(AddToWishlistRequest) updates) =>
      super.copyWith((message) => updates(message as AddToWishlistRequest))
          as AddToWishlistRequest;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  static AddToWishlistRequest create() => AddToWishlistRequest._();
  @$core.override
  AddToWishlistRequest createEmptyInstance() => create();
  static $pb.PbList<AddToWishlistRequest> createRepeated() =>
      $pb.PbList<AddToWishlistRequest>();
  @$core.pragma('dart2js:noInline')
  static AddToWishlistRequest getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<AddToWishlistRequest>(create);
  static AddToWishlistRequest? _defaultInstance;

  @$pb.TagNumber(1)
  $core.String get productId => $_getSZ(0);
  @$pb.TagNumber(1)
  set productId($core.String value) => $_setString(0, value);
  @$pb.TagNumber(1)
  $core.bool hasProductId() => $_has(0);
  @$pb.TagNumber(1)
  void clearProductId() => $_clearField(1);
}

const $core.bool _omitFieldNames =
    $core.bool.fromEnvironment('protobuf.omit_field_names');
const $core.bool _omitMessageNames =
    $core.bool.fromEnvironment('protobuf.omit_message_names');
