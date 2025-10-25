// Updated CategoriesBloc
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../../home/domain/usecases/customer_category_usecases.dart';
import '../../../../main/presentation/bloc/customer_data_bloc.dart';
import '../../../../main/presentation/bloc/customer_data_event.dart';
import '../../../../main/presentation/bloc/customer_data_state.dart';
import 'categories_event.dart';
import 'categories_state.dart';

class CategoriesBloc extends Bloc<CategoriesEvent, CategoriesState> {
  final CustomerCategoryUseCases categoryUseCases;
  final CustomerDataBloc customerDataBloc;

  CategoriesBloc({
    required this.categoryUseCases,
    required this.customerDataBloc
  }) : super(const CategoriesState()) {
    on<CategoriesLoadEvent>(_onLoad);
    on<CategoriesRefreshEvent>(_onRefresh);
    on<CategoryTappedEvent>(_onCategoryTapped);
  }

  Future<void> _onLoad(
      CategoriesLoadEvent event,
      Emitter<CategoriesState> emit,
      ) async {
    emit(state.copyWith(status: CategoriesStatus.loading));

    // Use data from CustomerDataBloc if available
    final customerState = customerDataBloc.state;
    if (customerState.status == CustomerDataStatus.loaded &&
        customerState.categories.isNotEmpty) {
      emit(state.copyWith(
        status: CategoriesStatus.loaded,
        categories: customerState.categories,
      ));
      return;
    }

    // Otherwise load from repository
    await _loadCategories(emit);
  }

  Future<void> _onRefresh(
      CategoriesRefreshEvent event,
      Emitter<CategoriesState> emit,
      ) async {
    emit(state.copyWith(isRefreshing: true));

    // Force refresh categories in CustomerDataBloc
    customerDataBloc.add(const RefreshCategoriesEvent());

    // Wait for a moment for the refresh to complete
    await Future.delayed(const Duration(milliseconds: 300));

    // Get the updated categories
    final customerState = customerDataBloc.state;
    if (customerState.status == CustomerDataStatus.loaded &&
        customerState.categories.isNotEmpty) {
      emit(state.copyWith(
        status: CategoriesStatus.loaded,
        categories: customerState.categories,
        isRefreshing: false,
      ));
      return;
    }

    // Fallback to direct loading
    await _loadCategories(emit);
    emit(state.copyWith(isRefreshing: false));
  }

  void _onCategoryTapped(
      CategoryTappedEvent event,
      Emitter<CategoriesState> emit,
      ) {
    
    // Add analytics tracking here
  }

  Future<void> _loadCategories(Emitter<CategoriesState> emit) async {
    try {
      final categories = await categoryUseCases.getCategories();
      emit(state.copyWith(
        status: CategoriesStatus.loaded,
        categories: categories,
      ));
    } catch (e) {
      emit(state.copyWith(
        status: CategoriesStatus.error,
        errorMessage: e.toString(),
      ));
    }
  }
}