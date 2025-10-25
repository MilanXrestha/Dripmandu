// This is a generated file - do not edit.
//
// Generated from product.proto.

// @dart = 3.3

// ignore_for_file: annotate_overrides, camel_case_types, comment_references
// ignore_for_file: constant_identifier_names
// ignore_for_file: curly_braces_in_flow_control_structures
// ignore_for_file: deprecated_member_use_from_same_package, library_prefixes
// ignore_for_file: non_constant_identifier_names

import 'dart:core' as $core;

import 'package:protobuf/protobuf.dart' as $pb;

export 'package:protobuf/protobuf.dart' show GeneratedMessageGenericExtensions;

class Product extends $pb.GeneratedMessage {
  factory Product({
    $core.String? id,
    $core.String? nameEn,
    $core.String? nameNp,
    $core.String? descriptionEn,
    $core.String? descriptionNp,
    $core.double? price,
    $core.double? discountPrice,
    $core.String? categoryId,
    $core.int? stockQuantity,
    $core.bool? isFeatured,
    $core.bool? isNewArrival,
    $core.bool? isBestDeal,
    $core.bool? isTopRated,
    $core.String? categoryNameEn,
    $core.String? categoryNameNp,
    $core.Iterable<ProductImage>? images,
    $core.Iterable<ProductVariant>? variants,
    $core.String? createdAt,
    $core.String? updatedAt,
    $core.double? averageRating,
    $core.int? reviewCount,
  }) {
    final result = create();
    if (id != null) result.id = id;
    if (nameEn != null) result.nameEn = nameEn;
    if (nameNp != null) result.nameNp = nameNp;
    if (descriptionEn != null) result.descriptionEn = descriptionEn;
    if (descriptionNp != null) result.descriptionNp = descriptionNp;
    if (price != null) result.price = price;
    if (discountPrice != null) result.discountPrice = discountPrice;
    if (categoryId != null) result.categoryId = categoryId;
    if (stockQuantity != null) result.stockQuantity = stockQuantity;
    if (isFeatured != null) result.isFeatured = isFeatured;
    if (isNewArrival != null) result.isNewArrival = isNewArrival;
    if (isBestDeal != null) result.isBestDeal = isBestDeal;
    if (isTopRated != null) result.isTopRated = isTopRated;
    if (categoryNameEn != null) result.categoryNameEn = categoryNameEn;
    if (categoryNameNp != null) result.categoryNameNp = categoryNameNp;
    if (images != null) result.images.addAll(images);
    if (variants != null) result.variants.addAll(variants);
    if (createdAt != null) result.createdAt = createdAt;
    if (updatedAt != null) result.updatedAt = updatedAt;
    if (averageRating != null) result.averageRating = averageRating;
    if (reviewCount != null) result.reviewCount = reviewCount;
    return result;
  }

  Product._();

