// This is a generated file - do not edit.
//
// Generated from review.proto.

// @dart = 3.3

// ignore_for_file: annotate_overrides, camel_case_types, comment_references
// ignore_for_file: constant_identifier_names
// ignore_for_file: curly_braces_in_flow_control_structures
// ignore_for_file: deprecated_member_use_from_same_package, library_prefixes
// ignore_for_file: non_constant_identifier_names, unused_import

import 'dart:convert' as $convert;
import 'dart:core' as $core;
import 'dart:typed_data' as $typed_data;

@$core.Deprecated('Use reviewDescriptor instead')
const Review$json = {
  '1': 'Review',
  '2': [
    {'1': 'id', '3': 1, '4': 1, '5': 9, '10': 'id'},
    {'1': 'user_id', '3': 2, '4': 1, '5': 9, '10': 'userId'},
    {'1': 'product_id', '3': 3, '4': 1, '5': 9, '10': 'productId'},
    {'1': 'rating', '3': 4, '4': 1, '5': 5, '10': 'rating'},
    {'1': 'comment_en', '3': 5, '4': 1, '5': 9, '10': 'commentEn'},
    {'1': 'comment_np', '3': 6, '4': 1, '5': 9, '10': 'commentNp'},
    {'1': 'comment', '3': 7, '4': 1, '5': 9, '10': 'comment'},
    {'1': 'created_at', '3': 8, '4': 1, '5': 9, '10': 'createdAt'},
    {'1': 'updated_at', '3': 9, '4': 1, '5': 9, '10': 'updatedAt'},
    {'1': 'user_name', '3': 10, '4': 1, '5': 9, '10': 'userName'},
  ],
};

/// Descriptor for `Review`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List reviewDescriptor = $convert.base64Decode(
    'CgZSZXZpZXcSDgoCaWQYASABKAlSAmlkEhcKB3VzZXJfaWQYAiABKAlSBnVzZXJJZBIdCgpwcm'
    '9kdWN0X2lkGAMgASgJUglwcm9kdWN0SWQSFgoGcmF0aW5nGAQgASgFUgZyYXRpbmcSHQoKY29t'
    'bWVudF9lbhgFIAEoCVIJY29tbWVudEVuEh0KCmNvbW1lbnRfbnAYBiABKAlSCWNvbW1lbnROcB'
    'IYCgdjb21tZW50GAcgASgJUgdjb21tZW50Eh0KCmNyZWF0ZWRfYXQYCCABKAlSCWNyZWF0ZWRB'
    'dBIdCgp1cGRhdGVkX2F0GAkgASgJUgl1cGRhdGVkQXQSGwoJdXNlcl9uYW1lGAogASgJUgh1c2'
    'VyTmFtZQ==');

@$core.Deprecated('Use reviewStatisticsDescriptor instead')
const ReviewStatistics$json = {
  '1': 'ReviewStatistics',
  '2': [
    {'1': 'average', '3': 1, '4': 1, '5': 1, '10': 'average'},
    {'1': 'count', '3': 2, '4': 1, '5': 5, '10': 'count'},
    {
      '1': 'distribution',
      '3': 3,
      '4': 3,
      '5': 11,
      '6': '.quickcart.ReviewStatistics.DistributionEntry',
      '10': 'distribution'
    },
  ],
  '3': [ReviewStatistics_DistributionEntry$json],
};

@$core.Deprecated('Use reviewStatisticsDescriptor instead')
const ReviewStatistics_DistributionEntry$json = {
  '1': 'DistributionEntry',
  '2': [
    {'1': 'key', '3': 1, '4': 1, '5': 9, '10': 'key'},
    {'1': 'value', '3': 2, '4': 1, '5': 5, '10': 'value'},
  ],
  '7': {'7': true},
};

/// Descriptor for `ReviewStatistics`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List reviewStatisticsDescriptor = $convert.base64Decode(
    'ChBSZXZpZXdTdGF0aXN0aWNzEhgKB2F2ZXJhZ2UYASABKAFSB2F2ZXJhZ2USFAoFY291bnQYAi'
    'ABKAVSBWNvdW50ElEKDGRpc3RyaWJ1dGlvbhgDIAMoCzItLnF1aWNrY2FydC5SZXZpZXdTdGF0'
    'aXN0aWNzLkRpc3RyaWJ1dGlvbkVudHJ5UgxkaXN0cmlidXRpb24aPwoRRGlzdHJpYnV0aW9uRW'
    '50cnkSEAoDa2V5GAEgASgJUgNrZXkSFAoFdmFsdWUYAiABKAVSBXZhbHVlOgI4AQ==');

