// This is a generated file - do not edit.
//
// Generated from product.proto.

// @dart = 3.3

// ignore_for_file: annotate_overrides, camel_case_types, comment_references
// ignore_for_file: constant_identifier_names
// ignore_for_file: curly_braces_in_flow_control_structures
// ignore_for_file: deprecated_member_use_from_same_package, library_prefixes
// ignore_for_file: non_constant_identifier_names, unused_import

import 'dart:convert' as $convert;
import 'dart:core' as $core;
import 'dart:typed_data' as $typed_data;

@$core.Deprecated('Use productDescriptor instead')
const Product$json = {
  '1': 'Product',
  '2': [
    {'1': 'id', '3': 1, '4': 1, '5': 9, '10': 'id'},
    {'1': 'name_en', '3': 2, '4': 1, '5': 9, '10': 'nameEn'},
    {'1': 'name_np', '3': 3, '4': 1, '5': 9, '10': 'nameNp'},
    {'1': 'description_en', '3': 4, '4': 1, '5': 9, '10': 'descriptionEn'},
    {'1': 'description_np', '3': 5, '4': 1, '5': 9, '10': 'descriptionNp'},
    {'1': 'price', '3': 6, '4': 1, '5': 1, '10': 'price'},
    {'1': 'discount_price', '3': 7, '4': 1, '5': 1, '10': 'discountPrice'},
    {'1': 'category_id', '3': 8, '4': 1, '5': 9, '10': 'categoryId'},
    {'1': 'stock_quantity', '3': 9, '4': 1, '5': 5, '10': 'stockQuantity'},
    {'1': 'is_featured', '3': 10, '4': 1, '5': 8, '10': 'isFeatured'},
    {'1': 'is_new_arrival', '3': 11, '4': 1, '5': 8, '10': 'isNewArrival'},
    {'1': 'is_best_deal', '3': 12, '4': 1, '5': 8, '10': 'isBestDeal'},
    {'1': 'is_top_rated', '3': 13, '4': 1, '5': 8, '10': 'isTopRated'},
    {'1': 'category_name_en', '3': 14, '4': 1, '5': 9, '10': 'categoryNameEn'},
    {'1': 'category_name_np', '3': 15, '4': 1, '5': 9, '10': 'categoryNameNp'},
    {
      '1': 'images',
      '3': 16,
      '4': 3,
      '5': 11,
      '6': '.quickcart.ProductImage',
      '10': 'images'
    },
    {
      '1': 'variants',
      '3': 17,
      '4': 3,
      '5': 11,
      '6': '.quickcart.ProductVariant',
      '10': 'variants'
    },
    {'1': 'created_at', '3': 18, '4': 1, '5': 9, '10': 'createdAt'},
    {'1': 'updated_at', '3': 19, '4': 1, '5': 9, '10': 'updatedAt'},
    {'1': 'average_rating', '3': 20, '4': 1, '5': 1, '10': 'averageRating'},
    {'1': 'review_count', '3': 21, '4': 1, '5': 5, '10': 'reviewCount'},
  ],
};

/// Descriptor for `Product`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List productDescriptor = $convert.base64Decode(
    'CgdQcm9kdWN0Eg4KAmlkGAEgASgJUgJpZBIXCgduYW1lX2VuGAIgASgJUgZuYW1lRW4SFwoHbm'
    'FtZV9ucBgDIAEoCVIGbmFtZU5wEiUKDmRlc2NyaXB0aW9uX2VuGAQgASgJUg1kZXNjcmlwdGlv'
    'bkVuEiUKDmRlc2NyaXB0aW9uX25wGAUgASgJUg1kZXNjcmlwdGlvbk5wEhQKBXByaWNlGAYgAS'
    'gBUgVwcmljZRIlCg5kaXNjb3VudF9wcmljZRgHIAEoAVINZGlzY291bnRQcmljZRIfCgtjYXRl'
    'Z29yeV9pZBgIIAEoCVIKY2F0ZWdvcnlJZBIlCg5zdG9ja19xdWFudGl0eRgJIAEoBVINc3RvY2'
    'tRdWFudGl0eRIfCgtpc19mZWF0dXJlZBgKIAEoCFIKaXNGZWF0dXJlZBIkCg5pc19uZXdfYXJy'
    'aXZhbBgLIAEoCFIMaXNOZXdBcnJpdmFsEiAKDGlzX2Jlc3RfZGVhbBgMIAEoCFIKaXNCZXN0RG'
    'VhbBIgCgxpc190b3BfcmF0ZWQYDSABKAhSCmlzVG9wUmF0ZWQSKAoQY2F0ZWdvcnlfbmFtZV9l'
    'bhgOIAEoCVIOY2F0ZWdvcnlOYW1lRW4SKAoQY2F0ZWdvcnlfbmFtZV9ucBgPIAEoCVIOY2F0ZW'
    'dvcnlOYW1lTnASLwoGaW1hZ2VzGBAgAygLMhcucXVpY2tjYXJ0LlByb2R1Y3RJbWFnZVIGaW1h'
    'Z2VzEjUKCHZhcmlhbnRzGBEgAygLMhkucXVpY2tjYXJ0LlByb2R1Y3RWYXJpYW50Ugh2YXJpYW'
    '50cxIdCgpjcmVhdGVkX2F0GBIgASgJUgljcmVhdGVkQXQSHQoKdXBkYXRlZF9hdBgTIAEoCVIJ'
    'dXBkYXRlZEF0EiUKDmF2ZXJhZ2VfcmF0aW5nGBQgASgBUg1hdmVyYWdlUmF0aW5nEiEKDHJldm'
    'lld19jb3VudBgVIAEoBVILcmV2aWV3Q291bnQ=');

