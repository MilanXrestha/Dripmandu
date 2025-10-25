import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../../core/storage/converters/entity_converters.dart';
import '../../../../../core/storage/local/hive_manager.dart';
import '../../../banners/domain/entities/banner_entity.dart';
import '../../../categories/domain/entities/category_entity.dart';
import '../../../contents/domain/entities/content_entity.dart';
import '../../../dashboard/domain/entities/dashboard_entity.dart';
import '../../../orders/data/models/order_model.dart';
import '../../../orders/domain/entities/order_entity.dart';
import '../../../products/domain/entities/product_entity.dart';
import '../../../reviews/domain/entities/review_entity.dart';
import '../../../shorts/domain/entities/shorts_entity.dart';
import '../../../transactions/domain/entities/transaction_entity.dart';
import '../../../users/domain/entities/user_entity.dart';
import '../../../banners/domain/usecases/banner_usecases.dart';
import '../../../categories/domain/usecases/category_usecases.dart';
import '../../../contents/domain/usecases/content_usecases.dart';
import '../../../dashboard/domain/usecases/dashboard_usecases.dart';
import '../../../orders/domain/usecases/order_usecases.dart';
import '../../../products/domain/usecases/product_usecases.dart';
import '../../../reviews/domain/usecases/review_usecases.dart';
import '../../../shorts/domain/usecases/shorts_usecases.dart';
import '../../../transactions/domain/usecases/transaction_usecases.dart';
import '../../../users/domain/usecases/user_usecases.dart';
import '../../../orders/data/datasources/local/order_local_datasource.dart';

// ==================== EVENTS ====================
abstract class AdminDataEvent extends Equatable {
  const AdminDataEvent();

  @override
  List<Object?> get props => [];
}

class PreloadAllDataEvent extends AdminDataEvent {}

class PreloadEssentialDataEvent extends AdminDataEvent {}

class PreloadNonEssentialDataEvent extends AdminDataEvent {}

class RefreshCategoriesDataEvent extends AdminDataEvent {}

class RefreshUsersDataEvent extends AdminDataEvent {}

class RefreshBannersDataEvent extends AdminDataEvent {}

class RefreshProductsDataEvent extends AdminDataEvent {}

class RefreshOrdersDataEvent extends AdminDataEvent {}

class RefreshReviewsDataEvent extends AdminDataEvent {}

class RefreshShortsDataEvent extends AdminDataEvent {}

class RefreshTransactionsDataEvent extends AdminDataEvent {}

class RefreshDashboardDataEvent extends AdminDataEvent {}

class LoadContentItemEvent extends AdminDataEvent {
  final String contentType;

  const LoadContentItemEvent(this.contentType);

  @override
  List<Object?> get props => [contentType];
}

class UpdateContentItemEvent extends AdminDataEvent {
  final ContentEntity content;

  const UpdateContentItemEvent(this.content);

  @override
  List<Object?> get props => [content];
}

class ClearAllDataEvent extends AdminDataEvent {}

// Internal update events
class _UpdateCategoriesEvent extends AdminDataEvent {
  final List<CategoryEntity> categories;

  const _UpdateCategoriesEvent(this.categories);

  @override
  List<Object?> get props => [categories];
}

class _UpdateProductsEvent extends AdminDataEvent {
  final List<ProductEntity> products;

  const _UpdateProductsEvent(this.products);

  @override
  List<Object?> get props => [products];
}

class _UpdateDashboardEvent extends AdminDataEvent {
  final DashboardEntity dashboard;

  const _UpdateDashboardEvent(this.dashboard);

  @override
  List<Object?> get props => [dashboard];
}

class _UpdateUsersEvent extends AdminDataEvent {
  final List<UserEntity> users;

  const _UpdateUsersEvent(this.users);

  @override
  List<Object?> get props => [users];
}

class _UpdateBannersEvent extends AdminDataEvent {
  final List<BannerEntity> banners;

  const _UpdateBannersEvent(this.banners);

  @override
  List<Object?> get props => [banners];
}

class _UpdateOrdersEvent extends AdminDataEvent {
  final List<OrderEntity> orders;

  const _UpdateOrdersEvent(this.orders);

  @override
  List<Object?> get props => [orders];
}

class _UpdateReviewsEvent extends AdminDataEvent {
  final List<ReviewEntity> reviews;

  const _UpdateReviewsEvent(this.reviews);

  @override
  List<Object?> get props => [reviews];
}

class _UpdateShortsEvent extends AdminDataEvent {
  final List<ShortEntity> shorts;

  const _UpdateShortsEvent(this.shorts);

  @override
  List<Object?> get props => [shorts];
}

class _UpdateTransactionsEvent extends AdminDataEvent {
  final List<TransactionEntity> transactions;

