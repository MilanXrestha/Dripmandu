import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:firebase_auth/firebase_auth.dart';
import '../../../../../core/error/exceptions.dart';
import '../../../../admin/banners/domain/entities/banner_entity.dart';
import '../../../../admin/cart/domain/entities/cart_entity.dart';
import '../../../../admin/cart/domain/usecases/cart_usecases.dart';
import '../../../../admin/categories/domain/entities/category_entity.dart';
import '../../../../admin/products/domain/entities/product_entity.dart';
import '../../../../admin/notifications/domain/entities/notification_entity.dart';
import '../../../../admin/wishlist/domain/entities/wishlist_entity.dart';
import '../../../../admin/reviews/domain/entities/review_entity.dart';
import '../../../../admin/reviews/domain/usecases/review_usecases.dart';
import '../../../authentication/data/models/user_model.dart';
import '../../../home/data/models/product_type.dart';
import '../../../home/data/repositories/customer_product_repository_impl.dart';
import '../../../home/domain/usecases/customer_banner_usecases.dart';
import '../../../home/domain/usecases/customer_category_usecases.dart';
import '../../../home/domain/usecases/customer_product_usecases.dart';
import '../../../../admin/notifications/domain/usecases/notification_usecases.dart';
import '../../../../admin/wishlist/domain/usecases/wishlist_usecases.dart';
import '../../../checkout/domain/usecases/address_usecases.dart';
import '../../../products/domain/usecases/customer_review_usecases.dart';
import 'customer_data_event.dart';
import 'customer_data_state.dart';

class CustomerDataBloc extends Bloc<CustomerDataEvent, CustomerDataState> {
  final CustomerBannerUseCases bannerUseCases;
  final CustomerCategoryUseCases categoryUseCases;
  final CustomerProductUseCases productUseCases;
  final NotificationUseCases notificationUseCases;
  final WishlistUseCases wishlistUseCases;
  final CartUseCases cartUseCases;
  final ReviewUseCases reviewUseCases;
  final CustomerReviewUseCases customerReviewUseCases;
  final AddressUseCases addressUseCases;

  CustomerDataBloc({
    required this.bannerUseCases,
    required this.categoryUseCases,
    required this.productUseCases,
    required this.notificationUseCases,
    required this.wishlistUseCases,
    required this.cartUseCases,
    required this.reviewUseCases,
    required this.customerReviewUseCases,
    required this.addressUseCases,
  }) : super(const CustomerDataState()) {
    on<InitializeCustomerDataEvent>(_onInitializeData);
    on<LoadInitialDataEvent>(_onLoadInitialData);
    on<RefreshAllDataEvent>(_onRefreshAllData);
    on<RefreshBannersEvent>(_onRefreshBanners);
    on<RefreshCategoriesEvent>(_onRefreshCategories);
    on<RefreshProductsEvent>(_onRefreshProducts);
    on<RefreshFeaturedProductsEvent>(_onRefreshFeaturedProducts);
    on<RefreshNewArrivalsEvent>(_onRefreshNewArrivals);
    on<RefreshTopRatedProductsEvent>(_onRefreshTopRatedProducts);
    on<RefreshBestDealsEvent>(_onRefreshBestDeals);
    on<RefreshNotificationsEvent>(_onRefreshNotifications);
    on<UpdateNotificationCountEvent>(_onUpdateNotificationCount);
    on<RefreshWishlistEvent>(_onRefreshWishlist);
    on<RefreshCartEvent>(_onRefreshCart);
    on<RefreshReviewStatisticsEvent>(_onRefreshReviewStatistics);
    on<RefreshProductReviewsEvent>(_onRefreshProductReviews);
    on<CacheProductReviewsEvent>(_onCacheProductReviews);
    on<CheckCanReviewProductEvent>(_onCheckCanReviewProduct);
    on<UpdateCanReviewProductEvent>(_onUpdateCanReviewProduct);
    on<RefreshAddressesEvent>(_onRefreshAddresses);
    on<AddAddressEvent>(_onAddAddress);
    on<UpdateAddressEvent>(_onUpdateAddress);
    on<DeleteAddressEvent>(_onDeleteAddress);
    on<SetDefaultAddressEvent>(_onSetDefaultAddress);
  }

  Future<void> _onInitializeData(
      InitializeCustomerDataEvent event,
      Emitter<CustomerDataState> emit,
      ) async {
    await _onLoadInitialData(const LoadInitialDataEvent(), emit);
  }

