// This is a generated file - do not edit.
//
// Generated from order.proto.

// @dart = 3.3

// ignore_for_file: annotate_overrides, camel_case_types, comment_references
// ignore_for_file: constant_identifier_names
// ignore_for_file: curly_braces_in_flow_control_structures
// ignore_for_file: deprecated_member_use_from_same_package, library_prefixes
// ignore_for_file: non_constant_identifier_names, unused_import

import 'dart:convert' as $convert;
import 'dart:core' as $core;
import 'dart:typed_data' as $typed_data;

@$core.Deprecated('Use orderDescriptor instead')
const Order$json = {
  '1': 'Order',
  '2': [
    {'1': 'id', '3': 1, '4': 1, '5': 9, '10': 'id'},
    {'1': 'user_id', '3': 2, '4': 1, '5': 9, '10': 'userId'},
    {'1': 'total_amount', '3': 3, '4': 1, '5': 1, '10': 'totalAmount'},
    {'1': 'payment_method', '3': 4, '4': 1, '5': 9, '10': 'paymentMethod'},
    {'1': 'payment_status', '3': 5, '4': 1, '5': 9, '10': 'paymentStatus'},
    {'1': 'order_status', '3': 6, '4': 1, '5': 9, '10': 'orderStatus'},
    {'1': 'transaction_id', '3': 7, '4': 1, '5': 9, '10': 'transactionId'},
    {
      '1': 'shipping_address_id',
      '3': 8,
      '4': 1,
      '5': 9,
      '10': 'shippingAddressId'
    },
    {'1': 'created_at', '3': 9, '4': 1, '5': 9, '10': 'createdAt'},
    {'1': 'updated_at', '3': 10, '4': 1, '5': 9, '10': 'updatedAt'},
    {
      '1': 'items',
      '3': 11,
      '4': 3,
      '5': 11,
      '6': '.quickcart.OrderItem',
      '10': 'items'
    },
    {
      '1': 'shipping_address',
      '3': 12,
      '4': 1,
      '5': 11,
      '6': '.quickcart.Address',
      '10': 'shippingAddress'
    },
    {
      '1': 'display_order_number',
      '3': 13,
      '4': 1,
      '5': 9,
      '10': 'displayOrderNumber'
    },
  ],
};

/// Descriptor for `Order`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List orderDescriptor = $convert.base64Decode(
    'CgVPcmRlchIOCgJpZBgBIAEoCVICaWQSFwoHdXNlcl9pZBgCIAEoCVIGdXNlcklkEiEKDHRvdG'
    'FsX2Ftb3VudBgDIAEoAVILdG90YWxBbW91bnQSJQoOcGF5bWVudF9tZXRob2QYBCABKAlSDXBh'
    'eW1lbnRNZXRob2QSJQoOcGF5bWVudF9zdGF0dXMYBSABKAlSDXBheW1lbnRTdGF0dXMSIQoMb3'
    'JkZXJfc3RhdHVzGAYgASgJUgtvcmRlclN0YXR1cxIlCg50cmFuc2FjdGlvbl9pZBgHIAEoCVIN'
    'dHJhbnNhY3Rpb25JZBIuChNzaGlwcGluZ19hZGRyZXNzX2lkGAggASgJUhFzaGlwcGluZ0FkZH'
    'Jlc3NJZBIdCgpjcmVhdGVkX2F0GAkgASgJUgljcmVhdGVkQXQSHQoKdXBkYXRlZF9hdBgKIAEo'
    'CVIJdXBkYXRlZEF0EioKBWl0ZW1zGAsgAygLMhQucXVpY2tjYXJ0Lk9yZGVySXRlbVIFaXRlbX'
    'MSPQoQc2hpcHBpbmdfYWRkcmVzcxgMIAEoCzISLnF1aWNrY2FydC5BZGRyZXNzUg9zaGlwcGlu'
    'Z0FkZHJlc3MSMAoUZGlzcGxheV9vcmRlcl9udW1iZXIYDSABKAlSEmRpc3BsYXlPcmRlck51bW'
    'Jlcg==');

