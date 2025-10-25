import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../../../admin/products/domain/entities/product_entity.dart';
import '../../../../../admin/categories/domain/entities/category_entity.dart';
import '../../../../home/domain/usecases/customer_product_usecases.dart';
import '../../../../home/domain/usecases/customer_category_usecases.dart';
import '../../../../main/presentation/bloc/customer_data_bloc.dart';
import '../../../../main/presentation/bloc/customer_data_state.dart';
import 'category_detail_event.dart';
import 'category_detail_state.dart';

class CategoryDetailBloc extends Bloc<CategoryDetailEvent, CategoryDetailState> {
  final CustomerProductUseCases productUseCases;
  final CustomerCategoryUseCases categoryUseCases;
  final CustomerDataBloc customerDataBloc;

  CategoryDetailBloc({
    required this.productUseCases,
    required this.categoryUseCases,
    required this.customerDataBloc,
  }) : super(const CategoryDetailState()) {
    on<CategoryDetailLoadEvent>(_onLoad);
    on<CategoryDetailRefreshEvent>(_onRefresh);
    on<CategoryProductTappedEvent>(_onProductTapped);
  }

  Future<void> _onLoad(
      CategoryDetailLoadEvent event,
      Emitter<CategoryDetailState> emit,
      ) async {
    emit(state.copyWith(status: CategoryDetailStatus.loading));
    await _loadCategoryData(event.categoryId, emit);
  }

  Future<void> _onRefresh(
      CategoryDetailRefreshEvent event,
      Emitter<CategoryDetailState> emit,
      ) async {
    emit(state.copyWith(isRefreshing: true));
    await _loadCategoryData(event.categoryId, emit, forceRefresh: true);
    emit(state.copyWith(isRefreshing: false));
  }

  void _onProductTapped(
      CategoryProductTappedEvent event,
      Emitter<CategoryDetailState> emit,
      ) {
    
    // Add analytics or navigation logic here if needed
  }

  Future<void> _loadCategoryData(
      String categoryId,
      Emitter<CategoryDetailState> emit,
      {bool forceRefresh = false}
      ) async {
    try {
      

      // ========================================
      // STEP 1: Get category info
      // ========================================
      CategoryEntity? category;
      final customerState = customerDataBloc.state;

      // Try to get from CustomerDataBloc cache first (instant)
      if (!forceRefresh && customerState.status == CustomerDataStatus.loaded) {
        category = customerState.categories
            .where((cat) => cat.id == categoryId)
            .firstOrNull;

        if (category != null) {
          
        }
      }

      // If not in cache, fetch it
      if (category == null) {
        try {
          
          category = await categoryUseCases.getCategoryById(categoryId);
          
        } catch (e) {
          
          emit(state.copyWith(
            status: CategoryDetailStatus.error,
            errorMessage: 'Category not found: $e',
          ));
          return;
        }
      }

      // ========================================
      // STEP 2: Get products for this category
      // ========================================
      List<ProductEntity> products = [];

      try {
        
        products = await productUseCases.getProductsByCategory(categoryId);
        
      } catch (e) {
        
        // Continue with empty product list instead of failing completely
        products = [];
      }

      // ========================================
      // STEP 3: Emit success state
      // ========================================
      emit(state.copyWith(
        status: CategoryDetailStatus.loaded,
        category: category,
        products: products,
      ));

      
    } catch (e) {
      
      emit(state.copyWith(
        status: CategoryDetailStatus.error,
        errorMessage: e.toString(),
      ));
    }
  }
}