import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import '../../features/customer/authentication/presentation/screens/login_screen.dart';
import '../../features/customer/authentication/presentation/screens/signup_screen.dart';
import '../../features/customer/categories/presentation/screens/categories_screen.dart';
import '../../features/customer/categories/presentation/screens/category_detail_screen.dart';
import '../../features/customer/checkout/presentation/screens/checkout_screen.dart';
import '../../features/customer/checkout/presentation/screens/order_success_screen.dart';
import '../../features/customer/main/presentation/bloc/customer_data_bloc.dart';
import '../../features/customer/main/presentation/bloc/customer_data_event.dart';
import '../../features/customer/main/presentation/bloc/customer_data_state.dart';
import '../../features/customer/main/presentation/screens/main_screen.dart';
import '../../features/customer/notification/presentation/screens/notification_screen.dart';
import '../../features/customer/onboarding/presentation/screens/onboarding_screen.dart';
import '../../features/customer/order/presentation/bloc/customer_order_bloc.dart';
import '../../features/customer/order/presentation/bloc/customer_order_event.dart';
import '../../features/customer/order/presentation/screens/order_detail_screen.dart';
import '../../features/customer/products/presentation/screens/product_detail_screen.dart';
import '../../features/customer/products/presentation/screens/products_list_screen.dart';
import '../../features/customer/profile/presentation/bloc/profile/profile_edit_bloc.dart';
import '../../features/customer/profile/presentation/bloc/transaction/customer_transaction_bloc.dart';
import '../../features/customer/profile/presentation/screens/app_info_screen.dart';
import '../../features/customer/profile/presentation/screens/edit_profile_screen.dart';
import '../../features/customer/profile/presentation/screens/my_orders_screen.dart';
import '../../features/customer/profile/presentation/screens/privacy_policy_screen.dart';
import '../../features/customer/profile/presentation/screens/profile_screen.dart';
import '../../features/customer/profile/presentation/screens/terms_conditions_screen.dart';
import '../../features/customer/profile/presentation/screens/transaction_history_screen.dart';
import '../../features/customer/search/presentation/screens/search_screen.dart';
import '../../features/customer/shorts/presentation/screens/downloads_screen.dart';
import '../../features/customer/splash/presentation/screens/splash_screen.dart';
import '../di/injection_container.dart' as di;
import '../utils/token_manager.dart';

/// Configures the routing for the customer section of the application using GoRouter.
class AppRouter {
  /// Root navigator key for the main navigation stack.
  static final _rootNavigatorKey = GlobalKey<NavigatorState>();

  /// Shell navigator key for nested navigation within the main screen.
  static final _shellNavigatorKey = GlobalKey<NavigatorState>();