@$core.Deprecated('Use orderItemDescriptor instead')
const OrderItem$json = {
  '1': 'OrderItem',
  '2': [
    {'1': 'id', '3': 1, '4': 1, '5': 9, '10': 'id'},
    {'1': 'order_id', '3': 2, '4': 1, '5': 9, '10': 'orderId'},
    {'1': 'product_id', '3': 3, '4': 1, '5': 9, '10': 'productId'},
    {'1': 'variant_id', '3': 4, '4': 1, '5': 9, '10': 'variantId'},
    {'1': 'product_name', '3': 5, '4': 1, '5': 9, '10': 'productName'},
    {'1': 'unit_price', '3': 6, '4': 1, '5': 1, '10': 'unitPrice'},
    {'1': 'quantity', '3': 7, '4': 1, '5': 5, '10': 'quantity'},
    {'1': 'total_price', '3': 8, '4': 1, '5': 1, '10': 'totalPrice'},
    {'1': 'image_url', '3': 9, '4': 1, '5': 9, '10': 'imageUrl'},
    {'1': 'size', '3': 10, '4': 1, '5': 9, '10': 'size'},
    {'1': 'color', '3': 11, '4': 1, '5': 9, '10': 'color'},
  ],
};

/// Descriptor for `OrderItem`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List orderItemDescriptor = $convert.base64Decode(
    'CglPcmRlckl0ZW0SDgoCaWQYASABKAlSAmlkEhkKCG9yZGVyX2lkGAIgASgJUgdvcmRlcklkEh'
    '0KCnByb2R1Y3RfaWQYAyABKAlSCXByb2R1Y3RJZBIdCgp2YXJpYW50X2lkGAQgASgJUgl2YXJp'
    'YW50SWQSIQoMcHJvZHVjdF9uYW1lGAUgASgJUgtwcm9kdWN0TmFtZRIdCgp1bml0X3ByaWNlGA'
    'YgASgBUgl1bml0UHJpY2USGgoIcXVhbnRpdHkYByABKAVSCHF1YW50aXR5Eh8KC3RvdGFsX3By'
    'aWNlGAggASgBUgp0b3RhbFByaWNlEhsKCWltYWdlX3VybBgJIAEoCVIIaW1hZ2VVcmwSEgoEc2'
    'l6ZRgKIAEoCVIEc2l6ZRIUCgVjb2xvchgLIAEoCVIFY29sb3I=');

@$core.Deprecated('Use createOrderRequestDescriptor instead')
const CreateOrderRequest$json = {
  '1': 'CreateOrderRequest',
  '2': [
    {
      '1': 'shipping_address_id',
      '3': 1,
      '4': 1,
      '5': 9,
      '10': 'shippingAddressId'
    },
    {'1': 'payment_method', '3': 2, '4': 1, '5': 9, '10': 'paymentMethod'},
  ],
};

/// Descriptor for `CreateOrderRequest`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List createOrderRequestDescriptor = $convert.base64Decode(
    'ChJDcmVhdGVPcmRlclJlcXVlc3QSLgoTc2hpcHBpbmdfYWRkcmVzc19pZBgBIAEoCVIRc2hpcH'
    'BpbmdBZGRyZXNzSWQSJQoOcGF5bWVudF9tZXRob2QYAiABKAlSDXBheW1lbnRNZXRob2Q=');

@$core.Deprecated('Use orderStatusUpdateRequestDescriptor instead')
const OrderStatusUpdateRequest$json = {
  '1': 'OrderStatusUpdateRequest',
  '2': [
    {'1': 'status', '3': 1, '4': 1, '5': 9, '10': 'status'},
  ],
};

/// Descriptor for `OrderStatusUpdateRequest`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List orderStatusUpdateRequestDescriptor =
    $convert.base64Decode(
        'ChhPcmRlclN0YXR1c1VwZGF0ZVJlcXVlc3QSFgoGc3RhdHVzGAEgASgJUgZzdGF0dXM=');

