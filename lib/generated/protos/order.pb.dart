// This is a generated file - do not edit.
//
// Generated from order.proto.

// @dart = 3.3

// ignore_for_file: annotate_overrides, camel_case_types, comment_references
// ignore_for_file: constant_identifier_names
// ignore_for_file: curly_braces_in_flow_control_structures
// ignore_for_file: deprecated_member_use_from_same_package, library_prefixes
// ignore_for_file: non_constant_identifier_names

import 'dart:core' as $core;

import 'package:protobuf/protobuf.dart' as $pb;

import 'common.pb.dart' as $0;

export 'package:protobuf/protobuf.dart' show GeneratedMessageGenericExtensions;

class Order extends $pb.GeneratedMessage {
  factory Order({
    $core.String? id,
    $core.String? userId,
    $core.double? totalAmount,
    $core.String? paymentMethod,
    $core.String? paymentStatus,
    $core.String? orderStatus,
    $core.String? transactionId,
    $core.String? shippingAddressId,
    $core.String? createdAt,
    $core.String? updatedAt,
    $core.Iterable<OrderItem>? items,
    $0.Address? shippingAddress,
    $core.String? displayOrderNumber,
  }) {
    final result = create();
    if (id != null) result.id = id;
    if (userId != null) result.userId = userId;
    if (totalAmount != null) result.totalAmount = totalAmount;
    if (paymentMethod != null) result.paymentMethod = paymentMethod;
    if (paymentStatus != null) result.paymentStatus = paymentStatus;
    if (orderStatus != null) result.orderStatus = orderStatus;
    if (transactionId != null) result.transactionId = transactionId;
    if (shippingAddressId != null) result.shippingAddressId = shippingAddressId;
    if (createdAt != null) result.createdAt = createdAt;
    if (updatedAt != null) result.updatedAt = updatedAt;
    if (items != null) result.items.addAll(items);
    if (shippingAddress != null) result.shippingAddress = shippingAddress;
    if (displayOrderNumber != null)
      result.displayOrderNumber = displayOrderNumber;
    return result;
  }

  Order._();

  factory Order.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      create()..mergeFromBuffer(data, registry);
  factory Order.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      create()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'Order',
      package: const $pb.PackageName(_omitMessageNames ? '' : 'quickcart'),
      createEmptyInstance: create)
    ..aOS(1, _omitFieldNames ? '' : 'id')
    ..aOS(2, _omitFieldNames ? '' : 'userId')
    ..a<$core.double>(
        3, _omitFieldNames ? '' : 'totalAmount', $pb.PbFieldType.OD)
    ..aOS(4, _omitFieldNames ? '' : 'paymentMethod')
    ..aOS(5, _omitFieldNames ? '' : 'paymentStatus')
    ..aOS(6, _omitFieldNames ? '' : 'orderStatus')
    ..aOS(7, _omitFieldNames ? '' : 'transactionId')
    ..aOS(8, _omitFieldNames ? '' : 'shippingAddressId')
    ..aOS(9, _omitFieldNames ? '' : 'createdAt')
    ..aOS(10, _omitFieldNames ? '' : 'updatedAt')
    ..pc<OrderItem>(11, _omitFieldNames ? '' : 'items', $pb.PbFieldType.PM,
        subBuilder: OrderItem.create)
    ..aOM<$0.Address>(12, _omitFieldNames ? '' : 'shippingAddress',
        subBuilder: $0.Address.create)
    ..aOS(13, _omitFieldNames ? '' : 'displayOrderNumber')
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  Order clone() => Order()..mergeFromMessage(this);
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  Order copyWith(void Function(Order) updates) =>
      super.copyWith((message) => updates(message as Order)) as Order;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  static Order create() => Order._();
  @$core.override
  Order createEmptyInstance() => create();
  static $pb.PbList<Order> createRepeated() => $pb.PbList<Order>();
  @$core.pragma('dart2js:noInline')
  static Order getDefault() =>
      _defaultInstance ??= $pb.GeneratedMessage.$_defaultFor<Order>(create);
  static Order? _defaultInstance;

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
  $core.double get totalAmount => $_getN(2);
  @$pb.TagNumber(3)
  set totalAmount($core.double value) => $_setDouble(2, value);
  @$pb.TagNumber(3)
  $core.bool hasTotalAmount() => $_has(2);
  @$pb.TagNumber(3)
  void clearTotalAmount() => $_clearField(3);

  @$pb.TagNumber(4)
  $core.String get paymentMethod => $_getSZ(3);
  @$pb.TagNumber(4)
  set paymentMethod($core.String value) => $_setString(3, value);
  @$pb.TagNumber(4)
  $core.bool hasPaymentMethod() => $_has(3);
  @$pb.TagNumber(4)
  void clearPaymentMethod() => $_clearField(4);

  @$pb.TagNumber(5)
  $core.String get paymentStatus => $_getSZ(4);
  @$pb.TagNumber(5)
  set paymentStatus($core.String value) => $_setString(4, value);
  @$pb.TagNumber(5)
  $core.bool hasPaymentStatus() => $_has(4);
  @$pb.TagNumber(5)
  void clearPaymentStatus() => $_clearField(5);

  @$pb.TagNumber(6)
  $core.String get orderStatus => $_getSZ(5);
  @$pb.TagNumber(6)
  set orderStatus($core.String value) => $_setString(5, value);
  @$pb.TagNumber(6)
  $core.bool hasOrderStatus() => $_has(5);
  @$pb.TagNumber(6)
  void clearOrderStatus() => $_clearField(6);

  @$pb.TagNumber(7)
  $core.String get transactionId => $_getSZ(6);
  @$pb.TagNumber(7)
  set transactionId($core.String value) => $_setString(6, value);
  @$pb.TagNumber(7)
  $core.bool hasTransactionId() => $_has(6);
  @$pb.TagNumber(7)
  void clearTransactionId() => $_clearField(7);

  @$pb.TagNumber(8)
  $core.String get shippingAddressId => $_getSZ(7);
  @$pb.TagNumber(8)
  set shippingAddressId($core.String value) => $_setString(7, value);
  @$pb.TagNumber(8)
  $core.bool hasShippingAddressId() => $_has(7);
  @$pb.TagNumber(8)
  void clearShippingAddressId() => $_clearField(8);

  @$pb.TagNumber(9)
  $core.String get createdAt => $_getSZ(8);
  @$pb.TagNumber(9)
  set createdAt($core.String value) => $_setString(8, value);
  @$pb.TagNumber(9)
  $core.bool hasCreatedAt() => $_has(8);
  @$pb.TagNumber(9)
  void clearCreatedAt() => $_clearField(9);

  @$pb.TagNumber(10)
  $core.String get updatedAt => $_getSZ(9);
  @$pb.TagNumber(10)
  set updatedAt($core.String value) => $_setString(9, value);
  @$pb.TagNumber(10)
  $core.bool hasUpdatedAt() => $_has(9);
  @$pb.TagNumber(10)
  void clearUpdatedAt() => $_clearField(10);

  @$pb.TagNumber(11)
  $pb.PbList<OrderItem> get items => $_getList(10);

  @$pb.TagNumber(12)
  $0.Address get shippingAddress => $_getN(11);
  @$pb.TagNumber(12)
  set shippingAddress($0.Address value) => $_setField(12, value);
  @$pb.TagNumber(12)
  $core.bool hasShippingAddress() => $_has(11);
  @$pb.TagNumber(12)
  void clearShippingAddress() => $_clearField(12);
  @$pb.TagNumber(12)
  $0.Address ensureShippingAddress() => $_ensure(11);

  @$pb.TagNumber(13)
  $core.String get displayOrderNumber => $_getSZ(12);
  @$pb.TagNumber(13)
  set displayOrderNumber($core.String value) => $_setString(12, value);
  @$pb.TagNumber(13)
  $core.bool hasDisplayOrderNumber() => $_has(12);
  @$pb.TagNumber(13)
  void clearDisplayOrderNumber() => $_clearField(13);
}