  factory Product.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      create()..mergeFromBuffer(data, registry);
  factory Product.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      create()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'Product',
      package: const $pb.PackageName(_omitMessageNames ? '' : 'quickcart'),
      createEmptyInstance: create)
    ..aOS(1, _omitFieldNames ? '' : 'id')
    ..aOS(2, _omitFieldNames ? '' : 'nameEn')
    ..aOS(3, _omitFieldNames ? '' : 'nameNp')
    ..aOS(4, _omitFieldNames ? '' : 'descriptionEn')
    ..aOS(5, _omitFieldNames ? '' : 'descriptionNp')
    ..a<$core.double>(6, _omitFieldNames ? '' : 'price', $pb.PbFieldType.OD)
    ..a<$core.double>(
        7, _omitFieldNames ? '' : 'discountPrice', $pb.PbFieldType.OD)
    ..aOS(8, _omitFieldNames ? '' : 'categoryId')
    ..a<$core.int>(
        9, _omitFieldNames ? '' : 'stockQuantity', $pb.PbFieldType.O3)
    ..aOB(10, _omitFieldNames ? '' : 'isFeatured')
    ..aOB(11, _omitFieldNames ? '' : 'isNewArrival')
    ..aOB(12, _omitFieldNames ? '' : 'isBestDeal')
    ..aOB(13, _omitFieldNames ? '' : 'isTopRated')
    ..aOS(14, _omitFieldNames ? '' : 'categoryNameEn')
    ..aOS(15, _omitFieldNames ? '' : 'categoryNameNp')
    ..pc<ProductImage>(16, _omitFieldNames ? '' : 'images', $pb.PbFieldType.PM,
        subBuilder: ProductImage.create)
    ..pc<ProductVariant>(
        17, _omitFieldNames ? '' : 'variants', $pb.PbFieldType.PM,
        subBuilder: ProductVariant.create)
    ..aOS(18, _omitFieldNames ? '' : 'createdAt')
    ..aOS(19, _omitFieldNames ? '' : 'updatedAt')
    ..a<$core.double>(
        20, _omitFieldNames ? '' : 'averageRating', $pb.PbFieldType.OD)
    ..a<$core.int>(21, _omitFieldNames ? '' : 'reviewCount', $pb.PbFieldType.O3)
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  Product clone() => Product()..mergeFromMessage(this);
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  Product copyWith(void Function(Product) updates) =>
      super.copyWith((message) => updates(message as Product)) as Product;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  static Product create() => Product._();
  @$core.override
  Product createEmptyInstance() => create();
  static $pb.PbList<Product> createRepeated() => $pb.PbList<Product>();
  @$core.pragma('dart2js:noInline')
  static Product getDefault() =>
      _defaultInstance ??= $pb.GeneratedMessage.$_defaultFor<Product>(create);
  static Product? _defaultInstance;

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
  $core.String get categoryId => $_getSZ(7);
  @$pb.TagNumber(8)
  set categoryId($core.String value) => $_setString(7, value);
  @$pb.TagNumber(8)
  $core.bool hasCategoryId() => $_has(7);
  @$pb.TagNumber(8)
  void clearCategoryId() => $_clearField(8);

  @$pb.TagNumber(9)
  $core.int get stockQuantity => $_getIZ(8);
  @$pb.TagNumber(9)
  set stockQuantity($core.int value) => $_setSignedInt32(8, value);
  @$pb.TagNumber(9)
  $core.bool hasStockQuantity() => $_has(8);
  @$pb.TagNumber(9)
  void clearStockQuantity() => $_clearField(9);

  @$pb.TagNumber(10)
  $core.bool get isFeatured => $_getBF(9);
  @$pb.TagNumber(10)
  set isFeatured($core.bool value) => $_setBool(9, value);
  @$pb.TagNumber(10)
  $core.bool hasIsFeatured() => $_has(9);
  @$pb.TagNumber(10)
  void clearIsFeatured() => $_clearField(10);

  @$pb.TagNumber(11)
  $core.bool get isNewArrival => $_getBF(10);
  @$pb.TagNumber(11)
  set isNewArrival($core.bool value) => $_setBool(10, value);
  @$pb.TagNumber(11)
  $core.bool hasIsNewArrival() => $_has(10);
  @$pb.TagNumber(11)
  void clearIsNewArrival() => $_clearField(11);

  @$pb.TagNumber(12)
  $core.bool get isBestDeal => $_getBF(11);
  @$pb.TagNumber(12)
  set isBestDeal($core.bool value) => $_setBool(11, value);
  @$pb.TagNumber(12)
  $core.bool hasIsBestDeal() => $_has(11);
  @$pb.TagNumber(12)
  void clearIsBestDeal() => $_clearField(12);

  @$pb.TagNumber(13)
  $core.bool get isTopRated => $_getBF(12);
  @$pb.TagNumber(13)
  set isTopRated($core.bool value) => $_setBool(12, value);
  @$pb.TagNumber(13)
  $core.bool hasIsTopRated() => $_has(12);
  @$pb.TagNumber(13)
  void clearIsTopRated() => $_clearField(13);

  @$pb.TagNumber(14)
  $core.String get categoryNameEn => $_getSZ(13);
  @$pb.TagNumber(14)
  set categoryNameEn($core.String value) => $_setString(13, value);
  @$pb.TagNumber(14)
  $core.bool hasCategoryNameEn() => $_has(13);
  @$pb.TagNumber(14)
  void clearCategoryNameEn() => $_clearField(14);

  @$pb.TagNumber(15)
  $core.String get categoryNameNp => $_getSZ(14);
  @$pb.TagNumber(15)
  set categoryNameNp($core.String value) => $_setString(14, value);
  @$pb.TagNumber(15)
  $core.bool hasCategoryNameNp() => $_has(14);
  @$pb.TagNumber(15)
  void clearCategoryNameNp() => $_clearField(15);

  @$pb.TagNumber(16)
  $pb.PbList<ProductImage> get images => $_getList(15);

  @$pb.TagNumber(17)
  $pb.PbList<ProductVariant> get variants => $_getList(16);

  @$pb.TagNumber(18)
  $core.String get createdAt => $_getSZ(17);
  @$pb.TagNumber(18)
  set createdAt($core.String value) => $_setString(17, value);
  @$pb.TagNumber(18)
  $core.bool hasCreatedAt() => $_has(17);
  @$pb.TagNumber(18)
  void clearCreatedAt() => $_clearField(18);

  @$pb.TagNumber(19)
  $core.String get updatedAt => $_getSZ(18);
  @$pb.TagNumber(19)
  set updatedAt($core.String value) => $_setString(18, value);
  @$pb.TagNumber(19)
  $core.bool hasUpdatedAt() => $_has(18);
  @$pb.TagNumber(19)
  void clearUpdatedAt() => $_clearField(19);

  @$pb.TagNumber(20)
  $core.double get averageRating => $_getN(19);
  @$pb.TagNumber(20)
  set averageRating($core.double value) => $_setDouble(19, value);
  @$pb.TagNumber(20)
  $core.bool hasAverageRating() => $_has(19);
  @$pb.TagNumber(20)
  void clearAverageRating() => $_clearField(20);

  @$pb.TagNumber(21)
  $core.int get reviewCount => $_getIZ(20);
  @$pb.TagNumber(21)
  set reviewCount($core.int value) => $_setSignedInt32(20, value);
  @$pb.TagNumber(21)
  $core.bool hasReviewCount() => $_has(20);
  @$pb.TagNumber(21)
  void clearReviewCount() => $_clearField(21);
}

