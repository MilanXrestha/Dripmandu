import 'dart:async';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../domain/usecases/search_usecases.dart';
import 'search_event.dart';
import 'search_state.dart';

/// BLoC managing search functionality
/// Handles instant suggestions, search execution, and history management
class SearchBloc extends Bloc<SearchEvent, SearchState> {
  final SearchUseCases searchUseCases;
  Timer? _debounceTimer;

  SearchBloc({required this.searchUseCases}) : super(const SearchState()) {
    on<SearchInitializedEvent>(_onInitialized);
    on<SearchQueryChangedEvent>(_onQueryChanged);
    on<SearchSubmittedEvent>(_onSearchSubmitted);
    on<SearchClearedEvent>(_onSearchCleared);
    on<SearchHistoryLoadedEvent>(_onHistoryLoaded);
    on<SearchHistoryItemRemovedEvent>(_onHistoryItemRemoved);
    on<SearchHistoryClearedEvent>(_onHistoryCleared);
    on<SearchSuggestionTappedEvent>(_onSuggestionTapped);
  }

  /// Loads search history on initialization
  Future<void> _onInitialized(
      SearchInitializedEvent event,
      Emitter<SearchState> emit,
      ) async {
    final history = await searchUseCases.getSearchHistory();
    emit(state.copyWith(history: history));
  }

  /// Handles query changes with instant suggestion generation
  /// No debounce - suggestions appear immediately from cache
  Future<void> _onQueryChanged(
      SearchQueryChangedEvent event,
      Emitter<SearchState> emit,
      ) async {
    final query = event.query.trim();

    if (query.isEmpty) {
      emit(state.copyWith(
        query: '',
        suggestions: [],
        results: [],
        status: SearchStatus.initial,
      ));
      return;
    }

    emit(state.copyWith(
      query: query,
      isSearching: true,
    ));

    // Cancel any pending debounce
    _debounceTimer?.cancel();

    // Generate instant suggestions from cache
    final suggestions = searchUseCases.getSuggestionsFromCache(query);
    emit(state.copyWith(
      suggestions: suggestions,
      isSearching: false,
    ));
  }

  /// Executes search with cache-first strategy
  /// Shows instant cache results before attempting API call
  Future<void> _onSearchSubmitted(
      SearchSubmittedEvent event,
      Emitter<SearchState> emit,
      ) async {
    final query = event.query.trim();

    if (query.isEmpty) return;

    emit(state.copyWith(
      status: SearchStatus.searching,
      query: query,
      suggestions: [],
      isSearching: true,
    ));

    try {
      // Attempt instant cache search first
      final cacheResults = await searchUseCases.searchProductsFromCache(query);

      if (cacheResults.isNotEmpty) {
        // Display cache results immediately
        emit(state.copyWith(
          status: SearchStatus.loaded,
          results: cacheResults,
          isSearching: false,
        ));

        // Reload history to show latest search
        final history = await searchUseCases.getSearchHistory();
        emit(state.copyWith(history: history));

        return;
      }

      // Fallback to API search if no cache results
      final results = await searchUseCases.searchProducts(query);

      emit(state.copyWith(
        status: SearchStatus.loaded,
        results: results,
        isSearching: false,
      ));

      // Update history
      final history = await searchUseCases.getSearchHistory();
      emit(state.copyWith(history: history));

    } catch (e) {
      emit(state.copyWith(
        status: SearchStatus.error,
        errorMessage: e.toString(),
        isSearching: false,
      ));
    }
  }

  /// Clears search state and cancels pending operations
  void _onSearchCleared(
      SearchClearedEvent event,
      Emitter<SearchState> emit,
      ) {
    _debounceTimer?.cancel();
    emit(const SearchState());
  }

  /// Reloads search history from storage
  Future<void> _onHistoryLoaded(
      SearchHistoryLoadedEvent event,
      Emitter<SearchState> emit,
      ) async {
    final history = await searchUseCases.getSearchHistory();
    emit(state.copyWith(history: history));
  }

  /// Removes specific item from search history
  Future<void> _onHistoryItemRemoved(
      SearchHistoryItemRemovedEvent event,
      Emitter<SearchState> emit,
      ) async {
    await searchUseCases.removeFromHistory(event.query);
    final history = await searchUseCases.getSearchHistory();
    emit(state.copyWith(history: history));
  }

  /// Clears all search history
  Future<void> _onHistoryCleared(
      SearchHistoryClearedEvent event,
      Emitter<SearchState> emit,
      ) async {
    await searchUseCases.clearHistory();
    emit(state.copyWith(history: []));
  }

  /// Handles suggestion tap by executing search
  Future<void> _onSuggestionTapped(
      SearchSuggestionTappedEvent event,
      Emitter<SearchState> emit,
      ) async {
    add(SearchSubmittedEvent(event.suggestion));
  }

  @override
  Future<void> close() {
    _debounceTimer?.cancel();
    return super.close();
  }
}