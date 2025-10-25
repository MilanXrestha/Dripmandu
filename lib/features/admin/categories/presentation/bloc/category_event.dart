import 'package:equatable/equatable.dart';
import '../../domain/entities/category_entity.dart';

/// Base class for all category-related events.
///
/// These events are dispatched to the CategoryBloc to trigger state changes.
abstract class CategoryEvent extends Equatable {
  const CategoryEvent();

  @override
  List<Object?> get props => [];
}

/// Event to load all categories, typically used on initial load.
class LoadCategoriesEvent extends CategoryEvent {}

/// Event to refresh all categories from the API, ignoring cache.
class RefreshCategoriesEvent extends CategoryEvent {}

/// Event to search through categories using the provided query.
class SearchCategoriesEvent extends CategoryEvent {
  final String query;

  const SearchCategoriesEvent({required this.query});

  @override
  List<Object?> get props => [query];
}

/// Event to clear current search and show all categories.
class ClearSearchEvent extends CategoryEvent {}

/// Event to fetch a specific category by its ID.
class GetCategoryEvent extends CategoryEvent {
  final String id;

  const GetCategoryEvent({required this.id});

  @override
  List<Object?> get props => [id];
}

/// Event to add a new category.
class AddCategoryEvent extends CategoryEvent {
  final CategoryEntity category;

  const AddCategoryEvent({required this.category});

  @override
  List<Object?> get props => [category];
}

/// Event to update an existing category.
class UpdateCategoryEvent extends CategoryEvent {
  final CategoryEntity category;

  const UpdateCategoryEvent({required this.category});

  @override
  List<Object?> get props => [category];
}

/// Event to delete a category by its ID.
class DeleteCategoryEvent extends CategoryEvent {
  final String id;

  const DeleteCategoryEvent({required this.id});

  @override
  List<Object?> get props => [id];
}

/// Event to set categories directly in the bloc.
///
/// Typically used when categories are fetched from another source
/// like the AdminDataBloc.
class SetCategoriesEvent extends CategoryEvent {
  final List<CategoryEntity> categories;

  const SetCategoriesEvent(this.categories);

  @override
  List<Object?> get props => [categories];
}