class OrderItem extends $pb.GeneratedMessage {
  factory OrderItem({
    $core.String? id,
    $core.String? orderId,
    $core.String? productId,
    $core.String? variantId,
    $core.String? productName,
    $core.double? unitPrice,
    $core.int? quantity,
    $core.double? totalPrice,
    $core.String? imageUrl,
    $core.String? size,
    $core.String? color,
  }) {
    final result = create();
    if (id != null) result.id = id;
    if (orderId != null) result.orderId = orderId;
    if (productId != null) result.productId = productId;
    if (variantId != null) result.variantId = variantId;
    if (productName != null) result.productName = productName;
    if (unitPrice != null) result.unitPrice = unitPrice;
    if (quantity != null) result.quantity = quantity;
    if (totalPrice != null) result.totalPrice = totalPrice;
    if (imageUrl != null) result.imageUrl = imageUrl;
    if (size != null) result.size = size;
    if (color != null) result.color = color;
    return result;
  }

  OrderItem._();

  factory OrderItem.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      create()..mergeFromBuffer(data, registry);
  factory OrderItem.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      create()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'OrderItem',
      package: const $pb.PackageName(_omitMessageNames ? '' : 'quickcart'),
      createEmptyInstance: create)
    ..aOS(1, _omitFieldNames ? '' : 'id')
    ..aOS(2, _omitFieldNames ? '' : 'orderId')
    ..aOS(3, _omitFieldNames ? '' : 'productId')
    ..aOS(4, _omitFieldNames ? '' : 'variantId')
    ..aOS(5, _omitFieldNames ? '' : 'productName')
    ..a<$core.double>(6, _omitFieldNames ? '' : 'unitPrice', $pb.PbFieldType.OD)
    ..a<$core.int>(7, _omitFieldNames ? '' : 'quantity', $pb.PbFieldType.O3)
    ..a<$core.double>(
        8, _omitFieldNames ? '' : 'totalPrice', $pb.PbFieldType.OD)
    ..aOS(9, _omitFieldNames ? '' : 'imageUrl')
    ..aOS(10, _omitFieldNames ? '' : 'size')
    ..aOS(11, _omitFieldNames ? '' : 'color')
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  OrderItem clone() => OrderItem()..mergeFromMessage(this);
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  OrderItem copyWith(void Function(OrderItem) updates) =>
      super.copyWith((message) => updates(message as OrderItem)) as OrderItem;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  static OrderItem create() => OrderItem._();
  @$core.override
  OrderItem createEmptyInstance() => create();
  static $pb.PbList<OrderItem> createRepeated() => $pb.PbList<OrderItem>();
  @$core.pragma('dart2js:noInline')
  static OrderItem getDefault() =>
      _defaultInstance ??= $pb.GeneratedMessage.$_defaultFor<OrderItem>(create);
  static OrderItem? _defaultInstance;

  @$pb.TagNumber(1)
  $core.String get id => $_getSZ(0);
  @$pb.TagNumber(1)
  set id($core.String value) => $_setString(0, value);
  @$pb.TagNumber(1)
  $core.bool hasId() => $_has(0);
  @$pb.TagNumber(1)
  void clearId() => $_clearField(1);

  @$pb.TagNumber(2)
  $core.String get orderId => $_getSZ(1);
  @$pb.TagNumber(2)
  set orderId($core.String value) => $_setString(1, value);
  @$pb.TagNumber(2)
  $core.bool hasOrderId() => $_has(1);
  @$pb.TagNumber(2)
  void clearOrderId() => $_clearField(2);

  @$pb.TagNumber(3)
  $core.String get productId => $_getSZ(2);
  @$pb.TagNumber(3)
  set productId($core.String value) => $_setString(2, value);
  @$pb.TagNumber(3)
  $core.bool hasProductId() => $_has(2);
  @$pb.TagNumber(3)
  void clearProductId() => $_clearField(3);

  @$pb.TagNumber(4)
  $core.String get variantId => $_getSZ(3);
  @$pb.TagNumber(4)
  set variantId($core.String value) => $_setString(3, value);
  @$pb.TagNumber(4)
  $core.bool hasVariantId() => $_has(3);
  @$pb.TagNumber(4)
  void clearVariantId() => $_clearField(4);

  @$pb.TagNumber(5)
  $core.String get productName => $_getSZ(4);
  @$pb.TagNumber(5)
  set productName($core.String value) => $_setString(4, value);
  @$pb.TagNumber(5)
  $core.bool hasProductName() => $_has(4);
  @$pb.TagNumber(5)
  void clearProductName() => $_clearField(5);

  @$pb.TagNumber(6)
  $core.double get unitPrice => $_getN(5);
  @$pb.TagNumber(6)
  set unitPrice($core.double value) => $_setDouble(5, value);
  @$pb.TagNumber(6)
  $core.bool hasUnitPrice() => $_has(5);
  @$pb.TagNumber(6)
  void clearUnitPrice() => $_clearField(6);

  @$pb.TagNumber(7)
  $core.int get quantity => $_getIZ(6);
  @$pb.TagNumber(7)
  set quantity($core.int value) => $_setSignedInt32(6, value);
  @$pb.TagNumber(7)
  $core.bool hasQuantity() => $_has(6);
  @$pb.TagNumber(7)
  void clearQuantity() => $_clearField(7);

  @$pb.TagNumber(8)
  $core.double get totalPrice => $_getN(7);
  @$pb.TagNumber(8)
  set totalPrice($core.double value) => $_setDouble(7, value);
  @$pb.TagNumber(8)
  $core.bool hasTotalPrice() => $_has(7);
  @$pb.TagNumber(8)
  void clearTotalPrice() => $_clearField(8);

  @$pb.TagNumber(9)
  $core.String get imageUrl => $_getSZ(8);
  @$pb.TagNumber(9)
  set imageUrl($core.String value) => $_setString(8, value);
  @$pb.TagNumber(9)
  $core.bool hasImageUrl() => $_has(8);
  @$pb.TagNumber(9)
  void clearImageUrl() => $_clearField(9);

  @$pb.TagNumber(10)
  $core.String get size => $_getSZ(9);
  @$pb.TagNumber(10)
  set size($core.String value) => $_setString(9, value);
  @$pb.TagNumber(10)
  $core.bool hasSize() => $_has(9);
  @$pb.TagNumber(10)
  void clearSize() => $_clearField(10);

  @$pb.TagNumber(11)
  $core.String get color => $_getSZ(10);
  @$pb.TagNumber(11)
  set color($core.String value) => $_setString(10, value);
  @$pb.TagNumber(11)
  $core.bool hasColor() => $_has(10);
  @$pb.TagNumber(11)
  void clearColor() => $_clearField(11);
}

