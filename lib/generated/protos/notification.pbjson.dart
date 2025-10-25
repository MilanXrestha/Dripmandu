// This is a generated file - do not edit.
//
// Generated from notification.proto.

// @dart = 3.3

// ignore_for_file: annotate_overrides, camel_case_types, comment_references
// ignore_for_file: constant_identifier_names
// ignore_for_file: curly_braces_in_flow_control_structures
// ignore_for_file: deprecated_member_use_from_same_package, library_prefixes
// ignore_for_file: non_constant_identifier_names, unused_import

import 'dart:convert' as $convert;
import 'dart:core' as $core;
import 'dart:typed_data' as $typed_data;

@$core.Deprecated('Use notificationDescriptor instead')
const Notification$json = {
  '1': 'Notification',
  '2': [
    {'1': 'id', '3': 1, '4': 1, '5': 9, '10': 'id'},
    {'1': 'user_id', '3': 2, '4': 1, '5': 9, '10': 'userId'},
    {'1': 'title', '3': 3, '4': 1, '5': 9, '10': 'title'},
    {'1': 'body', '3': 4, '4': 1, '5': 9, '10': 'body'},
    {'1': 'type', '3': 5, '4': 1, '5': 9, '10': 'type'},
    {'1': 'reference_id', '3': 6, '4': 1, '5': 9, '10': 'referenceId'},
    {'1': 'is_read', '3': 7, '4': 1, '5': 8, '10': 'isRead'},
    {'1': 'created_at', '3': 8, '4': 1, '5': 9, '10': 'createdAt'},
  ],
};

/// Descriptor for `Notification`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List notificationDescriptor = $convert.base64Decode(
    'CgxOb3RpZmljYXRpb24SDgoCaWQYASABKAlSAmlkEhcKB3VzZXJfaWQYAiABKAlSBnVzZXJJZB'
    'IUCgV0aXRsZRgDIAEoCVIFdGl0bGUSEgoEYm9keRgEIAEoCVIEYm9keRISCgR0eXBlGAUgASgJ'
    'UgR0eXBlEiEKDHJlZmVyZW5jZV9pZBgGIAEoCVILcmVmZXJlbmNlSWQSFwoHaXNfcmVhZBgHIA'
    'EoCFIGaXNSZWFkEh0KCmNyZWF0ZWRfYXQYCCABKAlSCWNyZWF0ZWRBdA==');

@$core.Deprecated('Use notificationListResponseDescriptor instead')
const NotificationListResponse$json = {
  '1': 'NotificationListResponse',
  '2': [
    {
      '1': 'notifications',
      '3': 1,
      '4': 3,
      '5': 11,
      '6': '.quickcart.Notification',
      '10': 'notifications'
    },
    {'1': 'total', '3': 2, '4': 1, '5': 5, '10': 'total'},
    {'1': 'unread_count', '3': 3, '4': 1, '5': 5, '10': 'unreadCount'},
  ],
};

/// Descriptor for `NotificationListResponse`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List notificationListResponseDescriptor = $convert.base64Decode(
    'ChhOb3RpZmljYXRpb25MaXN0UmVzcG9uc2USPQoNbm90aWZpY2F0aW9ucxgBIAMoCzIXLnF1aW'
    'NrY2FydC5Ob3RpZmljYXRpb25SDW5vdGlmaWNhdGlvbnMSFAoFdG90YWwYAiABKAVSBXRvdGFs'
    'EiEKDHVucmVhZF9jb3VudBgDIAEoBVILdW5yZWFkQ291bnQ=');

@$core.Deprecated('Use createNotificationRequestDescriptor instead')
const CreateNotificationRequest$json = {
  '1': 'CreateNotificationRequest',
  '2': [
    {'1': 'title', '3': 1, '4': 1, '5': 9, '10': 'title'},
    {'1': 'body', '3': 2, '4': 1, '5': 9, '10': 'body'},
    {'1': 'type', '3': 3, '4': 1, '5': 9, '10': 'type'},
    {'1': 'reference_id', '3': 4, '4': 1, '5': 9, '10': 'referenceId'},
    {'1': 'user_ids', '3': 5, '4': 3, '5': 9, '10': 'userIds'},
    {'1': 'send_to_all', '3': 6, '4': 1, '5': 8, '10': 'sendToAll'},
  ],
};

/// Descriptor for `CreateNotificationRequest`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List createNotificationRequestDescriptor = $convert.base64Decode(
    'ChlDcmVhdGVOb3RpZmljYXRpb25SZXF1ZXN0EhQKBXRpdGxlGAEgASgJUgV0aXRsZRISCgRib2'
    'R5GAIgASgJUgRib2R5EhIKBHR5cGUYAyABKAlSBHR5cGUSIQoMcmVmZXJlbmNlX2lkGAQgASgJ'
    'UgtyZWZlcmVuY2VJZBIZCgh1c2VyX2lkcxgFIAMoCVIHdXNlcklkcxIeCgtzZW5kX3RvX2FsbB'
    'gGIAEoCFIJc2VuZFRvQWxs');

@$core.Deprecated('Use markReadRequestDescriptor instead')
const MarkReadRequest$json = {
  '1': 'MarkReadRequest',
  '2': [
    {'1': 'notification_ids', '3': 1, '4': 3, '5': 9, '10': 'notificationIds'},
  ],
};

/// Descriptor for `MarkReadRequest`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List markReadRequestDescriptor = $convert.base64Decode(
    'Cg9NYXJrUmVhZFJlcXVlc3QSKQoQbm90aWZpY2F0aW9uX2lkcxgBIAMoCVIPbm90aWZpY2F0aW'
    '9uSWRz');

@$core.Deprecated('Use markReadResponseDescriptor instead')
const MarkReadResponse$json = {
  '1': 'MarkReadResponse',
  '2': [
    {'1': 'success', '3': 1, '4': 1, '5': 8, '10': 'success'},
    {'1': 'unread_count', '3': 2, '4': 1, '5': 5, '10': 'unreadCount'},
  ],
};

/// Descriptor for `MarkReadResponse`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List markReadResponseDescriptor = $convert.base64Decode(
    'ChBNYXJrUmVhZFJlc3BvbnNlEhgKB3N1Y2Nlc3MYASABKAhSB3N1Y2Nlc3MSIQoMdW5yZWFkX2'
    'NvdW50GAIgASgFUgt1bnJlYWRDb3VudA==');
