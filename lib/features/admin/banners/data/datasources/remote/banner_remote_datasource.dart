import 'package:dio/dio.dart';
import '../../../../../../core/constants/api_constants.dart';
import '../../../../../../core/error/exceptions.dart';
import '../../../../../../core/network/proto_api_client.dart';
import '../../models/banner_model.dart';
import '../../../../../../../generated/protos/banner.pb.dart';

/// Remote data source interface for banner operations.
abstract class BannerRemoteDataSource {
  Future<List<BannerModel>> getBanners();

  Future<BannerModel> getBannerById(String id);

  Future<BannerModel> createBanner(BannerModel banner);

  Future<BannerModel> updateBanner(BannerModel banner);

  Future<bool> deleteBanner(String id);

  Future<List<BannerModel>> getActiveBanners();
}

/// Implementation of banner remote data source using Protocol Buffers.
class BannerRemoteDataSourceImpl implements BannerRemoteDataSource {
  final Dio dio;
  late final ProtoApiClient _protoClient;

  BannerRemoteDataSourceImpl({required this.dio}) {
    _protoClient = ProtoApiClient(dio: dio);
  }

  /// Fetches all banners from the server using Protocol Buffers.
  @override
  Future<List<BannerModel>> getBanners() async {
    try {
      final url = '${ApiConstants.baseUrl}${ApiConstants.banners}';

      final response = await _protoClient.getProto<BannerListResponse>(
        url,
        BannerListResponse.fromBuffer,
      );

      // Convert Protocol Buffer messages to models
      final banners = response.message.banners
          .map((pb) => BannerModel.fromProto(pb))
          .toList();

      return banners;
    } catch (e) {
      throw ServerException(message: 'Error fetching banners: $e');
    }
  }

  /// Fetches only active banners for customer app.
  /// Falls back to JSON if Protocol Buffers fail.
  @override
  Future<List<BannerModel>> getActiveBanners() async {
    try {
      final url = '${ApiConstants.baseUrl}${ApiConstants.banners}/active';

      try {
        // Try Protocol Buffers first
        final response = await _protoClient.getProto<BannerListResponse>(
          url,
          BannerListResponse.fromBuffer,
        );

        final banners = response.message.banners
            .map((pb) => BannerModel.fromProto(pb))
            .toList();

        // Filter for valid active banners only
        final validBanners = banners
            .where(
              (banner) =>
                  banner.isActive &&
                  banner.imageUrl.isNotEmpty &&
                  (banner.titleEn.isNotEmpty || banner.titleNp.isNotEmpty),
            )
            .toList();

        return validBanners;
      } catch (e) {
        // Fallback to JSON if Protocol Buffers fail
        final response = await dio.get(url);

        if (response.statusCode == 200) {
          final List<dynamic> data = response.data is List
              ? response.data
              : [response.data];

          if (data.isEmpty) {
            return [];
          }

          final banners = data
              .map((item) => BannerModel.fromJson(item))
              .toList();

          // Filter for valid active banners only
          final validBanners = banners
              .where(
                (banner) =>
                    banner.isActive &&
                    banner.imageUrl.isNotEmpty &&
                    (banner.titleEn.isNotEmpty || banner.titleNp.isNotEmpty),
              )
              .toList();

          return validBanners;
        }

        throw ServerException(
          message: 'Failed to fetch banners: ${response.statusCode}',
        );
      }
    } catch (e) {
      throw ServerException(message: 'Error fetching active banners: $e');
    }
  }

  /// Fetches a single banner by its ID.
  @override
  Future<BannerModel> getBannerById(String id) async {
    try {
      final url = '${ApiConstants.baseUrl}${ApiConstants.banners}/$id';

      final response = await _protoClient.getProto<Banner>(
        url,
        Banner.fromBuffer,
      );

      return BannerModel.fromProto(response.message);
    } catch (e) {
      throw ServerException(message: 'Error fetching banner: $e');
    }
  }

  /// Creates a new banner on the server.
  @override
  Future<BannerModel> createBanner(BannerModel banner) async {
    try {
      final url = '${ApiConstants.baseUrl}${ApiConstants.banners}';

      final protoBanner = banner.toProto();

      final response = await _protoClient.postProto<Banner, Banner>(
        url,
        protoBanner,
        Banner.fromBuffer,
      );

      return BannerModel.fromProto(response.message);
    } catch (e) {
      throw ServerException(message: 'Error creating banner: $e');
    }
  }

  /// Updates an existing banner on the server.
  @override
  Future<BannerModel> updateBanner(BannerModel banner) async {
    try {
      final url = '${ApiConstants.baseUrl}${ApiConstants.banners}/${banner.id}';

      final protoBanner = banner.toProto();

      final response = await _protoClient.putProto<Banner, Banner>(
        url,
        protoBanner,
        Banner.fromBuffer,
      );

      return BannerModel.fromProto(response.message);
    } catch (e) {
      throw ServerException(message: 'Error updating banner: $e');
    }
  }

  /// Deletes a banner by its ID.
  @override
  Future<bool> deleteBanner(String id) async {
    try {
      final url = '${ApiConstants.baseUrl}${ApiConstants.banners}/$id';

      final success = await _protoClient.deleteProto(url);

      return success;
    } catch (e) {
      throw ServerException(message: 'Error deleting banner: $e');
    }
  }
}
