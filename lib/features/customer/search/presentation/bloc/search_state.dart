import 'package:equatable/equatable.dart';
import '../../../../admin/products/domain/entities/product_entity.dart';
import '../../data/models/search_history_model.dart';

/// Search operation status enumeration
enum SearchStatus { initial, searching, loaded, error }

/// Immutable state for search feature
/// Contains query, results, suggestions, and history
class SearchState extends Equatable {
  final SearchStatus status;
  final String query;
  final List<ProductEntity> results;
  final List<String> suggestions;
  final List<SearchHistoryModel> history;
  final String errorMessage;
  final bool isSearching;

  const SearchState({
    this.status = SearchStatus.initial,
    this.query = '',
    this.results = const [],
    this.suggestions = const [],
    this.history = const [],
    this.errorMessage = '',
    this.isSearching = false,
  });

  /// Creates copy with updated fields
  SearchState copyWith({
    SearchStatus? status,
    String? query,
    List<ProductEntity>? results,
    List<String>? suggestions,
    List<SearchHistoryModel>? history,
    String? errorMessage,
    bool? isSearching,
  }) {
    return SearchState(
      status: status ?? this.status,
      query: query ?? this.query,
      results: results ?? this.results,
      suggestions: suggestions ?? this.suggestions,
      history: history ?? this.history,
      errorMessage: errorMessage ?? this.errorMessage,
      isSearching: isSearching ?? this.isSearching,
    );
  }

  @override
  List<Object?> get props => [
    status,
    query,
    results,
    suggestions,
    history,
    errorMessage,
    isSearching,
  ];
}