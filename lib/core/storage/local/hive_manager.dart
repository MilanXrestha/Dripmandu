import 'package:hive_flutter/hive_flutter.dart';
import 'package:path_provider/path_provider.dart';
import 'package:flutter/foundation.dart';

/// Manages Hive storage operations for caching various entities and settings.
class HiveManager {
  // Box names for different data types
  static const String categoriesBoxName = 'categories';
  static const String usersBoxName = 'users';
  static const String bannersBoxName = 'banners';
  static const String productsBoxName = 'products';
  static const String ordersBoxName = 'orders';
  static const String reviewsBoxName = 'reviews';
  static const String shortsBoxName = 'shorts';
  static const String transactionsBoxName = 'transactions';
  static const String dashboardBoxName = 'dashboard';
  static const String reviewStatsBoxName = 'review_stats';
  static const String timestampsBoxName = 'timestamps';
  static const String settingsBoxName = 'settings';
  static const String contentBoxName = 'content';
  static const String reportsBoxName = 'reports';
  static const String cartsBoxName = 'carts';
  static const String wishlistBoxName = 'wishlists';
  static const String notificationBoxName = 'notifications';

  // Cache validity durations in minutes
  static const int defaultCacheValidity = 30;
  static const int shortCacheValidity = 5;
  static const int longCacheValidity = 60;

  // Chunk size for large data sets
  static const int chunkSize = 50;

  /// Returns a list of all registered box names.
  static List<String> getAllBoxNames() =>
      [
        categoriesBoxName,
        usersBoxName,
        bannersBoxName,
        productsBoxName,
        ordersBoxName,
        reviewsBoxName,
        shortsBoxName,
        transactionsBoxName,
        dashboardBoxName,
        reviewStatsBoxName,
        timestampsBoxName,
        settingsBoxName,
        contentBoxName,
        reportsBoxName,
        cartsBoxName,
        wishlistBoxName,
        notificationBoxName,
      ];

  /// Initializes Hive and opens all necessary boxes.
  static Future<void> init() async {
    if (!kIsWeb) {
      final appDocumentDir = await getApplicationDocumentsDirectory();
      Hive.init(appDocumentDir.path);
    } else {
      await Hive.initFlutter();
    }

    await Future.wait(getAllBoxNames().map((name) => Hive.openBox(name)));
  }

  /// Helper: Safely execute a function with optional error handling
  static T _safeExecute<T>(T Function() fn, T defaultValue) {
    try {
      return fn();
    } catch (e) {
      return defaultValue;
    }
  }

  /// Helper: Safely execute an async function with optional error handling
  static Future<T> _safeExecuteAsync<T>(Future<T> Function() fn,
      T defaultValue,) async {
    try {
      return await fn();
    } catch (e) {
      return defaultValue;
    }
  }

  /// Helper: Get a box safely
  static Box _getBox(String boxName) => Hive.box(boxName);

  /// Helper: Convert box data to entity
  static T? _convertBoxData<T>(dynamic data,
      T Function(Map<String, dynamic>) converter,) {
    if (data == null) return null;
    return converter(Map<String, dynamic>.from(data));
  }

  /// Saves a timestamp for a given key.
  static Future<void> saveTimestamp(String key) =>
      _safeExecuteAsync(
            () =>
            _getBox(timestampsBoxName).put(key, DateTime
                .now()
                .millisecondsSinceEpoch),
        null,
      );

  /// Retrieves a timestamp for a given key.
  static DateTime? getTimestamp(String key) =>
      _safeExecute(() {
        final timestamp = _getBox(timestampsBoxName).get(key);
        return timestamp != null ? DateTime.fromMillisecondsSinceEpoch(
            timestamp) : null;
      }, null);

  /// Checks if cached data is still valid based on its age.
  static bool isDataValid(String key,
      {int maxAgeMinutes = defaultCacheValidity}) {
    final lastUpdated = getTimestamp(key);
    if (lastUpdated == null) return false;
    return DateTime
        .now()
        .difference(lastUpdated)
        .inMinutes < maxAgeMinutes;
  }

  /// Helper: Get entities from box with optional range
  static Future<List<T>> _getEntitiesInRange<T>(String boxName,
      T Function(Map<String, dynamic>) converter, {
        int? start,
        int? limit,
      }) =>
      _safeExecuteAsync(() async {
        final box = _getBox(boxName);
        final startIndex = start ?? 0;
        final count = limit ?? box.length;
        final endIndex = (startIndex + count).clamp(0, box.length);

        return List.generate(
          endIndex - startIndex,
              (i) => _convertBoxData(box.getAt(startIndex + i), converter),
        ).whereType<T>().toList();
      }, []);

