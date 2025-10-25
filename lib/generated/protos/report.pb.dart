// This is a generated file - do not edit.
//
// Generated from report.proto.

// @dart = 3.3

// ignore_for_file: annotate_overrides, camel_case_types, comment_references
// ignore_for_file: constant_identifier_names
// ignore_for_file: curly_braces_in_flow_control_structures
// ignore_for_file: deprecated_member_use_from_same_package, library_prefixes
// ignore_for_file: non_constant_identifier_names

import 'dart:core' as $core;

import 'package:protobuf/protobuf.dart' as $pb;

export 'package:protobuf/protobuf.dart' show GeneratedMessageGenericExtensions;

class CategoryAnalytics extends $pb.GeneratedMessage {
  factory CategoryAnalytics({
    $core.String? category,
    $core.double? salesAmount,
    $core.int? orderCount,
    $core.double? percentage,
  }) {
    final result = create();
    if (category != null) result.category = category;
    if (salesAmount != null) result.salesAmount = salesAmount;
    if (orderCount != null) result.orderCount = orderCount;
    if (percentage != null) result.percentage = percentage;
    return result;
  }

  CategoryAnalytics._();

  factory CategoryAnalytics.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      create()..mergeFromBuffer(data, registry);
  factory CategoryAnalytics.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      create()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'CategoryAnalytics',
      package: const $pb.PackageName(_omitMessageNames ? '' : 'quickcart'),
      createEmptyInstance: create)
    ..aOS(1, _omitFieldNames ? '' : 'category')
    ..a<$core.double>(
        2, _omitFieldNames ? '' : 'salesAmount', $pb.PbFieldType.OD)
    ..a<$core.int>(3, _omitFieldNames ? '' : 'orderCount', $pb.PbFieldType.O3)
    ..a<$core.double>(
        4, _omitFieldNames ? '' : 'percentage', $pb.PbFieldType.OD)
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  CategoryAnalytics clone() => CategoryAnalytics()..mergeFromMessage(this);
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  CategoryAnalytics copyWith(void Function(CategoryAnalytics) updates) =>
      super.copyWith((message) => updates(message as CategoryAnalytics))
          as CategoryAnalytics;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  static CategoryAnalytics create() => CategoryAnalytics._();
  @$core.override
  CategoryAnalytics createEmptyInstance() => create();
  static $pb.PbList<CategoryAnalytics> createRepeated() =>
      $pb.PbList<CategoryAnalytics>();
  @$core.pragma('dart2js:noInline')
  static CategoryAnalytics getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<CategoryAnalytics>(create);
  static CategoryAnalytics? _defaultInstance;

  @$pb.TagNumber(1)
  $core.String get category => $_getSZ(0);
  @$pb.TagNumber(1)
  set category($core.String value) => $_setString(0, value);
  @$pb.TagNumber(1)
  $core.bool hasCategory() => $_has(0);
  @$pb.TagNumber(1)
  void clearCategory() => $_clearField(1);

  @$pb.TagNumber(2)
  $core.double get salesAmount => $_getN(1);
  @$pb.TagNumber(2)
  set salesAmount($core.double value) => $_setDouble(1, value);
  @$pb.TagNumber(2)
  $core.bool hasSalesAmount() => $_has(1);
  @$pb.TagNumber(2)
  void clearSalesAmount() => $_clearField(2);

  @$pb.TagNumber(3)
  $core.int get orderCount => $_getIZ(2);
  @$pb.TagNumber(3)
  set orderCount($core.int value) => $_setSignedInt32(2, value);
  @$pb.TagNumber(3)
  $core.bool hasOrderCount() => $_has(2);
  @$pb.TagNumber(3)
  void clearOrderCount() => $_clearField(3);

  @$pb.TagNumber(4)
  $core.double get percentage => $_getN(3);
  @$pb.TagNumber(4)
  set percentage($core.double value) => $_setDouble(3, value);
  @$pb.TagNumber(4)
  $core.bool hasPercentage() => $_has(3);
  @$pb.TagNumber(4)
  void clearPercentage() => $_clearField(4);
}

