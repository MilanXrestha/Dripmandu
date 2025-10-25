import 'package:flutter/material.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:window_size/window_size.dart';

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
import 'firebase_options_dev.dart';

/// Handles Firebase Cloud Messaging when app is in background or terminated.
///
/// This handler is invoked by the FCM plugin and must be a top-level function.
@pragma('vm:entry-point')
Future<void> _firebaseMessagingBackgroundHandler(RemoteMessage message) async {
  // Initialize Firebase before processing message
  await Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform);
  await firebaseMessagingBackgroundHandler(message);
}

/// Ensures backend user ID is synchronized with Firebase authentication.
///
/// Checks if user is authenticated and syncs their backend ID if missing.
Future<void> _ensureBackendUserIdSynced() async {
  try {
    final firebaseUser = FirebaseAuth.instance.currentUser;

    // Skip if no user is logged in
    if (firebaseUser == null) return;

    // Check if backend user ID already exists
    final backendUserId = await TokenManager.getBackendUserId();
    if (backendUserId != null && backendUserId.isNotEmpty) {
      return;
    }

    // Sync user with backend and retrieve ID
    await TokenManager.syncUserWithBackend(forceRefresh: true);
    final newBackendUserId = await TokenManager.getBackendUserId();
  } catch (e) {
    // Silent fail - non-critical operation
  }
}

/// Configures desktop window size and title.
///
/// Sets window frame to current screen size and updates title.
Future<void> _configureDesktopWindow() async {
  setWindowTitle('Dripmandu DEV - Admin Dashboard');

  final screen = await getCurrentScreen();
  if (screen != null) {
    setWindowFrame(screen.frame);
  }
}

/// Development environment entry point.
///
/// Initializes the app with development configuration, sets up all required
/// services, and launches Admin app for desktop or Customer app for mobile.
Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // Initialize flavor configuration for development environment
  FlavorConfig.initialize(
    flavor: Flavor.dev,
    name: 'Dripmandu DEV',
    apiBaseUrl: 'https://quickcart-api-dev.vercel.app',
    enableLogging: true,
    // Enabled for debugging
    enableAnalytics: false, // Disabled to avoid polluting analytics data
  );

  // Initialize Firebase with development configuration
  await Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform);

  // Register background message handler for FCM
  FirebaseMessaging.onBackgroundMessage(_firebaseMessagingBackgroundHandler);

  // Initialize Hive local database
  await HiveManager.init();

  // Initialize all dependency injection bindings
  await di.init();

  // Mobile-specific initialization
  if (!isDesktop()) {
    // Initialize Firebase Cloud Messaging service
    try {
      await FCMService.instance.initialize();
    } catch (e) {
      // Continue execution - FCM is not critical for app functionality
    }

    // Initialize background download worker
    try {
      await DownloadWorkerManager.initialize();
      await DownloadWorkerManager.registerPeriodicSync();
    } catch (e) {
      // Continue execution - download worker is optional
    }

    // Sync backend user ID for authenticated users
    await _ensureBackendUserIdSynced();

    // Load initial customer data into bloc
    di.sl<CustomerDataBloc>().add(const InitializeCustomerDataEvent());
  }

  // Launch appropriate app based on platform
  if (isDesktop()) {
    await _configureDesktopWindow();
    runApp(const AdminApp());
  } else {
    runApp(const CustomerApp());
  }
}
