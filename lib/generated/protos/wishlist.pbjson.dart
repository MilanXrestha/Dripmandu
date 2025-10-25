// This is a generated file - do not edit.
//
// Generated from wishlist.proto.

// @dart = 3.3

// ignore_for_file: annotate_overrides, camel_case_types, comment_references
// ignore_for_file: constant_identifier_names
// ignore_for_file: curly_braces_in_flow_control_structures
// ignore_for_file: deprecated_member_use_from_same_package, library_prefixes
// ignore_for_file: non_constant_identifier_names, unused_import

import 'dart:convert' as $convert;
import 'dart:core' as $core;
import 'dart:typed_data' as $typed_data;

@$core.Deprecated('Use wishlistItemDescriptor instead')
const WishlistItem$json = {
  '1': 'WishlistItem',
  '2': [
    {'1': 'id', '3': 1, '4': 1, '5': 9, '10': 'id'},
    {'1': 'product_id', '3': 2, '4': 1, '5': 9, '10': 'productId'},
    {'1': 'name', '3': 3, '4': 1, '5': 9, '10': 'name'},
    {'1': 'price', '3': 4, '4': 1, '5': 1, '10': 'price'},
    {'1': 'discount_price', '3': 5, '4': 1, '5': 1, '10': 'discountPrice'},
    {'1': 'image_url', '3': 6, '4': 1, '5': 9, '10': 'imageUrl'},
  ],
};

/// Descriptor for `WishlistItem`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List wishlistItemDescriptor = $convert.base64Decode(
    'CgxXaXNobGlzdEl0ZW0SDgoCaWQYASABKAlSAmlkEh0KCnByb2R1Y3RfaWQYAiABKAlSCXByb2'
    'R1Y3RJZBISCgRuYW1lGAMgASgJUgRuYW1lEhQKBXByaWNlGAQgASgBUgVwcmljZRIlCg5kaXNj'
    'b3VudF9wcmljZRgFIAEoAVINZGlzY291bnRQcmljZRIbCglpbWFnZV91cmwYBiABKAlSCGltYW'
    'dlVXJs');

@$core.Deprecated('Use wishlistDescriptor instead')
const Wishlist$json = {
  '1': 'Wishlist',
  '2': [
    {'1': 'id', '3': 1, '4': 1, '5': 9, '10': 'id'},
    {'1': 'user_id', '3': 2, '4': 1, '5': 9, '10': 'userId'},
    {
      '1': 'items',
      '3': 3,
      '4': 3,
      '5': 11,
      '6': '.quickcart.WishlistItem',
      '10': 'items'
    },
    {'1': 'item_count', '3': 4, '4': 1, '5': 5, '10': 'itemCount'},
  ],
};

/// Descriptor for `Wishlist`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List wishlistDescriptor = $convert.base64Decode(
    'CghXaXNobGlzdBIOCgJpZBgBIAEoCVICaWQSFwoHdXNlcl9pZBgCIAEoCVIGdXNlcklkEi0KBW'
    'l0ZW1zGAMgAygLMhcucXVpY2tjYXJ0Lldpc2hsaXN0SXRlbVIFaXRlbXMSHQoKaXRlbV9jb3Vu'
    'dBgEIAEoBVIJaXRlbUNvdW50');

@$core.Deprecated('Use addToWishlistRequestDescriptor instead')
const AddToWishlistRequest$json = {
  '1': 'AddToWishlistRequest',
  '2': [
    {'1': 'product_id', '3': 1, '4': 1, '5': 9, '10': 'productId'},
  ],
};

/// Descriptor for `AddToWishlistRequest`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List addToWishlistRequestDescriptor = $convert.base64Decode(
    'ChRBZGRUb1dpc2hsaXN0UmVxdWVzdBIdCgpwcm9kdWN0X2lkGAEgASgJUglwcm9kdWN0SWQ=');