class PaymentMethodAnalytics extends $pb.GeneratedMessage {
  factory PaymentMethodAnalytics({
    $core.String? method,
    $core.double? amount,
    $core.int? count,
    $core.double? percentage,
  }) {
    final result = create();
    if (method != null) result.method = method;
    if (amount != null) result.amount = amount;
    if (count != null) result.count = count;
    if (percentage != null) result.percentage = percentage;
    return result;
  }

  PaymentMethodAnalytics._();

  factory PaymentMethodAnalytics.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      create()..mergeFromBuffer(data, registry);
  factory PaymentMethodAnalytics.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      create()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'PaymentMethodAnalytics',
      package: const $pb.PackageName(_omitMessageNames ? '' : 'quickcart'),
      createEmptyInstance: create)
    ..aOS(1, _omitFieldNames ? '' : 'method')
    ..a<$core.double>(2, _omitFieldNames ? '' : 'amount', $pb.PbFieldType.OD)
    ..a<$core.int>(3, _omitFieldNames ? '' : 'count', $pb.PbFieldType.O3)
    ..a<$core.double>(
        4, _omitFieldNames ? '' : 'percentage', $pb.PbFieldType.OD)
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  PaymentMethodAnalytics clone() =>
      PaymentMethodAnalytics()..mergeFromMessage(this);
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  PaymentMethodAnalytics copyWith(
          void Function(PaymentMethodAnalytics) updates) =>
      super.copyWith((message) => updates(message as PaymentMethodAnalytics))
          as PaymentMethodAnalytics;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  static PaymentMethodAnalytics create() => PaymentMethodAnalytics._();
  @$core.override
  PaymentMethodAnalytics createEmptyInstance() => create();
  static $pb.PbList<PaymentMethodAnalytics> createRepeated() =>
      $pb.PbList<PaymentMethodAnalytics>();
  @$core.pragma('dart2js:noInline')
  static PaymentMethodAnalytics getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<PaymentMethodAnalytics>(create);
  static PaymentMethodAnalytics? _defaultInstance;

  @$pb.TagNumber(1)
  $core.String get method => $_getSZ(0);
  @$pb.TagNumber(1)
  set method($core.String value) => $_setString(0, value);
  @$pb.TagNumber(1)
  $core.bool hasMethod() => $_has(0);
  @$pb.TagNumber(1)
  void clearMethod() => $_clearField(1);

  @$pb.TagNumber(2)
  $core.double get amount => $_getN(1);
  @$pb.TagNumber(2)
  set amount($core.double value) => $_setDouble(1, value);
  @$pb.TagNumber(2)
  $core.bool hasAmount() => $_has(1);
  @$pb.TagNumber(2)
  void clearAmount() => $_clearField(2);

  @$pb.TagNumber(3)
  $core.int get count => $_getIZ(2);
  @$pb.TagNumber(3)
  set count($core.int value) => $_setSignedInt32(2, value);
  @$pb.TagNumber(3)
  $core.bool hasCount() => $_has(2);
  @$pb.TagNumber(3)
  void clearCount() => $_clearField(3);

  @$pb.TagNumber(4)
  $core.double get percentage => $_getN(3);
  @$pb.TagNumber(4)
  set percentage($core.double value) => $_setDouble(3, value);
  @$pb.TagNumber(4)
  $core.bool hasPercentage() => $_has(3);
  @$pb.TagNumber(4)
  void clearPercentage() => $_clearField(4);
}

class OrderStatusAnalytics extends $pb.GeneratedMessage {
  factory OrderStatusAnalytics({
    $core.String? status,
    $core.int? count,
    $core.double? percentage,
  }) {
    final result = create();
    if (status != null) result.status = status;
    if (count != null) result.count = count;
    if (percentage != null) result.percentage = percentage;
    return result;
  }

