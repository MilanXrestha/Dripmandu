import '../config/flavor_config.dart';

/// Provides constant API endpoint paths and helper methods to construct full URLs
/// based on the current flavor configuration.
class ApiConstants {
  /// Retrieves the base URL from the current flavor configuration.
  static String get baseUrl => FlavorConfig.instance.apiBaseUrl;

  /// Constructs a full API URL by combining the base URL with the provided endpoint.
  static String getUrl(String endpoint) {
    return FlavorConfig.instance.getApiUrl(endpoint);
  }

  /// Authentication-related endpoints.
  static const String login = '/api/users/login';
  static const String register = '/api/users/register';
  static const String refreshToken = '/api/users/refresh-token';
  static const String updateProfile = '/api/users/profile';

  /// Dashboard-related endpoints.
  static const String dashboardStats = '/api/orders/statistics';

  /// Category-related endpoints.
  static const String categories = '/api/categories';

  /// Product-related endpoints.
  static const String products = '/api/products';

  /// Banner-related endpoints.
  static const String banners = '/api/banners';

  /// Order-related endpoints.
  static const String orders = '/api/orders';

  /// User-related endpoints.
  static const String users = '/api/users';

  /// Shorts-related endpoints.
  static const String shorts = '/api/shorts';

  /// Review-related endpoints.
  static const String reviews = '/api/reviews';

  /// Notification-related endpoints.
  static const String notifications = '/api/notifications';
  static const String fcmToken = '/api/notifications/fcm-token';
  static const String markNotificationRead = '/api/notifications/read';

  /// Report-related endpoints.
  static const String reports = '/api/admin/reports';

  /// Transaction-related endpoints.
  static const String transactions = '/api/transactions';

  /// Cart-related endpoints.
  static const String cart = '/api/cart';

  /// Wishlist-related endpoints.
  static const String wishlist = '/api/wishlist';

  /// Content-related endpoints.
  static const String content = '/api/content';

  /// Helper methods to retrieve full URLs for specific endpoints.
  static String get loginUrl => getUrl(login);
  static String get registerUrl => getUrl(register);
  static String get fcmTokenUrl => getUrl(fcmToken);
  static String get notificationsUrl => getUrl(notifications);
  static String get dashboardStatsUrl => getUrl(dashboardStats);
  static String get categoriesUrl => getUrl(categories);
  static String get productsUrl => getUrl(products);
  static String get bannersUrl => getUrl(banners);
  static String get ordersUrl => getUrl(orders);
  static String get usersUrl => getUrl(users);
  static String get shortsUrl => getUrl(shorts);
  static String get reviewsUrl => getUrl(reviews);
  static String get reportsUrl => getUrl(reports);
  static String get transactionsUrl => getUrl(transactions);
  static String get cartUrl => getUrl(cart);
  static String get wishlistUrl => getUrl(wishlist);
  static String get contentUrl => getUrl(content);
}