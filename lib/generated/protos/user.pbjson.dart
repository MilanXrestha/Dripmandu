// This is a generated file - do not edit.
//
// Generated from user.proto.

// @dart = 3.3

// ignore_for_file: annotate_overrides, camel_case_types, comment_references
// ignore_for_file: constant_identifier_names
// ignore_for_file: curly_braces_in_flow_control_structures
// ignore_for_file: deprecated_member_use_from_same_package, library_prefixes
// ignore_for_file: non_constant_identifier_names, unused_import

import 'dart:convert' as $convert;
import 'dart:core' as $core;
import 'dart:typed_data' as $typed_data;

@$core.Deprecated('Use userDescriptor instead')
const User$json = {
  '1': 'User',
  '2': [
    {'1': 'id', '3': 1, '4': 1, '5': 9, '10': 'id'},
    {'1': 'email', '3': 2, '4': 1, '5': 9, '10': 'email'},
    {'1': 'full_name', '3': 3, '4': 1, '5': 9, '10': 'fullName'},
    {'1': 'phone', '3': 4, '4': 1, '5': 9, '10': 'phone'},
    {'1': 'is_admin', '3': 5, '4': 1, '5': 8, '10': 'isAdmin'},
    {'1': 'fcm_token', '3': 6, '4': 1, '5': 9, '10': 'fcmToken'},
    {'1': 'user_role', '3': 7, '4': 1, '5': 9, '10': 'userRole'},
    {'1': 'created_at', '3': 8, '4': 1, '5': 9, '10': 'createdAt'},
    {'1': 'updated_at', '3': 9, '4': 1, '5': 9, '10': 'updatedAt'},
    {
      '1': 'addresses',
      '3': 10,
      '4': 3,
      '5': 11,
      '6': '.quickcart.Address',
      '10': 'addresses'
    },
    {'1': 'photo_url', '3': 11, '4': 1, '5': 9, '10': 'photoUrl'},
    {'1': 'firebase_uid', '3': 12, '4': 1, '5': 9, '10': 'firebaseUid'},
  ],
};

/// Descriptor for `User`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List userDescriptor = $convert.base64Decode(
    'CgRVc2VyEg4KAmlkGAEgASgJUgJpZBIUCgVlbWFpbBgCIAEoCVIFZW1haWwSGwoJZnVsbF9uYW'
    '1lGAMgASgJUghmdWxsTmFtZRIUCgVwaG9uZRgEIAEoCVIFcGhvbmUSGQoIaXNfYWRtaW4YBSAB'
    'KAhSB2lzQWRtaW4SGwoJZmNtX3Rva2VuGAYgASgJUghmY21Ub2tlbhIbCgl1c2VyX3JvbGUYBy'
    'ABKAlSCHVzZXJSb2xlEh0KCmNyZWF0ZWRfYXQYCCABKAlSCWNyZWF0ZWRBdBIdCgp1cGRhdGVk'
    'X2F0GAkgASgJUgl1cGRhdGVkQXQSMAoJYWRkcmVzc2VzGAogAygLMhIucXVpY2tjYXJ0LkFkZH'
    'Jlc3NSCWFkZHJlc3NlcxIbCglwaG90b191cmwYCyABKAlSCHBob3RvVXJsEiEKDGZpcmViYXNl'
    'X3VpZBgMIAEoCVILZmlyZWJhc2VVaWQ=');

@$core.Deprecated('Use userListResponseDescriptor instead')
const UserListResponse$json = {
  '1': 'UserListResponse',
  '2': [
    {
      '1': 'users',
      '3': 1,
      '4': 3,
      '5': 11,
      '6': '.quickcart.User',
      '10': 'users'
    },
    {'1': 'total_count', '3': 2, '4': 1, '5': 5, '10': 'totalCount'},
    {'1': 'page', '3': 3, '4': 1, '5': 5, '10': 'page'},
    {'1': 'per_page', '3': 4, '4': 1, '5': 5, '10': 'perPage'},
  ],
};

/// Descriptor for `UserListResponse`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List userListResponseDescriptor = $convert.base64Decode(
    'ChBVc2VyTGlzdFJlc3BvbnNlEiUKBXVzZXJzGAEgAygLMg8ucXVpY2tjYXJ0LlVzZXJSBXVzZX'
    'JzEh8KC3RvdGFsX2NvdW50GAIgASgFUgp0b3RhbENvdW50EhIKBHBhZ2UYAyABKAVSBHBhZ2US'
    'GQoIcGVyX3BhZ2UYBCABKAVSB3BlclBhZ2U=');

