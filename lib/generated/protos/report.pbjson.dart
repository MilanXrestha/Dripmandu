// This is a generated file - do not edit.
//
// Generated from report.proto.

// @dart = 3.3

// ignore_for_file: annotate_overrides, camel_case_types, comment_references
// ignore_for_file: constant_identifier_names
// ignore_for_file: curly_braces_in_flow_control_structures
// ignore_for_file: deprecated_member_use_from_same_package, library_prefixes
// ignore_for_file: non_constant_identifier_names, unused_import

import 'dart:convert' as $convert;
import 'dart:core' as $core;
import 'dart:typed_data' as $typed_data;

@$core.Deprecated('Use categoryAnalyticsDescriptor instead')
const CategoryAnalytics$json = {
  '1': 'CategoryAnalytics',
  '2': [
    {'1': 'category', '3': 1, '4': 1, '5': 9, '10': 'category'},
    {'1': 'sales_amount', '3': 2, '4': 1, '5': 1, '10': 'salesAmount'},
    {'1': 'order_count', '3': 3, '4': 1, '5': 5, '10': 'orderCount'},
    {'1': 'percentage', '3': 4, '4': 1, '5': 1, '10': 'percentage'},
  ],
};

/// Descriptor for `CategoryAnalytics`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List categoryAnalyticsDescriptor = $convert.base64Decode(
    'ChFDYXRlZ29yeUFuYWx5dGljcxIaCghjYXRlZ29yeRgBIAEoCVIIY2F0ZWdvcnkSIQoMc2FsZX'
    'NfYW1vdW50GAIgASgBUgtzYWxlc0Ftb3VudBIfCgtvcmRlcl9jb3VudBgDIAEoBVIKb3JkZXJD'
    'b3VudBIeCgpwZXJjZW50YWdlGAQgASgBUgpwZXJjZW50YWdl');

@$core.Deprecated('Use paymentMethodAnalyticsDescriptor instead')
const PaymentMethodAnalytics$json = {
  '1': 'PaymentMethodAnalytics',
  '2': [
    {'1': 'method', '3': 1, '4': 1, '5': 9, '10': 'method'},
    {'1': 'amount', '3': 2, '4': 1, '5': 1, '10': 'amount'},
    {'1': 'count', '3': 3, '4': 1, '5': 5, '10': 'count'},
    {'1': 'percentage', '3': 4, '4': 1, '5': 1, '10': 'percentage'},
  ],
};

/// Descriptor for `PaymentMethodAnalytics`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List paymentMethodAnalyticsDescriptor = $convert.base64Decode(
    'ChZQYXltZW50TWV0aG9kQW5hbHl0aWNzEhYKBm1ldGhvZBgBIAEoCVIGbWV0aG9kEhYKBmFtb3'
    'VudBgCIAEoAVIGYW1vdW50EhQKBWNvdW50GAMgASgFUgVjb3VudBIeCgpwZXJjZW50YWdlGAQg'
    'ASgBUgpwZXJjZW50YWdl');

@$core.Deprecated('Use orderStatusAnalyticsDescriptor instead')
const OrderStatusAnalytics$json = {
  '1': 'OrderStatusAnalytics',
  '2': [
    {'1': 'status', '3': 1, '4': 1, '5': 9, '10': 'status'},
    {'1': 'count', '3': 2, '4': 1, '5': 5, '10': 'count'},
    {'1': 'percentage', '3': 3, '4': 1, '5': 1, '10': 'percentage'},
  ],
};

/// Descriptor for `OrderStatusAnalytics`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List orderStatusAnalyticsDescriptor = $convert.base64Decode(
    'ChRPcmRlclN0YXR1c0FuYWx5dGljcxIWCgZzdGF0dXMYASABKAlSBnN0YXR1cxIUCgVjb3VudB'
    'gCIAEoBVIFY291bnQSHgoKcGVyY2VudGFnZRgDIAEoAVIKcGVyY2VudGFnZQ==');

@$core.Deprecated('Use monthlyRevenueDataDescriptor instead')
const MonthlyRevenueData$json = {
  '1': 'MonthlyRevenueData',
  '2': [
    {'1': 'month', '3': 1, '4': 1, '5': 9, '10': 'month'},
    {'1': 'year', '3': 2, '4': 1, '5': 5, '10': 'year'},
    {'1': 'revenue', '3': 3, '4': 1, '5': 1, '10': 'revenue'},
    {'1': 'order_count', '3': 4, '4': 1, '5': 5, '10': 'orderCount'},
  ],
};

/// Descriptor for `MonthlyRevenueData`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List monthlyRevenueDataDescriptor = $convert.base64Decode(
    'ChJNb250aGx5UmV2ZW51ZURhdGESFAoFbW9udGgYASABKAlSBW1vbnRoEhIKBHllYXIYAiABKA'
    'VSBHllYXISGAoHcmV2ZW51ZRgDIAEoAVIHcmV2ZW51ZRIfCgtvcmRlcl9jb3VudBgEIAEoBVIK'
    'b3JkZXJDb3VudA==');

@$core.Deprecated('Use dailyRevenueDataDescriptor instead')
const DailyRevenueData$json = {
  '1': 'DailyRevenueData',
  '2': [
    {'1': 'date', '3': 1, '4': 1, '5': 9, '10': 'date'},
    {'1': 'revenue', '3': 2, '4': 1, '5': 1, '10': 'revenue'},
    {'1': 'order_count', '3': 3, '4': 1, '5': 5, '10': 'orderCount'},
  ],
};

