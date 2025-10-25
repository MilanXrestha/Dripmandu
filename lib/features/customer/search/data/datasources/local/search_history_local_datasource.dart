import 'package:hive/hive.dart';
import '../../models/search_history_model.dart';

/// Contract for local search history operations
/// Manages persistence of user search queries in Hive
abstract class SearchHistoryLocalDataSource {
  /// Retrieves all search history entries
  Future<List<SearchHistoryModel>> getSearchHistory();

  /// Adds a new search query to history
  Future<void> addSearchQuery(String query);

  /// Removes specific query from history
  Future<void> removeSearchQuery(String query);

  /// Clears all search history
  Future<void> clearSearchHistory();
}

/// Implementation of search history local data source using Hive
/// Maintains a maximum of 20 recent searches
class SearchHistoryLocalDataSourceImpl implements SearchHistoryLocalDataSource {
  /// Hive box name for search history storage
  static const String _boxName = 'search_history';

  /// Maximum number of history items to retain
  static const int _maxHistoryItems = 20;

  /// Opens or retrieves existing Hive box
  Future<Box> _getBox() async {
    if (!Hive.isBoxOpen(_boxName)) {
      return await Hive.openBox(_boxName);
    }
    return Hive.box(_boxName);
  }

  @override
  Future<List<SearchHistoryModel>> getSearchHistory() async {
    try {
      final box = await _getBox();
      final List<dynamic> data = box.get('history', defaultValue: []);

      final history = data
          .map((item) => SearchHistoryModel.fromJson(Map<String, dynamic>.from(item)))
          .toList();

      // Sort by timestamp with most recent first
      history.sort((a, b) => b.timestamp.compareTo(a.timestamp));

      return history;
    } catch (e) {
      return [];
    }
  }

  @override
  Future<void> addSearchQuery(String query) async {
    if (query.trim().isEmpty) return;

    try {
      final box = await _getBox();
      final history = await getSearchHistory();

      // Remove duplicate entries (case-insensitive)
      history.removeWhere((item) => item.query.toLowerCase() == query.toLowerCase());

      // Add new query at the beginning
      history.insert(0, SearchHistoryModel(
        query: query,
        timestamp: DateTime.now(),
      ));

      // Maintain maximum history limit
      final limitedHistory = history.take(_maxHistoryItems).toList();

      // Persist to Hive
      await box.put('history', limitedHistory.map((e) => e.toJson()).toList());
    } catch (e) {
      // Silently handle storage errors
    }
  }

  @override
  Future<void> removeSearchQuery(String query) async {
    try {
      final box = await _getBox();
      final history = await getSearchHistory();

      history.removeWhere((item) => item.query == query);

      await box.put('history', history.map((e) => e.toJson()).toList());
    } catch (e) {
      // Silently handle removal errors
    }
  }

  @override
  Future<void> clearSearchHistory() async {
    try {
      final box = await _getBox();
      await box.delete('history');
    } catch (e) {
      // Silently handle clear errors
    }
  }
}