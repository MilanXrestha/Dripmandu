// This is a generated file - do not edit.
//
// Generated from transaction.proto.

// @dart = 3.3

// ignore_for_file: annotate_overrides, camel_case_types, comment_references
// ignore_for_file: constant_identifier_names
// ignore_for_file: curly_braces_in_flow_control_structures
// ignore_for_file: deprecated_member_use_from_same_package, library_prefixes
// ignore_for_file: non_constant_identifier_names, unused_import

import 'dart:convert' as $convert;
import 'dart:core' as $core;
import 'dart:typed_data' as $typed_data;

@$core.Deprecated('Use transactionDescriptor instead')
const Transaction$json = {
  '1': 'Transaction',
  '2': [
    {'1': 'id', '3': 1, '4': 1, '5': 9, '10': 'id'},
    {'1': 'user_id', '3': 2, '4': 1, '5': 9, '10': 'userId'},
    {'1': 'order_id', '3': 3, '4': 1, '5': 9, '10': 'orderId'},
    {'1': 'amount', '3': 4, '4': 1, '5': 1, '10': 'amount'},
    {'1': 'payment_method', '3': 5, '4': 1, '5': 9, '10': 'paymentMethod'},
    {'1': 'transaction_id', '3': 6, '4': 1, '5': 9, '10': 'transactionId'},
    {'1': 'status', '3': 7, '4': 1, '5': 9, '10': 'status'},
    {
      '1': 'provider_response',
      '3': 8,
      '4': 1,
      '5': 9,
      '10': 'providerResponse'
    },
    {'1': 'created_at', '3': 9, '4': 1, '5': 9, '10': 'createdAt'},
  ],
};

/// Descriptor for `Transaction`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List transactionDescriptor = $convert.base64Decode(
    'CgtUcmFuc2FjdGlvbhIOCgJpZBgBIAEoCVICaWQSFwoHdXNlcl9pZBgCIAEoCVIGdXNlcklkEh'
    'kKCG9yZGVyX2lkGAMgASgJUgdvcmRlcklkEhYKBmFtb3VudBgEIAEoAVIGYW1vdW50EiUKDnBh'
    'eW1lbnRfbWV0aG9kGAUgASgJUg1wYXltZW50TWV0aG9kEiUKDnRyYW5zYWN0aW9uX2lkGAYgAS'
    'gJUg10cmFuc2FjdGlvbklkEhYKBnN0YXR1cxgHIAEoCVIGc3RhdHVzEisKEXByb3ZpZGVyX3Jl'
    'c3BvbnNlGAggASgJUhBwcm92aWRlclJlc3BvbnNlEh0KCmNyZWF0ZWRfYXQYCSABKAlSCWNyZW'
    'F0ZWRBdA==');

@$core.Deprecated('Use transactionListResponseDescriptor instead')
const TransactionListResponse$json = {
  '1': 'TransactionListResponse',
  '2': [
    {
      '1': 'transactions',
      '3': 1,
      '4': 3,
      '5': 11,
      '6': '.quickcart.Transaction',
      '10': 'transactions'
    },
    {'1': 'total', '3': 2, '4': 1, '5': 5, '10': 'total'},
  ],
};

/// Descriptor for `TransactionListResponse`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List transactionListResponseDescriptor = $convert.base64Decode(
    'ChdUcmFuc2FjdGlvbkxpc3RSZXNwb25zZRI6Cgx0cmFuc2FjdGlvbnMYASADKAsyFi5xdWlja2'
    'NhcnQuVHJhbnNhY3Rpb25SDHRyYW5zYWN0aW9ucxIUCgV0b3RhbBgCIAEoBVIFdG90YWw=');