@$core.Deprecated('Use orderStatisticsDescriptor instead')
const OrderStatistics$json = {
  '1': 'OrderStatistics',
  '2': [
    {'1': 'user_count', '3': 1, '4': 1, '5': 5, '10': 'userCount'},
    {'1': 'product_count', '3': 2, '4': 1, '5': 5, '10': 'productCount'},
    {'1': 'order_count', '3': 3, '4': 1, '5': 5, '10': 'orderCount'},
    {'1': 'revenue', '3': 4, '4': 1, '5': 1, '10': 'revenue'},
    {
      '1': 'order_status_counts',
      '3': 5,
      '4': 1,
      '5': 11,
      '6': '.quickcart.OrderStatusCounts',
      '10': 'orderStatusCounts'
    },
    {
      '1': 'recent_orders',
      '3': 6,
      '4': 3,
      '5': 11,
      '6': '.quickcart.RecentOrder',
      '10': 'recentOrders'
    },
    {
      '1': 'sales_data',
      '3': 7,
      '4': 3,
      '5': 11,
      '6': '.quickcart.SalesData',
      '10': 'salesData'
    },
    {
      '1': 'category_data',
      '3': 8,
      '4': 3,
      '5': 11,
      '6': '.quickcart.CategorySalesData',
      '10': 'categoryData'
    },
  ],
};

/// Descriptor for `OrderStatistics`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List orderStatisticsDescriptor = $convert.base64Decode(
    'Cg9PcmRlclN0YXRpc3RpY3MSHQoKdXNlcl9jb3VudBgBIAEoBVIJdXNlckNvdW50EiMKDXByb2'
    'R1Y3RfY291bnQYAiABKAVSDHByb2R1Y3RDb3VudBIfCgtvcmRlcl9jb3VudBgDIAEoBVIKb3Jk'
    'ZXJDb3VudBIYCgdyZXZlbnVlGAQgASgBUgdyZXZlbnVlEkwKE29yZGVyX3N0YXR1c19jb3VudH'
    'MYBSABKAsyHC5xdWlja2NhcnQuT3JkZXJTdGF0dXNDb3VudHNSEW9yZGVyU3RhdHVzQ291bnRz'
    'EjsKDXJlY2VudF9vcmRlcnMYBiADKAsyFi5xdWlja2NhcnQuUmVjZW50T3JkZXJSDHJlY2VudE'
    '9yZGVycxIzCgpzYWxlc19kYXRhGAcgAygLMhQucXVpY2tjYXJ0LlNhbGVzRGF0YVIJc2FsZXNE'
    'YXRhEkEKDWNhdGVnb3J5X2RhdGEYCCADKAsyHC5xdWlja2NhcnQuQ2F0ZWdvcnlTYWxlc0RhdG'
    'FSDGNhdGVnb3J5RGF0YQ==');

@$core.Deprecated('Use orderStatusCountsDescriptor instead')
const OrderStatusCounts$json = {
  '1': 'OrderStatusCounts',
  '2': [
    {'1': 'pending', '3': 1, '4': 1, '5': 5, '10': 'pending'},
    {'1': 'processing', '3': 2, '4': 1, '5': 5, '10': 'processing'},
    {'1': 'shipped', '3': 3, '4': 1, '5': 5, '10': 'shipped'},
    {'1': 'delivered', '3': 4, '4': 1, '5': 5, '10': 'delivered'},
    {'1': 'cancelled', '3': 5, '4': 1, '5': 5, '10': 'cancelled'},
    {'1': 'returned', '3': 6, '4': 1, '5': 5, '10': 'returned'},
    {'1': 'refunded', '3': 7, '4': 1, '5': 5, '10': 'refunded'},
  ],
};

/// Descriptor for `OrderStatusCounts`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List orderStatusCountsDescriptor = $convert.base64Decode(
    'ChFPcmRlclN0YXR1c0NvdW50cxIYCgdwZW5kaW5nGAEgASgFUgdwZW5kaW5nEh4KCnByb2Nlc3'
    'NpbmcYAiABKAVSCnByb2Nlc3NpbmcSGAoHc2hpcHBlZBgDIAEoBVIHc2hpcHBlZBIcCglkZWxp'
    'dmVyZWQYBCABKAVSCWRlbGl2ZXJlZBIcCgljYW5jZWxsZWQYBSABKAVSCWNhbmNlbGxlZBIaCg'
    'hyZXR1cm5lZBgGIAEoBVIIcmV0dXJuZWQSGgoIcmVmdW5kZWQYByABKAVSCHJlZnVuZGVk');

