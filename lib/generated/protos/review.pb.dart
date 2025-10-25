// This is a generated file - do not edit.
//
// Generated from review.proto.

// @dart = 3.3

// ignore_for_file: annotate_overrides, camel_case_types, comment_references
// ignore_for_file: constant_identifier_names
// ignore_for_file: curly_braces_in_flow_control_structures
// ignore_for_file: deprecated_member_use_from_same_package, library_prefixes
// ignore_for_file: non_constant_identifier_names

import 'dart:core' as $core;

import 'package:protobuf/protobuf.dart' as $pb;

export 'package:protobuf/protobuf.dart' show GeneratedMessageGenericExtensions;

class Review extends $pb.GeneratedMessage {
  factory Review({
    $core.String? id,
    $core.String? userId,
    $core.String? productId,
    $core.int? rating,
    $core.String? commentEn,
    $core.String? commentNp,
    $core.String? comment,
    $core.String? createdAt,
    $core.String? updatedAt,
    $core.String? userName,
  }) {
    final result = create();
    if (id != null) result.id = id;
    if (userId != null) result.userId = userId;
    if (productId != null) result.productId = productId;
    if (rating != null) result.rating = rating;
    if (commentEn != null) result.commentEn = commentEn;
    if (commentNp != null) result.commentNp = commentNp;
    if (comment != null) result.comment = comment;
    if (createdAt != null) result.createdAt = createdAt;
    if (updatedAt != null) result.updatedAt = updatedAt;
    if (userName != null) result.userName = userName;
    return result;
  }

  Review._();

