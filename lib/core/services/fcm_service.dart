import 'dart:async';
import 'dart:io';
import 'package:dio/dio.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:rxdart/subjects.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../config/flavor_config.dart';
import '../constants/api_constants.dart';
import '../constants/app_constants.dart';

/// Handles background Firebase Cloud Messaging (FCM) notifications.
@pragma('vm:entry-point')
Future<void> firebaseMessagingBackgroundHandler(RemoteMessage message) async {
  await FCMService.instance.showLocalNotification(message);
}

/// Service for managing Firebase Cloud Messaging (FCM) notifications, including initialization,
/// token management, and local notifications.
class FCMService {
  /// Singleton instance of [FCMService].
  static final FCMService instance = FCMService._internal();

  factory FCMService() => instance;

  FCMService._internal();

  /// Firebase Messaging instance for handling push notifications.
  final FirebaseMessaging _messaging = FirebaseMessaging.instance;

  /// Local notifications plugin for displaying notifications.
  final FlutterLocalNotificationsPlugin _localNotifications =
      FlutterLocalNotificationsPlugin();

  /// Stream for handling notification click events.
  final BehaviorSubject<Map<String, dynamic>?> _notificationClickSubject =
      BehaviorSubject<Map<String, dynamic>?>();

  /// Public stream for notification click events.
  Stream<Map<String, dynamic>?> get notificationClickStream =>
      _notificationClickSubject.stream;

  /// Indicates whether the service has been initialized.
  bool _initialized = false;

  /// The current FCM token.
  String? _fcmToken;

  /// Getter for the current FCM token.
  String? get fcmToken => _fcmToken;

  /// Initializes the FCM service, including permissions, local notifications, and token handling.
  Future<void> initialize() async {
    if (_initialized) return;

    try {
      await _requestPermission();
      await _initializeLocalNotifications();
      await _getAndCacheToken();
      _setupTokenRefreshListener();
      FirebaseMessaging.onMessage.listen(_handleForegroundMessage);
      FirebaseMessaging.onMessageOpenedApp.listen(_handleNotificationClick);

      final initialMessage = await _messaging.getInitialMessage();
      if (initialMessage != null) {
        _handleNotificationClick(initialMessage);
      }

      _initialized = true;
    } catch (e) {
      rethrow;
    }
  }

  /// Retrieves and caches the FCM token.
  Future<String?> _getAndCacheToken() async {
    try {
      _fcmToken = await _messaging.getToken();
      if (_fcmToken != null && _fcmToken!.isNotEmpty) {
        final prefs = await SharedPreferences.getInstance();
        await prefs.setString('fcm_token', _fcmToken!);
        await _updateTokenOnBackend(_fcmToken!);
        return _fcmToken;
      }
      return null;
    } catch (e) {
      return null;
    }
  }

  /// Sets up a listener for FCM token refresh events and updates the backend.
  void _setupTokenRefreshListener() {
    _messaging.onTokenRefresh.listen((newToken) async {
      _fcmToken = newToken;
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString('fcm_token', newToken);
      await _updateTokenOnBackend(newToken);
    });
  }

  /// Updates the FCM token on the backend using the provided API endpoint.
  Future<void> _updateTokenOnBackend(String fcmToken) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final authToken = prefs.getString(AppConstants.prefsAuthTokenKey);
      if (authToken == null || authToken.isEmpty) return;

      final dio = Dio();
      final response = await dio.post(
        ApiConstants.fcmTokenUrl,
        data: {'fcm_token': fcmToken},
        options: Options(
          headers: {
            'Authorization': 'Bearer $authToken',
            'Content-Type': 'application/json',
          },
          validateStatus: (status) => status! < 500,
        ),
      );

