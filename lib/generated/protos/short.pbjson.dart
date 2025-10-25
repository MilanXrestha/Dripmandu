// This is a generated file - do not edit.
//
// Generated from short.proto.

// @dart = 3.3

// ignore_for_file: annotate_overrides, camel_case_types, comment_references
// ignore_for_file: constant_identifier_names
// ignore_for_file: curly_braces_in_flow_control_structures
// ignore_for_file: deprecated_member_use_from_same_package, library_prefixes
// ignore_for_file: non_constant_identifier_names, unused_import

import 'dart:convert' as $convert;
import 'dart:core' as $core;
import 'dart:typed_data' as $typed_data;

@$core.Deprecated('Use shortDescriptor instead')
const Short$json = {
  '1': 'Short',
  '2': [
    {'1': 'id', '3': 1, '4': 1, '5': 9, '10': 'id'},
    {'1': 'title_en', '3': 2, '4': 1, '5': 9, '10': 'titleEn'},
    {'1': 'title_np', '3': 3, '4': 1, '5': 9, '10': 'titleNp'},
    {'1': 'description_en', '3': 4, '4': 1, '5': 9, '10': 'descriptionEn'},
    {'1': 'description_np', '3': 5, '4': 1, '5': 9, '10': 'descriptionNp'},
    {'1': 'title', '3': 6, '4': 1, '5': 9, '10': 'title'},
    {'1': 'description', '3': 7, '4': 1, '5': 9, '10': 'description'},
    {'1': 'video_url', '3': 8, '4': 1, '5': 9, '10': 'videoUrl'},
    {'1': 'thumbnail_url', '3': 9, '4': 1, '5': 9, '10': 'thumbnailUrl'},
    {'1': 'view_count', '3': 10, '4': 1, '5': 5, '10': 'viewCount'},
    {'1': 'like_count', '3': 11, '4': 1, '5': 5, '10': 'likeCount'},
    {'1': 'created_at', '3': 12, '4': 1, '5': 9, '10': 'createdAt'},
    {'1': 'updated_at', '3': 13, '4': 1, '5': 9, '10': 'updatedAt'},
    {'1': 'product_id', '3': 14, '4': 1, '5': 9, '10': 'productId'},
    {'1': 'product_name', '3': 15, '4': 1, '5': 9, '10': 'productName'},
    {'1': 'price', '3': 16, '4': 1, '5': 1, '10': 'price'},
    {'1': 'discount_price', '3': 17, '4': 1, '5': 1, '10': 'discountPrice'},
    {'1': 'product_image', '3': 18, '4': 1, '5': 9, '10': 'productImage'},
    {'1': 'user_liked', '3': 19, '4': 1, '5': 8, '10': 'userLiked'},
  ],
};

/// Descriptor for `Short`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List shortDescriptor = $convert.base64Decode(
    'CgVTaG9ydBIOCgJpZBgBIAEoCVICaWQSGQoIdGl0bGVfZW4YAiABKAlSB3RpdGxlRW4SGQoIdG'
    'l0bGVfbnAYAyABKAlSB3RpdGxlTnASJQoOZGVzY3JpcHRpb25fZW4YBCABKAlSDWRlc2NyaXB0'
    'aW9uRW4SJQoOZGVzY3JpcHRpb25fbnAYBSABKAlSDWRlc2NyaXB0aW9uTnASFAoFdGl0bGUYBi'
    'ABKAlSBXRpdGxlEiAKC2Rlc2NyaXB0aW9uGAcgASgJUgtkZXNjcmlwdGlvbhIbCgl2aWRlb191'
    'cmwYCCABKAlSCHZpZGVvVXJsEiMKDXRodW1ibmFpbF91cmwYCSABKAlSDHRodW1ibmFpbFVybB'
    'IdCgp2aWV3X2NvdW50GAogASgFUgl2aWV3Q291bnQSHQoKbGlrZV9jb3VudBgLIAEoBVIJbGlr'
    'ZUNvdW50Eh0KCmNyZWF0ZWRfYXQYDCABKAlSCWNyZWF0ZWRBdBIdCgp1cGRhdGVkX2F0GA0gAS'
    'gJUgl1cGRhdGVkQXQSHQoKcHJvZHVjdF9pZBgOIAEoCVIJcHJvZHVjdElkEiEKDHByb2R1Y3Rf'
    'bmFtZRgPIAEoCVILcHJvZHVjdE5hbWUSFAoFcHJpY2UYECABKAFSBXByaWNlEiUKDmRpc2NvdW'
    '50X3ByaWNlGBEgASgBUg1kaXNjb3VudFByaWNlEiMKDXByb2R1Y3RfaW1hZ2UYEiABKAlSDHBy'
    'b2R1Y3RJbWFnZRIdCgp1c2VyX2xpa2VkGBMgASgIUgl1c2VyTGlrZWQ=');

@$core.Deprecated('Use shortListResponseDescriptor instead')
const ShortListResponse$json = {
  '1': 'ShortListResponse',
  '2': [
    {
      '1': 'shorts',
      '3': 1,
      '4': 3,
      '5': 11,
      '6': '.quickcart.Short',
      '10': 'shorts'
    },
    {'1': 'total', '3': 2, '4': 1, '5': 5, '10': 'total'},
    {'1': 'page', '3': 3, '4': 1, '5': 5, '10': 'page'},
    {'1': 'pages', '3': 4, '4': 1, '5': 5, '10': 'pages'},
  ],
};

/// Descriptor for `ShortListResponse`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List shortListResponseDescriptor = $convert.base64Decode(
    'ChFTaG9ydExpc3RSZXNwb25zZRIoCgZzaG9ydHMYASADKAsyEC5xdWlja2NhcnQuU2hvcnRSBn'
    'Nob3J0cxIUCgV0b3RhbBgCIAEoBVIFdG90YWwSEgoEcGFnZRgDIAEoBVIEcGFnZRIUCgVwYWdl'
    'cxgEIAEoBVIFcGFnZXM=');

@$core.Deprecated('Use likeResponseDescriptor instead')
const LikeResponse$json = {
  '1': 'LikeResponse',
  '2': [
    {'1': 'liked', '3': 1, '4': 1, '5': 8, '10': 'liked'},
    {'1': 'like_count', '3': 2, '4': 1, '5': 5, '10': 'likeCount'},
  ],
};

/// Descriptor for `LikeResponse`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List likeResponseDescriptor = $convert.base64Decode(
    'CgxMaWtlUmVzcG9uc2USFAoFbGlrZWQYASABKAhSBWxpa2VkEh0KCmxpa2VfY291bnQYAiABKA'
    'VSCWxpa2VDb3VudA==');
