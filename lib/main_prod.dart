import 'package:flutter/material.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter_video_caching/flutter_video_caching.dart';
import 'package:window_size/window_size.dart';
import 'package:media_kit/media_kit.dart';

import 'app/admin_app.dart';
import 'app/customer_app.dart';
import 'core/config/flavor_config.dart';
import 'core/di/injection_container.dart' as di;
import 'core/services/fcm_service.dart';
import 'core/storage/local/hive_manager.dart';
import 'core/utils/platform_utils.dart';
import 'core/utils/token_manager.dart';
import 'features/customer/main/presentation/bloc/customer_data_bloc.dart';
import 'features/customer/main/presentation/bloc/customer_data_event.dart';
import 'features/customer/shorts/data/services/download_worker.dart';
import 'features/customer/shorts/data/services/permission_service.dart'; // ADD THIS
import 'firebase_options.dart';

@pragma('vm:entry-point')
Future<void> _firebaseMessagingBackgroundHandler(RemoteMessage message) async {
  await Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform);
  await firebaseMessagingBackgroundHandler(message);
}

Future<void> _ensureBackendUserIdSynced() async {
  try {
    final firebaseUser = FirebaseAuth.instance.currentUser;
    if (firebaseUser == null) return;

    final backendUserId = await TokenManager.getBackendUserId();
    if (backendUserId != null && backendUserId.isNotEmpty) {
      return;
    }

    await TokenManager.syncUserWithBackend(forceRefresh: true);
  } catch (e) {
    // Silent fail
  }
}

Future<void> _configureDesktopWindow() async {
  setWindowTitle('Dripmandu - Admin Dashboard');
  final screen = await getCurrentScreen();
  if (screen != null) {
    setWindowFrame(screen.frame);
  }
}

Future<void> _requestInitialPermissions() async {
  try {
    // Request storage permission for downloads
    await PermissionService.requestStoragePermission();
  } catch (e) {}
}

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  MediaKit.ensureInitialized();

  FlavorConfig.initialize(
    flavor: Flavor.prod,
    name: 'Dripmandu',
    apiBaseUrl: 'https://quickcart-api.vercel.app',
    enableLogging: false,
    enableAnalytics: true,
  );

  await Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform);
  FirebaseMessaging.onBackgroundMessage(_firebaseMessagingBackgroundHandler);
  await HiveManager.init();
  await di.init();

  if (!isDesktop()) {
    // Initialize Video Caching Proxy
    try {
      await VideoProxy.init(
        maxMemoryCacheSize: 50,
        maxStorageCacheSize: 512,
        segmentSize: 2,
        maxConcurrentDownloads: 4,
        logPrint: false,
      );
    } catch (e) {}

    try {
      await FCMService.instance.initialize();
    } catch (e) {}

    try {
      await DownloadWorkerManager.initialize();
      await DownloadWorkerManager.registerPeriodicSync();
    } catch (e) {}

    // Request permissions early
    await _requestInitialPermissions();

    await _ensureBackendUserIdSynced();
    di.sl<CustomerDataBloc>().add(const InitializeCustomerDataEvent());
  }

  if (isDesktop()) {
    await _configureDesktopWindow();
    runApp(const AdminApp());
  } else {
    runApp(const CustomerApp());
  }
}
