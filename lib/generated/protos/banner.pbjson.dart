// This is a generated file - do not edit.
//
// Generated from banner.proto.

// @dart = 3.3

// ignore_for_file: annotate_overrides, camel_case_types, comment_references
// ignore_for_file: constant_identifier_names
// ignore_for_file: curly_braces_in_flow_control_structures
// ignore_for_file: deprecated_member_use_from_same_package, library_prefixes
// ignore_for_file: non_constant_identifier_names, unused_import

import 'dart:convert' as $convert;
import 'dart:core' as $core;
import 'dart:typed_data' as $typed_data;

@$core.Deprecated('Use bannerDescriptor instead')
const Banner$json = {
  '1': 'Banner',
  '2': [
    {'1': 'id', '3': 1, '4': 1, '5': 9, '10': 'id'},
    {'1': 'title_en', '3': 2, '4': 1, '5': 9, '10': 'titleEn'},
    {'1': 'title_np', '3': 3, '4': 1, '5': 9, '10': 'titleNp'},
    {'1': 'subtitle_en', '3': 4, '4': 1, '5': 9, '10': 'subtitleEn'},
    {'1': 'subtitle_np', '3': 5, '4': 1, '5': 9, '10': 'subtitleNp'},
    {'1': 'image_url', '3': 6, '4': 1, '5': 9, '10': 'imageUrl'},
    {'1': 'action_link', '3': 7, '4': 1, '5': 9, '10': 'actionLink'},
    {'1': 'display_order', '3': 8, '4': 1, '5': 5, '10': 'displayOrder'},
    {'1': 'is_active', '3': 9, '4': 1, '5': 8, '10': 'isActive'},
    {'1': 'created_at', '3': 10, '4': 1, '5': 9, '10': 'createdAt'},
    {'1': 'updated_at', '3': 11, '4': 1, '5': 9, '10': 'updatedAt'},
  ],
};

/// Descriptor for `Banner`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List bannerDescriptor = $convert.base64Decode(
    'CgZCYW5uZXISDgoCaWQYASABKAlSAmlkEhkKCHRpdGxlX2VuGAIgASgJUgd0aXRsZUVuEhkKCH'
    'RpdGxlX25wGAMgASgJUgd0aXRsZU5wEh8KC3N1YnRpdGxlX2VuGAQgASgJUgpzdWJ0aXRsZUVu'
    'Eh8KC3N1YnRpdGxlX25wGAUgASgJUgpzdWJ0aXRsZU5wEhsKCWltYWdlX3VybBgGIAEoCVIIaW'
    '1hZ2VVcmwSHwoLYWN0aW9uX2xpbmsYByABKAlSCmFjdGlvbkxpbmsSIwoNZGlzcGxheV9vcmRl'
    'chgIIAEoBVIMZGlzcGxheU9yZGVyEhsKCWlzX2FjdGl2ZRgJIAEoCFIIaXNBY3RpdmUSHQoKY3'
    'JlYXRlZF9hdBgKIAEoCVIJY3JlYXRlZEF0Eh0KCnVwZGF0ZWRfYXQYCyABKAlSCXVwZGF0ZWRB'
    'dA==');

@$core.Deprecated('Use bannerListResponseDescriptor instead')
const BannerListResponse$json = {
  '1': 'BannerListResponse',
  '2': [
    {
      '1': 'banners',
      '3': 1,
      '4': 3,
      '5': 11,
      '6': '.quickcart.Banner',
      '10': 'banners'
    },
  ],
};

/// Descriptor for `BannerListResponse`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List bannerListResponseDescriptor = $convert.base64Decode(
    'ChJCYW5uZXJMaXN0UmVzcG9uc2USKwoHYmFubmVycxgBIAMoCzIRLnF1aWNrY2FydC5CYW5uZX'
    'JSB2Jhbm5lcnM=');

@$core.Deprecated('Use bannerResponseDescriptor instead')
const BannerResponse$json = {
  '1': 'BannerResponse',
  '2': [
    {'1': 'id', '3': 1, '4': 1, '5': 9, '10': 'id'},
    {'1': 'title', '3': 2, '4': 1, '5': 9, '10': 'title'},
    {'1': 'subtitle', '3': 3, '4': 1, '5': 9, '10': 'subtitle'},
    {'1': 'image_url', '3': 4, '4': 1, '5': 9, '10': 'imageUrl'},
    {'1': 'action_link', '3': 5, '4': 1, '5': 9, '10': 'actionLink'},
    {'1': 'display_order', '3': 6, '4': 1, '5': 5, '10': 'displayOrder'},
  ],
};

/// Descriptor for `BannerResponse`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List bannerResponseDescriptor = $convert.base64Decode(
    'Cg5CYW5uZXJSZXNwb25zZRIOCgJpZBgBIAEoCVICaWQSFAoFdGl0bGUYAiABKAlSBXRpdGxlEh'
    'oKCHN1YnRpdGxlGAMgASgJUghzdWJ0aXRsZRIbCglpbWFnZV91cmwYBCABKAlSCGltYWdlVXJs'
    'Eh8KC2FjdGlvbl9saW5rGAUgASgJUgphY3Rpb25MaW5rEiMKDWRpc3BsYXlfb3JkZXIYBiABKA'
    'VSDGRpc3BsYXlPcmRlcg==');
