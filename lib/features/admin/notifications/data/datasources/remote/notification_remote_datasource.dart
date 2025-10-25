import 'package:dio/dio.dart';
import '../../../../../../core/constants/api_constants.dart';
import '../../../../../../core/error/exceptions.dart';
import '../../models/notification_model.dart';

abstract class NotificationRemoteDataSource {
  Future<NotificationListResponseModel> getNotifications();
  Future<bool> sendNotification({
    required String title,
    required String body,
    required String type,
    String referenceId,
    List<String>? userIds,
    bool sendToAll = false,
    Map<String, dynamic>? customData,
  });
  Future<int> markNotificationsAsRead(List<String> notificationIds);
  Future<bool> deleteNotification(String notificationId);

  // FCM Token Management
  Future<bool> updateFcmToken(String token);
  Future<bool> removeFcmToken();
}

class NotificationRemoteDataSourceImpl implements NotificationRemoteDataSource {
  final Dio dio;

  NotificationRemoteDataSourceImpl({required this.dio});

  @override
  Future<NotificationListResponseModel> getNotifications() async {
    try {
      

      final response = await dio.get(
        '${ApiConstants.baseUrl}${ApiConstants.notifications}',
      );

      if (response.statusCode == 200) {
        
        return NotificationListResponseModel.fromJson(response.data);
      } else {
        throw ServerException(message: 'Failed to fetch notifications');
      }
    } on DioException catch (e) {
      
      throw ServerException(
        message: e.response?.data['message'] ?? e.message ?? 'Failed to fetch notifications',
      );
    } catch (e) {
      
      throw ServerException(message: e.toString());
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
    try {
      
      
      
      
      
      

      final Map<String, dynamic> requestData = {
        'title': title,
        'body': body,
        'type': type,
        'reference_id': referenceId,
        'user_ids': userIds ?? [],
        'send_to_all': sendToAll,
      };

      // Add custom data if provided
      if (customData != null && customData.isNotEmpty) {
        requestData['data'] = customData;
      }

      final response = await dio.post(
        '${ApiConstants.baseUrl}${ApiConstants.notifications}/send',
        data: requestData,
      );

      if (response.statusCode == 200 || response.statusCode == 201) {
        
        
        return true;
      } else {
        throw ServerException(message: 'Failed to send notification');
      }
    } on DioException catch (e) {
      
      
      throw ServerException(
        message: e.response?.data['message'] ?? e.message ?? 'Failed to send notification',
      );
    } catch (e) {
      
      throw ServerException(message: e.toString());
    }
  }

  @override
  Future<int> markNotificationsAsRead(List<String> notificationIds) async {
    try {
      

      final response = await dio.post(
        '${ApiConstants.baseUrl}${ApiConstants.notifications}/mark-read',
        data: {
          'notification_ids': notificationIds,
        },
      );

      if (response.statusCode == 200) {
        
        final unreadCount = response.data['unread_count'] ?? 0;
        return unreadCount;
      } else {
        throw ServerException(message: 'Failed to mark notifications as read');
      }
    } on DioException catch (e) {
      
      throw ServerException(
        message: e.response?.data['message'] ?? e.message ?? 'Failed to mark notifications as read',
      );
    } catch (e) {
      
      throw ServerException(message: e.toString());
    }
  }

  @override
  Future<bool> deleteNotification(String notificationId) async {
    try {
      

      final response = await dio.delete(
        '${ApiConstants.baseUrl}${ApiConstants.notifications}/$notificationId',
      );

      if (response.statusCode == 200) {
        
        return true;
      } else {
        throw ServerException(message: 'Failed to delete notification');
      }
    } on DioException catch (e) {
      
      throw ServerException(
        message: e.response?.data['message'] ?? e.message ?? 'Failed to delete notification',
      );
    } catch (e) {
      
      throw ServerException(message: e.toString());
    }
  }

  @override
  Future<bool> updateFcmToken(String token) async {
    try {
      

      final response = await dio.post(
        '${ApiConstants.baseUrl}${ApiConstants.notifications}/fcm-token',
        data: {
          'fcm_token': token,
        },
      );

      if (response.statusCode == 200) {
        
        return true;
      } else {
        throw ServerException(message: 'Failed to update FCM token');
      }
    } on DioException catch (e) {
      
      throw ServerException(
        message: e.response?.data['message'] ?? e.message ?? 'Failed to update FCM token',
      );
    } catch (e) {
      
      throw ServerException(message: e.toString());
    }
  }

  @override
  Future<bool> removeFcmToken() async {
    try {
      

      final response = await dio.delete(
        '${ApiConstants.baseUrl}${ApiConstants.notifications}/fcm-token',
      );

      if (response.statusCode == 200) {
        
        return true;
      } else {
        throw ServerException(message: 'Failed to remove FCM token');
      }
    } on DioException catch (e) {
      
      throw ServerException(
        message: e.response?.data['message'] ?? e.message ?? 'Failed to remove FCM token',
      );
    } catch (e) {
      
      throw ServerException(message: e.toString());
    }
  }
}