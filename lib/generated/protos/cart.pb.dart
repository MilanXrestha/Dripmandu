// This is a generated file - do not edit.
//
// Generated from cart.proto.

// @dart = 3.3

// ignore_for_file: annotate_overrides, camel_case_types, comment_references
// ignore_for_file: constant_identifier_names
// ignore_for_file: curly_braces_in_flow_control_structures
// ignore_for_file: deprecated_member_use_from_same_package, library_prefixes
// ignore_for_file: non_constant_identifier_names

import 'dart:core' as $core;

import 'package:protobuf/protobuf.dart' as $pb;

export 'package:protobuf/protobuf.dart' show GeneratedMessageGenericExtensions;

class CartItem extends $pb.GeneratedMessage {
  factory CartItem({
    $core.String? id,
    $core.String? productId,
    $core.String? variantId,
    $core.int? quantity,
    $core.String? name,
    $core.double? price,
    $core.double? discountPrice,
    $core.String? imageUrl,
    $core.String? size,
    $core.String? color,
    $core.double? priceAdjustment,
    $core.double? unitPrice,
    $core.double? totalPrice,
  }) {
    final result = create();
    if (id != null) result.id = id;
    if (productId != null) result.productId = productId;
    if (variantId != null) result.variantId = variantId;
    if (quantity != null) result.quantity = quantity;
    if (name != null) result.name = name;
    if (price != null) result.price = price;
    if (discountPrice != null) result.discountPrice = discountPrice;
    if (imageUrl != null) result.imageUrl = imageUrl;
    if (size != null) result.size = size;
    if (color != null) result.color = color;
    if (priceAdjustment != null) result.priceAdjustment = priceAdjustment;
    if (unitPrice != null) result.unitPrice = unitPrice;
    if (totalPrice != null) result.totalPrice = totalPrice;
    return result;
  }

  CartItem._();

