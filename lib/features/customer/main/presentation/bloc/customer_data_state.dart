import 'package:equatable/equatable.dart';
import '../../../../admin/banners/domain/entities/banner_entity.dart';
import '../../../../admin/cart/domain/entities/cart_entity.dart';
import '../../../../admin/categories/domain/entities/category_entity.dart';
import '../../../../admin/products/domain/entities/product_entity.dart';
import '../../../../admin/notifications/domain/entities/notification_entity.dart';
import '../../../../admin/wishlist/domain/entities/wishlist_entity.dart';
import '../../../../admin/orders/domain/entities/order_entity.dart';
import '../../../../admin/transactions/domain/entities/transaction_entity.dart';
import '../../../../admin/contents/domain/entities/content_entity.dart';
import '../../../../admin/reviews/domain/entities/review_entity.dart';
import '../../../authentication/data/models/user_model.dart'; // ADD

enum CustomerDataStatus { initial, loading, loaded, error }

class CustomerDataState extends Equatable {
  final CustomerDataStatus status;
  final List<BannerEntity> banners;
  final List<CategoryEntity> categories;
  final List<ProductEntity> featuredProducts;
  final List<ProductEntity> newArrivals;
  final List<ProductEntity> topRatedProducts;
  final List<ProductEntity> bestDeals;
  final List<NotificationEntity> notifications;
  final int notificationUnreadCount;
  final WishlistEntity? wishlist;
  final CartEntity? cart;
  final List<OrderEntity> orders;
  final List<TransactionEntity> transactions;
  final Map<String, ContentEntity> content;
  final ReviewStatisticsEntity? reviewStatistics;
  final Map<String, ProductReviewsEntity> productReviews;
  final Map<String, bool> canReviewProduct;
  final List<AddressModel> addresses; // ADD
  final String errorMessage;
  final bool isRefreshing;

  const CustomerDataState({
    this.status = CustomerDataStatus.initial,
    this.banners = const [],
    this.categories = const [],
    this.featuredProducts = const [],
    this.newArrivals = const [],
    this.topRatedProducts = const [],
    this.bestDeals = const [],
    this.notifications = const [],
    this.notificationUnreadCount = 0,
    this.wishlist,
    this.cart,
    this.orders = const [],
    this.transactions = const [],
    this.content = const {},
    this.reviewStatistics,
    this.productReviews = const {},
    this.canReviewProduct = const {},
    this.addresses = const [], // ADD
    this.errorMessage = '',
    this.isRefreshing = false,
  });

  CustomerDataState copyWith({
    CustomerDataStatus? status,
    List<BannerEntity>? banners,
    List<CategoryEntity>? categories,
    List<ProductEntity>? featuredProducts,
    List<ProductEntity>? newArrivals,
    List<ProductEntity>? topRatedProducts,
    List<ProductEntity>? bestDeals,
    List<NotificationEntity>? notifications,
    int? notificationUnreadCount,
    WishlistEntity? wishlist,
    CartEntity? cart,
    List<OrderEntity>? orders,
    List<TransactionEntity>? transactions,
    Map<String, ContentEntity>? content,
    ReviewStatisticsEntity? reviewStatistics,
    Map<String, ProductReviewsEntity>? productReviews,
    Map<String, bool>? canReviewProduct,
    List<AddressModel>? addresses, // ADD
    String? errorMessage,
    bool? isRefreshing,
  }) {
    return CustomerDataState(
      status: status ?? this.status,
      banners: banners ?? this.banners,
      categories: categories ?? this.categories,
      featuredProducts: featuredProducts ?? this.featuredProducts,
      newArrivals: newArrivals ?? this.newArrivals,
      topRatedProducts: topRatedProducts ?? this.topRatedProducts,
      bestDeals: bestDeals ?? this.bestDeals,
      notifications: notifications ?? this.notifications,
      notificationUnreadCount: notificationUnreadCount ?? this.notificationUnreadCount,
      wishlist: wishlist ?? this.wishlist,
      cart: cart ?? this.cart,
      orders: orders ?? this.orders,
      transactions: transactions ?? this.transactions,
      content: content ?? this.content,
      reviewStatistics: reviewStatistics ?? this.reviewStatistics,
      productReviews: productReviews ?? this.productReviews,
      canReviewProduct: canReviewProduct ?? this.canReviewProduct,
      addresses: addresses ?? this.addresses, // ADD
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
    notifications,
    notificationUnreadCount,
    wishlist,
    cart,
    orders,
    transactions,
    content,
    reviewStatistics,
    productReviews,
    canReviewProduct,
    addresses, // ADD
    errorMessage,
    isRefreshing,
  ];
}