/// Descriptor for `DailyRevenueData`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List dailyRevenueDataDescriptor = $convert.base64Decode(
    'ChBEYWlseVJldmVudWVEYXRhEhIKBGRhdGUYASABKAlSBGRhdGUSGAoHcmV2ZW51ZRgCIAEoAV'
    'IHcmV2ZW51ZRIfCgtvcmRlcl9jb3VudBgDIAEoBVIKb3JkZXJDb3VudA==');

@$core.Deprecated('Use reportDescriptor instead')
const Report$json = {
  '1': 'Report',
  '2': [
    {
      '1': 'category_analytics',
      '3': 1,
      '4': 3,
      '5': 11,
      '6': '.quickcart.CategoryAnalytics',
      '10': 'categoryAnalytics'
    },
    {
      '1': 'payment_method_analytics',
      '3': 2,
      '4': 3,
      '5': 11,
      '6': '.quickcart.PaymentMethodAnalytics',
      '10': 'paymentMethodAnalytics'
    },
    {
      '1': 'order_status_analytics',
      '3': 3,
      '4': 3,
      '5': 11,
      '6': '.quickcart.OrderStatusAnalytics',
      '10': 'orderStatusAnalytics'
    },
    {
      '1': 'monthly_revenue',
      '3': 4,
      '4': 3,
      '5': 11,
      '6': '.quickcart.MonthlyRevenueData',
      '10': 'monthlyRevenue'
    },
    {
      '1': 'daily_revenue',
      '3': 5,
      '4': 3,
      '5': 11,
      '6': '.quickcart.DailyRevenueData',
      '10': 'dailyRevenue'
    },
    {
      '1': 'growth_rates',
      '3': 6,
      '4': 3,
      '5': 11,
      '6': '.quickcart.Report.GrowthRatesEntry',
      '10': 'growthRates'
    },
  ],
  '3': [Report_GrowthRatesEntry$json],
};

@$core.Deprecated('Use reportDescriptor instead')
const Report_GrowthRatesEntry$json = {
  '1': 'GrowthRatesEntry',
  '2': [
    {'1': 'key', '3': 1, '4': 1, '5': 9, '10': 'key'},
    {'1': 'value', '3': 2, '4': 1, '5': 1, '10': 'value'},
  ],
  '7': {'7': true},
};

/// Descriptor for `Report`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List reportDescriptor = $convert.base64Decode(
    'CgZSZXBvcnQSSwoSY2F0ZWdvcnlfYW5hbHl0aWNzGAEgAygLMhwucXVpY2tjYXJ0LkNhdGVnb3'
    'J5QW5hbHl0aWNzUhFjYXRlZ29yeUFuYWx5dGljcxJbChhwYXltZW50X21ldGhvZF9hbmFseXRp'
    'Y3MYAiADKAsyIS5xdWlja2NhcnQuUGF5bWVudE1ldGhvZEFuYWx5dGljc1IWcGF5bWVudE1ldG'
    'hvZEFuYWx5dGljcxJVChZvcmRlcl9zdGF0dXNfYW5hbHl0aWNzGAMgAygLMh8ucXVpY2tjYXJ0'
    'Lk9yZGVyU3RhdHVzQW5hbHl0aWNzUhRvcmRlclN0YXR1c0FuYWx5dGljcxJGCg9tb250aGx5X3'
    'JldmVudWUYBCADKAsyHS5xdWlja2NhcnQuTW9udGhseVJldmVudWVEYXRhUg5tb250aGx5UmV2'
    'ZW51ZRJACg1kYWlseV9yZXZlbnVlGAUgAygLMhsucXVpY2tjYXJ0LkRhaWx5UmV2ZW51ZURhdG'
    'FSDGRhaWx5UmV2ZW51ZRJFCgxncm93dGhfcmF0ZXMYBiADKAsyIi5xdWlja2NhcnQuUmVwb3J0'
    'Lkdyb3d0aFJhdGVzRW50cnlSC2dyb3d0aFJhdGVzGj4KEEdyb3d0aFJhdGVzRW50cnkSEAoDa2'
    'V5GAEgASgJUgNrZXkSFAoFdmFsdWUYAiABKAFSBXZhbHVlOgI4AQ==');

@$core.Deprecated('Use reportRequestDescriptor instead')
const ReportRequest$json = {
  '1': 'ReportRequest',
  '2': [
    {'1': 'start_date', '3': 1, '4': 1, '5': 9, '10': 'startDate'},
    {'1': 'end_date', '3': 2, '4': 1, '5': 9, '10': 'endDate'},
    {'1': 'period', '3': 3, '4': 1, '5': 9, '10': 'period'},
  ],
};

/// Descriptor for `ReportRequest`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List reportRequestDescriptor = $convert.base64Decode(
    'Cg1SZXBvcnRSZXF1ZXN0Eh0KCnN0YXJ0X2RhdGUYASABKAlSCXN0YXJ0RGF0ZRIZCghlbmRfZG'
    'F0ZRgCIAEoCVIHZW5kRGF0ZRIWCgZwZXJpb2QYAyABKAlSBnBlcmlvZA==');