  /// Retrieves a list of entities from a specified box.
  static Future<List<T>> getEntities<T>(String boxName,
      T Function(Map<String, dynamic>) converter,) =>
      _getEntitiesInRange(boxName, converter);

  /// Retrieves a limited number of entities from a specified box.
  static Future<List<T>> getLimitedEntities<T>(String boxName,
      int limit,
      T Function(Map<String, dynamic>) converter,) =>
      _getEntitiesInRange(boxName, converter, limit: limit);

  /// Retrieves paginated entities from a specified box.
  static Future<List<T>> getPaginatedEntities<T>(String boxName,
      int page,
      int pageSize,
      T Function(Map<String, dynamic>) converter,) =>
      _getEntitiesInRange(
        boxName,
        converter,
        start: (page - 1) * pageSize,
        limit: pageSize,
      );

  /// Saves entities in chunks to handle large datasets efficiently.
  static Future<void> _saveEntitiesInChunks<T>(Box box,
      List<T> entities,
      Map<String, dynamic> Function(T) converter,) async {
    for (var i = 0; i < entities.length; i += chunkSize) {
      final chunk = entities.sublist(
        i,
        (i + chunkSize).clamp(0, entities.length),
      );
      await Future.wait(chunk.map((entity) => box.add(converter(entity))));
    }
  }

  /// Saves a list of entities to a specified box.
  static Future<void> saveEntities<T>(String boxName,
      List<T> entities,
      Map<String, dynamic> Function(T) converter,) async {
    final box = _getBox(boxName);
    await box.clear();

    if (entities.length > chunkSize) {
      await _saveEntitiesInChunks(box, entities, converter);
    } else {
      await Future.wait(entities.map((entity) => box.add(converter(entity))));
    }

    await saveTimestamp(boxName);
  }

  /// Saves a single entity to a specified box.
  static Future<void> saveSingleEntity<T>(String boxName,
      T entity,
      Map<String, dynamic> Function(T) converter,) async {
    final box = _getBox(boxName);
    await box.clear();
    await box.add(converter(entity));
    await saveTimestamp(boxName);
  }

  /// Retrieves a single entity from a specified box.
  static Future<T?> getSingleEntity<T>(String boxName,
      T Function(Map<String, dynamic>) converter,) =>
      _safeExecuteAsync(() async {
        final box = _getBox(boxName);
        return box.isNotEmpty ? _convertBoxData(box.getAt(0), converter) : null;
      }, null);

  /// Clears a specific box and its associated timestamp.
  static Future<void> clearBox(String boxName) =>
      _safeExecuteAsync(() async {
        await _getBox(boxName).clear();
        await _getBox(timestampsBoxName).delete(boxName);
      }, null);

  /// Clears all data from all boxes.
  static Future<void> clearAllData() async {
    await Future.wait(getAllBoxNames().map((name) => clearBox(name)));
  }

  /// Saves a setting to the settings box.
  static Future<void> saveSetting(String key, dynamic value) =>
      _safeExecuteAsync(() => _getBox(settingsBoxName).put(key, value), null);

  /// Retrieves a setting from the settings box with an optional default value.
  static T? getSetting<T>(String key, {T? defaultValue}) =>
      _safeExecute(
            () =>
        _getBox(settingsBoxName).get(key, defaultValue: defaultValue) as T?,
        defaultValue,
      );

  /// Checks if a box contains data.
  static bool hasData(String boxName) =>
      _safeExecute(() => _getBox(boxName).isNotEmpty, false);

  /// Returns the number of items in a specified box.
  static int getBoxSize(String boxName) =>
      _safeExecute(() => _getBox(boxName).length, 0);

  /// Compacts all boxes to optimize storage.
  static Future<void> compactBoxes() =>
      _safeExecuteAsync(
            () =>
            Future.wait(
                getAllBoxNames().map((name) => _getBox(name).compact())),
        null,
      );

  /// Retrieves cache information for all boxes.
  static Map<String, dynamic> getCacheInfo() =>
      _safeExecute(() {
        final info = <String, dynamic>{};
        for (final boxName in getAllBoxNames()) {
          final timestamp = getTimestamp(boxName);
          info[boxName] = {
            'size': getBoxSize(boxName),
            'lastUpdated': timestamp?.toIso8601String() ?? 'Never',
            'isValid': isDataValid(boxName),
          };
        }
        return info;
      }, {});

  /// Closes all open Hive boxes.
  static Future<void> closeAll() => _safeExecuteAsync(() => Hive.close(), null);