  factory Review.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      create()..mergeFromBuffer(data, registry);
  factory Review.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      create()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'Review',
      package: const $pb.PackageName(_omitMessageNames ? '' : 'quickcart'),
      createEmptyInstance: create)
    ..aOS(1, _omitFieldNames ? '' : 'id')
    ..aOS(2, _omitFieldNames ? '' : 'userId')
    ..aOS(3, _omitFieldNames ? '' : 'productId')
    ..a<$core.int>(4, _omitFieldNames ? '' : 'rating', $pb.PbFieldType.O3)
    ..aOS(5, _omitFieldNames ? '' : 'commentEn')
    ..aOS(6, _omitFieldNames ? '' : 'commentNp')
    ..aOS(7, _omitFieldNames ? '' : 'comment')
    ..aOS(8, _omitFieldNames ? '' : 'createdAt')
    ..aOS(9, _omitFieldNames ? '' : 'updatedAt')
    ..aOS(10, _omitFieldNames ? '' : 'userName')
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  Review clone() => Review()..mergeFromMessage(this);
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  Review copyWith(void Function(Review) updates) =>
      super.copyWith((message) => updates(message as Review)) as Review;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  static Review create() => Review._();
  @$core.override
  Review createEmptyInstance() => create();
  static $pb.PbList<Review> createRepeated() => $pb.PbList<Review>();
  @$core.pragma('dart2js:noInline')
  static Review getDefault() =>
      _defaultInstance ??= $pb.GeneratedMessage.$_defaultFor<Review>(create);
  static Review? _defaultInstance;

  @$pb.TagNumber(1)
  $core.String get id => $_getSZ(0);
  @$pb.TagNumber(1)
  set id($core.String value) => $_setString(0, value);
  @$pb.TagNumber(1)
  $core.bool hasId() => $_has(0);
  @$pb.TagNumber(1)
  void clearId() => $_clearField(1);

  @$pb.TagNumber(2)
  $core.String get userId => $_getSZ(1);
  @$pb.TagNumber(2)
  set userId($core.String value) => $_setString(1, value);
  @$pb.TagNumber(2)
  $core.bool hasUserId() => $_has(1);
  @$pb.TagNumber(2)
  void clearUserId() => $_clearField(2);

  @$pb.TagNumber(3)
  $core.String get productId => $_getSZ(2);
  @$pb.TagNumber(3)
  set productId($core.String value) => $_setString(2, value);
  @$pb.TagNumber(3)
  $core.bool hasProductId() => $_has(2);
  @$pb.TagNumber(3)
  void clearProductId() => $_clearField(3);

  @$pb.TagNumber(4)
  $core.int get rating => $_getIZ(3);
  @$pb.TagNumber(4)
  set rating($core.int value) => $_setSignedInt32(3, value);
  @$pb.TagNumber(4)
  $core.bool hasRating() => $_has(3);
  @$pb.TagNumber(4)
  void clearRating() => $_clearField(4);

  @$pb.TagNumber(5)
  $core.String get commentEn => $_getSZ(4);
  @$pb.TagNumber(5)
  set commentEn($core.String value) => $_setString(4, value);
  @$pb.TagNumber(5)
  $core.bool hasCommentEn() => $_has(4);
  @$pb.TagNumber(5)
  void clearCommentEn() => $_clearField(5);

  @$pb.TagNumber(6)
  $core.String get commentNp => $_getSZ(5);
  @$pb.TagNumber(6)
  set commentNp($core.String value) => $_setString(5, value);
  @$pb.TagNumber(6)
  $core.bool hasCommentNp() => $_has(5);
  @$pb.TagNumber(6)
  void clearCommentNp() => $_clearField(6);

  @$pb.TagNumber(7)
  $core.String get comment => $_getSZ(6);
  @$pb.TagNumber(7)
  set comment($core.String value) => $_setString(6, value);
  @$pb.TagNumber(7)
  $core.bool hasComment() => $_has(6);
  @$pb.TagNumber(7)
  void clearComment() => $_clearField(7);

  @$pb.TagNumber(8)
  $core.String get createdAt => $_getSZ(7);
  @$pb.TagNumber(8)
  set createdAt($core.String value) => $_setString(7, value);
  @$pb.TagNumber(8)
  $core.bool hasCreatedAt() => $_has(7);
  @$pb.TagNumber(8)
  void clearCreatedAt() => $_clearField(8);

  @$pb.TagNumber(9)
  $core.String get updatedAt => $_getSZ(8);
  @$pb.TagNumber(9)
  set updatedAt($core.String value) => $_setString(8, value);
  @$pb.TagNumber(9)
  $core.bool hasUpdatedAt() => $_has(8);
  @$pb.TagNumber(9)
  void clearUpdatedAt() => $_clearField(9);

  @$pb.TagNumber(10)
  $core.String get userName => $_getSZ(9);
  @$pb.TagNumber(10)
  set userName($core.String value) => $_setString(9, value);
  @$pb.TagNumber(10)
  $core.bool hasUserName() => $_has(9);
  @$pb.TagNumber(10)
  void clearUserName() => $_clearField(10);
}

class ReviewStatistics extends $pb.GeneratedMessage {
  factory ReviewStatistics({
    $core.double? average,
    $core.int? count,
    $core.Iterable<$core.MapEntry<$core.String, $core.int>>? distribution,
  }) {
    final result = create();
    if (average != null) result.average = average;
    if (count != null) result.count = count;
    if (distribution != null) result.distribution.addEntries(distribution);
    return result;
  }

  ReviewStatistics._();