  const _UpdateTransactionsEvent(this.transactions);

  @override
  List<Object?> get props => [transactions];
}

class _UpdateReviewStatsEvent extends AdminDataEvent {
  final ReviewStatisticsEntity stats;

  const _UpdateReviewStatsEvent(this.stats);

  @override
  List<Object?> get props => [stats];
}

class _UpdateContentItemsEvent extends AdminDataEvent {
  final Map<String, ContentEntity> contentItems;

  const _UpdateContentItemsEvent(this.contentItems);

  @override
  List<Object?> get props => [contentItems];
}

// ==================== STATE ====================
class AdminDataState extends Equatable {
  final bool isLoading;
  final bool isInitialized;
  final String? error;

  // Core data
  final List<CategoryEntity> categories;
  final List<UserEntity> users;
  final List<BannerEntity> banners;
  final List<ProductEntity> products;
  final List<OrderEntity> recentOrders;
  final List<ReviewEntity> reviews;
  final List<ShortEntity> shorts;
  final List<TransactionEntity> recentTransactions;
  final DashboardEntity? dashboardData;
  final ReviewStatisticsEntity? reviewStats;
  final Map<String, ContentEntity> contentItems;

  // Loading flags
  final bool isCategoriesLoading;
  final bool isUsersLoading;
  final bool isBannersLoading;
  final bool isProductsLoading;
  final bool isOrdersLoading;
  final bool isReviewsLoading;
  final bool isShortsLoading;
  final bool isTransactionsLoading;
  final bool isDashboardLoading;
  final bool isContentLoading;

  const AdminDataState({
    this.isLoading = false,
    this.isInitialized = false,
    this.error,
    this.categories = const [],
    this.users = const [],
    this.banners = const [],
    this.products = const [],
    this.recentOrders = const [],
    this.reviews = const [],
    this.shorts = const [],
    this.recentTransactions = const [],
    this.dashboardData,
    this.reviewStats,
    this.contentItems = const {},
    this.isCategoriesLoading = false,
    this.isUsersLoading = false,
    this.isBannersLoading = false,
    this.isProductsLoading = false,
    this.isOrdersLoading = false,
    this.isReviewsLoading = false,
    this.isShortsLoading = false,
    this.isTransactionsLoading = false,
    this.isDashboardLoading = false,
    this.isContentLoading = false,
  });

  AdminDataState copyWith({
    bool? isLoading,
    bool? isInitialized,
    String? error,
    List<CategoryEntity>? categories,
    List<UserEntity>? users,
    List<BannerEntity>? banners,
    List<ProductEntity>? products,
    List<OrderEntity>? recentOrders,
    List<ReviewEntity>? reviews,
    List<ShortEntity>? shorts,
    List<TransactionEntity>? recentTransactions,
    DashboardEntity? dashboardData,
    ReviewStatisticsEntity? reviewStats,
    Map<String, ContentEntity>? contentItems,
    bool? isCategoriesLoading,
    bool? isUsersLoading,
    bool? isBannersLoading,
    bool? isProductsLoading,
    bool? isOrdersLoading,
    bool? isReviewsLoading,
    bool? isShortsLoading,
    bool? isTransactionsLoading,
    bool? isDashboardLoading,
    bool? isContentLoading,
  }) {
    return AdminDataState(
      isLoading: isLoading ?? this.isLoading,
      isInitialized: isInitialized ?? this.isInitialized,
      error: error,
      categories: categories ?? this.categories,
      users: users ?? this.users,
      banners: banners ?? this.banners,
      products: products ?? this.products,
      recentOrders: recentOrders ?? this.recentOrders,
      reviews: reviews ?? this.reviews,
      shorts: shorts ?? this.shorts,
      recentTransactions: recentTransactions ?? this.recentTransactions,
      dashboardData: dashboardData ?? this.dashboardData,
      reviewStats: reviewStats ?? this.reviewStats,
      contentItems: contentItems ?? this.contentItems,
      isCategoriesLoading: isCategoriesLoading ?? this.isCategoriesLoading,
      isUsersLoading: isUsersLoading ?? this.isUsersLoading,
      isBannersLoading: isBannersLoading ?? this.isBannersLoading,
      isProductsLoading: isProductsLoading ?? this.isProductsLoading,
      isOrdersLoading: isOrdersLoading ?? this.isOrdersLoading,
      isReviewsLoading: isReviewsLoading ?? this.isReviewsLoading,
      isShortsLoading: isShortsLoading ?? this.isShortsLoading,
      isTransactionsLoading:
          isTransactionsLoading ?? this.isTransactionsLoading,
      isDashboardLoading: isDashboardLoading ?? this.isDashboardLoading,
      isContentLoading: isContentLoading ?? this.isContentLoading,
    );
  }