  /// The GoRouter instance for handling customer routes with authentication checks.
  static final router = GoRouter(
    navigatorKey: _rootNavigatorKey,
    initialLocation: '/',
    debugLogDiagnostics: true,
    redirect: (context, state) async {
      try {
        if (state.matchedLocation == '/') {
          return null;
        }

        final firebaseUser = FirebaseAuth.instance.currentUser;
        final firebaseLoggedIn = firebaseUser != null;
        final token = await TokenManager.getBackendToken();
        final backendLoggedIn = token != null && token.isNotEmpty;
        final isLoggedIn = firebaseLoggedIn && backendLoggedIn;

        if (state.matchedLocation == '/onboarding') {
          return null;
        }

        if (state.matchedLocation == '/login' ||
            state.matchedLocation == '/signup') {
          if (isLoggedIn) {
            _preInitializeData();
            return '/main';
          }
          return null;
        }

        if (!isLoggedIn) {
          if (firebaseLoggedIn && !backendLoggedIn) {
            final newToken = await TokenManager.syncUserWithBackend();
            if (newToken != null) {
              return null;
            }
          }
          return '/login';
        }

        return null;
      } catch (e) {
        return '/login';
      }
    },
    routes: [
      /// Splash screen route.
      GoRoute(
        path: '/',
        builder: (context, state) => BlocProvider.value(
          value: di.sl<CustomerDataBloc>(),
          child: const SplashScreen(),
        ),
      ),

      /// Onboarding screen route.
      GoRoute(
        path: '/onboarding',
        builder: (context, state) => const OnboardingScreen(),
      ),

      /// Authentication routes.
      GoRoute(path: '/login', builder: (context, state) => const LoginScreen()),
      GoRoute(
        path: '/signup',
        builder: (context, state) => const SignupScreen(),
      ),

      /// Main app routes wrapped in a shell for consistent navigation.
      ShellRoute(
        navigatorKey: _shellNavigatorKey,
        builder: (context, state, child) {
          return BlocProvider.value(
            value: di.sl<CustomerDataBloc>(),
            child: child,
          );
        },
        routes: [
          /// Main screen with bottom navigation.
          GoRoute(
            path: '/main',
            builder: (context, state) => const MainScreen(),
          ),

          /// Categories routes.
          GoRoute(
            path: '/categories',
            builder: (context, state) => const CategoriesScreen(),
          ),
          GoRoute(
            path: '/category/:id',
            builder: (context, state) {
              final categoryId = state.pathParameters['id'] ?? '';
              final extra = state.extra as Map<String, dynamic>?;
              return CategoryDetailScreen(
                categoryId: categoryId,
                categoryName: extra?['categoryName'],
                category: extra?['category'],
              );
            },
          ),

          /// Products routes.
          GoRoute(
            path: '/products/:type',
            builder: (context, state) {
              final type = state.pathParameters['type'] ?? '';
              final extra = state.extra as Map<String, dynamic>?;
              return ProductsListScreen(type: type, title: extra?['title']);
            },
          ),
          GoRoute(
            path: '/product/:id',
            builder: (context, state) {
              final productId = state.pathParameters['id'] ?? '';
              final extra = state.extra as Map<String, dynamic>?;
              return ProductDetailScreen(
                productId: productId,
                product: extra?['product'],
              );
            },
          ),

          /// Search route.
          GoRoute(
            path: '/search',
            builder: (context, state) => const SearchScreen(),
          ),

          /// Profile routes.
          GoRoute(
            path: '/profile',
            builder: (context, state) => const ProfileScreen(),
          ),
          GoRoute(
            path: '/profile/edit',
            builder: (context, state) => BlocProvider(
              create: (context) => di.sl<ProfileEditBloc>(),
              child: const EditProfileScreen(),
            ),
          ),

          /// Downloads (shorts) route.
          GoRoute(
            path: '/profile/downloads',
            builder: (context, state) => const DownloadsScreen(),
          ),

          /// Transactions route.
          GoRoute(
            path: '/profile/transactions',
            builder: (context, state) => BlocProvider(
              create: (context) => di.sl<CustomerTransactionBloc>(),
              child: const TransactionHistoryScreen(),
            ),
          ),

          /// Terms, privacy, and app info routes.
          GoRoute(
            path: '/profile/terms',
            builder: (context, state) => const TermsConditionsScreen(),
          ),
          GoRoute(
            path: '/profile/privacy',
            builder: (context, state) => const PrivacyPolicyScreen(),
          ),
          GoRoute(
            path: '/profile/app-info',
            builder: (context, state) => const AppInfoScreen(),
          ),

          /// Notifications route.
          GoRoute(
            path: '/profile/notifications',
            builder: (context, state) => const NotificationsScreen(),
          ),

          /// Orders routes.
          GoRoute(
            path: '/profile/orders',
            name: 'my-orders',
            builder: (context, state) {
              return BlocProvider(
                create: (context) =>
                    di.sl<CustomerOrderBloc>()
                      ..add(const LoadUserOrdersEvent()),
                child: const MyOrdersScreen(),
              );
            },
          ),
          GoRoute(
            path: '/profile/orders/:orderId',
            name: 'order-detail',
            builder: (context, state) {
              final orderId = state.pathParameters['orderId'] ?? '';
              return BlocProvider(
                create: (context) =>
                    di.sl<CustomerOrderBloc>()
                      ..add(LoadOrderDetailEvent(orderId)),
                child: OrderDetailScreen(orderId: orderId),
              );
            },
          ),

          /// Checkout and order success routes.
          GoRoute(
            path: '/checkout',
            name: 'checkout',
            pageBuilder: (context, state) => CustomTransitionPage(
              key: state.pageKey,
              child: const CheckoutScreen(),
              transitionsBuilder:
                  (context, animation, secondaryAnimation, child) {
                    return FadeTransition(opacity: animation, child: child);
                  },
            ),
          ),
          GoRoute(
            path: '/order-success/:orderId',
            name: 'order-success',
            pageBuilder: (context, state) {
              final orderId = state.pathParameters['orderId'] ?? '';
              return CustomTransitionPage(
                key: state.pageKey,
                child: OrderSuccessScreen(orderId: orderId),
                transitionsBuilder:
                    (context, animation, secondaryAnimation, child) {
                      return FadeTransition(opacity: animation, child: child);
                    },
              );
            },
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
              onPressed: () => context.go('/main'),
              child: const Text('Go Home'),
            ),
          ],
        ),
      ),
    ),
  );

  /// Initializes customer data if not already loaded.
  static void _preInitializeData() {
    try {
      final customerDataBloc = di.sl<CustomerDataBloc>();
      if (customerDataBloc.state.status == CustomerDataStatus.initial) {
        customerDataBloc.add(const InitializeCustomerDataEvent());
      }
    } catch (e) {
      // Handle error silently
    }
  }
}