class ProductImage extends $pb.GeneratedMessage {
  factory ProductImage({
    $core.String? id,
    $core.String? productId,
    $core.String? imageUrl,
    $core.bool? isPrimary,
  }) {
    final result = create();
    if (id != null) result.id = id;
    if (productId != null) result.productId = productId;
    if (imageUrl != null) result.imageUrl = imageUrl;
    if (isPrimary != null) result.isPrimary = isPrimary;
    return result;
  }

  ProductImage._();

  factory ProductImage.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      create()..mergeFromBuffer(data, registry);
  factory ProductImage.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      create()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'ProductImage',
      package: const $pb.PackageName(_omitMessageNames ? '' : 'quickcart'),
      createEmptyInstance: create)
    ..aOS(1, _omitFieldNames ? '' : 'id')
    ..aOS(2, _omitFieldNames ? '' : 'productId')
    ..aOS(3, _omitFieldNames ? '' : 'imageUrl')
    ..aOB(4, _omitFieldNames ? '' : 'isPrimary')
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  ProductImage clone() => ProductImage()..mergeFromMessage(this);
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  ProductImage copyWith(void Function(ProductImage) updates) =>
      super.copyWith((message) => updates(message as ProductImage))
          as ProductImage;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  static ProductImage create() => ProductImage._();
  @$core.override
  ProductImage createEmptyInstance() => create();
  static $pb.PbList<ProductImage> createRepeated() =>
      $pb.PbList<ProductImage>();
  @$core.pragma('dart2js:noInline')
  static ProductImage getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<ProductImage>(create);
  static ProductImage? _defaultInstance;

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
  $core.String get imageUrl => $_getSZ(2);
  @$pb.TagNumber(3)
  set imageUrl($core.String value) => $_setString(2, value);
  @$pb.TagNumber(3)
  $core.bool hasImageUrl() => $_has(2);
  @$pb.TagNumber(3)
  void clearImageUrl() => $_clearField(3);

  @$pb.TagNumber(4)
  $core.bool get isPrimary => $_getBF(3);
  @$pb.TagNumber(4)
  set isPrimary($core.bool value) => $_setBool(3, value);
  @$pb.TagNumber(4)
  $core.bool hasIsPrimary() => $_has(3);
  @$pb.TagNumber(4)
  void clearIsPrimary() => $_clearField(4);
}