class CreateOrderRequest extends $pb.GeneratedMessage {
  factory CreateOrderRequest({
    $core.String? shippingAddressId,
    $core.String? paymentMethod,
  }) {
    final result = create();
    if (shippingAddressId != null) result.shippingAddressId = shippingAddressId;
    if (paymentMethod != null) result.paymentMethod = paymentMethod;
    return result;
  }

  CreateOrderRequest._();

  factory CreateOrderRequest.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      create()..mergeFromBuffer(data, registry);
  factory CreateOrderRequest.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      create()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'CreateOrderRequest',
      package: const $pb.PackageName(_omitMessageNames ? '' : 'quickcart'),
      createEmptyInstance: create)
    ..aOS(1, _omitFieldNames ? '' : 'shippingAddressId')
    ..aOS(2, _omitFieldNames ? '' : 'paymentMethod')
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  CreateOrderRequest clone() => CreateOrderRequest()..mergeFromMessage(this);
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  CreateOrderRequest copyWith(void Function(CreateOrderRequest) updates) =>
      super.copyWith((message) => updates(message as CreateOrderRequest))
          as CreateOrderRequest;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  static CreateOrderRequest create() => CreateOrderRequest._();
  @$core.override
  CreateOrderRequest createEmptyInstance() => create();
  static $pb.PbList<CreateOrderRequest> createRepeated() =>
      $pb.PbList<CreateOrderRequest>();
  @$core.pragma('dart2js:noInline')
  static CreateOrderRequest getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<CreateOrderRequest>(create);
  static CreateOrderRequest? _defaultInstance;

  @$pb.TagNumber(1)
  $core.String get shippingAddressId => $_getSZ(0);
  @$pb.TagNumber(1)
  set shippingAddressId($core.String value) => $_setString(0, value);
  @$pb.TagNumber(1)
  $core.bool hasShippingAddressId() => $_has(0);
  @$pb.TagNumber(1)
  void clearShippingAddressId() => $_clearField(1);

  @$pb.TagNumber(2)
  $core.String get paymentMethod => $_getSZ(1);
  @$pb.TagNumber(2)
  set paymentMethod($core.String value) => $_setString(1, value);
  @$pb.TagNumber(2)
  $core.bool hasPaymentMethod() => $_has(1);
  @$pb.TagNumber(2)
  void clearPaymentMethod() => $_clearField(2);
}

