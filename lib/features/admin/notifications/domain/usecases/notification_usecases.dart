import '../entities/notification_entity.dart';
import '../repositories/notification_repository.dart';

class NotificationUseCases {
  final NotificationRepository repository;

  NotificationUseCases(this.repository);

  Future<NotificationListResponse> getNotifications() async {
    return await repository.getNotifications();
  }

  Future<bool> sendNotification({
    required String title,
    required String body,
    required String type,
    String referenceId = '',
    List<String>? userIds,
    bool sendToAll = false,
    Map<String, dynamic>? customData,
  }) async {
    return await repository.sendNotification(
      title: title,
      body: body,
      type: type,
      referenceId: referenceId,
      userIds: userIds,
      sendToAll: sendToAll,
      customData: customData,
    );
  }

  Future<int> markNotificationsAsRead(List<String> notificationIds) async {
    return await repository.markNotificationsAsRead(notificationIds);
  }

  Future<bool> deleteNotification(String notificationId) async {
    return await repository.deleteNotification(notificationId);
  }

  Future<bool> updateFcmToken(String token) async {
    return await repository.updateFcmToken(token);
  }

  Future<bool> removeFcmToken() async {
    return await repository.removeFcmToken();
  }

  Future<void> clearLocalCache() async {
    await repository.clearLocalCache();
  }
}