class ProductVariant extends $pb.GeneratedMessage {
  factory ProductVariant({
    $core.String? id,
    $core.String? productId,
    $core.String? size,
    $core.String? color,
    $core.double? priceAdjustment,
    $core.int? stockQuantity,
  }) {
    final result = create();
    if (id != null) result.id = id;
    if (productId != null) result.productId = productId;
    if (size != null) result.size = size;
    if (color != null) result.color = color;
    if (priceAdjustment != null) result.priceAdjustment = priceAdjustment;
    if (stockQuantity != null) result.stockQuantity = stockQuantity;
    return result;
  }

  ProductVariant._();

  factory ProductVariant.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      create()..mergeFromBuffer(data, registry);
  factory ProductVariant.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      create()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'ProductVariant',
      package: const $pb.PackageName(_omitMessageNames ? '' : 'quickcart'),
      createEmptyInstance: create)
    ..aOS(1, _omitFieldNames ? '' : 'id')
    ..aOS(2, _omitFieldNames ? '' : 'productId')
    ..aOS(3, _omitFieldNames ? '' : 'size')
    ..aOS(4, _omitFieldNames ? '' : 'color')
    ..a<$core.double>(
        5, _omitFieldNames ? '' : 'priceAdjustment', $pb.PbFieldType.OD)
    ..a<$core.int>(
        6, _omitFieldNames ? '' : 'stockQuantity', $pb.PbFieldType.O3)
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  ProductVariant clone() => ProductVariant()..mergeFromMessage(this);
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  ProductVariant copyWith(void Function(ProductVariant) updates) =>
      super.copyWith((message) => updates(message as ProductVariant))
          as ProductVariant;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  static ProductVariant create() => ProductVariant._();
  @$core.override
  ProductVariant createEmptyInstance() => create();
  static $pb.PbList<ProductVariant> createRepeated() =>
      $pb.PbList<ProductVariant>();
  @$core.pragma('dart2js:noInline')
  static ProductVariant getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<ProductVariant>(create);
  static ProductVariant? _defaultInstance;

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
  $core.String get size => $_getSZ(2);
  @$pb.TagNumber(3)
  set size($core.String value) => $_setString(2, value);
  @$pb.TagNumber(3)
  $core.bool hasSize() => $_has(2);
  @$pb.TagNumber(3)
  void clearSize() => $_clearField(3);

  @$pb.TagNumber(4)
  $core.String get color => $_getSZ(3);
  @$pb.TagNumber(4)
  set color($core.String value) => $_setString(3, value);
  @$pb.TagNumber(4)
  $core.bool hasColor() => $_has(3);
  @$pb.TagNumber(4)
  void clearColor() => $_clearField(4);

  @$pb.TagNumber(5)
  $core.double get priceAdjustment => $_getN(4);
  @$pb.TagNumber(5)
  set priceAdjustment($core.double value) => $_setDouble(4, value);
  @$pb.TagNumber(5)
  $core.bool hasPriceAdjustment() => $_has(4);
  @$pb.TagNumber(5)
  void clearPriceAdjustment() => $_clearField(5);

  @$pb.TagNumber(6)
  $core.int get stockQuantity => $_getIZ(5);
  @$pb.TagNumber(6)
  set stockQuantity($core.int value) => $_setSignedInt32(5, value);
  @$pb.TagNumber(6)
  $core.bool hasStockQuantity() => $_has(5);
  @$pb.TagNumber(6)
  void clearStockQuantity() => $_clearField(6);
}