  factory CartItem.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      create()..mergeFromBuffer(data, registry);
  factory CartItem.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      create()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'CartItem',
      package: const $pb.PackageName(_omitMessageNames ? '' : 'quickcart'),
      createEmptyInstance: create)
    ..aOS(1, _omitFieldNames ? '' : 'id')
    ..aOS(2, _omitFieldNames ? '' : 'productId')
    ..aOS(3, _omitFieldNames ? '' : 'variantId')
    ..a<$core.int>(4, _omitFieldNames ? '' : 'quantity', $pb.PbFieldType.O3)
    ..aOS(5, _omitFieldNames ? '' : 'name')
    ..a<$core.double>(6, _omitFieldNames ? '' : 'price', $pb.PbFieldType.OD)
    ..a<$core.double>(
        7, _omitFieldNames ? '' : 'discountPrice', $pb.PbFieldType.OD)
    ..aOS(8, _omitFieldNames ? '' : 'imageUrl')
    ..aOS(9, _omitFieldNames ? '' : 'size')
    ..aOS(10, _omitFieldNames ? '' : 'color')
    ..a<$core.double>(
        11, _omitFieldNames ? '' : 'priceAdjustment', $pb.PbFieldType.OD)
    ..a<$core.double>(
        12, _omitFieldNames ? '' : 'unitPrice', $pb.PbFieldType.OD)
    ..a<$core.double>(
        13, _omitFieldNames ? '' : 'totalPrice', $pb.PbFieldType.OD)
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  CartItem clone() => CartItem()..mergeFromMessage(this);
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  CartItem copyWith(void Function(CartItem) updates) =>
      super.copyWith((message) => updates(message as CartItem)) as CartItem;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  static CartItem create() => CartItem._();
  @$core.override
  CartItem createEmptyInstance() => create();
  static $pb.PbList<CartItem> createRepeated() => $pb.PbList<CartItem>();
  @$core.pragma('dart2js:noInline')
  static CartItem getDefault() =>
      _defaultInstance ??= $pb.GeneratedMessage.$_defaultFor<CartItem>(create);
  static CartItem? _defaultInstance;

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
  $core.String get variantId => $_getSZ(2);
  @$pb.TagNumber(3)
  set variantId($core.String value) => $_setString(2, value);
  @$pb.TagNumber(3)
  $core.bool hasVariantId() => $_has(2);
  @$pb.TagNumber(3)
  void clearVariantId() => $_clearField(3);

  @$pb.TagNumber(4)
  $core.int get quantity => $_getIZ(3);
  @$pb.TagNumber(4)
  set quantity($core.int value) => $_setSignedInt32(3, value);
  @$pb.TagNumber(4)
  $core.bool hasQuantity() => $_has(3);
  @$pb.TagNumber(4)
  void clearQuantity() => $_clearField(4);

  @$pb.TagNumber(5)
  $core.String get name => $_getSZ(4);
  @$pb.TagNumber(5)
  set name($core.String value) => $_setString(4, value);
  @$pb.TagNumber(5)
  $core.bool hasName() => $_has(4);
  @$pb.TagNumber(5)
  void clearName() => $_clearField(5);

  @$pb.TagNumber(6)
  $core.double get price => $_getN(5);
  @$pb.TagNumber(6)
  set price($core.double value) => $_setDouble(5, value);
  @$pb.TagNumber(6)
  $core.bool hasPrice() => $_has(5);
  @$pb.TagNumber(6)
  void clearPrice() => $_clearField(6);

  @$pb.TagNumber(7)
  $core.double get discountPrice => $_getN(6);
  @$pb.TagNumber(7)
  set discountPrice($core.double value) => $_setDouble(6, value);
  @$pb.TagNumber(7)
  $core.bool hasDiscountPrice() => $_has(6);
  @$pb.TagNumber(7)
  void clearDiscountPrice() => $_clearField(7);

  @$pb.TagNumber(8)
  $core.String get imageUrl => $_getSZ(7);
  @$pb.TagNumber(8)
  set imageUrl($core.String value) => $_setString(7, value);
  @$pb.TagNumber(8)
  $core.bool hasImageUrl() => $_has(7);
  @$pb.TagNumber(8)
  void clearImageUrl() => $_clearField(8);

  @$pb.TagNumber(9)
  $core.String get size => $_getSZ(8);
  @$pb.TagNumber(9)
  set size($core.String value) => $_setString(8, value);
  @$pb.TagNumber(9)
  $core.bool hasSize() => $_has(8);
  @$pb.TagNumber(9)
  void clearSize() => $_clearField(9);

  @$pb.TagNumber(10)
  $core.String get color => $_getSZ(9);
  @$pb.TagNumber(10)
  set color($core.String value) => $_setString(9, value);
  @$pb.TagNumber(10)
  $core.bool hasColor() => $_has(9);
  @$pb.TagNumber(10)
  void clearColor() => $_clearField(10);

  @$pb.TagNumber(11)
  $core.double get priceAdjustment => $_getN(10);
  @$pb.TagNumber(11)
  set priceAdjustment($core.double value) => $_setDouble(10, value);
  @$pb.TagNumber(11)
  $core.bool hasPriceAdjustment() => $_has(10);
  @$pb.TagNumber(11)
  void clearPriceAdjustment() => $_clearField(11);

  @$pb.TagNumber(12)
  $core.double get unitPrice => $_getN(11);
  @$pb.TagNumber(12)
  set unitPrice($core.double value) => $_setDouble(11, value);
  @$pb.TagNumber(12)
  $core.bool hasUnitPrice() => $_has(11);
  @$pb.TagNumber(12)
  void clearUnitPrice() => $_clearField(12);

  @$pb.TagNumber(13)
  $core.double get totalPrice => $_getN(12);
  @$pb.TagNumber(13)
  set totalPrice($core.double value) => $_setDouble(12, value);
  @$pb.TagNumber(13)
  $core.bool hasTotalPrice() => $_has(12);
  @$pb.TagNumber(13)
  void clearTotalPrice() => $_clearField(13);
}

