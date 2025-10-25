import 'package:equatable/equatable.dart';

abstract class HomeEvent extends Equatable {
  const HomeEvent();

  @override
  List<Object?> get props => [];
}

class HomeLoadEvent extends HomeEvent {
  const HomeLoadEvent();
}

class HomeRefreshEvent extends HomeEvent {
  const HomeRefreshEvent();
}

class HomeBannerTappedEvent extends HomeEvent {
  final String bannerId;
  final String actionLink;

  const HomeBannerTappedEvent({
    required this.bannerId,
    required this.actionLink,
  });

  @override
  List<Object?> get props => [bannerId, actionLink];
}

class HomeCategoryTappedEvent extends HomeEvent {
  final String categoryId;
  final String categoryName;

  const HomeCategoryTappedEvent({
    required this.categoryId,
    required this.categoryName,
  });

  @override
  List<Object?> get props => [categoryId, categoryName];
}

class HomeSeeAllCategoriesEvent extends HomeEvent {
  const HomeSeeAllCategoriesEvent();
}

class HomeProductTappedEvent extends HomeEvent {
  final String productId;
  final String productName;
  final String section; // featured, new_arrival, top_rated, best_deal

  const HomeProductTappedEvent({
    required this.productId,
    required this.productName,
    required this.section,
  });

  @override
  List<Object?> get props => [productId, productName, section];
}

class HomeSeeAllProductsEvent extends HomeEvent {
  final String section; // featured, new_arrival, top_rated, best_deal

  const HomeSeeAllProductsEvent({
    required this.section,
  });

  @override
  List<Object?> get props => [section];
}