  @override
  List<Object?> get props => [
    isLoading,
    isInitialized,
    error,
    categories,
    users,
    banners,
    products,
    recentOrders,
    reviews,
    shorts,
    recentTransactions,
    dashboardData,
    reviewStats,
    contentItems,
    isCategoriesLoading,
    isUsersLoading,
    isBannersLoading,
    isProductsLoading,
    isOrdersLoading,
    isReviewsLoading,
    isShortsLoading,
    isTransactionsLoading,
    isDashboardLoading,
    isContentLoading,
  ];
}

// ==================== BLOC ====================
class AdminDataBloc extends Bloc<AdminDataEvent, AdminDataState> {
  final CategoryUseCases categoryUseCases;
  final UserUseCases userUseCases;
  final BannerUseCases bannerUseCases;
  final ProductUseCases productUseCases;
  final OrderUseCases orderUseCases;
  final ReviewUseCases reviewUseCases;
  final ShortUseCases shortUseCases;
  final TransactionUseCases transactionUseCases;
  final DashboardUseCases dashboardUseCases;
  final ContentUseCases contentUseCases;
  final OrderLocalDataSource orderLocalDataSource; // ADDED

  AdminDataBloc({
    required this.categoryUseCases,
    required this.userUseCases,
    required this.bannerUseCases,
    required this.productUseCases,
    required this.orderUseCases,
    required this.reviewUseCases,
    required this.shortUseCases,
    required this.transactionUseCases,
    required this.dashboardUseCases,
    required this.contentUseCases,
    required this.orderLocalDataSource, // ADDED
  }) : super(const AdminDataState()) {
    on<PreloadAllDataEvent>(_onPreloadAllData);
    on<PreloadEssentialDataEvent>(_onPreloadEssentialData);
    on<PreloadNonEssentialDataEvent>(_onPreloadNonEssentialData);
    on<RefreshCategoriesDataEvent>(_onRefreshCategories);
    on<RefreshUsersDataEvent>(_onRefreshUsers);
    on<RefreshBannersDataEvent>(_onRefreshBanners);
    on<RefreshProductsDataEvent>(_onRefreshProducts);
    on<RefreshOrdersDataEvent>(_onRefreshOrders);
    on<RefreshReviewsDataEvent>(_onRefreshReviews);
    on<RefreshShortsDataEvent>(_onRefreshShorts);
    on<RefreshTransactionsDataEvent>(_onRefreshTransactions);
    on<RefreshDashboardDataEvent>(_onRefreshDashboard);
    on<LoadContentItemEvent>(_onLoadContentItem);
    on<UpdateContentItemEvent>(_onUpdateContentItem);
    on<ClearAllDataEvent>(_onClearAllData);

    // Internal update handlers
    on<_UpdateCategoriesEvent>((event, emit) {
      emit(state.copyWith(categories: event.categories));
    });

    on<_UpdateProductsEvent>((event, emit) {
      emit(state.copyWith(products: event.products));
    });

    on<_UpdateDashboardEvent>((event, emit) {
      emit(state.copyWith(dashboardData: event.dashboard));
    });

    on<_UpdateUsersEvent>((event, emit) {
      emit(state.copyWith(users: event.users));
    });

    on<_UpdateBannersEvent>((event, emit) {
      emit(state.copyWith(banners: event.banners));
    });

    on<_UpdateOrdersEvent>((event, emit) {
      emit(state.copyWith(recentOrders: event.orders));
    });

    on<_UpdateReviewsEvent>((event, emit) {
      emit(state.copyWith(reviews: event.reviews));
    });

    on<_UpdateShortsEvent>((event, emit) {
      emit(state.copyWith(shorts: event.shorts));
    });

    on<_UpdateTransactionsEvent>((event, emit) {
      emit(state.copyWith(recentTransactions: event.transactions));
    });

    on<_UpdateReviewStatsEvent>((event, emit) {
      emit(state.copyWith(reviewStats: event.stats));
    });

    on<_UpdateContentItemsEvent>((event, emit) {
      emit(state.copyWith(contentItems: event.contentItems));
    });
  }

  Future<void> _onPreloadAllData(
    PreloadAllDataEvent event,
    Emitter<AdminDataState> emit,
  ) async {
    await _onPreloadEssentialData(PreloadEssentialDataEvent(), emit);
  }

