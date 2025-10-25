import 'package:hive/hive.dart';
import '../../../../../../core/storage/local/hive_manager.dart';
import '../../models/notification_model.dart';

abstract class NotificationLocalDataSource {
  Future<void> cacheNotifications(List<NotificationModel> notifications);
  Future<List<NotificationModel>> getCachedNotifications();
  Future<void> cacheUnreadCount(int count);
  Future<int> getCachedUnreadCount();
  Future<void> markNotificationAsReadLocally(String notificationId);
  Future<void> markAllAsReadLocally();
  Future<void> deleteNotificationLocally(String notificationId);
  Future<void> clearCache();
  bool hasValidCache();
}

class NotificationLocalDataSourceImpl implements NotificationLocalDataSource {
  static const String _notificationsBox = 'notifications';
  static const String _unreadCountKey = 'unread_count';

  @override
  Future<void> cacheNotifications(List<NotificationModel> notifications) async {
    try {
      await HiveManager.saveEntities(
        _notificationsBox,
        notifications,
            (notification) => notification.toJson(),
      );
      
    } catch (e) {
      
      rethrow;
    }
  }

  @override
  Future<List<NotificationModel>> getCachedNotifications() async {
    try {
      final notifications = await HiveManager.getEntities(
        _notificationsBox,
            (json) => NotificationModel.fromJson(json),
      );
      
      return notifications;
    } catch (e) {
      
      return [];
    }
  }

  @override
  Future<void> cacheUnreadCount(int count) async {
    try {
      await HiveManager.saveSetting(_unreadCountKey, count);
      
    } catch (e) {
      
    }
  }

  @override
  Future<int> getCachedUnreadCount() async {
    try {
      final count = HiveManager.getSetting<int>(_unreadCountKey, defaultValue: 0);
      return count ?? 0;
    } catch (e) {
      
      return 0;
    }
  }

  @override
  Future<void> markNotificationAsReadLocally(String notificationId) async {
    try {
      final notifications = await getCachedNotifications();
      final index = notifications.indexWhere((n) => n.id == notificationId);

      if (index != -1) {
        // FIXED: copyWith now returns NotificationModel
        final updatedNotification = notifications[index].copyWith(isRead: true);
        notifications[index] = updatedNotification;
        await cacheNotifications(notifications);

        // Update unread count
        final unreadCount = notifications.where((n) => !n.isRead).length;
        await cacheUnreadCount(unreadCount);

        
      }
    } catch (e) {
      
    }
  }

  @override
  Future<void> markAllAsReadLocally() async {
    try {
      final notifications = await getCachedNotifications();
      // FIXED: Cast to NotificationModel after copyWith
      final updatedNotifications = notifications
          .map((n) => n.copyWith(isRead: true))
          .toList();

      await cacheNotifications(updatedNotifications);
      await cacheUnreadCount(0);

      
    } catch (e) {
      
    }
  }

  @override
  Future<void> deleteNotificationLocally(String notificationId) async {
    try {
      final notifications = await getCachedNotifications();
      final updatedNotifications = notifications
          .where((n) => n.id != notificationId)
          .toList();

      await cacheNotifications(updatedNotifications);

      // Update unread count
      final unreadCount = updatedNotifications.where((n) => !n.isRead).length;
      await cacheUnreadCount(unreadCount);

      
    } catch (e) {
      
    }
  }

  @override
  Future<void> clearCache() async {
    try {
      await HiveManager.clearBox(_notificationsBox);
      await HiveManager.saveSetting(_unreadCountKey, 0);
      
    } catch (e) {
      
    }
  }

  @override
  bool hasValidCache() {
    return HiveManager.hasData(_notificationsBox) &&
        HiveManager.isDataValid(_notificationsBox, maxAgeMinutes: 5);
  }
}