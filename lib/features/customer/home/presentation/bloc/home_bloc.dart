import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:firebase_auth/firebase_auth.dart' as firebase_auth;
import '../../../../../core/error/exceptions.dart';
import '../../../../../core/utils/token_manager.dart';
import '../../../authentication/data/models/user_model.dart';
import '../../../../admin/banners/domain/entities/banner_entity.dart';
import '../../../../admin/categories/domain/entities/category_entity.dart';
import '../../../../admin/products/domain/entities/product_entity.dart';
import '../../domain/usecases/customer_banner_usecases.dart';
import '../../domain/usecases/customer_category_usecases.dart';
import '../../domain/usecases/customer_product_usecases.dart';
import 'home_event.dart';
import 'home_state.dart';

class HomeBloc extends Bloc<HomeEvent, HomeState> {
  final CustomerBannerUseCases bannerUseCases;
  final CustomerCategoryUseCases categoryUseCases;
  final CustomerProductUseCases productUseCases;

  HomeBloc({
    required this.bannerUseCases,
    required this.categoryUseCases,
    required this.productUseCases,
  }) : super(const HomeState()) {
    on<HomeLoadEvent>(_onHomeLoad);
    on<HomeRefreshEvent>(_onHomeRefresh);
    on<HomeBannerTappedEvent>(_onBannerTapped);
    on<HomeCategoryTappedEvent>(_onCategoryTapped);
    on<HomeSeeAllCategoriesEvent>(_onSeeAllCategories);
    on<HomeProductTappedEvent>(_onProductTapped);
    on<HomeSeeAllProductsEvent>(_onSeeAllProducts);
  }

  Future<void> _onHomeLoad(
      HomeLoadEvent event,
      Emitter<HomeState> emit,
      ) async {
    if (state.status == HomeStatus.loading) return;

    emit(state.copyWith(status: HomeStatus.loading));
    await _loadData(emit);
  }

  Future<void> _onHomeRefresh(
      HomeRefreshEvent event,
      Emitter<HomeState> emit,
      ) async {
    emit(state.copyWith(isRefreshing: true));
    await _loadData(emit);
    emit(state.copyWith(isRefreshing: false));
  }

  Future<void> _onBannerTapped(
      HomeBannerTappedEvent event,
      Emitter<HomeState> emit,
      ) async {
    
    // Add analytics tracking here
  }

  Future<void> _onCategoryTapped(
      HomeCategoryTappedEvent event,
      Emitter<HomeState> emit,
      ) async {
    
    // Add analytics tracking here
  }

  Future<void> _onSeeAllCategories(
      HomeSeeAllCategoriesEvent event,
      Emitter<HomeState> emit,
      ) async {
    
    // Add analytics tracking here
  }

  Future<void> _onProductTapped(
      HomeProductTappedEvent event,
      Emitter<HomeState> emit,
      ) async {
    
    // Add analytics tracking here
  }

  Future<void> _onSeeAllProducts(
      HomeSeeAllProductsEvent event,
      Emitter<HomeState> emit,
      ) async {
    
    // Add analytics tracking here
  }

  Future<void> _loadData(Emitter<HomeState> emit) async {
    try {
      // Check authentication first
      final token = await TokenManager.getBackendToken();

      if (token == null || token.isEmpty) {
        

        final newToken = await TokenManager.syncUserWithBackend();
        if (newToken == null) {
          emit(state.copyWith(
            status: HomeStatus.error,
            errorMessage: 'Authentication required. Please login.',
          ));
          return;
        }
      }

      // Load data concurrently for better performance
      final results = await Future.wait([
        bannerUseCases.getActiveBanners(),
        categoryUseCases.getCategories(),
        productUseCases.getFeaturedProducts(),
        productUseCases.getNewArrivals(),
        productUseCases.getTopRatedProducts(),
        productUseCases.getBestDeals(),
      ]);

      // Properly cast the results to the correct types
      final List<BannerEntity> banners = results[0] as List<BannerEntity>;
      final List<CategoryEntity> categories = results[1] as List<CategoryEntity>;
      final List<ProductEntity> featuredProducts = results[2] as List<ProductEntity>;
      final List<ProductEntity> newArrivals = results[3] as List<ProductEntity>;
      final List<ProductEntity> topRatedProducts = results[4] as List<ProductEntity>;
      final List<ProductEntity> bestDeals = results[5] as List<ProductEntity>;

      // Get user profile from Firebase Auth
      UserModel? userProfile;
      final firebaseUser = firebase_auth.FirebaseAuth.instance.currentUser;
      if (firebaseUser != null) {
        userProfile = UserModel.fromFirebaseUser(firebaseUser);
      }

      // Update state with loaded data
      emit(state.copyWith(
        status: HomeStatus.loaded,
        banners: banners,
        categories: categories,
        featuredProducts: featuredProducts,
        newArrivals: newArrivals,
        topRatedProducts: topRatedProducts,
        bestDeals: bestDeals,
        userProfile: userProfile,
      ));

      
      
      
      
      
      
      

    } catch (e) {
      

      if (e is AuthException) {
        // Try to refresh token
        try {
          final newToken = await TokenManager.syncUserWithBackend(forceRefresh: true);
          if (newToken != null) {
            await _loadData(emit);
            return;
          }
        } catch (_) {}

        emit(state.copyWith(
          status: HomeStatus.error,
          errorMessage: 'Authentication required. Please login.',
        ));
      } else {
        emit(state.copyWith(
          status: HomeStatus.error,
          errorMessage: e.toString(),
        ));
      }
    }
  }
}