class OrderStatusUpdateRequest extends $pb.GeneratedMessage {
  factory OrderStatusUpdateRequest({
    $core.String? status,
  }) {
    final result = create();
    if (status != null) result.status = status;
    return result;
  }

  OrderStatusUpdateRequest._();

  factory OrderStatusUpdateRequest.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      create()..mergeFromBuffer(data, registry);
  factory OrderStatusUpdateRequest.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      create()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'OrderStatusUpdateRequest',
      package: const $pb.PackageName(_omitMessageNames ? '' : 'quickcart'),
      createEmptyInstance: create)
    ..aOS(1, _omitFieldNames ? '' : 'status')
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  OrderStatusUpdateRequest clone() =>
      OrderStatusUpdateRequest()..mergeFromMessage(this);
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  OrderStatusUpdateRequest copyWith(
          void Function(OrderStatusUpdateRequest) updates) =>
      super.copyWith((message) => updates(message as OrderStatusUpdateRequest))
          as OrderStatusUpdateRequest;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  static OrderStatusUpdateRequest create() => OrderStatusUpdateRequest._();
  @$core.override
  OrderStatusUpdateRequest createEmptyInstance() => create();
  static $pb.PbList<OrderStatusUpdateRequest> createRepeated() =>
      $pb.PbList<OrderStatusUpdateRequest>();
  @$core.pragma('dart2js:noInline')
  static OrderStatusUpdateRequest getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<OrderStatusUpdateRequest>(create);
  static OrderStatusUpdateRequest? _defaultInstance;

  @$pb.TagNumber(1)
  $core.String get status => $_getSZ(0);
  @$pb.TagNumber(1)
  set status($core.String value) => $_setString(0, value);
  @$pb.TagNumber(1)
  $core.bool hasStatus() => $_has(0);
  @$pb.TagNumber(1)
  void clearStatus() => $_clearField(1);
}

class OrderStatistics extends $pb.GeneratedMessage {
  factory OrderStatistics({
    $core.int? userCount,
    $core.int? productCount,
    $core.int? orderCount,
    $core.double? revenue,
    OrderStatusCounts? orderStatusCounts,
    $core.Iterable<RecentOrder>? recentOrders,
    $core.Iterable<SalesData>? salesData,
    $core.Iterable<CategorySalesData>? categoryData,
  }) {
    final result = create();
    if (userCount != null) result.userCount = userCount;
    if (productCount != null) result.productCount = productCount;
    if (orderCount != null) result.orderCount = orderCount;
    if (revenue != null) result.revenue = revenue;
    if (orderStatusCounts != null) result.orderStatusCounts = orderStatusCounts;
    if (recentOrders != null) result.recentOrders.addAll(recentOrders);
    if (salesData != null) result.salesData.addAll(salesData);
    if (categoryData != null) result.categoryData.addAll(categoryData);
    return result;
  }

  OrderStatistics._();