class ProductListResponse extends $pb.GeneratedMessage {
  factory ProductListResponse({
    $core.Iterable<Product>? products,
    $core.int? total,
    $core.int? page,
    $core.int? pages,
  }) {
    final result = create();
    if (products != null) result.products.addAll(products);
    if (total != null) result.total = total;
    if (page != null) result.page = page;
    if (pages != null) result.pages = pages;
    return result;
  }

  ProductListResponse._();

  factory ProductListResponse.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      create()..mergeFromBuffer(data, registry);
  factory ProductListResponse.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      create()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'ProductListResponse',
      package: const $pb.PackageName(_omitMessageNames ? '' : 'quickcart'),
      createEmptyInstance: create)
    ..pc<Product>(1, _omitFieldNames ? '' : 'products', $pb.PbFieldType.PM,
        subBuilder: Product.create)
    ..a<$core.int>(2, _omitFieldNames ? '' : 'total', $pb.PbFieldType.O3)
    ..a<$core.int>(3, _omitFieldNames ? '' : 'page', $pb.PbFieldType.O3)
    ..a<$core.int>(4, _omitFieldNames ? '' : 'pages', $pb.PbFieldType.O3)
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  ProductListResponse clone() => ProductListResponse()..mergeFromMessage(this);
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  ProductListResponse copyWith(void Function(ProductListResponse) updates) =>
      super.copyWith((message) => updates(message as ProductListResponse))
          as ProductListResponse;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  static ProductListResponse create() => ProductListResponse._();
  @$core.override
  ProductListResponse createEmptyInstance() => create();
  static $pb.PbList<ProductListResponse> createRepeated() =>
      $pb.PbList<ProductListResponse>();
  @$core.pragma('dart2js:noInline')
  static ProductListResponse getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<ProductListResponse>(create);
  static ProductListResponse? _defaultInstance;

  @$pb.TagNumber(1)
  $pb.PbList<Product> get products => $_getList(0);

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

class ProductSearchRequest extends $pb.GeneratedMessage {
  factory ProductSearchRequest({
    $core.String? query,
    $core.String? language,
    $core.String? categoryId,
    $core.double? minPrice,
    $core.double? maxPrice,
    $core.String? sortBy,
    $core.int? limit,
    $core.int? page,
  }) {
    final result = create();
    if (query != null) result.query = query;
    if (language != null) result.language = language;
    if (categoryId != null) result.categoryId = categoryId;
    if (minPrice != null) result.minPrice = minPrice;
    if (maxPrice != null) result.maxPrice = maxPrice;
    if (sortBy != null) result.sortBy = sortBy;
    if (limit != null) result.limit = limit;
    if (page != null) result.page = page;
    return result;
  }

  ProductSearchRequest._();