  factory ReviewStatistics.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      create()..mergeFromBuffer(data, registry);
  factory ReviewStatistics.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      create()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'ReviewStatistics',
      package: const $pb.PackageName(_omitMessageNames ? '' : 'quickcart'),
      createEmptyInstance: create)
    ..a<$core.double>(1, _omitFieldNames ? '' : 'average', $pb.PbFieldType.OD)
    ..a<$core.int>(2, _omitFieldNames ? '' : 'count', $pb.PbFieldType.O3)
    ..m<$core.String, $core.int>(3, _omitFieldNames ? '' : 'distribution',
        entryClassName: 'ReviewStatistics.DistributionEntry',
        keyFieldType: $pb.PbFieldType.OS,
        valueFieldType: $pb.PbFieldType.O3,
        packageName: const $pb.PackageName('quickcart'))
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  ReviewStatistics clone() => ReviewStatistics()..mergeFromMessage(this);
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  ReviewStatistics copyWith(void Function(ReviewStatistics) updates) =>
      super.copyWith((message) => updates(message as ReviewStatistics))
          as ReviewStatistics;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  static ReviewStatistics create() => ReviewStatistics._();
  @$core.override
  ReviewStatistics createEmptyInstance() => create();
  static $pb.PbList<ReviewStatistics> createRepeated() =>
      $pb.PbList<ReviewStatistics>();
  @$core.pragma('dart2js:noInline')
  static ReviewStatistics getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<ReviewStatistics>(create);
  static ReviewStatistics? _defaultInstance;

  @$pb.TagNumber(1)
  $core.double get average => $_getN(0);
  @$pb.TagNumber(1)
  set average($core.double value) => $_setDouble(0, value);
  @$pb.TagNumber(1)
  $core.bool hasAverage() => $_has(0);
  @$pb.TagNumber(1)
  void clearAverage() => $_clearField(1);

  @$pb.TagNumber(2)
  $core.int get count => $_getIZ(1);
  @$pb.TagNumber(2)
  set count($core.int value) => $_setSignedInt32(1, value);
  @$pb.TagNumber(2)
  $core.bool hasCount() => $_has(1);
  @$pb.TagNumber(2)
  void clearCount() => $_clearField(2);

  @$pb.TagNumber(3)
  $pb.PbMap<$core.String, $core.int> get distribution => $_getMap(2);
}

class ProductReviewsResponse extends $pb.GeneratedMessage {
  factory ProductReviewsResponse({
    $core.Iterable<Review>? reviews,
    ReviewStatistics? stats,
  }) {
    final result = create();
    if (reviews != null) result.reviews.addAll(reviews);
    if (stats != null) result.stats = stats;
    return result;
  }

  ProductReviewsResponse._();

  factory ProductReviewsResponse.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      create()..mergeFromBuffer(data, registry);
  factory ProductReviewsResponse.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      create()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'ProductReviewsResponse',
      package: const $pb.PackageName(_omitMessageNames ? '' : 'quickcart'),
      createEmptyInstance: create)
    ..pc<Review>(1, _omitFieldNames ? '' : 'reviews', $pb.PbFieldType.PM,
        subBuilder: Review.create)
    ..aOM<ReviewStatistics>(2, _omitFieldNames ? '' : 'stats',
        subBuilder: ReviewStatistics.create)
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  ProductReviewsResponse clone() =>
      ProductReviewsResponse()..mergeFromMessage(this);
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  ProductReviewsResponse copyWith(
          void Function(ProductReviewsResponse) updates) =>
      super.copyWith((message) => updates(message as ProductReviewsResponse))
          as ProductReviewsResponse;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  static ProductReviewsResponse create() => ProductReviewsResponse._();
  @$core.override
  ProductReviewsResponse createEmptyInstance() => create();
  static $pb.PbList<ProductReviewsResponse> createRepeated() =>
      $pb.PbList<ProductReviewsResponse>();
  @$core.pragma('dart2js:noInline')
  static ProductReviewsResponse getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<ProductReviewsResponse>(create);
  static ProductReviewsResponse? _defaultInstance;

  @$pb.TagNumber(1)
  $pb.PbList<Review> get reviews => $_getList(0);

  @$pb.TagNumber(2)
  ReviewStatistics get stats => $_getN(1);
  @$pb.TagNumber(2)
  set stats(ReviewStatistics value) => $_setField(2, value);
  @$pb.TagNumber(2)
  $core.bool hasStats() => $_has(1);
  @$pb.TagNumber(2)
  void clearStats() => $_clearField(2);
  @$pb.TagNumber(2)
  ReviewStatistics ensureStats() => $_ensure(1);
}