  Future<void> _onLoadInitialData(
      LoadInitialDataEvent event,
      Emitter<CustomerDataState> emit,
      ) async {
    if (state.status == CustomerDataStatus.loading) return;

    emit(state.copyWith(status: CustomerDataStatus.loading));

    try {
      final user = FirebaseAuth.instance.currentUser;
      

      // STEP 1: Load ALL products first
      
      await productUseCases.repository.getProducts(limit: 100);

      final repo = productUseCases.repository as CustomerProductRepositoryImpl;
      

      // STEP 2: Build futures list based on authentication
      final futures = <Future>[
        bannerUseCases.getActiveBanners(),
        categoryUseCases.getCategories(),
        productUseCases.getFeaturedProducts(limit: 10),
        productUseCases.getNewArrivals(limit: 10),
        productUseCases.getTopRatedProducts(limit: 10),
        productUseCases.getBestDeals(limit: 10),
        notificationUseCases.getNotifications(),
        reviewUseCases.getReviewStatistics(),
      ];

      // Load wishlist, cart & addresses ONLY if user is logged in
      if (user != null) {
        
        futures.add(wishlistUseCases.getUserWishlist(user.uid));
        futures.add(cartUseCases.getUserCart(user.uid));
        futures.add(addressUseCases.getAddresses());
      }

      final results = await Future.wait(futures);

      // Cast the basic results
      final List<BannerEntity> banners = results[0] as List<BannerEntity>;
      final List<CategoryEntity> categories = results[1] as List<CategoryEntity>;
      final List<ProductEntity> featuredProducts = results[2] as List<ProductEntity>;
      final List<ProductEntity> newArrivals = results[3] as List<ProductEntity>;
      final List<ProductEntity> topRatedProducts = results[4] as List<ProductEntity>;
      final List<ProductEntity> bestDeals = results[5] as List<ProductEntity>;
      final notificationResponse = results[6] as NotificationListResponse;
      final ReviewStatisticsEntity reviewStats = results[7] as ReviewStatisticsEntity;

      // Cast wishlist, cart & addresses if user is logged in
      WishlistEntity? wishlist;
      CartEntity? cart;
      List<AddressModel> addresses = [];

      if (user != null) {
        wishlist = results[8] as WishlistEntity;
        cart = results[9] as CartEntity;
        addresses = results[10] as List<AddressModel>;
      }

      emit(state.copyWith(
        status: CustomerDataStatus.loaded,
        banners: banners,
        categories: categories,
        featuredProducts: featuredProducts,
        newArrivals: newArrivals,
        topRatedProducts: topRatedProducts,
        bestDeals: bestDeals,
        notifications: notificationResponse.notifications,
        notificationUnreadCount: notificationResponse.unreadCount,
        wishlist: wishlist,
        cart: cart,
        addresses: addresses,
        reviewStatistics: reviewStats,
      ));

      
      
      
      
      
      
      
      
      
      if (user != null) {
        
        
        
      }
      
    } catch (e) {
      
      emit(state.copyWith(
        status: CustomerDataStatus.error,
        errorMessage: e.toString(),
      ));
    }
  }