  OrderStatusAnalytics._();

  factory OrderStatusAnalytics.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      create()..mergeFromBuffer(data, registry);
  factory OrderStatusAnalytics.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      create()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'OrderStatusAnalytics',
      package: const $pb.PackageName(_omitMessageNames ? '' : 'quickcart'),
      createEmptyInstance: create)
    ..aOS(1, _omitFieldNames ? '' : 'status')
    ..a<$core.int>(2, _omitFieldNames ? '' : 'count', $pb.PbFieldType.O3)
    ..a<$core.double>(
        3, _omitFieldNames ? '' : 'percentage', $pb.PbFieldType.OD)
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  OrderStatusAnalytics clone() =>
      OrderStatusAnalytics()..mergeFromMessage(this);
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  OrderStatusAnalytics copyWith(void Function(OrderStatusAnalytics) updates) =>
      super.copyWith((message) => updates(message as OrderStatusAnalytics))
          as OrderStatusAnalytics;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  static OrderStatusAnalytics create() => OrderStatusAnalytics._();
  @$core.override
  OrderStatusAnalytics createEmptyInstance() => create();
  static $pb.PbList<OrderStatusAnalytics> createRepeated() =>
      $pb.PbList<OrderStatusAnalytics>();
  @$core.pragma('dart2js:noInline')
  static OrderStatusAnalytics getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<OrderStatusAnalytics>(create);
  static OrderStatusAnalytics? _defaultInstance;

  @$pb.TagNumber(1)
  $core.String get status => $_getSZ(0);
  @$pb.TagNumber(1)
  set status($core.String value) => $_setString(0, value);
  @$pb.TagNumber(1)
  $core.bool hasStatus() => $_has(0);
  @$pb.TagNumber(1)
  void clearStatus() => $_clearField(1);

  @$pb.TagNumber(2)
  $core.int get count => $_getIZ(1);
  @$pb.TagNumber(2)
  set count($core.int value) => $_setSignedInt32(1, value);
  @$pb.TagNumber(2)
  $core.bool hasCount() => $_has(1);
  @$pb.TagNumber(2)
  void clearCount() => $_clearField(2);

  @$pb.TagNumber(3)
  $core.double get percentage => $_getN(2);
  @$pb.TagNumber(3)
  set percentage($core.double value) => $_setDouble(2, value);
  @$pb.TagNumber(3)
  $core.bool hasPercentage() => $_has(2);
  @$pb.TagNumber(3)
  void clearPercentage() => $_clearField(3);
}

class MonthlyRevenueData extends $pb.GeneratedMessage {
  factory MonthlyRevenueData({
    $core.String? month,
    $core.int? year,
    $core.double? revenue,
    $core.int? orderCount,
  }) {
    final result = create();
    if (month != null) result.month = month;
    if (year != null) result.year = year;
    if (revenue != null) result.revenue = revenue;
    if (orderCount != null) result.orderCount = orderCount;
    return result;
  }

  MonthlyRevenueData._();