class CreateReviewRequest extends $pb.GeneratedMessage {
  factory CreateReviewRequest({
    $core.String? productId,
    $core.int? rating,
    $core.String? commentEn,
    $core.String? commentNp,
  }) {
    final result = create();
    if (productId != null) result.productId = productId;
    if (rating != null) result.rating = rating;
    if (commentEn != null) result.commentEn = commentEn;
    if (commentNp != null) result.commentNp = commentNp;
    return result;
  }

  CreateReviewRequest._();

  factory CreateReviewRequest.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      create()..mergeFromBuffer(data, registry);
  factory CreateReviewRequest.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      create()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'CreateReviewRequest',
      package: const $pb.PackageName(_omitMessageNames ? '' : 'quickcart'),
      createEmptyInstance: create)
    ..aOS(1, _omitFieldNames ? '' : 'productId')
    ..a<$core.int>(2, _omitFieldNames ? '' : 'rating', $pb.PbFieldType.O3)
    ..aOS(3, _omitFieldNames ? '' : 'commentEn')
    ..aOS(4, _omitFieldNames ? '' : 'commentNp')
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  CreateReviewRequest clone() => CreateReviewRequest()..mergeFromMessage(this);
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  CreateReviewRequest copyWith(void Function(CreateReviewRequest) updates) =>
      super.copyWith((message) => updates(message as CreateReviewRequest))
          as CreateReviewRequest;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  static CreateReviewRequest create() => CreateReviewRequest._();
  @$core.override
  CreateReviewRequest createEmptyInstance() => create();
  static $pb.PbList<CreateReviewRequest> createRepeated() =>
      $pb.PbList<CreateReviewRequest>();
  @$core.pragma('dart2js:noInline')
  static CreateReviewRequest getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<CreateReviewRequest>(create);
  static CreateReviewRequest? _defaultInstance;

  @$pb.TagNumber(1)
  $core.String get productId => $_getSZ(0);
  @$pb.TagNumber(1)
  set productId($core.String value) => $_setString(0, value);
  @$pb.TagNumber(1)
  $core.bool hasProductId() => $_has(0);
  @$pb.TagNumber(1)
  void clearProductId() => $_clearField(1);

  @$pb.TagNumber(2)
  $core.int get rating => $_getIZ(1);
  @$pb.TagNumber(2)
  set rating($core.int value) => $_setSignedInt32(1, value);
  @$pb.TagNumber(2)
  $core.bool hasRating() => $_has(1);
  @$pb.TagNumber(2)
  void clearRating() => $_clearField(2);

  @$pb.TagNumber(3)
  $core.String get commentEn => $_getSZ(2);
  @$pb.TagNumber(3)
  set commentEn($core.String value) => $_setString(2, value);
  @$pb.TagNumber(3)
  $core.bool hasCommentEn() => $_has(2);
  @$pb.TagNumber(3)
  void clearCommentEn() => $_clearField(3);

  @$pb.TagNumber(4)
  $core.String get commentNp => $_getSZ(3);
  @$pb.TagNumber(4)
  set commentNp($core.String value) => $_setString(3, value);
  @$pb.TagNumber(4)
  $core.bool hasCommentNp() => $_has(3);
  @$pb.TagNumber(4)
  void clearCommentNp() => $_clearField(4);
}

class UpdateReviewRequest extends $pb.GeneratedMessage {
  factory UpdateReviewRequest({
    $core.int? rating,
    $core.String? commentEn,
    $core.String? commentNp,
  }) {
    final result = create();
    if (rating != null) result.rating = rating;
    if (commentEn != null) result.commentEn = commentEn;
    if (commentNp != null) result.commentNp = commentNp;
    return result;
  }

  UpdateReviewRequest._();

