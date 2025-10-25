import 'dart:io';
import 'package:path_provider/path_provider.dart';
import '../../../../../../core/storage/local/hive_manager.dart';
import '../../models/download_item_model.dart';

/// Contract for local download data operations
/// Manages persistence of download items and directory handling
abstract class DownloadLocalDataSource {
  /// Retrieves all downloads from local storage
  Future<List<DownloadItemModel>> getAllDownloads();

  /// Persists a new download item
  Future<void> saveDownload(DownloadItemModel download);

  /// Updates an existing download item
  Future<void> updateDownload(DownloadItemModel download);

  /// Removes a download item by ID
  Future<void> deleteDownload(String id);

  /// Finds a specific download by ID
  Future<DownloadItemModel?> getDownloadById(String id);

  /// Returns the directory path for storing downloaded files
  Future<String> getDownloadDirectory();
}

/// Implementation of download local data source using Hive storage
class DownloadLocalDataSourceImpl implements DownloadLocalDataSource {
  /// Hive box key for storing downloads list
  static const String _downloadsBoxKey = 'downloads_list';

  @override
  Future<List<DownloadItemModel>> getAllDownloads() async {
    try {
      final box = HiveManager.getSetting<List>(_downloadsBoxKey) ?? [];
      return box
          .map(
            (json) =>
                DownloadItemModel.fromJson(Map<String, dynamic>.from(json)),
          )
          .toList();
    } catch (e) {
      return [];
    }
  }

  @override
  Future<void> saveDownload(DownloadItemModel download) async {
    try {
      final downloads = await getAllDownloads();
      downloads.add(download);
      await HiveManager.saveSetting(
        _downloadsBoxKey,
        downloads.map((d) => d.toJson()).toList(),
      );
    } catch (e) {
      // Silently handle save errors to prevent UI disruption
    }
  }

  @override
  Future<void> updateDownload(DownloadItemModel download) async {
    try {
      final downloads = await getAllDownloads();
      final index = downloads.indexWhere((d) => d.id == download.id);

      if (index != -1) {
        downloads[index] = download;
        await HiveManager.saveSetting(
          _downloadsBoxKey,
          downloads.map((d) => d.toJson()).toList(),
        );
      }
    } catch (e) {
      // Silently handle update errors
    }
  }

  @override
  Future<void> deleteDownload(String id) async {
    try {
      final downloads = await getAllDownloads();
      downloads.removeWhere((d) => d.id == id);
      await HiveManager.saveSetting(
        _downloadsBoxKey,
        downloads.map((d) => d.toJson()).toList(),
      );
    } catch (e) {
      // Silently handle deletion errors
    }
  }

  @override
  Future<DownloadItemModel?> getDownloadById(String id) async {
    try {
      final downloads = await getAllDownloads();
      return downloads.firstWhere(
        (d) => d.id == id,
        orElse: () => throw Exception('Download not found'),
      );
    } catch (e) {
      return null;
    }
  }

  @override
  Future<String> getDownloadDirectory() async {
    try {
      final directory = await getApplicationDocumentsDirectory();
      final downloadDir = Directory('${directory.path}/shorts_downloads');

      // Create directory if it doesn't exist
      if (!await downloadDir.exists()) {
        await downloadDir.create(recursive: true);
      }

      return downloadDir.path;
    } catch (e) {
      rethrow;
    }
  }
}