  Future<void> _onPreloadEssentialData(
    PreloadEssentialDataEvent event,
    Emitter<AdminDataState> emit,
  ) async {
    if (state.isInitialized) return;

    emit(state.copyWith(isLoading: true));

    try {
      

      // Mark as initialized immediately
      emit(state.copyWith(isLoading: false, isInitialized: true));

      // Load data asynchronously
      _loadCategories()
          .then((categories) {
            add(_UpdateCategoriesEvent(categories));
          })
          .catchError((e) {
            
          });

      _loadProducts()
          .then((products) {
            add(_UpdateProductsEvent(products));
          })
          .catchError((e) {
            
          });

      _loadDashboardData()
          .then((dashboard) {
            add(_UpdateDashboardEvent(dashboard));
          })
          .catchError((e) {
            
          });

      // FIXED: Load all orders
      _loadAllOrders()
          .then((orders) {
            add(_UpdateOrdersEvent(orders));
          })
          .catchError((e) {
            
          });

      add(PreloadNonEssentialDataEvent());
    } catch (e) {
      
      emit(
        state.copyWith(
          isLoading: false,
          isInitialized: true,
          error: 'Failed to preload essential data: ${e.toString()}',
        ),
      );
    }
  }

  Future<void> _onPreloadNonEssentialData(
    PreloadNonEssentialDataEvent event,
    Emitter<AdminDataState> emit,
  ) async {
    try {
      

      _loadUsers().then((users) => add(_UpdateUsersEvent(users)));
      _loadBanners().then((banners) => add(_UpdateBannersEvent(banners)));
      _loadReviews().then((reviews) => add(_UpdateReviewsEvent(reviews)));
      _loadShorts().then((shorts) => add(_UpdateShortsEvent(shorts)));
      _loadRecentTransactions().then(
        (transactions) => add(_UpdateTransactionsEvent(transactions)),
      );
      _loadReviewStats().then((stats) => add(_UpdateReviewStatsEvent(stats)));

      _preloadCommonContentItems();

      
    } catch (e) {
      
    }
  }

  Future<void> _preloadCommonContentItems() async {
    final contentTypes = ['privacy-policy', 'terms-conditions'];

    for (final type in contentTypes) {
      try {
        add(LoadContentItemEvent(type));
      } catch (e) {
        
      }
    }
  }

  // FIXED: Load all orders using OrderLocalDataSource
  Future<List<OrderEntity>> _loadAllOrders() async {
    try {
      
      
      

      // Check if cache is valid
      if (orderLocalDataSource.hasCachedData()) {
        
        final orders = await orderLocalDataSource.getCachedOrders();

        if (orders.isNotEmpty) {
          

          // VERIFY: Items are present
          int ordersWithItems = 0;
          int totalItems = 0;
          for (var order in orders) {
            if (order.items.isNotEmpty) {
              ordersWithItems++;
              totalItems += order.items.length;
            }
          }

          
          
          
          
          
          
          

          // Sample first order
          if (orders.isNotEmpty) {
            final firstOrder = orders.first;
            
            
            
            

            if (firstOrder.items.isNotEmpty) {
              final firstItem = firstOrder.items.first;
              
              
              
              
              
            } else {
              
            }
          }

          
          return orders;
        }
      }

      
      
      final orders = await orderUseCases.getOrders();

      

      // VERIFY: Items from API
      if (orders.isNotEmpty) {
        int ordersWithItems = 0;
        int totalItems = 0;
        for (var order in orders) {
          if (order.items.isNotEmpty) {
            ordersWithItems++;
            totalItems += order.items.length;
          }
        }

        
        
        
        
        
        
        

        if (totalItems == 0) {
          
          
          
          
          
        } else {
          // Sample first order
          final firstOrder = orders.first;
          
          
          
          

          if (firstOrder.items.isNotEmpty) {
            final firstItem = firstOrder.items.first;
            
            
            
            
            
          }
        }
      }

      // FIXED: Convert entities to models before caching
      
      
      final orderModels = orders
          .map((order) => OrderModel.fromEntity(order))
          .toList();

      print(
        '💾 Caching ${orderModels.length} orders to Protocol Buffer storage...',
      );
      await orderLocalDataSource.cacheOrders(orderModels);
      
      

      return orders;
    } catch (e) {
      
      

      try {
        
        final orders = await orderLocalDataSource.getCachedOrders();

        if (orders.isNotEmpty) {
          
          return orders;
        }
      } catch (cacheError) {
        
      }

      
      return [];
    }
  }

