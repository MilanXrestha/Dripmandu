import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../../features/admin/banners/presentation/screens/banner_add_edit_screen.dart';
import '../../features/admin/banners/presentation/screens/banner_list_screen.dart';
import '../../features/admin/dashboard/presentation/screens/dashboard_screen.dart';
import '../../features/admin/authentication/presentation/screens/login_screen.dart';
import '../../features/admin/main/presentation/screens/admin_main_screen.dart';
import '../../features/admin/notifications/presentation/screens/notification_list_screen.dart';
import '../../features/admin/notifications/presentation/screens/send_notification_screen.dart';
import '../../features/admin/orders/presentation/screens/order_detail_screen.dart';
import '../../features/admin/orders/presentation/screens/order_list_screen.dart';
import '../../features/admin/reports/presentation/screens/reports_screen.dart';
import '../../features/admin/reviews/presentation/screens/review_detail_screen.dart';
import '../../features/admin/reviews/presentation/screens/review_list_screen.dart';
import '../../features/admin/contents/presentation/screens/content_editor_screen.dart';
import '../../features/admin/settings/presentation/screens/settings_screen.dart';
import '../../features/admin/shorts/presentation/screens/shorts_add_edit_screen.dart';
import '../../features/admin/shorts/presentation/screens/shorts_list_screen.dart';
import '../../features/admin/authentication/presentation/screens/splash_screen.dart';
import '../../features/admin/categories/presentation/screens/category_list_screen.dart';
import '../../features/admin/categories/presentation/screens/category_add_edit_screen.dart';
import '../../features/admin/products/presentation/screens/product_list_screen.dart';
import '../../features/admin/products/presentation/screens/product_add_edit_screen.dart';
import '../../features/admin/transactions/presentation/screens/transaction_detail_screen.dart';
import '../../features/admin/transactions/presentation/screens/transaction_list_screen.dart';
import '../../features/admin/users/presentation/screens/profile_settings_screen.dart';
import '../../features/admin/users/presentation/screens/user_detail_screen.dart';
import '../../features/admin/users/presentation/screens/user_list_screen.dart';
import '../../features/admin/users/presentation/bloc/user_bloc.dart';
import '../di/injection_container.dart' as di;
import '../constants/app_constants.dart';

/// Configures the routing for the admin section of the application using GoRouter.
class AdminRouter {
  /// Root navigator key for the main navigation stack.
  static final _rootNavigatorKey = GlobalKey<NavigatorState>();

  /// Shell navigator key for nested navigation within the admin main screen.
  static final _shellNavigatorKey = GlobalKey<NavigatorState>();

