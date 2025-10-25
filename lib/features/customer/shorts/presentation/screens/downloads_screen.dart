import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import '../../../../../generated/app_localizations.dart';
import '../bloc/downloads/download_bloc.dart';
import '../bloc/downloads/download_event.dart';
import '../bloc/downloads/download_state.dart';
import '../widgets/download_item_card.dart';
import '../widgets/download_storage_info.dart';

/// Screen displaying all downloads organized by status
/// Tabs: Active (downloading/queued/paused), Completed, Failed
class DownloadsScreen extends StatefulWidget {
  const DownloadsScreen({super.key});

  @override
  State<DownloadsScreen> createState() => _DownloadsScreenState();
}

class _DownloadsScreenState extends State<DownloadsScreen>
    with SingleTickerProviderStateMixin {
  late final TabController _tabController;
  late final DownloadBloc _downloadBloc;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 3, vsync: this);
    _downloadBloc = context.read<DownloadBloc>();
    _downloadBloc.add(const DownloadLoadEvent());
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  /// Shows confirmation dialog before deleting all downloads
  void _showDeleteAllConfirmation() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Clear All Downloads'),
        content: const Text(
          'Are you sure you want to delete all downloaded videos? This action cannot be undone.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () {
              Navigator.pop(context);
              _deleteAllDownloads();
            },
            style: TextButton.styleFrom(
              foregroundColor: Colors.red,
            ),
            child: const Text('Delete All'),
          ),
        ],
      ),
    );
  }

  /// Deletes all downloads and shows confirmation snackbar
  void _deleteAllDownloads() {
    final downloads = _downloadBloc.state.downloads;

    for (final download in downloads) {
      _downloadBloc.add(DownloadDeleteEvent(download.id));
    }

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('🗑️ Deleting ${downloads.length} downloads...'),
        duration: const Duration(seconds: 2),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Downloads'),
        actions: [
          // Delete all button - only shown when downloads exist
          BlocBuilder<DownloadBloc, DownloadState>(
            builder: (context, state) {
              if (state.downloads.isEmpty) return const SizedBox.shrink();

              return IconButton(
                icon: const Icon(Icons.delete_sweep),
                onPressed: _showDeleteAllConfirmation,
                tooltip: 'Delete all',
              );
            },
          ),
        ],
        bottom: TabBar(
          controller: _tabController,
          tabs: const [
            Tab(text: 'Active'),
            Tab(text: 'Completed'),
            Tab(text: 'Failed'),
          ],
        ),
      ),
      body: BlocBuilder<DownloadBloc, DownloadState>(
        builder: (context, state) {
          if (state.status == DownloadManagerStatus.loading) {
            return const Center(child: CircularProgressIndicator());
          }

          return Column(
            children: [
              // Storage usage information
              DownloadStorageInfo(
                totalSize: state.totalDownloadedSize,
                itemCount: state.completedDownloads.length,
              ),

              // Tab views
              Expanded(
                child: TabBarView(
                  controller: _tabController,
                  children: [
                    // Active downloads (downloading + queued + paused)
                    _buildDownloadList(
                      state.activeDownloads,
                      emptyMessage: 'No active downloads',
                    ),

                    // Completed downloads
                    _buildDownloadList(
                      state.completedDownloads,
                      emptyMessage: 'No completed downloads',
                    ),

                    // Failed and cancelled downloads
                    _buildDownloadList(
                      state.failedDownloads,
                      emptyMessage: 'No failed downloads',
                    ),
                  ],
                ),
              ),
            ],
          );
        },
      ),
    );
  }

  /// Builds list of download items or empty state
  Widget _buildDownloadList(List downloads, {required String emptyMessage}) {
    if (downloads.isEmpty) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              Icons.download_outlined,
              size: 64.sp,
              color: Colors.grey,
            ),
            SizedBox(height: 16.h),
            Text(
              emptyMessage,
              style: TextStyle(
                color: Colors.grey,
                fontSize: 16.sp,
              ),
            ),
          ],
        ),
      );
    }

    return ListView.builder(
      padding: EdgeInsets.all(16.w),
      itemCount: downloads.length,
      itemBuilder: (context, index) {
        return DownloadItemCard(
          download: downloads[index],
          onPause: () => _downloadBloc.add(
            DownloadPauseEvent(downloads[index].id),
          ),
          onResume: () => _downloadBloc.add(
            DownloadResumeEvent(downloads[index].id),
          ),
          onCancel: () => _downloadBloc.add(
            DownloadCancelEvent(downloads[index].id),
          ),
          onDelete: () => _downloadBloc.add(
            DownloadDeleteEvent(downloads[index].id),
          ),
          onRetry: () => _downloadBloc.add(
            DownloadRetryEvent(downloads[index].id),
          ),
        );
      },
    );
  }
}