class Cart extends $pb.GeneratedMessage {
  factory Cart({
    $core.String? id,
    $core.String? userId,
    $core.Iterable<CartItem>? items,
    $core.double? total,
    $core.int? itemCount,
  }) {
    final result = create();
    if (id != null) result.id = id;
    if (userId != null) result.userId = userId;
    if (items != null) result.items.addAll(items);
    if (total != null) result.total = total;
    if (itemCount != null) result.itemCount = itemCount;
    return result;
  }

  Cart._();

  factory Cart.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      create()..mergeFromBuffer(data, registry);
  factory Cart.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      create()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'Cart',
      package: const $pb.PackageName(_omitMessageNames ? '' : 'quickcart'),
      createEmptyInstance: create)
    ..aOS(1, _omitFieldNames ? '' : 'id')
    ..aOS(2, _omitFieldNames ? '' : 'userId')
    ..pc<CartItem>(3, _omitFieldNames ? '' : 'items', $pb.PbFieldType.PM,
        subBuilder: CartItem.create)
    ..a<$core.double>(4, _omitFieldNames ? '' : 'total', $pb.PbFieldType.OD)
    ..a<$core.int>(5, _omitFieldNames ? '' : 'itemCount', $pb.PbFieldType.O3)
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  Cart clone() => Cart()..mergeFromMessage(this);
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  Cart copyWith(void Function(Cart) updates) =>
      super.copyWith((message) => updates(message as Cart)) as Cart;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  static Cart create() => Cart._();
  @$core.override
  Cart createEmptyInstance() => create();
  static $pb.PbList<Cart> createRepeated() => $pb.PbList<Cart>();
  @$core.pragma('dart2js:noInline')
  static Cart getDefault() =>
      _defaultInstance ??= $pb.GeneratedMessage.$_defaultFor<Cart>(create);
  static Cart? _defaultInstance;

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
  $pb.PbList<CartItem> get items => $_getList(2);

  @$pb.TagNumber(4)
  $core.double get total => $_getN(3);
  @$pb.TagNumber(4)
  set total($core.double value) => $_setDouble(3, value);
  @$pb.TagNumber(4)
  $core.bool hasTotal() => $_has(3);
  @$pb.TagNumber(4)
  void clearTotal() => $_clearField(4);

  @$pb.TagNumber(5)
  $core.int get itemCount => $_getIZ(4);
  @$pb.TagNumber(5)
  set itemCount($core.int value) => $_setSignedInt32(4, value);
  @$pb.TagNumber(5)
  $core.bool hasItemCount() => $_has(4);
  @$pb.TagNumber(5)
  void clearItemCount() => $_clearField(5);
}

class AddToCartRequest extends $pb.GeneratedMessage {
  factory AddToCartRequest({
    $core.String? productId,
    $core.String? variantId,
    $core.int? quantity,
  }) {
    final result = create();
    if (productId != null) result.productId = productId;
    if (variantId != null) result.variantId = variantId;
    if (quantity != null) result.quantity = quantity;
    return result;
  }

  AddToCartRequest._();