@$core.Deprecated('Use loginRequestDescriptor instead')
const LoginRequest$json = {
  '1': 'LoginRequest',
  '2': [
    {'1': 'email', '3': 1, '4': 1, '5': 9, '10': 'email'},
    {'1': 'password', '3': 2, '4': 1, '5': 9, '10': 'password'},
    {'1': 'firebase_uid', '3': 3, '4': 1, '5': 9, '10': 'firebaseUid'},
  ],
};

/// Descriptor for `LoginRequest`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List loginRequestDescriptor = $convert.base64Decode(
    'CgxMb2dpblJlcXVlc3QSFAoFZW1haWwYASABKAlSBWVtYWlsEhoKCHBhc3N3b3JkGAIgASgJUg'
    'hwYXNzd29yZBIhCgxmaXJlYmFzZV91aWQYAyABKAlSC2ZpcmViYXNlVWlk');

@$core.Deprecated('Use loginResponseDescriptor instead')
const LoginResponse$json = {
  '1': 'LoginResponse',
  '2': [
    {
      '1': 'user',
      '3': 1,
      '4': 1,
      '5': 11,
      '6': '.quickcart.User',
      '10': 'user'
    },
    {'1': 'token', '3': 2, '4': 1, '5': 9, '10': 'token'},
  ],
};

/// Descriptor for `LoginResponse`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List loginResponseDescriptor = $convert.base64Decode(
    'Cg1Mb2dpblJlc3BvbnNlEiMKBHVzZXIYASABKAsyDy5xdWlja2NhcnQuVXNlclIEdXNlchIUCg'
    'V0b2tlbhgCIAEoCVIFdG9rZW4=');

@$core.Deprecated('Use registerRequestDescriptor instead')
const RegisterRequest$json = {
  '1': 'RegisterRequest',
  '2': [
    {'1': 'email', '3': 1, '4': 1, '5': 9, '10': 'email'},
    {'1': 'password', '3': 2, '4': 1, '5': 9, '10': 'password'},
    {'1': 'full_name', '3': 3, '4': 1, '5': 9, '10': 'fullName'},
    {'1': 'phone', '3': 4, '4': 1, '5': 9, '10': 'phone'},
    {'1': 'fcm_token', '3': 5, '4': 1, '5': 9, '10': 'fcmToken'},
    {'1': 'photo_url', '3': 6, '4': 1, '5': 9, '10': 'photoUrl'},
  ],
};

/// Descriptor for `RegisterRequest`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List registerRequestDescriptor = $convert.base64Decode(
    'Cg9SZWdpc3RlclJlcXVlc3QSFAoFZW1haWwYASABKAlSBWVtYWlsEhoKCHBhc3N3b3JkGAIgAS'
    'gJUghwYXNzd29yZBIbCglmdWxsX25hbWUYAyABKAlSCGZ1bGxOYW1lEhQKBXBob25lGAQgASgJ'
    'UgVwaG9uZRIbCglmY21fdG9rZW4YBSABKAlSCGZjbVRva2VuEhsKCXBob3RvX3VybBgGIAEoCV'
    'IIcGhvdG9Vcmw=');

@$core.Deprecated('Use registerResponseDescriptor instead')
const RegisterResponse$json = {
  '1': 'RegisterResponse',
  '2': [
    {
      '1': 'user',
      '3': 1,
      '4': 1,
      '5': 11,
      '6': '.quickcart.User',
      '10': 'user'
    },
    {'1': 'token', '3': 2, '4': 1, '5': 9, '10': 'token'},
  ],
};

/// Descriptor for `RegisterResponse`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List registerResponseDescriptor = $convert.base64Decode(
    'ChBSZWdpc3RlclJlc3BvbnNlEiMKBHVzZXIYASABKAsyDy5xdWlja2NhcnQuVXNlclIEdXNlch'
    'IUCgV0b2tlbhgCIAEoCVIFdG9rZW4=');

@$core.Deprecated('Use updateFcmTokenRequestDescriptor instead')
const UpdateFcmTokenRequest$json = {
  '1': 'UpdateFcmTokenRequest',
  '2': [
    {'1': 'fcm_token', '3': 1, '4': 1, '5': 9, '10': 'fcmToken'},
  ],
};

/// Descriptor for `UpdateFcmTokenRequest`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List updateFcmTokenRequestDescriptor = $convert.base64Decode(
    'ChVVcGRhdGVGY21Ub2tlblJlcXVlc3QSGwoJZmNtX3Rva2VuGAEgASgJUghmY21Ub2tlbg==');

@$core.Deprecated('Use updateFcmTokenResponseDescriptor instead')
const UpdateFcmTokenResponse$json = {
  '1': 'UpdateFcmTokenResponse',
  '2': [
    {'1': 'success', '3': 1, '4': 1, '5': 8, '10': 'success'},
  ],
};