  factory ProductSearchRequest.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      create()..mergeFromBuffer(data, registry);
  factory ProductSearchRequest.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      create()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'ProductSearchRequest',
      package: const $pb.PackageName(_omitMessageNames ? '' : 'quickcart'),
      createEmptyInstance: create)
    ..aOS(1, _omitFieldNames ? '' : 'query')
    ..aOS(2, _omitFieldNames ? '' : 'language')
    ..aOS(3, _omitFieldNames ? '' : 'categoryId')
    ..a<$core.double>(4, _omitFieldNames ? '' : 'minPrice', $pb.PbFieldType.OD)
    ..a<$core.double>(5, _omitFieldNames ? '' : 'maxPrice', $pb.PbFieldType.OD)
    ..aOS(6, _omitFieldNames ? '' : 'sortBy')
    ..a<$core.int>(7, _omitFieldNames ? '' : 'limit', $pb.PbFieldType.O3)
    ..a<$core.int>(8, _omitFieldNames ? '' : 'page', $pb.PbFieldType.O3)
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  ProductSearchRequest clone() =>
      ProductSearchRequest()..mergeFromMessage(this);
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  ProductSearchRequest copyWith(void Function(ProductSearchRequest) updates) =>
      super.copyWith((message) => updates(message as ProductSearchRequest))
          as ProductSearchRequest;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  static ProductSearchRequest create() => ProductSearchRequest._();
  @$core.override
  ProductSearchRequest createEmptyInstance() => create();
  static $pb.PbList<ProductSearchRequest> createRepeated() =>
      $pb.PbList<ProductSearchRequest>();
  @$core.pragma('dart2js:noInline')
  static ProductSearchRequest getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<ProductSearchRequest>(create);
  static ProductSearchRequest? _defaultInstance;

  @$pb.TagNumber(1)
  $core.String get query => $_getSZ(0);
  @$pb.TagNumber(1)
  set query($core.String value) => $_setString(0, value);
  @$pb.TagNumber(1)
  $core.bool hasQuery() => $_has(0);
  @$pb.TagNumber(1)
  void clearQuery() => $_clearField(1);

  @$pb.TagNumber(2)
  $core.String get language => $_getSZ(1);
  @$pb.TagNumber(2)
  set language($core.String value) => $_setString(1, value);
  @$pb.TagNumber(2)
  $core.bool hasLanguage() => $_has(1);
  @$pb.TagNumber(2)
  void clearLanguage() => $_clearField(2);

  @$pb.TagNumber(3)
  $core.String get categoryId => $_getSZ(2);
  @$pb.TagNumber(3)
  set categoryId($core.String value) => $_setString(2, value);
  @$pb.TagNumber(3)
  $core.bool hasCategoryId() => $_has(2);
  @$pb.TagNumber(3)
  void clearCategoryId() => $_clearField(3);

  @$pb.TagNumber(4)
  $core.double get minPrice => $_getN(3);
  @$pb.TagNumber(4)
  set minPrice($core.double value) => $_setDouble(3, value);
  @$pb.TagNumber(4)
  $core.bool hasMinPrice() => $_has(3);
  @$pb.TagNumber(4)
  void clearMinPrice() => $_clearField(4);

  @$pb.TagNumber(5)
  $core.double get maxPrice => $_getN(4);
  @$pb.TagNumber(5)
  set maxPrice($core.double value) => $_setDouble(4, value);
  @$pb.TagNumber(5)
  $core.bool hasMaxPrice() => $_has(4);
  @$pb.TagNumber(5)
  void clearMaxPrice() => $_clearField(5);

  @$pb.TagNumber(6)
  $core.String get sortBy => $_getSZ(5);
  @$pb.TagNumber(6)
  set sortBy($core.String value) => $_setString(5, value);
  @$pb.TagNumber(6)
  $core.bool hasSortBy() => $_has(5);
  @$pb.TagNumber(6)
  void clearSortBy() => $_clearField(6);

  @$pb.TagNumber(7)
  $core.int get limit => $_getIZ(6);
  @$pb.TagNumber(7)
  set limit($core.int value) => $_setSignedInt32(6, value);
  @$pb.TagNumber(7)
  $core.bool hasLimit() => $_has(6);
  @$pb.TagNumber(7)
  void clearLimit() => $_clearField(7);

  @$pb.TagNumber(8)
  $core.int get page => $_getIZ(7);
  @$pb.TagNumber(8)
  set page($core.int value) => $_setSignedInt32(7, value);
  @$pb.TagNumber(8)
  $core.bool hasPage() => $_has(7);
  @$pb.TagNumber(8)
  void clearPage() => $_clearField(8);
}

const $core.bool _omitFieldNames =
    $core.bool.fromEnvironment('protobuf.omit_field_names');
const $core.bool _omitMessageNames =
    $core.bool.fromEnvironment('protobuf.omit_message_names');
