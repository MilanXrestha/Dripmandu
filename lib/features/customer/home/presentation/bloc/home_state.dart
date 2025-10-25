import 'package:equatable/equatable.dart';
import '../../../../admin/banners/domain/entities/banner_entity.dart';
import '../../../../admin/categories/domain/entities/category_entity.dart';
import '../../../../admin/products/domain/entities/product_entity.dart';
import '../../../authentication/data/models/user_model.dart';

enum HomeStatus { initial, loading, loaded, error }

class HomeState extends Equatable {
  final HomeStatus status;
  final List<BannerEntity> banners;
  final List<CategoryEntity> categories;
  final List<ProductEntity> featuredProducts;
  final List<ProductEntity> newArrivals;
  final List<ProductEntity> topRatedProducts;
  final List<ProductEntity> bestDeals;
  final UserModel? userProfile;
  final String errorMessage;
  final bool isRefreshing;

  const HomeState({
    this.status = HomeStatus.initial,
    this.banners = const [],
    this.categories = const [],
    this.featuredProducts = const [],
    this.newArrivals = const [],
    this.topRatedProducts = const [],
    this.bestDeals = const [],
    this.userProfile,
    this.errorMessage = '',
    this.isRefreshing = false,
  });

  HomeState copyWith({
    HomeStatus? status,
    List<BannerEntity>? banners,
    List<CategoryEntity>? categories,
    List<ProductEntity>? featuredProducts,
    List<ProductEntity>? newArrivals,
    List<ProductEntity>? topRatedProducts,
    List<ProductEntity>? bestDeals,
    UserModel? userProfile,
    String? errorMessage,
    bool? isRefreshing,
  }) {
    return HomeState(
      status: status ?? this.status,
      banners: banners ?? this.banners,
      categories: categories ?? this.categories,
      featuredProducts: featuredProducts ?? this.featuredProducts,
      newArrivals: newArrivals ?? this.newArrivals,
      topRatedProducts: topRatedProducts ?? this.topRatedProducts,
      bestDeals: bestDeals ?? this.bestDeals,
      userProfile: userProfile ?? this.userProfile,
      errorMessage: errorMessage ?? this.errorMessage,
      isRefreshing: isRefreshing ?? this.isRefreshing,
    );
  }

  @override
  List<Object?> get props => [
    status,
    banners,
    categories,
    featuredProducts,
    newArrivals,
    topRatedProducts,
    bestDeals,
    userProfile,
    errorMessage,
    isRefreshing
  ];
}