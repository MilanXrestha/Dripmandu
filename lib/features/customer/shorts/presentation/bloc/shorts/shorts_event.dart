import 'package:equatable/equatable.dart';

/// Base class for all shorts-related events
abstract class ShortsEvent extends Equatable {
  const ShortsEvent();

  @override
  List<Object?> get props => [];
}

/// Event to load initial shorts
class ShortsLoadEvent extends ShortsEvent {
  final bool refresh;

  const ShortsLoadEvent({this.refresh = false});

  @override
  List<Object?> get props => [refresh];
}

/// Event to load more shorts for pagination
class ShortsLoadMoreEvent extends ShortsEvent {
  const ShortsLoadMoreEvent();
}

/// Event to toggle like status on a short
class ShortsLikeToggleEvent extends ShortsEvent {
  final String shortId;

  const ShortsLikeToggleEvent(this.shortId);

  @override
  List<Object?> get props => [shortId];
}

/// Event to increment view count for analytics
class ShortsViewIncrementEvent extends ShortsEvent {
  final String shortId;

  const ShortsViewIncrementEvent(this.shortId);

  @override
  List<Object?> get props => [shortId];
}

/// Event to download a short for offline viewing
class ShortsDownloadEvent extends ShortsEvent {
  final String shortId;

  const ShortsDownloadEvent(this.shortId);

  @override
  List<Object?> get props => [shortId];
}

/// Event triggered when user swipes to different short
/// Used for pre-caching upcoming videos
class ShortsPageChangedEvent extends ShortsEvent {
  final int index;

  const ShortsPageChangedEvent(this.index);

  @override
  List<Object?> get props => [index];
}