  Future<void> _onRefreshAllData(
      RefreshAllDataEvent event,
      Emitter<CustomerDataState> emit,
      ) async {
    emit(state.copyWith(isRefreshing: true));

    try {
      final user = FirebaseAuth.instance.currentUser;

      productUseCases.clearCache();

      

      await productUseCases.repository.getProducts(limit: 100, forceRefresh: true);

      final futures = <Future>[
        bannerUseCases.getActiveBanners(forceRefresh: true),
        categoryUseCases.getCategories(forceRefresh: true),
        productUseCases.getFeaturedProducts(limit: 10, forceRefresh: true),
        productUseCases.getNewArrivals(limit: 10, forceRefresh: true),
        productUseCases.getTopRatedProducts(limit: 10, forceRefresh: true),
        productUseCases.getBestDeals(limit: 10, forceRefresh: true),
        notificationUseCases.getNotifications(),
        reviewUseCases.getReviewStatistics(),
      ];

      if (user != null) {
        futures.add(wishlistUseCases.getUserWishlist(user.uid));
        futures.add(cartUseCases.getUserCart(user.uid));
        futures.add(addressUseCases.getAddresses());
      }

      final results = await Future.wait(futures);

      final List<BannerEntity> banners = results[0] as List<BannerEntity>;
      final List<CategoryEntity> categories = results[1] as List<CategoryEntity>;
      final List<ProductEntity> featuredProducts = results[2] as List<ProductEntity>;
      final List<ProductEntity> newArrivals = results[3] as List<ProductEntity>;
      final List<ProductEntity> topRatedProducts = results[4] as List<ProductEntity>;
      final List<ProductEntity> bestDeals = results[5] as List<ProductEntity>;
      final notificationResponse = results[6] as NotificationListResponse;
      final ReviewStatisticsEntity reviewStats = results[7] as ReviewStatisticsEntity;

      WishlistEntity? wishlist;
      CartEntity? cart;
      List<AddressModel> addresses = [];

      if (user != null) {
        wishlist = results[8] as WishlistEntity;
        cart = results[9] as CartEntity;
        addresses = results[10] as List<AddressModel>;
      }

      emit(state.copyWith(
        status: CustomerDataStatus.loaded,
        isRefreshing: false,
        banners: banners,
        categories: categories,
        featuredProducts: featuredProducts,
        newArrivals: newArrivals,
        topRatedProducts: topRatedProducts,
        bestDeals: bestDeals,
        notifications: notificationResponse.notifications,
        notificationUnreadCount: notificationResponse.unreadCount,
        wishlist: wishlist,
        cart: cart,
        addresses: addresses,
        reviewStatistics: reviewStats,
      ));

      
    } catch (e) {
      
      emit(state.copyWith(
        isRefreshing: false,
        status: CustomerDataStatus.error,
        errorMessage: e.toString(),
      ));
    }
  }

  Future<void> _onRefreshReviewStatistics(
      RefreshReviewStatisticsEvent event,
      Emitter<CustomerDataState> emit,
      ) async {
    try {
      final stats = await reviewUseCases.getReviewStatistics();
      emit(state.copyWith(reviewStatistics: stats));
      
    } catch (e) {
      
    }
  }

  Future<void> _onRefreshProductReviews(
      RefreshProductReviewsEvent event,
      Emitter<CustomerDataState> emit,
      ) async {
    try {
      final productReviews = await reviewUseCases.getProductReviews(event.productId);

      final updatedCache = Map<String, ProductReviewsEntity>.from(state.productReviews);
      updatedCache[event.productId] = productReviews;

      emit(state.copyWith(productReviews: updatedCache));
      

      add(CheckCanReviewProductEvent(event.productId));
    } catch (e) {
      
    }
  }

  Future<void> _onCacheProductReviews(
      CacheProductReviewsEvent event,
      Emitter<CustomerDataState> emit,
      ) async {
    if (state.productReviews.containsKey(event.productId)) {
      

      if (!state.canReviewProduct.containsKey(event.productId)) {
        add(CheckCanReviewProductEvent(event.productId));
      }
      return;
    }

    try {
      final productReviews = await reviewUseCases.getProductReviews(event.productId);

      final updatedCache = Map<String, ProductReviewsEntity>.from(state.productReviews);
      updatedCache[event.productId] = productReviews;

      emit(state.copyWith(productReviews: updatedCache));
      

      add(CheckCanReviewProductEvent(event.productId));
    } catch (e) {
      
    }
  }

  Future<void> _onCheckCanReviewProduct(
      CheckCanReviewProductEvent event,
      Emitter<CustomerDataState> emit,
      ) async {
    if (state.canReviewProduct.containsKey(event.productId)) {
      
      return;
    }

    final user = FirebaseAuth.instance.currentUser;
    if (user == null) {
      final updatedCache = Map<String, bool>.from(state.canReviewProduct);
      updatedCache[event.productId] = false;
      emit(state.copyWith(canReviewProduct: updatedCache));
      
      return;
    }

    try {
      final canReview = await customerReviewUseCases.canUserReviewProduct(
        user.uid,
        event.productId,
      );

      final updatedCache = Map<String, bool>.from(state.canReviewProduct);
      updatedCache[event.productId] = canReview;

      emit(state.copyWith(canReviewProduct: updatedCache));
      
    } catch (e) {
      
      final updatedCache = Map<String, bool>.from(state.canReviewProduct);
      updatedCache[event.productId] = false;
      emit(state.copyWith(canReviewProduct: updatedCache));
    }
  }