  factory OrderStatistics.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      create()..mergeFromBuffer(data, registry);
  factory OrderStatistics.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      create()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'OrderStatistics',
      package: const $pb.PackageName(_omitMessageNames ? '' : 'quickcart'),
      createEmptyInstance: create)
    ..a<$core.int>(1, _omitFieldNames ? '' : 'userCount', $pb.PbFieldType.O3)
    ..a<$core.int>(2, _omitFieldNames ? '' : 'productCount', $pb.PbFieldType.O3)
    ..a<$core.int>(3, _omitFieldNames ? '' : 'orderCount', $pb.PbFieldType.O3)
    ..a<$core.double>(4, _omitFieldNames ? '' : 'revenue', $pb.PbFieldType.OD)
    ..aOM<OrderStatusCounts>(5, _omitFieldNames ? '' : 'orderStatusCounts',
        subBuilder: OrderStatusCounts.create)
    ..pc<RecentOrder>(
        6, _omitFieldNames ? '' : 'recentOrders', $pb.PbFieldType.PM,
        subBuilder: RecentOrder.create)
    ..pc<SalesData>(7, _omitFieldNames ? '' : 'salesData', $pb.PbFieldType.PM,
        subBuilder: SalesData.create)
    ..pc<CategorySalesData>(
        8, _omitFieldNames ? '' : 'categoryData', $pb.PbFieldType.PM,
        subBuilder: CategorySalesData.create)
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  OrderStatistics clone() => OrderStatistics()..mergeFromMessage(this);
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  OrderStatistics copyWith(void Function(OrderStatistics) updates) =>
      super.copyWith((message) => updates(message as OrderStatistics))
          as OrderStatistics;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  static OrderStatistics create() => OrderStatistics._();
  @$core.override
  OrderStatistics createEmptyInstance() => create();
  static $pb.PbList<OrderStatistics> createRepeated() =>
      $pb.PbList<OrderStatistics>();
  @$core.pragma('dart2js:noInline')
  static OrderStatistics getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<OrderStatistics>(create);
  static OrderStatistics? _defaultInstance;

  @$pb.TagNumber(1)
  $core.int get userCount => $_getIZ(0);
  @$pb.TagNumber(1)
  set userCount($core.int value) => $_setSignedInt32(0, value);
  @$pb.TagNumber(1)
  $core.bool hasUserCount() => $_has(0);
  @$pb.TagNumber(1)
  void clearUserCount() => $_clearField(1);

  @$pb.TagNumber(2)
  $core.int get productCount => $_getIZ(1);
  @$pb.TagNumber(2)
  set productCount($core.int value) => $_setSignedInt32(1, value);
  @$pb.TagNumber(2)
  $core.bool hasProductCount() => $_has(1);
  @$pb.TagNumber(2)
  void clearProductCount() => $_clearField(2);

  @$pb.TagNumber(3)
  $core.int get orderCount => $_getIZ(2);
  @$pb.TagNumber(3)
  set orderCount($core.int value) => $_setSignedInt32(2, value);
  @$pb.TagNumber(3)
  $core.bool hasOrderCount() => $_has(2);
  @$pb.TagNumber(3)
  void clearOrderCount() => $_clearField(3);

  @$pb.TagNumber(4)
  $core.double get revenue => $_getN(3);
  @$pb.TagNumber(4)
  set revenue($core.double value) => $_setDouble(3, value);
  @$pb.TagNumber(4)
  $core.bool hasRevenue() => $_has(3);
  @$pb.TagNumber(4)
  void clearRevenue() => $_clearField(4);

  @$pb.TagNumber(5)
  OrderStatusCounts get orderStatusCounts => $_getN(4);
  @$pb.TagNumber(5)
  set orderStatusCounts(OrderStatusCounts value) => $_setField(5, value);
  @$pb.TagNumber(5)
  $core.bool hasOrderStatusCounts() => $_has(4);
  @$pb.TagNumber(5)
  void clearOrderStatusCounts() => $_clearField(5);
  @$pb.TagNumber(5)
  OrderStatusCounts ensureOrderStatusCounts() => $_ensure(4);

  @$pb.TagNumber(6)
  $pb.PbList<RecentOrder> get recentOrders => $_getList(5);

  @$pb.TagNumber(7)
  $pb.PbList<SalesData> get salesData => $_getList(6);

  @$pb.TagNumber(8)
  $pb.PbList<CategorySalesData> get categoryData => $_getList(7);
}

class OrderStatusCounts extends $pb.GeneratedMessage {
  factory OrderStatusCounts({
    $core.int? pending,
    $core.int? processing,
    $core.int? shipped,
    $core.int? delivered,
    $core.int? cancelled,
    $core.int? returned,
    $core.int? refunded,
  }) {
    final result = create();
    if (pending != null) result.pending = pending;
    if (processing != null) result.processing = processing;
    if (shipped != null) result.shipped = shipped;
    if (delivered != null) result.delivered = delivered;
    if (cancelled != null) result.cancelled = cancelled;
    if (returned != null) result.returned = returned;
    if (refunded != null) result.refunded = refunded;
    return result;
  }

  OrderStatusCounts._();