  factory AddToCartRequest.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      create()..mergeFromBuffer(data, registry);
  factory AddToCartRequest.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      create()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'AddToCartRequest',
      package: const $pb.PackageName(_omitMessageNames ? '' : 'quickcart'),
      createEmptyInstance: create)
    ..aOS(1, _omitFieldNames ? '' : 'productId')
    ..aOS(2, _omitFieldNames ? '' : 'variantId')
    ..a<$core.int>(3, _omitFieldNames ? '' : 'quantity', $pb.PbFieldType.O3)
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  AddToCartRequest clone() => AddToCartRequest()..mergeFromMessage(this);
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  AddToCartRequest copyWith(void Function(AddToCartRequest) updates) =>
      super.copyWith((message) => updates(message as AddToCartRequest))
          as AddToCartRequest;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  static AddToCartRequest create() => AddToCartRequest._();
  @$core.override
  AddToCartRequest createEmptyInstance() => create();
  static $pb.PbList<AddToCartRequest> createRepeated() =>
      $pb.PbList<AddToCartRequest>();
  @$core.pragma('dart2js:noInline')
  static AddToCartRequest getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<AddToCartRequest>(create);
  static AddToCartRequest? _defaultInstance;

  @$pb.TagNumber(1)
  $core.String get productId => $_getSZ(0);
  @$pb.TagNumber(1)
  set productId($core.String value) => $_setString(0, value);
  @$pb.TagNumber(1)
  $core.bool hasProductId() => $_has(0);
  @$pb.TagNumber(1)
  void clearProductId() => $_clearField(1);

  @$pb.TagNumber(2)
  $core.String get variantId => $_getSZ(1);
  @$pb.TagNumber(2)
  set variantId($core.String value) => $_setString(1, value);
  @$pb.TagNumber(2)
  $core.bool hasVariantId() => $_has(1);
  @$pb.TagNumber(2)
  void clearVariantId() => $_clearField(2);

  @$pb.TagNumber(3)
  $core.int get quantity => $_getIZ(2);
  @$pb.TagNumber(3)
  set quantity($core.int value) => $_setSignedInt32(2, value);
  @$pb.TagNumber(3)
  $core.bool hasQuantity() => $_has(2);
  @$pb.TagNumber(3)
  void clearQuantity() => $_clearField(3);
}

class UpdateCartItemRequest extends $pb.GeneratedMessage {
  factory UpdateCartItemRequest({
    $core.String? itemId,
    $core.int? quantity,
  }) {
    final result = create();
    if (itemId != null) result.itemId = itemId;
    if (quantity != null) result.quantity = quantity;
    return result;
  }

  UpdateCartItemRequest._();

  factory UpdateCartItemRequest.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      create()..mergeFromBuffer(data, registry);
  factory UpdateCartItemRequest.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      create()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'UpdateCartItemRequest',
      package: const $pb.PackageName(_omitMessageNames ? '' : 'quickcart'),
      createEmptyInstance: create)
    ..aOS(1, _omitFieldNames ? '' : 'itemId')
    ..a<$core.int>(2, _omitFieldNames ? '' : 'quantity', $pb.PbFieldType.O3)
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  UpdateCartItemRequest clone() =>
      UpdateCartItemRequest()..mergeFromMessage(this);
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  UpdateCartItemRequest copyWith(
          void Function(UpdateCartItemRequest) updates) =>
      super.copyWith((message) => updates(message as UpdateCartItemRequest))
          as UpdateCartItemRequest;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  static UpdateCartItemRequest create() => UpdateCartItemRequest._();
  @$core.override
  UpdateCartItemRequest createEmptyInstance() => create();
  static $pb.PbList<UpdateCartItemRequest> createRepeated() =>
      $pb.PbList<UpdateCartItemRequest>();
  @$core.pragma('dart2js:noInline')
  static UpdateCartItemRequest getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<UpdateCartItemRequest>(create);
  static UpdateCartItemRequest? _defaultInstance;

  @$pb.TagNumber(1)
  $core.String get itemId => $_getSZ(0);
  @$pb.TagNumber(1)
  set itemId($core.String value) => $_setString(0, value);
  @$pb.TagNumber(1)
  $core.bool hasItemId() => $_has(0);
  @$pb.TagNumber(1)
  void clearItemId() => $_clearField(1);

  @$pb.TagNumber(2)
  $core.int get quantity => $_getIZ(1);
  @$pb.TagNumber(2)
  set quantity($core.int value) => $_setSignedInt32(1, value);
  @$pb.TagNumber(2)
  $core.bool hasQuantity() => $_has(1);
  @$pb.TagNumber(2)
  void clearQuantity() => $_clearField(2);
}

const $core.bool _omitFieldNames =
    $core.bool.fromEnvironment('protobuf.omit_field_names');
const $core.bool _omitMessageNames =
    $core.bool.fromEnvironment('protobuf.omit_message_names');