  Future<void> _onRefreshOrders(
    RefreshOrdersDataEvent event,
    Emitter<AdminDataState> emit,
  ) async {
    emit(state.copyWith(isOrdersLoading: true));
    try {
      
      
      

      // Clear old cache first
      await orderLocalDataSource.clearCachedOrders();
      
      

      // Get fresh data
      final orders = await orderUseCases.getOrders();

      

      // VERIFY: Items from API
      if (orders.isNotEmpty) {
        int ordersWithItems = 0;
        int totalItems = 0;
        for (var order in orders) {
          if (order.items.isNotEmpty) {
            ordersWithItems++;
            totalItems += order.items.length;
          }
        }

        
        
        
        
        
        
        

        if (totalItems == 0) {
          
          
          
          
        } else {
          
        }
      }

      // FIXED: Convert entities to models before caching
      
      final orderModels = orders
          .map((order) => OrderModel.fromEntity(order))
          .toList();

      
      await orderLocalDataSource.cacheOrders(orderModels);
      

      emit(state.copyWith(recentOrders: orders, isOrdersLoading: false));
      
      
    } catch (e) {
      
      
      
      emit(
        state.copyWith(
          isOrdersLoading: false,
          error: 'Failed to refresh orders: ${e.toString()}',
        ),
      );
    }
  }

  // Rest of the methods remain the same...
  Future<List<CategoryEntity>> _loadCategories() async {
    try {
      if (HiveManager.isDataValid(HiveManager.categoriesBoxName)) {
        final categories = await HiveManager.getEntities<CategoryEntity>(
          HiveManager.categoriesBoxName,
          EntityConverters.mapToCategory,
        );

        if (categories.isNotEmpty) {
          
          return categories;
        }
      }

      
      final categories = await categoryUseCases.getCategories();

      await HiveManager.saveEntities(
        HiveManager.categoriesBoxName,
        categories,
        EntityConverters.categoryToMap,
      );

      
      return categories;
    } catch (e) {
      

      try {
        final categories = await HiveManager.getEntities<CategoryEntity>(
          HiveManager.categoriesBoxName,
          EntityConverters.mapToCategory,
        );

        if (categories.isNotEmpty) {
          
          return categories;
        }
      } catch (_) {}

      return [];
    }
  }

  Future<List<UserEntity>> _loadUsers() async {
    try {
      if (HiveManager.isDataValid(HiveManager.usersBoxName)) {
        final users = await HiveManager.getEntities<UserEntity>(
          HiveManager.usersBoxName,
          EntityConverters.mapToUser,
        );

        if (users.isNotEmpty) {
          
          return users;
        }
      }

      
      final users = await userUseCases.getUsers();

      await HiveManager.saveEntities(
        HiveManager.usersBoxName,
        users,
        EntityConverters.userToMap,
      );

      
      return users;
    } catch (e) {
      

      try {
        final users = await HiveManager.getEntities<UserEntity>(
          HiveManager.usersBoxName,
          EntityConverters.mapToUser,
        );

        if (users.isNotEmpty) {
          
          return users;
        }
      } catch (_) {}

      return [];
    }
  }

  Future<List<BannerEntity>> _loadBanners() async {
    try {
      if (HiveManager.isDataValid(HiveManager.bannersBoxName)) {
        final banners = await HiveManager.getEntities<BannerEntity>(
          HiveManager.bannersBoxName,
          EntityConverters.mapToBanner,
        );

        if (banners.isNotEmpty) {
          
          return banners;
        }
      }

      
      final banners = await bannerUseCases.getBanners();

      await HiveManager.saveEntities(
        HiveManager.bannersBoxName,
        banners,
        EntityConverters.bannerToMap,
      );

      
      return banners;
    } catch (e) {
      

      try {
        final banners = await HiveManager.getEntities<BannerEntity>(
          HiveManager.bannersBoxName,
          EntityConverters.mapToBanner,
        );

        if (banners.isNotEmpty) {
          
          return banners;
        }
      } catch (_) {}

      return [];
    }
  }

  Future<List<ProductEntity>> _loadProducts() async {
    try {
      if (HiveManager.isDataValid(HiveManager.productsBoxName)) {
        final products = await HiveManager.getEntities<ProductEntity>(
          HiveManager.productsBoxName,
          EntityConverters.mapToProduct,
        );

        if (products.isNotEmpty) {
          
          return products;
        }
      }

      
      final products = await productUseCases.getProducts(limit: 10000);

      await HiveManager.saveEntities(
        HiveManager.productsBoxName,
        products,
        EntityConverters.productToMap,
      );

      
      return products;
    } catch (e) {
      

      try {
        final products = await HiveManager.getEntities<ProductEntity>(
          HiveManager.productsBoxName,
          EntityConverters.mapToProduct,
        );

        if (products.isNotEmpty) {
          
          return products;
        }
      } catch (_) {}

      return [];
    }
  }

