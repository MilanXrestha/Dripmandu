import 'package:equatable/equatable.dart';

/// Base class for all search-related events
abstract class SearchEvent extends Equatable {
  const SearchEvent();

  @override
  List<Object?> get props => [];
}

/// Event to initialize search screen and load history
class SearchInitializedEvent extends SearchEvent {
  const SearchInitializedEvent();
}

/// Event triggered when search query changes
/// Used for instant suggestion generation
class SearchQueryChangedEvent extends SearchEvent {
  final String query;

  const SearchQueryChangedEvent(this.query);

  @override
  List<Object?> get props => [query];
}

/// Event triggered when search is submitted
/// Executes actual search operation
class SearchSubmittedEvent extends SearchEvent {
  final String query;

  const SearchSubmittedEvent(this.query);

  @override
  List<Object?> get props => [query];
}

/// Event to clear search state
class SearchClearedEvent extends SearchEvent {
  const SearchClearedEvent();
}

/// Event to reload search history
class SearchHistoryLoadedEvent extends SearchEvent {
  const SearchHistoryLoadedEvent();
}

/// Event to remove specific item from history
class SearchHistoryItemRemovedEvent extends SearchEvent {
  final String query;

  const SearchHistoryItemRemovedEvent(this.query);

  @override
  List<Object?> get props => [query];
}

/// Event to clear all search history
class SearchHistoryClearedEvent extends SearchEvent {
  const SearchHistoryClearedEvent();
}

/// Event triggered when user taps a suggestion
class SearchSuggestionTappedEvent extends SearchEvent {
  final String suggestion;

  const SearchSuggestionTappedEvent(this.suggestion);

  @override
  List<Object?> get props => [suggestion];
}