  factory MonthlyRevenueData.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      create()..mergeFromBuffer(data, registry);
  factory MonthlyRevenueData.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      create()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'MonthlyRevenueData',
      package: const $pb.PackageName(_omitMessageNames ? '' : 'quickcart'),
      createEmptyInstance: create)
    ..aOS(1, _omitFieldNames ? '' : 'month')
    ..a<$core.int>(2, _omitFieldNames ? '' : 'year', $pb.PbFieldType.O3)
    ..a<$core.double>(3, _omitFieldNames ? '' : 'revenue', $pb.PbFieldType.OD)
    ..a<$core.int>(4, _omitFieldNames ? '' : 'orderCount', $pb.PbFieldType.O3)
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  MonthlyRevenueData clone() => MonthlyRevenueData()..mergeFromMessage(this);
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  MonthlyRevenueData copyWith(void Function(MonthlyRevenueData) updates) =>
      super.copyWith((message) => updates(message as MonthlyRevenueData))
          as MonthlyRevenueData;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  static MonthlyRevenueData create() => MonthlyRevenueData._();
  @$core.override
  MonthlyRevenueData createEmptyInstance() => create();
  static $pb.PbList<MonthlyRevenueData> createRepeated() =>
      $pb.PbList<MonthlyRevenueData>();
  @$core.pragma('dart2js:noInline')
  static MonthlyRevenueData getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<MonthlyRevenueData>(create);
  static MonthlyRevenueData? _defaultInstance;

  @$pb.TagNumber(1)
  $core.String get month => $_getSZ(0);
  @$pb.TagNumber(1)
  set month($core.String value) => $_setString(0, value);
  @$pb.TagNumber(1)
  $core.bool hasMonth() => $_has(0);
  @$pb.TagNumber(1)
  void clearMonth() => $_clearField(1);

  @$pb.TagNumber(2)
  $core.int get year => $_getIZ(1);
  @$pb.TagNumber(2)
  set year($core.int value) => $_setSignedInt32(1, value);
  @$pb.TagNumber(2)
  $core.bool hasYear() => $_has(1);
  @$pb.TagNumber(2)
  void clearYear() => $_clearField(2);

  @$pb.TagNumber(3)
  $core.double get revenue => $_getN(2);
  @$pb.TagNumber(3)
  set revenue($core.double value) => $_setDouble(2, value);
  @$pb.TagNumber(3)
  $core.bool hasRevenue() => $_has(2);
  @$pb.TagNumber(3)
  void clearRevenue() => $_clearField(3);

  @$pb.TagNumber(4)
  $core.int get orderCount => $_getIZ(3);
  @$pb.TagNumber(4)
  set orderCount($core.int value) => $_setSignedInt32(3, value);
  @$pb.TagNumber(4)
  $core.bool hasOrderCount() => $_has(3);
  @$pb.TagNumber(4)
  void clearOrderCount() => $_clearField(4);
}

class DailyRevenueData extends $pb.GeneratedMessage {
  factory DailyRevenueData({
    $core.String? date,
    $core.double? revenue,
    $core.int? orderCount,
  }) {
    final result = create();
    if (date != null) result.date = date;
    if (revenue != null) result.revenue = revenue;
    if (orderCount != null) result.orderCount = orderCount;
    return result;
  }

  DailyRevenueData._();

  factory DailyRevenueData.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      create()..mergeFromBuffer(data, registry);
  factory DailyRevenueData.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      create()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'DailyRevenueData',
      package: const $pb.PackageName(_omitMessageNames ? '' : 'quickcart'),
      createEmptyInstance: create)
    ..aOS(1, _omitFieldNames ? '' : 'date')
    ..a<$core.double>(2, _omitFieldNames ? '' : 'revenue', $pb.PbFieldType.OD)
    ..a<$core.int>(3, _omitFieldNames ? '' : 'orderCount', $pb.PbFieldType.O3)
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  DailyRevenueData clone() => DailyRevenueData()..mergeFromMessage(this);
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  DailyRevenueData copyWith(void Function(DailyRevenueData) updates) =>
      super.copyWith((message) => updates(message as DailyRevenueData))
          as DailyRevenueData;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  static DailyRevenueData create() => DailyRevenueData._();
  @$core.override
  DailyRevenueData createEmptyInstance() => create();
  static $pb.PbList<DailyRevenueData> createRepeated() =>
      $pb.PbList<DailyRevenueData>();
  @$core.pragma('dart2js:noInline')
  static DailyRevenueData getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<DailyRevenueData>(create);
  static DailyRevenueData? _defaultInstance;

  @$pb.TagNumber(1)
  $core.String get date => $_getSZ(0);
  @$pb.TagNumber(1)
  set date($core.String value) => $_setString(0, value);
  @$pb.TagNumber(1)
  $core.bool hasDate() => $_has(0);
  @$pb.TagNumber(1)
  void clearDate() => $_clearField(1);

  @$pb.TagNumber(2)
  $core.double get revenue => $_getN(1);
  @$pb.TagNumber(2)
  set revenue($core.double value) => $_setDouble(1, value);
  @$pb.TagNumber(2)
  $core.bool hasRevenue() => $_has(1);
  @$pb.TagNumber(2)
  void clearRevenue() => $_clearField(2);

  @$pb.TagNumber(3)
  $core.int get orderCount => $_getIZ(2);
  @$pb.TagNumber(3)
  set orderCount($core.int value) => $_setSignedInt32(2, value);
  @$pb.TagNumber(3)
  $core.bool hasOrderCount() => $_has(2);
  @$pb.TagNumber(3)
  void clearOrderCount() => $_clearField(3);
}