  void _onUpdateCanReviewProduct(
      UpdateCanReviewProductEvent event,
      Emitter<CustomerDataState> emit,
      ) {
    final updatedCache = Map<String, bool>.from(state.canReviewProduct);
    updatedCache[event.productId] = event.canReview;
    emit(state.copyWith(canReviewProduct: updatedCache));
    
  }

  // ========================================
  // ADDRESS HANDLERS WITH LAT/LNG SUPPORT
  // ========================================

  Future<void> _onRefreshAddresses(
      RefreshAddressesEvent event,
      Emitter<CustomerDataState> emit,
      ) async {
    try {
      final user = FirebaseAuth.instance.currentUser;
      if (user == null) {
        
        return;
      }

      final addresses = await addressUseCases.getAddresses();
      emit(state.copyWith(addresses: addresses));
      
    } catch (e) {
      
    }
  }

  Future<void> _onAddAddress(
      AddAddressEvent event,
      Emitter<CustomerDataState> emit,
      ) async {
    try {
      final newAddress = await addressUseCases.addAddress(
        fullName: event.address.fullName,
        phoneNumber: event.address.phoneNumber,
        addressLine1: event.address.addressLine1,
        addressLine2: event.address.addressLine2,
        city: event.address.city,
        state: event.address.state,
        postalCode: event.address.postalCode,
        country: event.address.country,
        isDefault: event.address.isDefault,
        latitude: event.address.latitude,   // NEW
        longitude: event.address.longitude, // NEW
      );

      final updatedAddresses = List<AddressModel>.from(state.addresses);
      updatedAddresses.add(newAddress);

      // Sort to put default address first
      updatedAddresses.sort((a, b) {
        if (a.isDefault && !b.isDefault) return -1;
        if (!a.isDefault && b.isDefault) return 1;
        return 0;
      });

      emit(state.copyWith(addresses: updatedAddresses));
      
    } catch (e) {
      
      add(const RefreshAddressesEvent());
    }
  }

  Future<void> _onUpdateAddress(
      UpdateAddressEvent event,
      Emitter<CustomerDataState> emit,
      ) async {
    try {
      final updatedAddress = await addressUseCases.updateAddress(
        addressId: event.address.id,
        fullName: event.address.fullName,
        phoneNumber: event.address.phoneNumber,
        addressLine1: event.address.addressLine1,
        addressLine2: event.address.addressLine2,
        city: event.address.city,
        state: event.address.state,
        postalCode: event.address.postalCode,
        country: event.address.country,
        isDefault: event.address.isDefault,
        latitude: event.address.latitude,   // NEW
        longitude: event.address.longitude, // NEW
      );

      final updatedAddresses = state.addresses.map((addr) {
        return addr.id == updatedAddress.id ? updatedAddress : addr;
      }).toList();

      // Sort to put default address first
      updatedAddresses.sort((a, b) {
        if (a.isDefault && !b.isDefault) return -1;
        if (!a.isDefault && b.isDefault) return 1;
        return 0;
      });

      emit(state.copyWith(addresses: updatedAddresses));
      
    } catch (e) {
      
      add(const RefreshAddressesEvent());
    }
  }

  Future<void> _onDeleteAddress(
      DeleteAddressEvent event,
      Emitter<CustomerDataState> emit,
      ) async {
    try {
      // Optimistic delete
      final updatedAddresses = state.addresses
          .where((addr) => addr.id != event.addressId)
          .toList();

      emit(state.copyWith(addresses: updatedAddresses));
      

      // Delete on backend
      await addressUseCases.deleteAddress(event.addressId);
      
    } catch (e) {
      
      add(const RefreshAddressesEvent());
    }
  }

  Future<void> _onSetDefaultAddress(
      SetDefaultAddressEvent event,
      Emitter<CustomerDataState> emit,
      ) async {
    try {
      // Optimistic update
      final updatedAddresses = state.addresses.map((addr) {
        return addr.copyWith(isDefault: addr.id == event.addressId);
      }).toList();

      // Sort to put default address first
      updatedAddresses.sort((a, b) {
        if (a.isDefault && !b.isDefault) return -1;
        if (!a.isDefault && b.isDefault) return 1;
        return 0;
      });

      emit(state.copyWith(addresses: updatedAddresses));
      

      // Update on backend
      await addressUseCases.setDefaultAddress(event.addressId);
      
    } catch (e) {
      
      add(const RefreshAddressesEvent());
    }
  }

  // ========================================
  // OTHER DATA REFRESH HANDLERS
  // ========================================

