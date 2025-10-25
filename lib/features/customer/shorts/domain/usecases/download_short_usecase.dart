import '../repositories/download_repository.dart';

/// Use case for initiating short video download
/// Encapsulates download business logic
class DownloadShortUseCase {
  final DownloadRepository repository;

  DownloadShortUseCase(this.repository);

  /// Executes download operation
  /// Returns download ID for tracking
  Future<String> call(String shortId, String videoUrl, String title) async {
    return await repository.downloadShort(shortId, videoUrl, title);
  }
}