class Report extends $pb.GeneratedMessage {
  factory Report({
    $core.Iterable<CategoryAnalytics>? categoryAnalytics,
    $core.Iterable<PaymentMethodAnalytics>? paymentMethodAnalytics,
    $core.Iterable<OrderStatusAnalytics>? orderStatusAnalytics,
    $core.Iterable<MonthlyRevenueData>? monthlyRevenue,
    $core.Iterable<DailyRevenueData>? dailyRevenue,
    $core.Iterable<$core.MapEntry<$core.String, $core.double>>? growthRates,
  }) {
    final result = create();
    if (categoryAnalytics != null)
      result.categoryAnalytics.addAll(categoryAnalytics);
    if (paymentMethodAnalytics != null)
      result.paymentMethodAnalytics.addAll(paymentMethodAnalytics);
    if (orderStatusAnalytics != null)
      result.orderStatusAnalytics.addAll(orderStatusAnalytics);
    if (monthlyRevenue != null) result.monthlyRevenue.addAll(monthlyRevenue);
    if (dailyRevenue != null) result.dailyRevenue.addAll(dailyRevenue);
    if (growthRates != null) result.growthRates.addEntries(growthRates);
    return result;
  }

  Report._();

  factory Report.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      create()..mergeFromBuffer(data, registry);
  factory Report.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      create()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'Report',
      package: const $pb.PackageName(_omitMessageNames ? '' : 'quickcart'),
      createEmptyInstance: create)
    ..pc<CategoryAnalytics>(
        1, _omitFieldNames ? '' : 'categoryAnalytics', $pb.PbFieldType.PM,
        subBuilder: CategoryAnalytics.create)
    ..pc<PaymentMethodAnalytics>(
        2, _omitFieldNames ? '' : 'paymentMethodAnalytics', $pb.PbFieldType.PM,
        subBuilder: PaymentMethodAnalytics.create)
    ..pc<OrderStatusAnalytics>(
        3, _omitFieldNames ? '' : 'orderStatusAnalytics', $pb.PbFieldType.PM,
        subBuilder: OrderStatusAnalytics.create)
    ..pc<MonthlyRevenueData>(
        4, _omitFieldNames ? '' : 'monthlyRevenue', $pb.PbFieldType.PM,
        subBuilder: MonthlyRevenueData.create)
    ..pc<DailyRevenueData>(
        5, _omitFieldNames ? '' : 'dailyRevenue', $pb.PbFieldType.PM,
        subBuilder: DailyRevenueData.create)
    ..m<$core.String, $core.double>(6, _omitFieldNames ? '' : 'growthRates',
        entryClassName: 'Report.GrowthRatesEntry',
        keyFieldType: $pb.PbFieldType.OS,
        valueFieldType: $pb.PbFieldType.OD,
        packageName: const $pb.PackageName('quickcart'))
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  Report clone() => Report()..mergeFromMessage(this);
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  Report copyWith(void Function(Report) updates) =>
      super.copyWith((message) => updates(message as Report)) as Report;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  static Report create() => Report._();
  @$core.override
  Report createEmptyInstance() => create();
  static $pb.PbList<Report> createRepeated() => $pb.PbList<Report>();
  @$core.pragma('dart2js:noInline')
  static Report getDefault() =>
      _defaultInstance ??= $pb.GeneratedMessage.$_defaultFor<Report>(create);
  static Report? _defaultInstance;

  @$pb.TagNumber(1)
  $pb.PbList<CategoryAnalytics> get categoryAnalytics => $_getList(0);

  @$pb.TagNumber(2)
  $pb.PbList<PaymentMethodAnalytics> get paymentMethodAnalytics => $_getList(1);

  @$pb.TagNumber(3)
  $pb.PbList<OrderStatusAnalytics> get orderStatusAnalytics => $_getList(2);

  @$pb.TagNumber(4)
  $pb.PbList<MonthlyRevenueData> get monthlyRevenue => $_getList(3);

  @$pb.TagNumber(5)
  $pb.PbList<DailyRevenueData> get dailyRevenue => $_getList(4);

  @$pb.TagNumber(6)
  $pb.PbMap<$core.String, $core.double> get growthRates => $_getMap(5);
}