  factory OrderStatusCounts.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      create()..mergeFromBuffer(data, registry);
  factory OrderStatusCounts.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      create()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'OrderStatusCounts',
      package: const $pb.PackageName(_omitMessageNames ? '' : 'quickcart'),
      createEmptyInstance: create)
    ..a<$core.int>(1, _omitFieldNames ? '' : 'pending', $pb.PbFieldType.O3)
    ..a<$core.int>(2, _omitFieldNames ? '' : 'processing', $pb.PbFieldType.O3)
    ..a<$core.int>(3, _omitFieldNames ? '' : 'shipped', $pb.PbFieldType.O3)
    ..a<$core.int>(4, _omitFieldNames ? '' : 'delivered', $pb.PbFieldType.O3)
    ..a<$core.int>(5, _omitFieldNames ? '' : 'cancelled', $pb.PbFieldType.O3)
    ..a<$core.int>(6, _omitFieldNames ? '' : 'returned', $pb.PbFieldType.O3)
    ..a<$core.int>(7, _omitFieldNames ? '' : 'refunded', $pb.PbFieldType.O3)
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  OrderStatusCounts clone() => OrderStatusCounts()..mergeFromMessage(this);
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  OrderStatusCounts copyWith(void Function(OrderStatusCounts) updates) =>
      super.copyWith((message) => updates(message as OrderStatusCounts))
          as OrderStatusCounts;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  static OrderStatusCounts create() => OrderStatusCounts._();
  @$core.override
  OrderStatusCounts createEmptyInstance() => create();
  static $pb.PbList<OrderStatusCounts> createRepeated() =>
      $pb.PbList<OrderStatusCounts>();
  @$core.pragma('dart2js:noInline')
  static OrderStatusCounts getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<OrderStatusCounts>(create);
  static OrderStatusCounts? _defaultInstance;

  @$pb.TagNumber(1)
  $core.int get pending => $_getIZ(0);
  @$pb.TagNumber(1)
  set pending($core.int value) => $_setSignedInt32(0, value);
  @$pb.TagNumber(1)
  $core.bool hasPending() => $_has(0);
  @$pb.TagNumber(1)
  void clearPending() => $_clearField(1);

  @$pb.TagNumber(2)
  $core.int get processing => $_getIZ(1);
  @$pb.TagNumber(2)
  set processing($core.int value) => $_setSignedInt32(1, value);
  @$pb.TagNumber(2)
  $core.bool hasProcessing() => $_has(1);
  @$pb.TagNumber(2)
  void clearProcessing() => $_clearField(2);

  @$pb.TagNumber(3)
  $core.int get shipped => $_getIZ(2);
  @$pb.TagNumber(3)
  set shipped($core.int value) => $_setSignedInt32(2, value);
  @$pb.TagNumber(3)
  $core.bool hasShipped() => $_has(2);
  @$pb.TagNumber(3)
  void clearShipped() => $_clearField(3);

  @$pb.TagNumber(4)
  $core.int get delivered => $_getIZ(3);
  @$pb.TagNumber(4)
  set delivered($core.int value) => $_setSignedInt32(3, value);
  @$pb.TagNumber(4)
  $core.bool hasDelivered() => $_has(3);
  @$pb.TagNumber(4)
  void clearDelivered() => $_clearField(4);

  @$pb.TagNumber(5)
  $core.int get cancelled => $_getIZ(4);
  @$pb.TagNumber(5)
  set cancelled($core.int value) => $_setSignedInt32(4, value);
  @$pb.TagNumber(5)
  $core.bool hasCancelled() => $_has(4);
  @$pb.TagNumber(5)
  void clearCancelled() => $_clearField(5);

  @$pb.TagNumber(6)
  $core.int get returned => $_getIZ(5);
  @$pb.TagNumber(6)
  set returned($core.int value) => $_setSignedInt32(5, value);
  @$pb.TagNumber(6)
  $core.bool hasReturned() => $_has(5);
  @$pb.TagNumber(6)
  void clearReturned() => $_clearField(6);

  @$pb.TagNumber(7)
  $core.int get refunded => $_getIZ(6);
  @$pb.TagNumber(7)
  set refunded($core.int value) => $_setSignedInt32(6, value);
  @$pb.TagNumber(7)
  $core.bool hasRefunded() => $_has(6);
  @$pb.TagNumber(7)
  void clearRefunded() => $_clearField(7);
}

class RecentOrder extends $pb.GeneratedMessage {
  factory RecentOrder({
    $core.String? id,
    $core.String? userId,
    $core.double? totalAmount,
    $core.String? paymentMethod,
    $core.String? paymentStatus,
    $core.String? orderStatus,
    $core.String? transactionId,
    $core.String? createdAt,
    $core.String? userName,
    $core.int? itemCount,
  }) {
    final result = create();
    if (id != null) result.id = id;
    if (userId != null) result.userId = userId;
    if (totalAmount != null) result.totalAmount = totalAmount;
    if (paymentMethod != null) result.paymentMethod = paymentMethod;
    if (paymentStatus != null) result.paymentStatus = paymentStatus;
    if (orderStatus != null) result.orderStatus = orderStatus;
    if (transactionId != null) result.transactionId = transactionId;
    if (createdAt != null) result.createdAt = createdAt;
    if (userName != null) result.userName = userName;
    if (itemCount != null) result.itemCount = itemCount;
    return result;
  }

  RecentOrder._();