  Future<List<ReviewEntity>> _loadReviews() async {
    try {
      if (HiveManager.isDataValid(HiveManager.reviewsBoxName)) {
        final reviews = await HiveManager.getEntities<ReviewEntity>(
          HiveManager.reviewsBoxName,
          EntityConverters.mapToReview,
        );

        if (reviews.isNotEmpty) {
          
          return reviews;
        }
      }

      
      final reviews = await reviewUseCases.getAllReviews();

      await HiveManager.saveEntities(
        HiveManager.reviewsBoxName,
        reviews,
        EntityConverters.reviewToMap,
      );

      
      return reviews;
    } catch (e) {
      

      try {
        final reviews = await HiveManager.getEntities<ReviewEntity>(
          HiveManager.reviewsBoxName,
          EntityConverters.mapToReview,
        );

        if (reviews.isNotEmpty) {
          
          return reviews;
        }
      } catch (_) {}

      return [];
    }
  }

  Future<List<ShortEntity>> _loadShorts() async {
    try {
      if (HiveManager.isDataValid(HiveManager.shortsBoxName)) {
        final shorts = await HiveManager.getEntities<ShortEntity>(
          HiveManager.shortsBoxName,
          EntityConverters.mapToShort,
        );

        if (shorts.isNotEmpty) {
          
          return shorts;
        }
      }

      
      final shorts = await shortUseCases.getShorts();

      await HiveManager.saveEntities(
        HiveManager.shortsBoxName,
        shorts,
        EntityConverters.shortToMap,
      );

      
      return shorts;
    } catch (e) {
      

      try {
        final shorts = await HiveManager.getEntities<ShortEntity>(
          HiveManager.shortsBoxName,
          EntityConverters.mapToShort,
        );

        if (shorts.isNotEmpty) {
          
          return shorts;
        }
      } catch (_) {}

      return [];
    }
  }

  Future<List<TransactionEntity>> _loadRecentTransactions() async {
    try {
      if (HiveManager.isDataValid(HiveManager.transactionsBoxName)) {
        final transactions = await HiveManager.getEntities<TransactionEntity>(
          HiveManager.transactionsBoxName,
          EntityConverters.mapToTransaction,
        );

        if (transactions.isNotEmpty) {
          
          return transactions;
        }
      }

      
      final result = await transactionUseCases.getTransactions(limit: 10);
      final transactions = result.transactions;

      await HiveManager.saveEntities(
        HiveManager.transactionsBoxName,
        transactions,
        EntityConverters.transactionToMap,
      );

      
      return transactions;
    } catch (e) {
      

      try {
        final transactions = await HiveManager.getEntities<TransactionEntity>(
          HiveManager.transactionsBoxName,
          EntityConverters.mapToTransaction,
        );

        if (transactions.isNotEmpty) {
          
          return transactions;
        }
      } catch (_) {}

      return [];
    }
  }

  Future<DashboardEntity> _loadDashboardData() async {
    try {
      if (HiveManager.isDataValid(HiveManager.dashboardBoxName)) {
        final dashboardData =
            await HiveManager.getSingleEntity<DashboardEntity>(
              HiveManager.dashboardBoxName,
              EntityConverters.mapToDashboard,
            );

        if (dashboardData != null) {
          
          return dashboardData;
        }
      }

      
      final dashboardData = await dashboardUseCases.getDashboardData();

      await HiveManager.saveSingleEntity(
        HiveManager.dashboardBoxName,
        dashboardData,
        EntityConverters.dashboardToMap,
      );

      
      return dashboardData;
    } catch (e) {
      

      try {
        final dashboardData =
            await HiveManager.getSingleEntity<DashboardEntity>(
              HiveManager.dashboardBoxName,
              EntityConverters.mapToDashboard,
            );

        if (dashboardData != null) {
          
          return dashboardData;
        }
      } catch (_) {}

      return DashboardEntity.empty();
    }
  }

  Future<ReviewStatisticsEntity> _loadReviewStats() async {
    try {
      if (HiveManager.isDataValid(HiveManager.reviewStatsBoxName)) {
        final stats = await HiveManager.getSingleEntity<ReviewStatisticsEntity>(
          HiveManager.reviewStatsBoxName,
          EntityConverters.mapToReviewStatistics,
        );

        if (stats != null) {
          
          return stats;
        }
      }

      
      final stats = await reviewUseCases.getReviewStatistics();

      await HiveManager.saveSingleEntity(
        HiveManager.reviewStatsBoxName,
        stats,
        EntityConverters.reviewStatisticsToMap,
      );

      
      return stats;
    } catch (e) {
      

      try {
        final stats = await HiveManager.getSingleEntity<ReviewStatisticsEntity>(
          HiveManager.reviewStatsBoxName,
          EntityConverters.mapToReviewStatistics,
        );

        if (stats != null) {
          
          return stats;
        }
      } catch (_) {}

      return const ReviewStatisticsEntity();
    }
  }