      if (response.statusCode != 200 && response.statusCode != 201) {
        // Handle non-successful response silently
      }
    } catch (e) {
      // Handle error silently
    }
  }

  /// Requests notification permissions for the platform.
  Future<void> _requestPermission() async {
    try {
      final settings = await _messaging.requestPermission(
        alert: true,
        announcement: false,
        badge: true,
        carPlay: false,
        criticalAlert: false,
        provisional: false,
        sound: true,
      );

      if (Platform.isAndroid) {
        await _localNotifications
            .resolvePlatformSpecificImplementation<
              AndroidFlutterLocalNotificationsPlugin
            >()
            ?.requestNotificationsPermission();
      }
    } catch (e) {
      // Handle error silently
    }
  }

  /// Initializes local notifications for Android and iOS.
  Future<void> _initializeLocalNotifications() async {
    const androidSettings = AndroidInitializationSettings(
      '@drawable/ic_notification',
    );
    const iosSettings = DarwinInitializationSettings(
      requestAlertPermission: true,
      requestBadgePermission: true,
      requestSoundPermission: true,
      defaultPresentAlert: true,
      defaultPresentSound: true,
      defaultPresentBadge: true,
      defaultPresentBanner: true,
      defaultPresentList: true,
    );

    const initSettings = InitializationSettings(
      android: androidSettings,
      iOS: iosSettings,
    );

    await _localNotifications.initialize(
      initSettings,
      onDidReceiveNotificationResponse: _onSelectNotification,
    );

    if (Platform.isAndroid) {
      final channel = AndroidNotificationChannel(
        'quickcart_notifications',
        '${FlavorConfig.instance.name} Notifications',
        description: 'Notifications for orders, promotions, and updates',
        importance: Importance.high,
        enableVibration: true,
        playSound: true,
      );

      await _localNotifications
          .resolvePlatformSpecificImplementation<
            AndroidFlutterLocalNotificationsPlugin
          >()
          ?.createNotificationChannel(channel);
    }
  }

  /// Handles foreground FCM messages by displaying a local notification.
  void _handleForegroundMessage(RemoteMessage message) {
    showLocalNotification(message);
  }

  /// Displays a local notification for the given FCM message.
  Future<void> showLocalNotification(RemoteMessage message) async {
    final notification = message.notification;
    final data = message.data;

    if (notification == null) return;

    final androidDetails = AndroidNotificationDetails(
      'quickcart_notifications',
      '${FlavorConfig.instance.name} Notifications',
      channelDescription: 'Notifications for orders, promotions, and updates',
      importance: Importance.high,
      priority: Priority.high,
      showWhen: true,
      enableVibration: true,
      playSound: true,
    );

    const iosDetails = DarwinNotificationDetails(
      presentAlert: true,
      presentBadge: true,
      presentSound: true,
    );

    final details = NotificationDetails(
      android: androidDetails,
      iOS: iosDetails,
    );

    try {
      await _localNotifications.show(
        notification.hashCode,
        notification.title,
        notification.body,
        details,
        payload: data.isNotEmpty ? _encodePayload(data) : null,
      );
    } catch (e) {
      // Handle error silently
    }
  }

  /// Handles notification click events, adding data to the click stream.
  void _handleNotificationClick(RemoteMessage message) {
    _notificationClickSubject.add(message.data);
  }

  /// Handles local notification selection, decoding payload and adding to click stream.
  void _onSelectNotification(NotificationResponse response) {
    if (response.payload != null) {
      final data = _decodePayload(response.payload!);
      _notificationClickSubject.add(data);
    }
  }

  /// Encodes notification payload data into a string.
  static String _encodePayload(Map<String, dynamic> data) {
    return data.entries.map((e) => '${e.key}=${e.value}').join('&');
  }

  /// Decodes notification payload string into a map.
  static Map<String, dynamic> _decodePayload(String payload) {
    final map = <String, dynamic>{};
    for (final pair in payload.split('&')) {
      final parts = pair.split('=');
      if (parts.length == 2) {
        map[parts[0]] = parts[1];
      }
    }
    return map;
  }

  /// Retrieves the FCM token, checking cache first and fetching if necessary.
  Future<String?> getToken() async {
    if (_fcmToken != null && _fcmToken!.isNotEmpty) {
      return _fcmToken;
    }

    try {
      final prefs = await SharedPreferences.getInstance();
      final cachedToken = prefs.getString('fcm_token');
      if (cachedToken != null && cachedToken.isNotEmpty) {
        _fcmToken = cachedToken;
        return cachedToken;
      }
    } catch (e) {
      // Handle error silently
    }

    return await _getAndCacheToken();
  }

  /// Subscribes to a flavor-aware FCM topic.
  Future<void> subscribeToTopic(String topic) async {
    try {
      final flavorTopic = '${FlavorConfig.instance.flavor.name}_$topic';
      await _messaging.subscribeToTopic(flavorTopic);
    } catch (e) {
      // Handle error silently
    }
  }

  /// Unsubscribes from a flavor-aware FCM topic.
  Future<void> unsubscribeFromTopic(String topic) async {
    try {
      final flavorTopic = '${FlavorConfig.instance.flavor.name}_$topic';
      await _messaging.unsubscribeFromTopic(flavorTopic);
    } catch (e) {
      // Handle error silently
    }
  }

  /// Deletes the FCM token and removes it from cache.
  Future<void> deleteToken() async {
    try {
      await _messaging.deleteToken();
      _fcmToken = null;
      final prefs = await SharedPreferences.getInstance();
      await prefs.remove('fcm_token');
    } catch (e) {
      // Handle error silently
    }
  }

  /// Manually updates the FCM token on the backend.
  Future<bool> updateTokenOnBackendManually() async {
    if (_fcmToken == null || _fcmToken!.isEmpty) {
      return false;
    }

    try {
      await _updateTokenOnBackend(_fcmToken!);
      return true;
    } catch (e) {
      return false;
    }
  }

  /// Disposes of resources, closing the notification click stream.
  void dispose() {
    _notificationClickSubject.close();
  }
}