/// Descriptor for `UpdateFcmTokenResponse`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List updateFcmTokenResponseDescriptor =
    $convert.base64Decode(
        'ChZVcGRhdGVGY21Ub2tlblJlc3BvbnNlEhgKB3N1Y2Nlc3MYASABKAhSB3N1Y2Nlc3M=');

@$core.Deprecated('Use updateProfilePhotoRequestDescriptor instead')
const UpdateProfilePhotoRequest$json = {
  '1': 'UpdateProfilePhotoRequest',
  '2': [
    {'1': 'photo_url', '3': 1, '4': 1, '5': 9, '10': 'photoUrl'},
  ],
};

/// Descriptor for `UpdateProfilePhotoRequest`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List updateProfilePhotoRequestDescriptor =
    $convert.base64Decode(
        'ChlVcGRhdGVQcm9maWxlUGhvdG9SZXF1ZXN0EhsKCXBob3RvX3VybBgBIAEoCVIIcGhvdG9Vcm'
        'w=');

@$core.Deprecated('Use updateProfilePhotoResponseDescriptor instead')
const UpdateProfilePhotoResponse$json = {
  '1': 'UpdateProfilePhotoResponse',
  '2': [
    {'1': 'success', '3': 1, '4': 1, '5': 8, '10': 'success'},
    {'1': 'photo_url', '3': 2, '4': 1, '5': 9, '10': 'photoUrl'},
  ],
};

/// Descriptor for `UpdateProfilePhotoResponse`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List updateProfilePhotoResponseDescriptor =
    $convert.base64Decode(
        'ChpVcGRhdGVQcm9maWxlUGhvdG9SZXNwb25zZRIYCgdzdWNjZXNzGAEgASgIUgdzdWNjZXNzEh'
        'sKCXBob3RvX3VybBgCIAEoCVIIcGhvdG9Vcmw=');

@$core.Deprecated('Use syncFirebaseUserRequestDescriptor instead')
const SyncFirebaseUserRequest$json = {
  '1': 'SyncFirebaseUserRequest',
  '2': [
    {'1': 'firebase_uid', '3': 1, '4': 1, '5': 9, '10': 'firebaseUid'},
    {'1': 'email', '3': 2, '4': 1, '5': 9, '10': 'email'},
    {'1': 'full_name', '3': 3, '4': 1, '5': 9, '10': 'fullName'},
    {'1': 'phone', '3': 4, '4': 1, '5': 9, '10': 'phone'},
    {'1': 'photo_url', '3': 5, '4': 1, '5': 9, '10': 'photoUrl'},
    {'1': 'fcm_token', '3': 6, '4': 1, '5': 9, '10': 'fcmToken'},
  ],
};

/// Descriptor for `SyncFirebaseUserRequest`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List syncFirebaseUserRequestDescriptor = $convert.base64Decode(
    'ChdTeW5jRmlyZWJhc2VVc2VyUmVxdWVzdBIhCgxmaXJlYmFzZV91aWQYASABKAlSC2ZpcmViYX'
    'NlVWlkEhQKBWVtYWlsGAIgASgJUgVlbWFpbBIbCglmdWxsX25hbWUYAyABKAlSCGZ1bGxOYW1l'
    'EhQKBXBob25lGAQgASgJUgVwaG9uZRIbCglwaG90b191cmwYBSABKAlSCHBob3RvVXJsEhsKCW'
    'ZjbV90b2tlbhgGIAEoCVIIZmNtVG9rZW4=');

@$core.Deprecated('Use syncFirebaseUserResponseDescriptor instead')
const SyncFirebaseUserResponse$json = {
  '1': 'SyncFirebaseUserResponse',
  '2': [
    {
      '1': 'user',
      '3': 1,
      '4': 1,
      '5': 11,
      '6': '.quickcart.User',
      '10': 'user'
    },
    {'1': 'success', '3': 2, '4': 1, '5': 8, '10': 'success'},
    {'1': 'message', '3': 3, '4': 1, '5': 9, '10': 'message'},
    {'1': 'token', '3': 4, '4': 1, '5': 9, '10': 'token'},
  ],
};

/// Descriptor for `SyncFirebaseUserResponse`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List syncFirebaseUserResponseDescriptor = $convert.base64Decode(
    'ChhTeW5jRmlyZWJhc2VVc2VyUmVzcG9uc2USIwoEdXNlchgBIAEoCzIPLnF1aWNrY2FydC5Vc2'
    'VyUgR1c2VyEhgKB3N1Y2Nlc3MYAiABKAhSB3N1Y2Nlc3MSGAoHbWVzc2FnZRgDIAEoCVIHbWVz'
    'c2FnZRIUCgV0b2tlbhgEIAEoCVIFdG9rZW4=');