  Future<void> _onLoadContentItem(
    LoadContentItemEvent event,
    Emitter<AdminDataState> emit,
  ) async {
    if (state.contentItems.containsKey(event.contentType)) {
      return;
    }

    emit(state.copyWith(isContentLoading: true));

    try {
      

      final cacheKey = 'content_${event.contentType}';
      ContentEntity? content;

      if (HiveManager.isDataValid(cacheKey)) {
        
        final contentEntries = await HiveManager.getEntities<ContentEntity>(
          HiveManager.contentBoxName,
          EntityConverters.mapToContent,
        );

        for (var entry in contentEntries) {
          if (entry.type == event.contentType) {
            content = entry;
            
            break;
          }
        }
      }

      if (content == null) {
        
        final normalizedType = event.contentType.replaceAll('_', '-');
        content = await contentUseCases.getContent(normalizedType);

        await _saveContentToCache(content);
        
      }

      final updatedContentItems = Map<String, ContentEntity>.from(
        state.contentItems,
      );
      updatedContentItems[event.contentType] = content;

      emit(
        state.copyWith(
          contentItems: updatedContentItems,
          isContentLoading: false,
        ),
      );

      
    } catch (e) {
      

      try {
        final contentEntries = await HiveManager.getEntities<ContentEntity>(
          HiveManager.contentBoxName,
          EntityConverters.mapToContent,
        );

        for (var entry in contentEntries) {
          if (entry.type == event.contentType) {
            final updatedContentItems = Map<String, ContentEntity>.from(
              state.contentItems,
            );
            updatedContentItems[event.contentType] = entry;

            emit(
              state.copyWith(
                contentItems: updatedContentItems,
                isContentLoading: false,
              ),
            );

            
            return;
          }
        }
      } catch (_) {}

      emit(state.copyWith(isContentLoading: false));
    }
  }

  Future<void> _onUpdateContentItem(
    UpdateContentItemEvent event,
    Emitter<AdminDataState> emit,
  ) async {
    try {
      

      final success = await contentUseCases.updateContent(event.content);

      if (success) {
        final updatedContentItems = Map<String, ContentEntity>.from(
          state.contentItems,
        );
        updatedContentItems[event.content.type] = event.content;

        await _saveContentToCache(event.content);

        emit(state.copyWith(contentItems: updatedContentItems));
        
      }
    } catch (e) {
      
    }
  }

  Future<void> _saveContentToCache(ContentEntity content) async {
    try {
      final existingEntries = await HiveManager.getEntities<ContentEntity>(
        HiveManager.contentBoxName,
        EntityConverters.mapToContent,
      );

      bool found = false;
      final updatedEntries = <ContentEntity>[];

      for (var entry in existingEntries) {
        if (entry.type == content.type) {
          updatedEntries.add(content);
          found = true;
        } else {
          updatedEntries.add(entry);
        }
      }

      if (!found) {
        updatedEntries.add(content);
      }

      await HiveManager.saveEntities(
        HiveManager.contentBoxName,
        updatedEntries,
        EntityConverters.contentToMap,
      );

      await HiveManager.saveTimestamp('content_${content.type}');
    } catch (e) {
      
    }
  }

  Future<void> _onRefreshCategories(
    RefreshCategoriesDataEvent event,
    Emitter<AdminDataState> emit,
  ) async {
    emit(state.copyWith(isCategoriesLoading: true));
    try {
      
      final categories = await categoryUseCases.getCategories();

      await HiveManager.saveEntities(
        HiveManager.categoriesBoxName,
        categories,
        EntityConverters.categoryToMap,
      );

      emit(state.copyWith(categories: categories, isCategoriesLoading: false));
      
    } catch (e) {
      emit(
        state.copyWith(
          isCategoriesLoading: false,
          error: 'Failed to refresh categories: ${e.toString()}',
        ),
      );
    }
  }

  Future<void> _onRefreshUsers(
    RefreshUsersDataEvent event,
    Emitter<AdminDataState> emit,
  ) async {
    emit(state.copyWith(isUsersLoading: true));
    try {
      
      final users = await userUseCases.getUsers();

      await HiveManager.saveEntities(
        HiveManager.usersBoxName,
        users,
        EntityConverters.userToMap,
      );

      emit(state.copyWith(users: users, isUsersLoading: false));
      
    } catch (e) {
      emit(
        state.copyWith(
          isUsersLoading: false,
          error: 'Failed to refresh users: ${e.toString()}',
        ),
      );
    }
  }

