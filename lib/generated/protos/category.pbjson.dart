// This is a generated file - do not edit.
//
// Generated from category.proto.

// @dart = 3.3

// ignore_for_file: annotate_overrides, camel_case_types, comment_references
// ignore_for_file: constant_identifier_names
// ignore_for_file: curly_braces_in_flow_control_structures
// ignore_for_file: deprecated_member_use_from_same_package, library_prefixes
// ignore_for_file: non_constant_identifier_names, unused_import

import 'dart:convert' as $convert;
import 'dart:core' as $core;
import 'dart:typed_data' as $typed_data;

@$core.Deprecated('Use categoryDescriptor instead')
const Category$json = {
  '1': 'Category',
  '2': [
    {'1': 'id', '3': 1, '4': 1, '5': 9, '10': 'id'},
    {'1': 'name_en', '3': 2, '4': 1, '5': 9, '10': 'nameEn'},
    {'1': 'name_np', '3': 3, '4': 1, '5': 9, '10': 'nameNp'},
    {'1': 'description_en', '3': 4, '4': 1, '5': 9, '10': 'descriptionEn'},
    {'1': 'description_np', '3': 5, '4': 1, '5': 9, '10': 'descriptionNp'},
    {'1': 'image_url', '3': 6, '4': 1, '5': 9, '10': 'imageUrl'},
    {'1': 'product_count', '3': 7, '4': 1, '5': 5, '10': 'productCount'},
    {'1': 'created_at', '3': 8, '4': 1, '5': 9, '10': 'createdAt'},
    {'1': 'updated_at', '3': 9, '4': 1, '5': 9, '10': 'updatedAt'},
  ],
};

/// Descriptor for `Category`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List categoryDescriptor = $convert.base64Decode(
    'CghDYXRlZ29yeRIOCgJpZBgBIAEoCVICaWQSFwoHbmFtZV9lbhgCIAEoCVIGbmFtZUVuEhcKB2'
    '5hbWVfbnAYAyABKAlSBm5hbWVOcBIlCg5kZXNjcmlwdGlvbl9lbhgEIAEoCVINZGVzY3JpcHRp'
    'b25FbhIlCg5kZXNjcmlwdGlvbl9ucBgFIAEoCVINZGVzY3JpcHRpb25OcBIbCglpbWFnZV91cm'
    'wYBiABKAlSCGltYWdlVXJsEiMKDXByb2R1Y3RfY291bnQYByABKAVSDHByb2R1Y3RDb3VudBId'
    'CgpjcmVhdGVkX2F0GAggASgJUgljcmVhdGVkQXQSHQoKdXBkYXRlZF9hdBgJIAEoCVIJdXBkYX'
    'RlZEF0');

@$core.Deprecated('Use categoryListResponseDescriptor instead')
const CategoryListResponse$json = {
  '1': 'CategoryListResponse',
  '2': [
    {
      '1': 'categories',
      '3': 1,
      '4': 3,
      '5': 11,
      '6': '.quickcart.Category',
      '10': 'categories'
    },
  ],
};

/// Descriptor for `CategoryListResponse`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List categoryListResponseDescriptor = $convert.base64Decode(
    'ChRDYXRlZ29yeUxpc3RSZXNwb25zZRIzCgpjYXRlZ29yaWVzGAEgAygLMhMucXVpY2tjYXJ0Lk'
    'NhdGVnb3J5UgpjYXRlZ29yaWVz');
