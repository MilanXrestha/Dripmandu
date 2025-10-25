import 'package:equatable/equatable.dart';

/// Model representing a search history entry
/// Immutable data class with timestamp tracking
class SearchHistoryModel extends Equatable {
  final String query;
  final DateTime timestamp;

  const SearchHistoryModel({
    required this.query,
    required this.timestamp,
  });

  /// Converts model to JSON for persistence
  Map<String, dynamic> toJson() {
    return {
      'query': query,
      'timestamp': timestamp.toIso8601String(),
    };
  }

  /// Creates model from JSON stored in Hive
  factory SearchHistoryModel.fromJson(Map<String, dynamic> json) {
    return SearchHistoryModel(
      query: json['query'] ?? '',
      timestamp: DateTime.parse(json['timestamp']),
    );
  }

  @override
  List<Object?> get props => [query, timestamp];
}