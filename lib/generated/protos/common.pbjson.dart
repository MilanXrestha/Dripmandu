// This is a generated file - do not edit.
//
// Generated from common.proto.

// @dart = 3.3

// ignore_for_file: annotate_overrides, camel_case_types, comment_references
// ignore_for_file: constant_identifier_names
// ignore_for_file: curly_braces_in_flow_control_structures
// ignore_for_file: deprecated_member_use_from_same_package, library_prefixes
// ignore_for_file: non_constant_identifier_names, unused_import

import 'dart:convert' as $convert;
import 'dart:core' as $core;
import 'dart:typed_data' as $typed_data;

@$core.Deprecated('Use addressDescriptor instead')
const Address$json = {
  '1': 'Address',
  '2': [
    {'1': 'id', '3': 1, '4': 1, '5': 9, '10': 'id'},
    {'1': 'user_id', '3': 2, '4': 1, '5': 9, '10': 'userId'},
    {'1': 'full_name', '3': 3, '4': 1, '5': 9, '10': 'fullName'},
    {'1': 'phone_number', '3': 4, '4': 1, '5': 9, '10': 'phoneNumber'},
    {'1': 'address_line1', '3': 5, '4': 1, '5': 9, '10': 'addressLine1'},
    {'1': 'address_line2', '3': 6, '4': 1, '5': 9, '10': 'addressLine2'},
    {'1': 'city', '3': 7, '4': 1, '5': 9, '10': 'city'},
    {'1': 'state', '3': 8, '4': 1, '5': 9, '10': 'state'},
    {'1': 'postal_code', '3': 9, '4': 1, '5': 9, '10': 'postalCode'},
    {'1': 'country', '3': 10, '4': 1, '5': 9, '10': 'country'},
    {'1': 'is_default', '3': 11, '4': 1, '5': 8, '10': 'isDefault'},
    {'1': 'latitude', '3': 12, '4': 1, '5': 1, '10': 'latitude'},
    {'1': 'longitude', '3': 13, '4': 1, '5': 1, '10': 'longitude'},
  ],
};

/// Descriptor for `Address`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List addressDescriptor = $convert.base64Decode(
    'CgdBZGRyZXNzEg4KAmlkGAEgASgJUgJpZBIXCgd1c2VyX2lkGAIgASgJUgZ1c2VySWQSGwoJZn'
    'VsbF9uYW1lGAMgASgJUghmdWxsTmFtZRIhCgxwaG9uZV9udW1iZXIYBCABKAlSC3Bob25lTnVt'
    'YmVyEiMKDWFkZHJlc3NfbGluZTEYBSABKAlSDGFkZHJlc3NMaW5lMRIjCg1hZGRyZXNzX2xpbm'
    'UyGAYgASgJUgxhZGRyZXNzTGluZTISEgoEY2l0eRgHIAEoCVIEY2l0eRIUCgVzdGF0ZRgIIAEo'
    'CVIFc3RhdGUSHwoLcG9zdGFsX2NvZGUYCSABKAlSCnBvc3RhbENvZGUSGAoHY291bnRyeRgKIA'
    'EoCVIHY291bnRyeRIdCgppc19kZWZhdWx0GAsgASgIUglpc0RlZmF1bHQSGgoIbGF0aXR1ZGUY'
    'DCABKAFSCGxhdGl0dWRlEhwKCWxvbmdpdHVkZRgNIAEoAVIJbG9uZ2l0dWRl');
