// Updated ProductsListBloc
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../../../admin/products/domain/entities/product_entity.dart';
import '../../../../home/domain/usecases/customer_product_usecases.dart';
import '../../../../main/presentation/bloc/customer_data_bloc.dart';
import '../../../../main/presentation/bloc/customer_data_event.dart';
import '../../../../main/presentation/bloc/customer_data_state.dart';
import 'products_list_event.dart';
import 'products_list_state.dart';

class ProductsListBloc extends Bloc<ProductsListEvent, ProductsListState> {
  final CustomerProductUseCases productUseCases;
  final CustomerDataBloc customerDataBloc;

  ProductsListBloc({
    required this.productUseCases,
    required this.customerDataBloc,
  }) : super(const ProductsListState()) {
    on<ProductsListLoadEvent>(_onLoad);
    on<ProductsListRefreshEvent>(_onRefresh);
    on<ProductTappedEvent>(_onProductTapped);
  }

  Future<void> _onLoad(
      ProductsListLoadEvent event,
      Emitter<ProductsListState> emit,
      ) async {
    emit(state.copyWith(
      status: ProductsListStatus.loading,
      type: event.type,
    ));

    // Try to use cached data from CustomerDataBloc first
    final customerState = customerDataBloc.state;
    if (customerState.status == CustomerDataStatus.loaded) {
      final products = _getProductsByTypeFromCache(event.type, customerState);
      if (products.isNotEmpty) {
        emit(state.copyWith(
          status: ProductsListStatus.loaded,
          products: products,
        ));
        return;
      }
    }

    // Fallback to loading from repository
    await _loadProducts(event.type, emit);
  }

  Future<void> _onRefresh(
      ProductsListRefreshEvent event,
      Emitter<ProductsListState> emit,
      ) async {
    emit(state.copyWith(isRefreshing: true));

    // Trigger refresh in the main CustomerDataBloc
    switch (event.type) {
      case 'featured':
        customerDataBloc.add(const RefreshFeaturedProductsEvent());
        break;
      case 'new_arrival':
        customerDataBloc.add(const RefreshNewArrivalsEvent());
        break;
      case 'top_rated':
        customerDataBloc.add(const RefreshTopRatedProductsEvent());
        break;
      case 'best_deal':
        customerDataBloc.add(const RefreshBestDealsEvent());
        break;
      default:
        customerDataBloc.add(const RefreshProductsEvent());
    }

    // Wait for the refresh to complete
    await Future.delayed(const Duration(milliseconds: 300));

    // Get updated products
    final customerState = customerDataBloc.state;
    if (customerState.status == CustomerDataStatus.loaded) {
      final products = _getProductsByTypeFromCache(event.type, customerState);
      if (products.isNotEmpty) {
        emit(state.copyWith(
          status: ProductsListStatus.loaded,
          products: products,
          isRefreshing: false,
        ));
        return;
      }
    }

    // Fallback to loading directly
    await _loadProducts(event.type, emit);
    emit(state.copyWith(isRefreshing: false));
  }

  void _onProductTapped(
      ProductTappedEvent event,
      Emitter<ProductsListState> emit,
      ) {
    
    // Add analytics tracking here
  }

  Future<void> _loadProducts(
      String type,
      Emitter<ProductsListState> emit,
      ) async {
    try {
      final products = await productUseCases.getProductsByType(type);
      emit(state.copyWith(
        status: ProductsListStatus.loaded,
        products: products,
      ));
    } catch (e) {
      emit(state.copyWith(
        status: ProductsListStatus.error,
        errorMessage: e.toString(),
      ));
    }
  }

  // Helper method to get products by type from cache
// Updated method with correct return type
  List<ProductEntity> _getProductsByTypeFromCache(
      String type,
      CustomerDataState customerState
      ) {
    switch (type.toLowerCase()) {
      case 'featured':
        return customerState.featuredProducts;
      case 'new_arrival':
        return customerState.newArrivals;
      case 'top_rated':
        return customerState.topRatedProducts;
      case 'best_deal':
        return customerState.bestDeals;
      default:
        return [];
    }
  }
}