  factory RecentOrder.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      create()..mergeFromBuffer(data, registry);
  factory RecentOrder.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      create()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'RecentOrder',
      package: const $pb.PackageName(_omitMessageNames ? '' : 'quickcart'),
      createEmptyInstance: create)
    ..aOS(1, _omitFieldNames ? '' : 'id')
    ..aOS(2, _omitFieldNames ? '' : 'userId')
    ..a<$core.double>(
        3, _omitFieldNames ? '' : 'totalAmount', $pb.PbFieldType.OD)
    ..aOS(4, _omitFieldNames ? '' : 'paymentMethod')
    ..aOS(5, _omitFieldNames ? '' : 'paymentStatus')
    ..aOS(6, _omitFieldNames ? '' : 'orderStatus')
    ..aOS(7, _omitFieldNames ? '' : 'transactionId')
    ..aOS(8, _omitFieldNames ? '' : 'createdAt')
    ..aOS(9, _omitFieldNames ? '' : 'userName')
    ..a<$core.int>(10, _omitFieldNames ? '' : 'itemCount', $pb.PbFieldType.O3)
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  RecentOrder clone() => RecentOrder()..mergeFromMessage(this);
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  RecentOrder copyWith(void Function(RecentOrder) updates) =>
      super.copyWith((message) => updates(message as RecentOrder))
          as RecentOrder;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  static RecentOrder create() => RecentOrder._();
  @$core.override
  RecentOrder createEmptyInstance() => create();
  static $pb.PbList<RecentOrder> createRepeated() => $pb.PbList<RecentOrder>();
  @$core.pragma('dart2js:noInline')
  static RecentOrder getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<RecentOrder>(create);
  static RecentOrder? _defaultInstance;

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
  $core.double get totalAmount => $_getN(2);
  @$pb.TagNumber(3)
  set totalAmount($core.double value) => $_setDouble(2, value);
  @$pb.TagNumber(3)
  $core.bool hasTotalAmount() => $_has(2);
  @$pb.TagNumber(3)
  void clearTotalAmount() => $_clearField(3);

  @$pb.TagNumber(4)
  $core.String get paymentMethod => $_getSZ(3);
  @$pb.TagNumber(4)
  set paymentMethod($core.String value) => $_setString(3, value);
  @$pb.TagNumber(4)
  $core.bool hasPaymentMethod() => $_has(3);
  @$pb.TagNumber(4)
  void clearPaymentMethod() => $_clearField(4);

  @$pb.TagNumber(5)
  $core.String get paymentStatus => $_getSZ(4);
  @$pb.TagNumber(5)
  set paymentStatus($core.String value) => $_setString(4, value);
  @$pb.TagNumber(5)
  $core.bool hasPaymentStatus() => $_has(4);
  @$pb.TagNumber(5)
  void clearPaymentStatus() => $_clearField(5);

  @$pb.TagNumber(6)
  $core.String get orderStatus => $_getSZ(5);
  @$pb.TagNumber(6)
  set orderStatus($core.String value) => $_setString(5, value);
  @$pb.TagNumber(6)
  $core.bool hasOrderStatus() => $_has(5);
  @$pb.TagNumber(6)
  void clearOrderStatus() => $_clearField(6);

  @$pb.TagNumber(7)
  $core.String get transactionId => $_getSZ(6);
  @$pb.TagNumber(7)
  set transactionId($core.String value) => $_setString(6, value);
  @$pb.TagNumber(7)
  $core.bool hasTransactionId() => $_has(6);
  @$pb.TagNumber(7)
  void clearTransactionId() => $_clearField(7);

  @$pb.TagNumber(8)
  $core.String get createdAt => $_getSZ(7);
  @$pb.TagNumber(8)
  set createdAt($core.String value) => $_setString(7, value);
  @$pb.TagNumber(8)
  $core.bool hasCreatedAt() => $_has(7);
  @$pb.TagNumber(8)
  void clearCreatedAt() => $_clearField(8);

  @$pb.TagNumber(9)
  $core.String get userName => $_getSZ(8);
  @$pb.TagNumber(9)
  set userName($core.String value) => $_setString(8, value);
  @$pb.TagNumber(9)
  $core.bool hasUserName() => $_has(8);
  @$pb.TagNumber(9)
  void clearUserName() => $_clearField(9);

  @$pb.TagNumber(10)
  $core.int get itemCount => $_getIZ(9);
  @$pb.TagNumber(10)
  set itemCount($core.int value) => $_setSignedInt32(9, value);
  @$pb.TagNumber(10)
  $core.bool hasItemCount() => $_has(9);
  @$pb.TagNumber(10)
  void clearItemCount() => $_clearField(10);
}

class SalesData extends $pb.GeneratedMessage {
  factory SalesData({
    $core.String? date,
    $core.double? sales,
  }) {
    final result = create();
    if (date != null) result.date = date;
    if (sales != null) result.sales = sales;
    return result;
  }

  SalesData._();