@$core.Deprecated('Use productReviewsResponseDescriptor instead')
const ProductReviewsResponse$json = {
  '1': 'ProductReviewsResponse',
  '2': [
    {
      '1': 'reviews',
      '3': 1,
      '4': 3,
      '5': 11,
      '6': '.quickcart.Review',
      '10': 'reviews'
    },
    {
      '1': 'stats',
      '3': 2,
      '4': 1,
      '5': 11,
      '6': '.quickcart.ReviewStatistics',
      '10': 'stats'
    },
  ],
};

/// Descriptor for `ProductReviewsResponse`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List productReviewsResponseDescriptor = $convert.base64Decode(
    'ChZQcm9kdWN0UmV2aWV3c1Jlc3BvbnNlEisKB3Jldmlld3MYASADKAsyES5xdWlja2NhcnQuUm'
    'V2aWV3UgdyZXZpZXdzEjEKBXN0YXRzGAIgASgLMhsucXVpY2tjYXJ0LlJldmlld1N0YXRpc3Rp'
    'Y3NSBXN0YXRz');

@$core.Deprecated('Use createReviewRequestDescriptor instead')
const CreateReviewRequest$json = {
  '1': 'CreateReviewRequest',
  '2': [
    {'1': 'product_id', '3': 1, '4': 1, '5': 9, '10': 'productId'},
    {'1': 'rating', '3': 2, '4': 1, '5': 5, '10': 'rating'},
    {'1': 'comment_en', '3': 3, '4': 1, '5': 9, '10': 'commentEn'},
    {'1': 'comment_np', '3': 4, '4': 1, '5': 9, '10': 'commentNp'},
  ],
};

/// Descriptor for `CreateReviewRequest`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List createReviewRequestDescriptor = $convert.base64Decode(
    'ChNDcmVhdGVSZXZpZXdSZXF1ZXN0Eh0KCnByb2R1Y3RfaWQYASABKAlSCXByb2R1Y3RJZBIWCg'
    'ZyYXRpbmcYAiABKAVSBnJhdGluZxIdCgpjb21tZW50X2VuGAMgASgJUgljb21tZW50RW4SHQoK'
    'Y29tbWVudF9ucBgEIAEoCVIJY29tbWVudE5w');

@$core.Deprecated('Use updateReviewRequestDescriptor instead')
const UpdateReviewRequest$json = {
  '1': 'UpdateReviewRequest',
  '2': [
    {'1': 'rating', '3': 1, '4': 1, '5': 5, '10': 'rating'},
    {'1': 'comment_en', '3': 2, '4': 1, '5': 9, '10': 'commentEn'},
    {'1': 'comment_np', '3': 3, '4': 1, '5': 9, '10': 'commentNp'},
  ],
};

/// Descriptor for `UpdateReviewRequest`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List updateReviewRequestDescriptor = $convert.base64Decode(
    'ChNVcGRhdGVSZXZpZXdSZXF1ZXN0EhYKBnJhdGluZxgBIAEoBVIGcmF0aW5nEh0KCmNvbW1lbn'
    'RfZW4YAiABKAlSCWNvbW1lbnRFbhIdCgpjb21tZW50X25wGAMgASgJUgljb21tZW50TnA=');

@$core.Deprecated('Use reviewListResponseDescriptor instead')
const ReviewListResponse$json = {
  '1': 'ReviewListResponse',
  '2': [
    {
      '1': 'reviews',
      '3': 1,
      '4': 3,
      '5': 11,
      '6': '.quickcart.Review',
      '10': 'reviews'
    },
  ],
};

/// Descriptor for `ReviewListResponse`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List reviewListResponseDescriptor = $convert.base64Decode(
    'ChJSZXZpZXdMaXN0UmVzcG9uc2USKwoHcmV2aWV3cxgBIAMoCzIRLnF1aWNrY2FydC5SZXZpZX'
    'dSB3Jldmlld3M=');
