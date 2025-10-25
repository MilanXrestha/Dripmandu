import 'package:equatable/equatable.dart';
import '../../domain/entities/shorts_entity.dart';

/// Enum defining the types of operations performed on shorts.
enum ShortOperation { create, update, delete, none }

/// Base class for all short-related states.
abstract class ShortState extends Equatable {
  const ShortState();

  @override
  List<Object?> get props => [];
}

/// Initial state when the bloc is first created.
class ShortInitial extends ShortState {}

/// State indicating that shorts are being loaded or an operation is in progress.
class ShortLoading extends ShortState {
  /// The type of operation being performed
  final ShortOperation operation;

  /// Shorts to display during loading, if available
  final List<ShortEntity>? shorts;

  const ShortLoading({
    this.operation = ShortOperation.none,
    this.shorts,
  });

  @override
  List<Object?> get props => [operation, shorts];
}

/// State when shorts have been successfully loaded.
class ShortsLoaded extends ShortState {
  /// All available shorts
  final List<ShortEntity> shorts;

  /// Shorts filtered by search, if applicable
  final List<ShortEntity> filteredShorts;

  /// Current search query, if any
  final String searchQuery;

  /// Whether a search is currently in progress
  final bool isSearching;

  const ShortsLoaded({
    required this.shorts,
    required this.filteredShorts,
    this.searchQuery = '',
    this.isSearching = false,
  });

  @override
  List<Object?> get props => [
    shorts,
    filteredShorts,
    searchQuery,
    isSearching,
  ];

  /// Creates a copy of this state with optional new values.
  ShortsLoaded copyWith({
    List<ShortEntity>? shorts,
    List<ShortEntity>? filteredShorts,
    String? searchQuery,
    bool? isSearching,
  }) {
    return ShortsLoaded(
      shorts: shorts ?? this.shorts,
      filteredShorts: filteredShorts ?? this.filteredShorts,
      searchQuery: searchQuery ?? this.searchQuery,
      isSearching: isSearching ?? this.isSearching,
    );
  }
}

/// State when a single short has been loaded.
class ShortLoaded extends ShortState {
  final ShortEntity short;

  const ShortLoaded({required this.short});

  @override
  List<Object?> get props => [short];
}

/// State indicating a successful short operation (create, update, delete).
class ShortOperationSuccess extends ShortState {
  /// Success message
  final String message;

  /// Type of operation that succeeded
  final ShortOperation operation;

  /// Updated list of shorts after the operation
  final List<ShortEntity> shorts;

  const ShortOperationSuccess({
    required this.message,
    required this.shorts,
    this.operation = ShortOperation.none,
  });

  @override
  List<Object?> get props => [message, operation, shorts];
}

/// State indicating an error occurred during a short operation.
class ShortError extends ShortState {
  /// Error message
  final String message;

  /// Shorts to display even when an error occurred, if available
  final List<ShortEntity>? shorts;

  const ShortError({required this.message, this.shorts});

  @override
  List<Object?> get props => [message, shorts];
}