  Future<void> _onRefreshWishlist(
      RefreshWishlistEvent event,
      Emitter<CustomerDataState> emit,
      ) async {
    try {
      final user = FirebaseAuth.instance.currentUser;
      if (user == null) {
        
        return;
      }

      final wishlist = await wishlistUseCases.getUserWishlist(user.uid);
      emit(state.copyWith(wishlist: wishlist));
      
    } catch (e) {
      
    }
  }

  Future<void> _onRefreshCart(
      RefreshCartEvent event,
      Emitter<CustomerDataState> emit,
      ) async {
    try {
      final user = FirebaseAuth.instance.currentUser;
      if (user == null) {
        
        return;
      }

      final cart = await cartUseCases.getUserCart(user.uid);
      emit(state.copyWith(cart: cart));
      
    } catch (e) {
      
    }
  }

  Future<void> _onRefreshBanners(
      RefreshBannersEvent event,
      Emitter<CustomerDataState> emit,
      ) async {
    try {
      final banners = await bannerUseCases.getActiveBanners(forceRefresh: true);
      emit(state.copyWith(banners: banners));
      
    } catch (e) {
      
    }
  }

  Future<void> _onRefreshCategories(
      RefreshCategoriesEvent event,
      Emitter<CustomerDataState> emit,
      ) async {
    try {
      final categories = await categoryUseCases.getCategories(forceRefresh: true);
      emit(state.copyWith(categories: categories));
      
    } catch (e) {
      
    }
  }

  Future<void> _onRefreshProducts(
      RefreshProductsEvent event,
      Emitter<CustomerDataState> emit,
      ) async {
    try {
      productUseCases.clearCache();

      final results = await Future.wait([
        productUseCases.getFeaturedProducts(limit: 10),
        productUseCases.getNewArrivals(limit: 10),
        productUseCases.getTopRatedProducts(limit: 10),
        productUseCases.getBestDeals(limit: 10),
      ]);

      final List<ProductEntity> featuredProducts = results[0] as List<ProductEntity>;
      final List<ProductEntity> newArrivals = results[1] as List<ProductEntity>;
      final List<ProductEntity> topRatedProducts = results[2] as List<ProductEntity>;
      final List<ProductEntity> bestDeals = results[3] as List<ProductEntity>;

      emit(state.copyWith(
        featuredProducts: featuredProducts,
        newArrivals: newArrivals,
        topRatedProducts: topRatedProducts,
        bestDeals: bestDeals,
      ));

      
    } catch (e) {
      
    }
  }

  Future<void> _onRefreshFeaturedProducts(
      RefreshFeaturedProductsEvent event,
      Emitter<CustomerDataState> emit,
      ) async {
    try {
      final products = await productUseCases.getFeaturedProducts();
      emit(state.copyWith(featuredProducts: products));
      
    } catch (e) {
      
    }
  }

  Future<void> _onRefreshNewArrivals(
      RefreshNewArrivalsEvent event,
      Emitter<CustomerDataState> emit,
      ) async {
    try {
      final products = await productUseCases.getNewArrivals();
      emit(state.copyWith(newArrivals: products));
      
    } catch (e) {
      
    }
  }

  Future<void> _onRefreshTopRatedProducts(
      RefreshTopRatedProductsEvent event,
      Emitter<CustomerDataState> emit,
      ) async {
    try {
      final products = await productUseCases.getTopRatedProducts();
      emit(state.copyWith(topRatedProducts: products));
      
    } catch (e) {
      
    }
  }

  Future<void> _onRefreshBestDeals(
      RefreshBestDealsEvent event,
      Emitter<CustomerDataState> emit,
      ) async {
    try {
      final products = await productUseCases.getBestDeals();
      emit(state.copyWith(bestDeals: products));
      
    } catch (e) {
      
    }
  }

  Future<void> _onRefreshNotifications(
      RefreshNotificationsEvent event,
      Emitter<CustomerDataState> emit,
      ) async {
    try {
      final result = await notificationUseCases.getNotifications();
      emit(state.copyWith(
        notifications: result.notifications,
        notificationUnreadCount: result.unreadCount,
      ));
      
    } catch (e) {
      
    }
  }

  void _onUpdateNotificationCount(
      UpdateNotificationCountEvent event,
      Emitter<CustomerDataState> emit,
      ) {
    emit(state.copyWith(notificationUnreadCount: event.unreadCount));
  }
}