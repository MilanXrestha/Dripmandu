import '../../../../../core/error/exceptions.dart';
import '../../../../../core/network/network_info.dart';
import '../../domain/entities/notification_entity.dart';
import '../../domain/repositories/notification_repository.dart';
import '../datasources/local/notification_local_datasource.dart';
import '../datasources/remote/notification_remote_datasource.dart';
import '../models/notification_model.dart'; // ADD THIS IMPORT

class NotificationRepositoryImpl implements NotificationRepository {
  final NotificationRemoteDataSource remoteDataSource;
  final NotificationLocalDataSource localDataSource;
  final NetworkInfo networkInfo;

  NotificationRepositoryImpl({
    required this.remoteDataSource,
    required this.localDataSource,
    required this.networkInfo,
  });

  @override
  Future<NotificationListResponse> getNotifications() async {
    // Try to get from cache first
    if (localDataSource.hasValidCache()) {
      try {
        
        final cachedNotifications = await localDataSource.getCachedNotifications();
        final unreadCount = await localDataSource.getCachedUnreadCount();

        return NotificationListResponse(
          notifications: cachedNotifications,
          total: cachedNotifications.length,
          unreadCount: unreadCount,
        );
      } catch (e) {
        
      }
    }

    // Fetch from server
    if (await networkInfo.isConnected) {
      try {
        final result = await remoteDataSource.getNotifications();

        // FIXED: Convert to NotificationModel list
        final notificationModels = result.notifications
            .map((entity) => NotificationModel.fromEntity(entity))
            .toList();

        // Cache the result
        await localDataSource.cacheNotifications(notificationModels);
        await localDataSource.cacheUnreadCount(result.unreadCount);

        return result;
      } on ServerException catch (e) {
        // If server fails, try to return stale cache
        final cachedNotifications = await localDataSource.getCachedNotifications();
        if (cachedNotifications.isNotEmpty) {
          
          final unreadCount = await localDataSource.getCachedUnreadCount();
          return NotificationListResponse(
            notifications: cachedNotifications,
            total: cachedNotifications.length,
            unreadCount: unreadCount,
          );
        }
        throw Exception(e.message);
      }
    } else {
      // No internet, use cache
      final cachedNotifications = await localDataSource.getCachedNotifications();
      if (cachedNotifications.isNotEmpty) {
        
        final unreadCount = await localDataSource.getCachedUnreadCount();
        return NotificationListResponse(
          notifications: cachedNotifications,
          total: cachedNotifications.length,
          unreadCount: unreadCount,
        );
      }
      throw Exception('No internet connection and no cached data available');
    }
  }

  @override
  Future<bool> sendNotification({
    required String title,
    required String body,
    required String type,
    String referenceId = '',
    List<String>? userIds,
    bool sendToAll = false,
    Map<String, dynamic>? customData,
  }) async {
    if (await networkInfo.isConnected) {
      try {
        return await remoteDataSource.sendNotification(
          title: title,
          body: body,
          type: type,
          referenceId: referenceId,
          userIds: userIds,
          sendToAll: sendToAll,
          customData: customData,
        );
      } on ServerException catch (e) {
        throw Exception(e.message);
      }
    } else {
      throw Exception('No internet connection');
    }
  }

  @override
  Future<int> markNotificationsAsRead(List<String> notificationIds) async {
    // Update locally first for immediate UI feedback
    for (final id in notificationIds) {
      await localDataSource.markNotificationAsReadLocally(id);
    }

    // Then update on server
    if (await networkInfo.isConnected) {
      try {
        final unreadCount = await remoteDataSource.markNotificationsAsRead(notificationIds);
        await localDataSource.cacheUnreadCount(unreadCount);
        return unreadCount;
      } on ServerException catch (e) {
        // Return local unread count if server fails
        return await localDataSource.getCachedUnreadCount();
      }
    } else {
      // No internet, return local count
      return await localDataSource.getCachedUnreadCount();
    }
  }

  @override
  Future<bool> deleteNotification(String notificationId) async {
    // Delete locally first
    await localDataSource.deleteNotificationLocally(notificationId);

    // Then delete on server
    if (await networkInfo.isConnected) {
      try {
        return await remoteDataSource.deleteNotification(notificationId);
      } on ServerException catch (e) {
        // Already deleted locally, so return true
        
        return true;
      }
    } else {
      // No internet, but already deleted locally
      return true;
    }
  }

  @override
  Future<bool> updateFcmToken(String token) async {
    if (await networkInfo.isConnected) {
      try {
        return await remoteDataSource.updateFcmToken(token);
      } on ServerException catch (e) {
        throw Exception(e.message);
      }
    } else {
      throw Exception('No internet connection');
    }
  }

  @override
  Future<bool> removeFcmToken() async {
    if (await networkInfo.isConnected) {
      try {
        return await remoteDataSource.removeFcmToken();
      } on ServerException catch (e) {
        throw Exception(e.message);
      }
    } else {
      throw Exception('No internet connection');
    }
  }

  @override
  Future<void> clearLocalCache() async {
    await localDataSource.clearCache();
  }
}