  factory UpdateReviewRequest.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      create()..mergeFromBuffer(data, registry);
  factory UpdateReviewRequest.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      create()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'UpdateReviewRequest',
      package: const $pb.PackageName(_omitMessageNames ? '' : 'quickcart'),
      createEmptyInstance: create)
    ..a<$core.int>(1, _omitFieldNames ? '' : 'rating', $pb.PbFieldType.O3)
    ..aOS(2, _omitFieldNames ? '' : 'commentEn')
    ..aOS(3, _omitFieldNames ? '' : 'commentNp')
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  UpdateReviewRequest clone() => UpdateReviewRequest()..mergeFromMessage(this);
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  UpdateReviewRequest copyWith(void Function(UpdateReviewRequest) updates) =>
      super.copyWith((message) => updates(message as UpdateReviewRequest))
          as UpdateReviewRequest;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  static UpdateReviewRequest create() => UpdateReviewRequest._();
  @$core.override
  UpdateReviewRequest createEmptyInstance() => create();
  static $pb.PbList<UpdateReviewRequest> createRepeated() =>
      $pb.PbList<UpdateReviewRequest>();
  @$core.pragma('dart2js:noInline')
  static UpdateReviewRequest getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<UpdateReviewRequest>(create);
  static UpdateReviewRequest? _defaultInstance;

  @$pb.TagNumber(1)
  $core.int get rating => $_getIZ(0);
  @$pb.TagNumber(1)
  set rating($core.int value) => $_setSignedInt32(0, value);
  @$pb.TagNumber(1)
  $core.bool hasRating() => $_has(0);
  @$pb.TagNumber(1)
  void clearRating() => $_clearField(1);

  @$pb.TagNumber(2)
  $core.String get commentEn => $_getSZ(1);
  @$pb.TagNumber(2)
  set commentEn($core.String value) => $_setString(1, value);
  @$pb.TagNumber(2)
  $core.bool hasCommentEn() => $_has(1);
  @$pb.TagNumber(2)
  void clearCommentEn() => $_clearField(2);

  @$pb.TagNumber(3)
  $core.String get commentNp => $_getSZ(2);
  @$pb.TagNumber(3)
  set commentNp($core.String value) => $_setString(2, value);
  @$pb.TagNumber(3)
  $core.bool hasCommentNp() => $_has(2);
  @$pb.TagNumber(3)
  void clearCommentNp() => $_clearField(3);
}

class ReviewListResponse extends $pb.GeneratedMessage {
  factory ReviewListResponse({
    $core.Iterable<Review>? reviews,
  }) {
    final result = create();
    if (reviews != null) result.reviews.addAll(reviews);
    return result;
  }

  ReviewListResponse._();

  factory ReviewListResponse.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      create()..mergeFromBuffer(data, registry);
  factory ReviewListResponse.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      create()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'ReviewListResponse',
      package: const $pb.PackageName(_omitMessageNames ? '' : 'quickcart'),
      createEmptyInstance: create)
    ..pc<Review>(1, _omitFieldNames ? '' : 'reviews', $pb.PbFieldType.PM,
        subBuilder: Review.create)
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  ReviewListResponse clone() => ReviewListResponse()..mergeFromMessage(this);
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  ReviewListResponse copyWith(void Function(ReviewListResponse) updates) =>
      super.copyWith((message) => updates(message as ReviewListResponse))
          as ReviewListResponse;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  static ReviewListResponse create() => ReviewListResponse._();
  @$core.override
  ReviewListResponse createEmptyInstance() => create();
  static $pb.PbList<ReviewListResponse> createRepeated() =>
      $pb.PbList<ReviewListResponse>();
  @$core.pragma('dart2js:noInline')
  static ReviewListResponse getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<ReviewListResponse>(create);
  static ReviewListResponse? _defaultInstance;

  @$pb.TagNumber(1)
  $pb.PbList<Review> get reviews => $_getList(0);
}

const $core.bool _omitFieldNames =
    $core.bool.fromEnvironment('protobuf.omit_field_names');
const $core.bool _omitMessageNames =
    $core.bool.fromEnvironment('protobuf.omit_message_names');