  /// The GoRouter instance for handling admin routes with authentication checks.
  static final router = GoRouter(
    navigatorKey: _rootNavigatorKey,
    initialLocation: '/admin/splash',
    debugLogDiagnostics: true,
    redirect: (context, state) async {
      try {
        final prefs = await SharedPreferences.getInstance();
        final token = prefs.getString(AppConstants.prefsAuthTokenKey);
        final isAdmin = prefs.getBool(AppConstants.prefsIsAdminKey) ?? false;
        final isAdminLoggedIn =
            prefs.getBool(AppConstants.prefsAdminLoggedInKey) ?? false;
        final isLoggedIn =
            token != null && token.isNotEmpty && isAdmin && isAdminLoggedIn;

        if (state.matchedLocation == '/admin/splash') {
          return null;
        }

        if (state.matchedLocation == '/admin/login') {
          return isLoggedIn ? '/admin/dashboard' : null;
        }

        return isLoggedIn ? null : '/admin/login';
      } catch (e) {
        return '/admin/login';
      }
    },
    routes: [
      /// Standalone route for the splash screen.
      GoRoute(
        path: '/admin/splash',
        pageBuilder: (context, state) =>
            const NoTransitionPage(child: SplashScreen()),
      ),

      /// Standalone route for the login screen.
      GoRoute(
        path: '/admin/login',
        pageBuilder: (context, state) =>
            const NoTransitionPage(child: LoginScreen()),
      ),

      /// Shell route for admin main layout, wrapping all nested admin routes.
      ShellRoute(
        navigatorKey: _shellNavigatorKey,
        builder: (context, state, child) {
          return AdminMainScreen(currentPath: state.uri.path, child: child);
        },
        routes: [
          /// Redirects root admin path to dashboard.
          GoRoute(path: '/admin', redirect: (_, __) => '/admin/dashboard'),

          /// Dashboard route.
          GoRoute(
            path: '/admin/dashboard',
            pageBuilder: (context, state) =>
                const NoTransitionPage(child: DashboardScreen()),
          ),

          /// Profile settings route with UserBloc provider.
          GoRoute(
            path: '/admin/profile',
            pageBuilder: (context, state) => NoTransitionPage(
              child: BlocProvider<UserBloc>(
                create: (context) => di.sl<UserBloc>(),
                child: const ProfileSettingsScreen(),
              ),
            ),
          ),

          /// Categories routes for listing, adding, and editing.
          GoRoute(
            path: '/admin/categories',
            pageBuilder: (context, state) =>
                const NoTransitionPage(child: CategoryListScreen()),
            routes: [
              GoRoute(
                path: 'add',
                pageBuilder: (context, state) =>
                    const NoTransitionPage(child: CategoryAddEditScreen()),
              ),
              GoRoute(
                path: 'edit/:id',
                pageBuilder: (context, state) {
                  final id = state.pathParameters['id'] ?? '';
                  return NoTransitionPage(child: CategoryAddEditScreen(id: id));
                },
              ),
            ],
          ),

          /// Products routes for listing, adding, and editing
          GoRoute(
            path: '/admin/products',
            pageBuilder: (context, state) {
              // Extract filter query parameter
              final filter = state.uri.queryParameters['filter'];
              return NoTransitionPage(
                child: ProductListScreen(filter: filter),
              );
            },
            routes: [
              GoRoute(
                path: 'add',
                pageBuilder: (context, state) =>
                const NoTransitionPage(child: ProductAddEditScreen()),
              ),
              GoRoute(
                path: 'edit/:id',
                pageBuilder: (context, state) {
                  final id = state.pathParameters['id'] ?? '';
                  return NoTransitionPage(child: ProductAddEditScreen(id: id));
                },
              ),
            ],
          ),

          /// Banners routes for listing, adding, and editing.
          GoRoute(
            path: '/admin/banners',
            pageBuilder: (context, state) =>
                const NoTransitionPage(child: BannerListScreen()),
            routes: [
              GoRoute(
                path: 'add',
                pageBuilder: (context, state) =>
                    const NoTransitionPage(child: BannerAddEditScreen()),
              ),
              GoRoute(
                path: 'edit/:id',
                pageBuilder: (context, state) {
                  final id = state.pathParameters['id'] ?? '';
                  return NoTransitionPage(child: BannerAddEditScreen(id: id));
                },
              ),
            ],
          ),

          /// Shorts routes for listing, adding, and editing.
          GoRoute(
            path: '/admin/shorts',
            pageBuilder: (context, state) =>
                const NoTransitionPage(child: ShortListScreen()),
            routes: [
              GoRoute(
                path: 'add',
                pageBuilder: (context, state) =>
                    const NoTransitionPage(child: ShortAddEditScreen()),
              ),
              GoRoute(
                path: 'edit/:id',
                pageBuilder: (context, state) {
                  final id = state.pathParameters['id'] ?? '';
                  return NoTransitionPage(child: ShortAddEditScreen(id: id));
                },
              ),
            ],
          ),

          /// Orders routes for listing and viewing details.
          GoRoute(
            path: '/admin/orders',
            pageBuilder: (context, state) {
              final status = state.uri.queryParameters['status'];
              return NoTransitionPage(
                child: OrderListScreen(status: status),
              );
            },
            routes: [
              GoRoute(
                path: ':id',
                pageBuilder: (context, state) {
                  final id = state.pathParameters['id'] ?? '';
                  return NoTransitionPage(child: OrderDetailScreen(id: id));
                },
              ),
            ],
          ),
          /// Users routes for listing and viewing details.
          GoRoute(
            path: '/admin/users',
            pageBuilder: (context, state) =>
                const NoTransitionPage(child: UserListScreen()),
            routes: [
              GoRoute(
                path: ':id',
                pageBuilder: (context, state) {
                  final id = state.pathParameters['id'] ?? '';
                  return NoTransitionPage(child: UserDetailScreen(id: id));
                },
              ),
            ],
          ),

          /// Reviews routes for listing and viewing details.
          GoRoute(
            path: '/admin/reviews',
            pageBuilder: (context, state) =>
                const NoTransitionPage(child: ReviewListScreen()),
            routes: [
              GoRoute(
                path: ':id',
                pageBuilder: (context, state) {
                  final id = state.pathParameters['id'] ?? '';
                  return NoTransitionPage(child: ReviewDetailScreen(id: id));
                },
              ),
            ],
          ),

          /// Transactions routes for listing and viewing details.
          GoRoute(
            path: '/admin/transactions',
            pageBuilder: (context, state) =>
                const NoTransitionPage(child: TransactionListScreen()),
            routes: [
              GoRoute(
                path: ':id',
                pageBuilder: (context, state) {
                  final id = state.pathParameters['id'] ?? '';
                  return NoTransitionPage(
                    child: TransactionDetailScreen(id: id),
                  );
                },
              ),
            ],
          ),

          /// Reports route.
          GoRoute(
            path: '/admin/reports',
            pageBuilder: (context, state) =>
                const NoTransitionPage(child: ReportsScreen()),
          ),

          /// Notifications routes for listing and sending.
          GoRoute(
            path: '/admin/notifications',
            pageBuilder: (context, state) =>
                const NoTransitionPage(child: NotificationListScreen()),
            routes: [
              GoRoute(
                path: 'send',
                pageBuilder: (context, state) =>
                    const NoTransitionPage(child: SendNotificationScreen()),
              ),
            ],
          ),

          /// Settings routes for general settings and content editing.
          GoRoute(
            path: '/admin/settings',
            pageBuilder: (context, state) =>
                const NoTransitionPage(child: SettingsScreen()),
            routes: [
              GoRoute(
                path: 'privacy-policy',
                pageBuilder: (context, state) => const NoTransitionPage(
                  child: ContentEditorScreen(contentType: 'privacy-policy'),
                ),
              ),
              GoRoute(
                path: 'terms-conditions',
                pageBuilder: (context, state) => const NoTransitionPage(
                  child: ContentEditorScreen(contentType: 'terms_conditions'),
                ),
              ),
            ],
          ),
        ],
      ),
    ],
    errorBuilder: (context, state) => Scaffold(
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(Icons.error_outline, size: 64, color: Colors.red),
            const SizedBox(height: 16),
            Text(
              'Page Not Found',
              style: Theme.of(context).textTheme.headlineSmall,
            ),
            const SizedBox(height: 8),
            Text('Could not find route: ${state.uri.path}'),
            const SizedBox(height: 16),
            ElevatedButton(
              onPressed: () => context.go('/admin/dashboard'),
              child: const Text('Go Home'),
            ),
          ],
        ),
      ),
    ),
  );
}