@$core.Deprecated('Use productImageDescriptor instead')
const ProductImage$json = {
  '1': 'ProductImage',
  '2': [
    {'1': 'id', '3': 1, '4': 1, '5': 9, '10': 'id'},
    {'1': 'product_id', '3': 2, '4': 1, '5': 9, '10': 'productId'},
    {'1': 'image_url', '3': 3, '4': 1, '5': 9, '10': 'imageUrl'},
    {'1': 'is_primary', '3': 4, '4': 1, '5': 8, '10': 'isPrimary'},
  ],
};

/// Descriptor for `ProductImage`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List productImageDescriptor = $convert.base64Decode(
    'CgxQcm9kdWN0SW1hZ2USDgoCaWQYASABKAlSAmlkEh0KCnByb2R1Y3RfaWQYAiABKAlSCXByb2'
    'R1Y3RJZBIbCglpbWFnZV91cmwYAyABKAlSCGltYWdlVXJsEh0KCmlzX3ByaW1hcnkYBCABKAhS'
    'CWlzUHJpbWFyeQ==');

@$core.Deprecated('Use productVariantDescriptor instead')
const ProductVariant$json = {
  '1': 'ProductVariant',
  '2': [
    {'1': 'id', '3': 1, '4': 1, '5': 9, '10': 'id'},
    {'1': 'product_id', '3': 2, '4': 1, '5': 9, '10': 'productId'},
    {'1': 'size', '3': 3, '4': 1, '5': 9, '10': 'size'},
    {'1': 'color', '3': 4, '4': 1, '5': 9, '10': 'color'},
    {'1': 'price_adjustment', '3': 5, '4': 1, '5': 1, '10': 'priceAdjustment'},
    {'1': 'stock_quantity', '3': 6, '4': 1, '5': 5, '10': 'stockQuantity'},
  ],
};

/// Descriptor for `ProductVariant`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List productVariantDescriptor = $convert.base64Decode(
    'Cg5Qcm9kdWN0VmFyaWFudBIOCgJpZBgBIAEoCVICaWQSHQoKcHJvZHVjdF9pZBgCIAEoCVIJcH'
    'JvZHVjdElkEhIKBHNpemUYAyABKAlSBHNpemUSFAoFY29sb3IYBCABKAlSBWNvbG9yEikKEHBy'
    'aWNlX2FkanVzdG1lbnQYBSABKAFSD3ByaWNlQWRqdXN0bWVudBIlCg5zdG9ja19xdWFudGl0eR'
    'gGIAEoBVINc3RvY2tRdWFudGl0eQ==');

@$core.Deprecated('Use productListResponseDescriptor instead')
const ProductListResponse$json = {
  '1': 'ProductListResponse',
  '2': [
    {
      '1': 'products',
      '3': 1,
      '4': 3,
      '5': 11,
      '6': '.quickcart.Product',
      '10': 'products'
    },
    {'1': 'total', '3': 2, '4': 1, '5': 5, '10': 'total'},
    {'1': 'page', '3': 3, '4': 1, '5': 5, '10': 'page'},
    {'1': 'pages', '3': 4, '4': 1, '5': 5, '10': 'pages'},
  ],
};

/// Descriptor for `ProductListResponse`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List productListResponseDescriptor = $convert.base64Decode(
    'ChNQcm9kdWN0TGlzdFJlc3BvbnNlEi4KCHByb2R1Y3RzGAEgAygLMhIucXVpY2tjYXJ0LlByb2'
    'R1Y3RSCHByb2R1Y3RzEhQKBXRvdGFsGAIgASgFUgV0b3RhbBISCgRwYWdlGAMgASgFUgRwYWdl'
    'EhQKBXBhZ2VzGAQgASgFUgVwYWdlcw==');

@$core.Deprecated('Use productSearchRequestDescriptor instead')
const ProductSearchRequest$json = {
  '1': 'ProductSearchRequest',
  '2': [
    {'1': 'query', '3': 1, '4': 1, '5': 9, '10': 'query'},
    {'1': 'language', '3': 2, '4': 1, '5': 9, '10': 'language'},
    {'1': 'category_id', '3': 3, '4': 1, '5': 9, '10': 'categoryId'},
    {'1': 'min_price', '3': 4, '4': 1, '5': 1, '10': 'minPrice'},
    {'1': 'max_price', '3': 5, '4': 1, '5': 1, '10': 'maxPrice'},
    {'1': 'sort_by', '3': 6, '4': 1, '5': 9, '10': 'sortBy'},
    {'1': 'limit', '3': 7, '4': 1, '5': 5, '10': 'limit'},
    {'1': 'page', '3': 8, '4': 1, '5': 5, '10': 'page'},
  ],
};

/// Descriptor for `ProductSearchRequest`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List productSearchRequestDescriptor = $convert.base64Decode(
    'ChRQcm9kdWN0U2VhcmNoUmVxdWVzdBIUCgVxdWVyeRgBIAEoCVIFcXVlcnkSGgoIbGFuZ3VhZ2'
    'UYAiABKAlSCGxhbmd1YWdlEh8KC2NhdGVnb3J5X2lkGAMgASgJUgpjYXRlZ29yeUlkEhsKCW1p'
    'bl9wcmljZRgEIAEoAVIIbWluUHJpY2USGwoJbWF4X3ByaWNlGAUgASgBUghtYXhQcmljZRIXCg'
    'dzb3J0X2J5GAYgASgJUgZzb3J0QnkSFAoFbGltaXQYByABKAVSBWxpbWl0EhIKBHBhZ2UYCCAB'
    'KAVSBHBhZ2U=');