  /// Exports all data from all boxes for backup.
  static Future<Map<String, dynamic>> exportAllData() =>
      _safeExecuteAsync(() async {
        final exportData = <String, dynamic>{};

        for (final boxName in getAllBoxNames()) {
          final box = _getBox(boxName);
          exportData[boxName] = {
            for (var i = 0; i < box.length; i++)
              if (box.getAt(i) != null) i.toString(): box.getAt(i)
          };
        }

        final timestampBox = _getBox(timestampsBoxName);
        exportData['timestamps'] =
        {for (final key in timestampBox.keys) key: timestampBox.get(key)};

        return exportData;
      }, {});

  /// Imports data into all boxes for restoration.
  static Future<void> importAllData(Map<String, dynamic> data) async {
    await clearAllData();

    for (final entry in data.entries) {
      final box = _getBox(
          entry.key == 'timestamps' ? timestampsBoxName : entry.key);
      final boxData = entry.value as Map<String, dynamic>;

      if (entry.key == 'timestamps') {
        for (final e in boxData.entries) {
          await box.put(e.key, e.value);
        }
      } else {
        final sortedKeys = boxData.keys.toList()
          ..sort();
        for (final key in sortedKeys) {
          await box.add(boxData[key]);
        }
      }
    }
  }

  /// Performs batch saving of entities to multiple boxes.
  static Future<void> batchSave(Map<String, List<dynamic>> batchData) async {
    await Future.wait(
      batchData.entries
          .where((entry) => entry.value.isNotEmpty)
          .map((entry) =>
          saveEntities(
            entry.key,
            entry.value,
                (entity) => entity.toMap(),
          )),
    );
  }

  /// Searches for entities in a box based on a predicate.
  static Future<List<T>> searchEntities<T>(String boxName,
      T Function(Map<String, dynamic>) converter,
      bool Function(T) predicate,) async {
    final allEntities = await getEntities(boxName, converter);
    return allEntities.where(predicate).toList();
  }

  /// Calculates the total number of pages for pagination.
  static int getTotalPages(String boxName, int pageSize) =>
      _safeExecute(() => (_getBox(boxName).length / pageSize).ceil(), 0);

  /// Updates an entity at a specific index in a box.
  static Future<void> updateEntityAt<T>(String boxName,
      int index,
      T entity,
      Map<String, dynamic> Function(T) converter,) async {
    final box = _getBox(boxName);
    if (index >= 0 && index < box.length) {
      await box.putAt(index, converter(entity));
      await saveTimestamp(boxName);
    }
  }

  /// Deletes an entity at a specific index in a box.
  static Future<void> deleteEntityAt(String boxName, int index) async {
    final box = _getBox(boxName);
    if (index >= 0 && index < box.length) {
      await box.deleteAt(index);
      await saveTimestamp(boxName);
    }
  }

  /// Finds the index of an entity in a box based on a predicate.
  static Future<int> findEntityIndex<T>(String boxName,
      T Function(Map<String, dynamic>) converter,
      bool Function(T) predicate,) =>
      _safeExecuteAsync(() async {
        final box = _getBox(boxName);
        for (var i = 0; i < box.length; i++) {
          final entity = _convertBoxData(box.getAt(i), converter);
          if (entity != null && predicate(entity)) return i;
        }
        return -1;
      }, -1);

  /// Retrieves cache statistics for all boxes.
  static Future<Map<String, dynamic>> getCacheStatistics() =>
      _safeExecuteAsync(() async {
        final boxNames = getAllBoxNames();
        int totalEntities = 0;
        int validCaches = 0;
        int expiredCaches = 0;

        for (final boxName in boxNames) {
          totalEntities += getBoxSize(boxName);
          if (isDataValid(boxName)) {
            validCaches++;
          } else if (hasData(boxName)) {
            expiredCaches++;
          }
        }

        return {
          'totalEntities': totalEntities,
          'validCaches': validCaches,
          'expiredCaches': expiredCaches,
          'totalBoxes': boxNames.length,
          'cacheHitRate': validCaches > 0
              ? '${(validCaches / boxNames.length * 100).toStringAsFixed(1)}%'
              : '0.0%',
        };
      }, {});

  /// Retrieves all keys from the timestamps box, optionally filtered by prefix.
  static Future<List<String>> getKeys({String? prefix}) =>
      _safeExecuteAsync(() async {
        final keys = _getBox(timestampsBoxName).keys.map((key) =>
            key.toString()).toList();
        return prefix != null ? keys
            .where((key) => key.startsWith(prefix))
            .toList() : keys;
      }, []);
}