  factory SalesData.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      create()..mergeFromBuffer(data, registry);
  factory SalesData.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      create()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'SalesData',
      package: const $pb.PackageName(_omitMessageNames ? '' : 'quickcart'),
      createEmptyInstance: create)
    ..aOS(1, _omitFieldNames ? '' : 'date')
    ..a<$core.double>(2, _omitFieldNames ? '' : 'sales', $pb.PbFieldType.OD)
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  SalesData clone() => SalesData()..mergeFromMessage(this);
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  SalesData copyWith(void Function(SalesData) updates) =>
      super.copyWith((message) => updates(message as SalesData)) as SalesData;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  static SalesData create() => SalesData._();
  @$core.override
  SalesData createEmptyInstance() => create();
  static $pb.PbList<SalesData> createRepeated() => $pb.PbList<SalesData>();
  @$core.pragma('dart2js:noInline')
  static SalesData getDefault() =>
      _defaultInstance ??= $pb.GeneratedMessage.$_defaultFor<SalesData>(create);
  static SalesData? _defaultInstance;

  @$pb.TagNumber(1)
  $core.String get date => $_getSZ(0);
  @$pb.TagNumber(1)
  set date($core.String value) => $_setString(0, value);
  @$pb.TagNumber(1)
  $core.bool hasDate() => $_has(0);
  @$pb.TagNumber(1)
  void clearDate() => $_clearField(1);

  @$pb.TagNumber(2)
  $core.double get sales => $_getN(1);
  @$pb.TagNumber(2)
  set sales($core.double value) => $_setDouble(1, value);
  @$pb.TagNumber(2)
  $core.bool hasSales() => $_has(1);
  @$pb.TagNumber(2)
  void clearSales() => $_clearField(2);
}

class CategorySalesData extends $pb.GeneratedMessage {
  factory CategorySalesData({
    $core.String? category,
    $core.double? sales,
    $core.int? percentage,
  }) {
    final result = create();
    if (category != null) result.category = category;
    if (sales != null) result.sales = sales;
    if (percentage != null) result.percentage = percentage;
    return result;
  }

  CategorySalesData._();

  factory CategorySalesData.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      create()..mergeFromBuffer(data, registry);
  factory CategorySalesData.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      create()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'CategorySalesData',
      package: const $pb.PackageName(_omitMessageNames ? '' : 'quickcart'),
      createEmptyInstance: create)
    ..aOS(1, _omitFieldNames ? '' : 'category')
    ..a<$core.double>(2, _omitFieldNames ? '' : 'sales', $pb.PbFieldType.OD)
    ..a<$core.int>(3, _omitFieldNames ? '' : 'percentage', $pb.PbFieldType.O3)
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  CategorySalesData clone() => CategorySalesData()..mergeFromMessage(this);
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  CategorySalesData copyWith(void Function(CategorySalesData) updates) =>
      super.copyWith((message) => updates(message as CategorySalesData))
          as CategorySalesData;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  static CategorySalesData create() => CategorySalesData._();
  @$core.override
  CategorySalesData createEmptyInstance() => create();
  static $pb.PbList<CategorySalesData> createRepeated() =>
      $pb.PbList<CategorySalesData>();
  @$core.pragma('dart2js:noInline')
  static CategorySalesData getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<CategorySalesData>(create);
  static CategorySalesData? _defaultInstance;

  @$pb.TagNumber(1)
  $core.String get category => $_getSZ(0);
  @$pb.TagNumber(1)
  set category($core.String value) => $_setString(0, value);
  @$pb.TagNumber(1)
  $core.bool hasCategory() => $_has(0);
  @$pb.TagNumber(1)
  void clearCategory() => $_clearField(1);

  @$pb.TagNumber(2)
  $core.double get sales => $_getN(1);
  @$pb.TagNumber(2)
  set sales($core.double value) => $_setDouble(1, value);
  @$pb.TagNumber(2)
  $core.bool hasSales() => $_has(1);
  @$pb.TagNumber(2)
  void clearSales() => $_clearField(2);

  @$pb.TagNumber(3)
  $core.int get percentage => $_getIZ(2);
  @$pb.TagNumber(3)
  set percentage($core.int value) => $_setSignedInt32(2, value);
  @$pb.TagNumber(3)
  $core.bool hasPercentage() => $_has(2);
  @$pb.TagNumber(3)
  void clearPercentage() => $_clearField(3);
}

class OrderListResponse extends $pb.GeneratedMessage {
  factory OrderListResponse({
    $core.Iterable<Order>? orders,
  }) {
    final result = create();
    if (orders != null) result.orders.addAll(orders);
    return result;
  }

  OrderListResponse._();

  factory OrderListResponse.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      create()..mergeFromBuffer(data, registry);
  factory OrderListResponse.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      create()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'OrderListResponse',
      package: const $pb.PackageName(_omitMessageNames ? '' : 'quickcart'),
      createEmptyInstance: create)
    ..pc<Order>(1, _omitFieldNames ? '' : 'orders', $pb.PbFieldType.PM,
        subBuilder: Order.create)
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  OrderListResponse clone() => OrderListResponse()..mergeFromMessage(this);
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  OrderListResponse copyWith(void Function(OrderListResponse) updates) =>
      super.copyWith((message) => updates(message as OrderListResponse))
          as OrderListResponse;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  static OrderListResponse create() => OrderListResponse._();
  @$core.override
  OrderListResponse createEmptyInstance() => create();
  static $pb.PbList<OrderListResponse> createRepeated() =>
      $pb.PbList<OrderListResponse>();
  @$core.pragma('dart2js:noInline')
  static OrderListResponse getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<OrderListResponse>(create);
  static OrderListResponse? _defaultInstance;

  @$pb.TagNumber(1)
  $pb.PbList<Order> get orders => $_getList(0);
}

const $core.bool _omitFieldNames =
    $core.bool.fromEnvironment('protobuf.omit_field_names');
const $core.bool _omitMessageNames =
    $core.bool.fromEnvironment('protobuf.omit_message_names');
