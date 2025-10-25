// This is a generated file - do not edit.
//
// Generated from cart.proto.

// @dart = 3.3

// ignore_for_file: annotate_overrides, camel_case_types, comment_references
// ignore_for_file: constant_identifier_names
// ignore_for_file: curly_braces_in_flow_control_structures
// ignore_for_file: deprecated_member_use_from_same_package, library_prefixes
// ignore_for_file: non_constant_identifier_names, unused_import

import 'dart:convert' as $convert;
import 'dart:core' as $core;
import 'dart:typed_data' as $typed_data;

@$core.Deprecated('Use cartItemDescriptor instead')
const CartItem$json = {
  '1': 'CartItem',
  '2': [
    {'1': 'id', '3': 1, '4': 1, '5': 9, '10': 'id'},
    {'1': 'product_id', '3': 2, '4': 1, '5': 9, '10': 'productId'},
    {'1': 'variant_id', '3': 3, '4': 1, '5': 9, '10': 'variantId'},
    {'1': 'quantity', '3': 4, '4': 1, '5': 5, '10': 'quantity'},
    {'1': 'name', '3': 5, '4': 1, '5': 9, '10': 'name'},
    {'1': 'price', '3': 6, '4': 1, '5': 1, '10': 'price'},
    {'1': 'discount_price', '3': 7, '4': 1, '5': 1, '10': 'discountPrice'},
    {'1': 'image_url', '3': 8, '4': 1, '5': 9, '10': 'imageUrl'},
    {'1': 'size', '3': 9, '4': 1, '5': 9, '10': 'size'},
    {'1': 'color', '3': 10, '4': 1, '5': 9, '10': 'color'},
    {'1': 'price_adjustment', '3': 11, '4': 1, '5': 1, '10': 'priceAdjustment'},
    {'1': 'unit_price', '3': 12, '4': 1, '5': 1, '10': 'unitPrice'},
    {'1': 'total_price', '3': 13, '4': 1, '5': 1, '10': 'totalPrice'},
  ],
};

/// Descriptor for `CartItem`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List cartItemDescriptor = $convert.base64Decode(
    'CghDYXJ0SXRlbRIOCgJpZBgBIAEoCVICaWQSHQoKcHJvZHVjdF9pZBgCIAEoCVIJcHJvZHVjdE'
    'lkEh0KCnZhcmlhbnRfaWQYAyABKAlSCXZhcmlhbnRJZBIaCghxdWFudGl0eRgEIAEoBVIIcXVh'
    'bnRpdHkSEgoEbmFtZRgFIAEoCVIEbmFtZRIUCgVwcmljZRgGIAEoAVIFcHJpY2USJQoOZGlzY2'
    '91bnRfcHJpY2UYByABKAFSDWRpc2NvdW50UHJpY2USGwoJaW1hZ2VfdXJsGAggASgJUghpbWFn'
    'ZVVybBISCgRzaXplGAkgASgJUgRzaXplEhQKBWNvbG9yGAogASgJUgVjb2xvchIpChBwcmljZV'
    '9hZGp1c3RtZW50GAsgASgBUg9wcmljZUFkanVzdG1lbnQSHQoKdW5pdF9wcmljZRgMIAEoAVIJ'
    'dW5pdFByaWNlEh8KC3RvdGFsX3ByaWNlGA0gASgBUgp0b3RhbFByaWNl');

@$core.Deprecated('Use cartDescriptor instead')
const Cart$json = {
  '1': 'Cart',
  '2': [
    {'1': 'id', '3': 1, '4': 1, '5': 9, '10': 'id'},
    {'1': 'user_id', '3': 2, '4': 1, '5': 9, '10': 'userId'},
    {
      '1': 'items',
      '3': 3,
      '4': 3,
      '5': 11,
      '6': '.quickcart.CartItem',
      '10': 'items'
    },
    {'1': 'total', '3': 4, '4': 1, '5': 1, '10': 'total'},
    {'1': 'item_count', '3': 5, '4': 1, '5': 5, '10': 'itemCount'},
  ],
};

/// Descriptor for `Cart`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List cartDescriptor = $convert.base64Decode(
    'CgRDYXJ0Eg4KAmlkGAEgASgJUgJpZBIXCgd1c2VyX2lkGAIgASgJUgZ1c2VySWQSKQoFaXRlbX'
    'MYAyADKAsyEy5xdWlja2NhcnQuQ2FydEl0ZW1SBWl0ZW1zEhQKBXRvdGFsGAQgASgBUgV0b3Rh'
    'bBIdCgppdGVtX2NvdW50GAUgASgFUglpdGVtQ291bnQ=');

@$core.Deprecated('Use addToCartRequestDescriptor instead')
const AddToCartRequest$json = {
  '1': 'AddToCartRequest',
  '2': [
    {'1': 'product_id', '3': 1, '4': 1, '5': 9, '10': 'productId'},
    {'1': 'variant_id', '3': 2, '4': 1, '5': 9, '10': 'variantId'},
    {'1': 'quantity', '3': 3, '4': 1, '5': 5, '10': 'quantity'},
  ],
};

/// Descriptor for `AddToCartRequest`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List addToCartRequestDescriptor = $convert.base64Decode(
    'ChBBZGRUb0NhcnRSZXF1ZXN0Eh0KCnByb2R1Y3RfaWQYASABKAlSCXByb2R1Y3RJZBIdCgp2YX'
    'JpYW50X2lkGAIgASgJUgl2YXJpYW50SWQSGgoIcXVhbnRpdHkYAyABKAVSCHF1YW50aXR5');

@$core.Deprecated('Use updateCartItemRequestDescriptor instead')
const UpdateCartItemRequest$json = {
  '1': 'UpdateCartItemRequest',
  '2': [
    {'1': 'item_id', '3': 1, '4': 1, '5': 9, '10': 'itemId'},
    {'1': 'quantity', '3': 2, '4': 1, '5': 5, '10': 'quantity'},
  ],
};

/// Descriptor for `UpdateCartItemRequest`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List updateCartItemRequestDescriptor = $convert.base64Decode(
    'ChVVcGRhdGVDYXJ0SXRlbVJlcXVlc3QSFwoHaXRlbV9pZBgBIAEoCVIGaXRlbUlkEhoKCHF1YW'
    '50aXR5GAIgASgFUghxdWFudGl0eQ==');
