import 'package:equatable/equatable.dart';

abstract class CategoriesEvent extends Equatable {
  const CategoriesEvent();

  @override
  List<Object?> get props => [];
}

class CategoriesLoadEvent extends CategoriesEvent {
  const CategoriesLoadEvent();
}

class CategoriesRefreshEvent extends CategoriesEvent {
  const CategoriesRefreshEvent();
}

class CategoryTappedEvent extends CategoriesEvent {
  final String categoryId;
  final String categoryName;

  const CategoryTappedEvent({
    required this.categoryId,
    required this.categoryName,
  });

  @override
  List<Object?> get props => [categoryId, categoryName];
}