class ReportRequest extends $pb.GeneratedMessage {
  factory ReportRequest({
    $core.String? startDate,
    $core.String? endDate,
    $core.String? period,
  }) {
    final result = create();
    if (startDate != null) result.startDate = startDate;
    if (endDate != null) result.endDate = endDate;
    if (period != null) result.period = period;
    return result;
  }

  ReportRequest._();

  factory ReportRequest.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      create()..mergeFromBuffer(data, registry);
  factory ReportRequest.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      create()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'ReportRequest',
      package: const $pb.PackageName(_omitMessageNames ? '' : 'quickcart'),
      createEmptyInstance: create)
    ..aOS(1, _omitFieldNames ? '' : 'startDate')
    ..aOS(2, _omitFieldNames ? '' : 'endDate')
    ..aOS(3, _omitFieldNames ? '' : 'period')
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  ReportRequest clone() => ReportRequest()..mergeFromMessage(this);
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  ReportRequest copyWith(void Function(ReportRequest) updates) =>
      super.copyWith((message) => updates(message as ReportRequest))
          as ReportRequest;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  static ReportRequest create() => ReportRequest._();
  @$core.override
  ReportRequest createEmptyInstance() => create();
  static $pb.PbList<ReportRequest> createRepeated() =>
      $pb.PbList<ReportRequest>();
  @$core.pragma('dart2js:noInline')
  static ReportRequest getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<ReportRequest>(create);
  static ReportRequest? _defaultInstance;

  @$pb.TagNumber(1)
  $core.String get startDate => $_getSZ(0);
  @$pb.TagNumber(1)
  set startDate($core.String value) => $_setString(0, value);
  @$pb.TagNumber(1)
  $core.bool hasStartDate() => $_has(0);
  @$pb.TagNumber(1)
  void clearStartDate() => $_clearField(1);

  @$pb.TagNumber(2)
  $core.String get endDate => $_getSZ(1);
  @$pb.TagNumber(2)
  set endDate($core.String value) => $_setString(1, value);
  @$pb.TagNumber(2)
  $core.bool hasEndDate() => $_has(1);
  @$pb.TagNumber(2)
  void clearEndDate() => $_clearField(2);

  @$pb.TagNumber(3)
  $core.String get period => $_getSZ(2);
  @$pb.TagNumber(3)
  set period($core.String value) => $_setString(2, value);
  @$pb.TagNumber(3)
  $core.bool hasPeriod() => $_has(2);
  @$pb.TagNumber(3)
  void clearPeriod() => $_clearField(3);
}

const $core.bool _omitFieldNames =
    $core.bool.fromEnvironment('protobuf.omit_field_names');
const $core.bool _omitMessageNames =
    $core.bool.fromEnvironment('protobuf.omit_message_names');