  Future<void> _onRefreshBanners(
    RefreshBannersDataEvent event,
    Emitter<AdminDataState> emit,
  ) async {
    emit(state.copyWith(isBannersLoading: true));
    try {
      
      final banners = await bannerUseCases.getBanners();

      await HiveManager.saveEntities(
        HiveManager.bannersBoxName,
        banners,
        EntityConverters.bannerToMap,
      );

      emit(state.copyWith(banners: banners, isBannersLoading: false));
      
    } catch (e) {
      emit(
        state.copyWith(
          isBannersLoading: false,
          error: 'Failed to refresh banners: ${e.toString()}',
        ),
      );
    }
  }

  Future<void> _onRefreshProducts(
    RefreshProductsDataEvent event,
    Emitter<AdminDataState> emit,
  ) async {
    emit(state.copyWith(isProductsLoading: true));
    try {
      
      final products = await productUseCases.getProducts(limit: 10000);

      await HiveManager.saveEntities(
        HiveManager.productsBoxName,
        products,
        EntityConverters.productToMap,
      );

      emit(state.copyWith(products: products, isProductsLoading: false));
      
    } catch (e) {
      
      emit(
        state.copyWith(
          isProductsLoading: false,
          error: 'Failed to refresh products: ${e.toString()}',
        ),
      );
    }
  }

  Future<void> _onRefreshReviews(
    RefreshReviewsDataEvent event,
    Emitter<AdminDataState> emit,
  ) async {
    emit(state.copyWith(isReviewsLoading: true));
    try {
      
      final reviews = await reviewUseCases.getAllReviews();
      final stats = await reviewUseCases.getReviewStatistics();

      await HiveManager.saveEntities(
        HiveManager.reviewsBoxName,
        reviews,
        EntityConverters.reviewToMap,
      );

      await HiveManager.saveSingleEntity(
        HiveManager.reviewStatsBoxName,
        stats,
        EntityConverters.reviewStatisticsToMap,
      );

      emit(
        state.copyWith(
          reviews: reviews,
          reviewStats: stats,
          isReviewsLoading: false,
        ),
      );
      
    } catch (e) {
      emit(
        state.copyWith(
          isReviewsLoading: false,
          error: 'Failed to refresh reviews: ${e.toString()}',
        ),
      );
    }
  }

  Future<void> _onRefreshShorts(
    RefreshShortsDataEvent event,
    Emitter<AdminDataState> emit,
  ) async {
    emit(state.copyWith(isShortsLoading: true));
    try {
      
      final shorts = await shortUseCases.getShorts();

      await HiveManager.saveEntities(
        HiveManager.shortsBoxName,
        shorts,
        EntityConverters.shortToMap,
      );

      emit(state.copyWith(shorts: shorts, isShortsLoading: false));
      
    } catch (e) {
      emit(
        state.copyWith(
          isShortsLoading: false,
          error: 'Failed to refresh shorts: ${e.toString()}',
        ),
      );
    }
  }

  Future<void> _onRefreshTransactions(
    RefreshTransactionsDataEvent event,
    Emitter<AdminDataState> emit,
  ) async {
    emit(state.copyWith(isTransactionsLoading: true));
    try {
      
      final result = await transactionUseCases.getTransactions(limit: 10);

      await HiveManager.saveEntities(
        HiveManager.transactionsBoxName,
        result.transactions,
        EntityConverters.transactionToMap,
      );

      emit(
        state.copyWith(
          recentTransactions: result.transactions,
          isTransactionsLoading: false,
        ),
      );
      
    } catch (e) {
      emit(
        state.copyWith(
          isTransactionsLoading: false,
          error: 'Failed to refresh transactions: ${e.toString()}',
        ),
      );
    }
  }

  Future<void> _onRefreshDashboard(
    RefreshDashboardDataEvent event,
    Emitter<AdminDataState> emit,
  ) async {
    emit(state.copyWith(isDashboardLoading: true));
    try {
      
      final dashboardData = await dashboardUseCases.getDashboardData();

      await HiveManager.saveSingleEntity(
        HiveManager.dashboardBoxName,
        dashboardData,
        EntityConverters.dashboardToMap,
      );

      emit(
        state.copyWith(dashboardData: dashboardData, isDashboardLoading: false),
      );
      
    } catch (e) {
      emit(
        state.copyWith(
          isDashboardLoading: false,
          error: 'Failed to refresh dashboard: ${e.toString()}',
        ),
      );
    }
  }

  Future<void> _onClearAllData(
    ClearAllDataEvent event,
    Emitter<AdminDataState> emit,
  ) async {
    try {
      
      await HiveManager.clearAllData();
      await orderLocalDataSource
          .clearCachedOrders(); // Also clear order cache

      emit(const AdminDataState(isInitialized: false));

      
    } catch (e) {
      emit(state.copyWith(error: 'Failed to clear data: ${e.toString()}'));
    }
  }
}