@$core.Deprecated('Use recentOrderDescriptor instead')
const RecentOrder$json = {
  '1': 'RecentOrder',
  '2': [
    {'1': 'id', '3': 1, '4': 1, '5': 9, '10': 'id'},
    {'1': 'user_id', '3': 2, '4': 1, '5': 9, '10': 'userId'},
    {'1': 'total_amount', '3': 3, '4': 1, '5': 1, '10': 'totalAmount'},
    {'1': 'payment_method', '3': 4, '4': 1, '5': 9, '10': 'paymentMethod'},
    {'1': 'payment_status', '3': 5, '4': 1, '5': 9, '10': 'paymentStatus'},
    {'1': 'order_status', '3': 6, '4': 1, '5': 9, '10': 'orderStatus'},
    {'1': 'transaction_id', '3': 7, '4': 1, '5': 9, '10': 'transactionId'},
    {'1': 'created_at', '3': 8, '4': 1, '5': 9, '10': 'createdAt'},
    {'1': 'user_name', '3': 9, '4': 1, '5': 9, '10': 'userName'},
    {'1': 'item_count', '3': 10, '4': 1, '5': 5, '10': 'itemCount'},
  ],
};

/// Descriptor for `RecentOrder`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List recentOrderDescriptor = $convert.base64Decode(
    'CgtSZWNlbnRPcmRlchIOCgJpZBgBIAEoCVICaWQSFwoHdXNlcl9pZBgCIAEoCVIGdXNlcklkEi'
    'EKDHRvdGFsX2Ftb3VudBgDIAEoAVILdG90YWxBbW91bnQSJQoOcGF5bWVudF9tZXRob2QYBCAB'
    'KAlSDXBheW1lbnRNZXRob2QSJQoOcGF5bWVudF9zdGF0dXMYBSABKAlSDXBheW1lbnRTdGF0dX'
    'MSIQoMb3JkZXJfc3RhdHVzGAYgASgJUgtvcmRlclN0YXR1cxIlCg50cmFuc2FjdGlvbl9pZBgH'
    'IAEoCVINdHJhbnNhY3Rpb25JZBIdCgpjcmVhdGVkX2F0GAggASgJUgljcmVhdGVkQXQSGwoJdX'
    'Nlcl9uYW1lGAkgASgJUgh1c2VyTmFtZRIdCgppdGVtX2NvdW50GAogASgFUglpdGVtQ291bnQ=');

@$core.Deprecated('Use salesDataDescriptor instead')
const SalesData$json = {
  '1': 'SalesData',
  '2': [
    {'1': 'date', '3': 1, '4': 1, '5': 9, '10': 'date'},
    {'1': 'sales', '3': 2, '4': 1, '5': 1, '10': 'sales'},
  ],
};

/// Descriptor for `SalesData`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List salesDataDescriptor = $convert.base64Decode(
    'CglTYWxlc0RhdGESEgoEZGF0ZRgBIAEoCVIEZGF0ZRIUCgVzYWxlcxgCIAEoAVIFc2FsZXM=');

@$core.Deprecated('Use categorySalesDataDescriptor instead')
const CategorySalesData$json = {
  '1': 'CategorySalesData',
  '2': [
    {'1': 'category', '3': 1, '4': 1, '5': 9, '10': 'category'},
    {'1': 'sales', '3': 2, '4': 1, '5': 1, '10': 'sales'},
    {'1': 'percentage', '3': 3, '4': 1, '5': 5, '10': 'percentage'},
  ],
};

/// Descriptor for `CategorySalesData`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List categorySalesDataDescriptor = $convert.base64Decode(
    'ChFDYXRlZ29yeVNhbGVzRGF0YRIaCghjYXRlZ29yeRgBIAEoCVIIY2F0ZWdvcnkSFAoFc2FsZX'
    'MYAiABKAFSBXNhbGVzEh4KCnBlcmNlbnRhZ2UYAyABKAVSCnBlcmNlbnRhZ2U=');

@$core.Deprecated('Use orderListResponseDescriptor instead')
const OrderListResponse$json = {
  '1': 'OrderListResponse',
  '2': [
    {
      '1': 'orders',
      '3': 1,
      '4': 3,
      '5': 11,
      '6': '.quickcart.Order',
      '10': 'orders'
    },
  ],
};

/// Descriptor for `OrderListResponse`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List orderListResponseDescriptor = $convert.base64Decode(
    'ChFPcmRlckxpc3RSZXNwb25zZRIoCgZvcmRlcnMYASADKAsyEC5xdWlja2NhcnQuT3JkZXJSBm'
    '9yZGVycw==');
