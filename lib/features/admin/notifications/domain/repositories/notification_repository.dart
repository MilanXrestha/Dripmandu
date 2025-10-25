import '../entities/notification_entity.dart';

abstract class NotificationRepository {
  Future<NotificationListResponse> getNotifications();

  Future<bool> sendNotification({
    required String title,
    required String body,
    required String type,
    String referenceId,
    List<String>? userIds,
    bool sendToAll,
    Map<String, dynamic>? customData,
  });

  Future<int> markNotificationsAsRead(List<String> notificationIds);

  Future<bool> deleteNotification(String notificationId);

  // FCM Token Management
  Future<bool> updateFcmToken(String token);
  Future<bool> removeFcmToken();

  // Cache Management
  Future<void> clearLocalCache();
}