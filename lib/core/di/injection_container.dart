import 'dart:math';
import 'package:flutter/material.dart';
import 'package:dio/dio.dart';
import 'package:firebase_auth/firebase_auth.dart' as firebase_auth;
import 'package:flutter_facebook_auth/flutter_facebook_auth.dart';
import 'package:get_it/get_it.dart';
import 'package:google_sign_in/google_sign_in.dart';
import 'package:hive/hive.dart';
import 'package:http/http.dart' as http;
import 'package:internet_connection_checker/internet_connection_checker.dart';
import 'package:path_provider/path_provider.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:cloudinary_public/cloudinary_public.dart';
import '../../features/customer/checkout/domain/usecases/address_usecases.dart';
import '../constants/app_constants.dart';
import '../localization/cubit/localization_cubit.dart';
import '../network/network_info.dart';
import '../network/proto_api_client.dart';
import '../network/proto_interceptor.dart';
import '../services/esewa_payment_service.dart';
import '../services/fcm_service.dart';
import '../services/location_service.dart';
import '../services/geocoding_service.dart';
import '../theme/cubit/theme_cubit.dart';
import '../utils/platform_utils.dart';
import '../../features/admin/authentication/data/datasources/local/auth_local_datasource.dart';
import '../../features/admin/authentication/data/datasources/remote/auth_remote_datasource.dart'
    as admin_auth_remote;
import '../../features/admin/authentication/data/repositories/auth_repository_impl.dart'
    as admin_auth_repo;
import '../../features/admin/authentication/domain/repositories/auth_repository.dart'
    as admin_auth;
import '../../features/admin/authentication/domain/usecases/auth_usecases.dart';
import '../../features/admin/authentication/presentation/bloc/auth_bloc.dart'
    as admin_auth_bloc;
import '../../features/admin/dashboard/data/datasources/local/dashboard_local_datasource.dart';
import '../../features/admin/dashboard/data/datasources/remote/dashboard_remote_datasource.dart';
import '../../features/admin/dashboard/data/repositories/dashboard_repository_impl.dart';
import '../../features/admin/dashboard/domain/repositories/dashboard_repository.dart';
import '../../features/admin/dashboard/domain/usecases/dashboard_usecases.dart';
import '../../features/admin/dashboard/presentation/bloc/dashboard_bloc.dart';
import '../../features/admin/banners/data/datasources/local/banner_local_datasource.dart';
import '../../features/admin/banners/data/datasources/remote/banner_remote_datasource.dart';
import '../../features/admin/banners/data/repositories/banner_repository_impl.dart';
import '../../features/admin/banners/domain/repositories/banner_repository.dart';
import '../../features/admin/banners/domain/usecases/banner_usecases.dart';
import '../../features/admin/banners/presentation/bloc/banner_bloc.dart';
import '../../features/admin/cart/data/datasources/local/cart_local_datasource.dart';
import '../../features/admin/cart/data/datasources/remote/cart_remote_datasource.dart';
import '../../features/admin/cart/data/repositories/cart_repository_impl.dart';
import '../../features/admin/cart/domain/repositories/cart_repository.dart';
import '../../features/admin/cart/domain/usecases/cart_usecases.dart';
import '../../features/admin/categories/data/datasources/local/category_local_datasource.dart';
import '../../features/admin/categories/data/datasources/remote/category_remote_datasource.dart';
import '../../features/admin/categories/data/repositories/category_repository_impl.dart';
import '../../features/admin/categories/domain/repositories/category_repository.dart';
import '../../features/admin/categories/domain/usecases/category_usecases.dart';
import '../../features/admin/categories/presentation/bloc/category_bloc.dart';
import '../../features/admin/contents/data/datasources/local/content_local_datasource.dart';
import '../../features/admin/contents/data/datasources/remote/content_remote_datasource.dart';
import '../../features/admin/contents/data/repositories/content_repository_impl.dart';
import '../../features/admin/contents/domain/repositories/content_repository.dart';
import '../../features/admin/contents/domain/usecases/content_usecases.dart';
import '../../features/admin/contents/presentation/bloc/content_bloc.dart';
import '../../features/admin/notifications/data/datasources/local/notification_local_datasource.dart';
import '../../features/admin/notifications/data/datasources/remote/notification_remote_datasource.dart';
import '../../features/admin/notifications/data/repositories/notification_repository_impl.dart';
import '../../features/admin/notifications/domain/repositories/notification_repository.dart';
import '../../features/admin/notifications/domain/usecases/notification_usecases.dart';
import '../../features/admin/notifications/presentation/bloc/notification_bloc.dart';
import '../../features/admin/orders/data/datasources/local/order_local_datasource.dart';
import '../../features/admin/orders/data/datasources/remote/order_remote_datasource.dart';
import '../../features/admin/orders/data/repositories/order_repository_impl.dart';
import '../../features/admin/orders/domain/repositories/order_repository.dart';
import '../../features/admin/orders/domain/usecases/order_usecases.dart';
import '../../features/admin/orders/presentation/bloc/order_bloc.dart';
import '../../features/admin/products/data/datasources/local/product_local_datasource.dart';
import '../../features/admin/products/data/datasources/remote/product_remote_datasource.dart';
import '../../features/admin/products/data/repositories/product_repository_impl.dart';
import '../../features/admin/products/domain/repositories/product_repository.dart';
import '../../features/admin/products/domain/usecases/product_usecases.dart';
import '../../features/admin/products/presentation/bloc/product_bloc.dart';
import '../../features/admin/reports/data/datasources/local/report_local_datasource.dart';
import '../../features/admin/reports/data/datasources/remote/report_remote_datasource.dart';
import '../../features/admin/reports/data/repositories/report_repository_impl.dart';
import '../../features/admin/reports/domain/repositories/report_repository.dart';
import '../../features/admin/reports/domain/usecases/report_usecases.dart';
import '../../features/admin/reports/presentation/bloc/report_bloc.dart';
import '../../features/admin/reviews/data/datasources/local/review_local_datasource.dart';
import '../../features/admin/reviews/data/datasources/remote/review_remote_datasource.dart';
import '../../features/admin/reviews/data/repositories/review_repository_impl.dart';
import '../../features/admin/reviews/domain/repositories/review_repository.dart';
import '../../features/admin/reviews/domain/usecases/review_usecases.dart';
import '../../features/admin/reviews/presentation/bloc/review_bloc.dart';
import '../../features/admin/settings/data/datasources/local/settings_local_datasource.dart';
import '../../features/admin/settings/data/repositories/settings_repository_impl.dart';
import '../../features/admin/settings/domain/repositories/settings_repository.dart';
import '../../features/admin/settings/domain/usecases/settings_usecases.dart';
import '../../features/admin/settings/presentation/bloc/settings_bloc.dart';
import '../../features/admin/shorts/data/datasources/local/short_local_datasource.dart';
import '../../features/admin/shorts/data/datasources/remote/shorts_remote_datasource.dart';
import '../../features/admin/shorts/data/repositories/shorts_repository_impl.dart';
import '../../features/admin/shorts/domain/repositories/shorts_repository.dart';
import '../../features/admin/shorts/domain/usecases/shorts_usecases.dart';
import '../../features/admin/shorts/presentation/bloc/shorts_bloc.dart';
import '../../features/admin/shorts/presentation/cubit/video_player_cubit.dart';
import '../../features/admin/shorts/presentation/cubit/video_upload_cubit.dart';
import '../../features/admin/transactions/data/datasources/local/transaction_local_datasource.dart';
import '../../features/admin/transactions/data/datasources/remote/transaction_remote_datasource.dart';
import '../../features/admin/transactions/data/repositories/transaction_repository_impl.dart';
import '../../features/admin/transactions/domain/repositories/transaction_repository.dart';
import '../../features/admin/transactions/domain/usecases/transaction_usecases.dart';
import '../../features/admin/transactions/presentation/bloc/transaction_bloc.dart';
import '../../features/admin/users/data/datasources/local/user_local_datasource.dart';
import '../../features/admin/users/data/datasources/remote/user_remote_datasource.dart';
import '../../features/admin/users/data/repositories/user_repository_impl.dart';
import '../../features/admin/users/domain/repositories/user_repository.dart'
    as admin_user_repo;
import '../../features/admin/users/domain/usecases/user_usecases.dart';
import '../../features/admin/users/presentation/bloc/user_bloc.dart';
import '../../features/admin/wishlist/data/datasources/local/wishlist_local_datasource.dart';
import '../../features/admin/wishlist/data/datasources/remote/wishlist_remote_datasource.dart';
import '../../features/admin/wishlist/data/repositories/wishlist_repository_impl.dart';
import '../../features/admin/wishlist/domain/repositories/wishlist_repository.dart';
import '../../features/admin/wishlist/domain/usecases/wishlist_usecases.dart';
import '../../features/admin/main/presentation/bloc/admin_data_bloc.dart';
import '../../features/admin/shared/presentation/cubit/image_upload_cubit.dart';
import '../../features/customer/authentication/data/datasources/local/auth_local_datasource.dart'
    as customer_auth_local;
import '../../features/customer/authentication/data/datasources/remote/auth_remote_datasource.dart';
import '../../features/customer/authentication/data/datasources/remote/auth_remote_datasource_impl.dart';
import '../../features/customer/authentication/data/repositories/auth_repository_impl.dart';
import '../../features/customer/authentication/domain/repositories/auth_repository.dart';
import '../../features/customer/authentication/domain/usecases/get_auth_state.dart';
import '../../features/customer/authentication/domain/usecases/reset_password.dart';
import '../../features/customer/authentication/domain/usecases/sign_in_with_email_password.dart';
import '../../features/customer/authentication/domain/usecases/sign_in_with_facebook.dart';
import '../../features/customer/authentication/domain/usecases/sign_in_with_google.dart';
import '../../features/customer/authentication/domain/usecases/sign_out.dart';
import '../../features/customer/authentication/domain/usecases/sign_up_with_email_password.dart';
import '../../features/customer/authentication/domain/usecases/verify_otp.dart';
import '../../features/customer/authentication/domain/usecases/verify_phone_number.dart';
import '../../features/customer/authentication/presentation/bloc/auth_bloc.dart';
import '../../features/customer/authentication/presentation/cubits/form_cubit.dart';
import '../../features/customer/cart/presentation/bloc/cart_bloc.dart';
import '../../features/customer/categories/presentation/bloc/categories/categories_bloc.dart';
import '../../features/customer/categories/presentation/bloc/category_detail/category_detail_bloc.dart';
import '../../features/customer/checkout/data/datasources/checkout_remote_datasource.dart';
import '../../features/customer/checkout/data/repositories/checkout_repository_impl.dart';
import '../../features/customer/checkout/domain/repositories/checkout_repository.dart';
import '../../features/customer/checkout/domain/usecases/checkout_usecases.dart';
import '../../features/customer/checkout/presentation/bloc/checkout_bloc.dart';
import '../../features/customer/checkout/presentation/bloc/map_location_bloc.dart';
import '../../features/customer/explore/presentation/bloc/explore_bloc.dart';
import '../../features/customer/home/data/repositories/customer_banner_repository_impl.dart';
import '../../features/customer/home/data/repositories/customer_category_repository_impl.dart';
import '../../features/customer/home/data/repositories/customer_product_repository_impl.dart';
import '../../features/customer/home/domain/usecases/customer_banner_usecases.dart';
import '../../features/customer/home/domain/usecases/customer_category_usecases.dart';
import '../../features/customer/home/domain/usecases/customer_product_usecases.dart';
import '../../features/customer/home/presentation/bloc/home_bloc.dart';
import '../../features/customer/order/data/repositories/customer_order_repository.dart';
import '../../features/customer/order/presentation/bloc/customer_order_bloc.dart';
import '../../features/customer/products/domain/usecases/customer_review_usecases.dart';
import '../../features/customer/products/presentation/bloc/product_detail/product_detail_bloc.dart';
import '../../features/customer/products/presentation/bloc/products/products_list_bloc.dart';
import '../../features/customer/profile/data/datasources/remote/profile_remote_datasource.dart';
import '../../features/customer/profile/data/datasources/remote/profile_remote_datasource_impl.dart';
import '../../features/customer/profile/data/repositories/profile_repository_impl.dart';
import '../../features/customer/profile/domain/repositories/profile_repository.dart';
import '../../features/customer/profile/domain/usecases/add_password.dart';
import '../../features/customer/profile/domain/usecases/check_password_provider.dart';
import '../../features/customer/profile/domain/usecases/update_password.dart';
import '../../features/customer/profile/domain/usecases/update_user_profile.dart';
import '../../features/customer/profile/domain/usecases/upload_profile_picture.dart';
import '../../features/customer/profile/presentation/bloc/profile/profile_edit_bloc.dart';
import '../../features/customer/profile/presentation/bloc/transaction/customer_transaction_bloc.dart';
import '../../features/customer/profile/presentation/cubit/user_profile_cubit.dart';
import '../../features/customer/search/data/datasources/local/search_history_local_datasource.dart';
import '../../features/customer/search/domain/usecases/search_usecases.dart';
import '../../features/customer/search/presentation/bloc/search_bloc.dart';
import '../../features/customer/shorts/data/datasources/local/download_local_datasource.dart';
import '../../features/customer/shorts/data/datasources/local/shorts_local_datasource.dart';
import '../../features/customer/shorts/data/datasources/remote/shorts_remote_datasource.dart';
import '../../features/customer/shorts/data/repositories/customer_shorts_repository_impl.dart';
import '../../features/customer/shorts/data/repositories/download_repository_impl.dart';
import '../../features/customer/shorts/data/services/download_service.dart';
import '../../features/customer/shorts/domain/repositories/customer_shorts_repository.dart';
import '../../features/customer/shorts/domain/repositories/download_repository.dart';
import '../../features/customer/shorts/domain/usecases/download_short_usecase.dart';
import '../../features/customer/shorts/domain/usecases/get_shorts_usecase.dart';
import '../../features/customer/shorts/domain/usecases/like_short_usecase.dart';
import '../../features/customer/shorts/presentation/bloc/downloads/download_bloc.dart';
import '../../features/customer/shorts/presentation/bloc/shorts/shorts_bloc.dart';
import '../../features/customer/wishlist/presentation/bloc/wishlist_bloc.dart';
import '../../features/customer/main/presentation/bloc/customer_data_bloc.dart';
import '../../features/customer/main/presentation/cubit/bottom_nav_cubit.dart';

/// Global instance of the GetIt service locator for dependency injection.
final sl = GetIt.instance;

/// Initializes all dependencies for the application, including external packages,
/// core services, and feature-specific dependencies for both admin and customer modules.
Future<void> init() async {
  /// Register external dependencies and services.
  final sharedPreferences = await SharedPreferences.getInstance();
  sl.registerLazySingleton(() => sharedPreferences);

  final firebaseAuth = firebase_auth.FirebaseAuth.instance;
  sl.registerLazySingleton(() => firebaseAuth);

  final facebookAuth = FacebookAuth.instance;
  sl.registerLazySingleton(() => facebookAuth);

  final internetConnectionChecker = InternetConnectionChecker.createInstance();
  sl.registerLazySingleton(() => internetConnectionChecker);

  /// Initialize Google Sign-In for mobile platforms only.
  if (isMobile()) {
    await GoogleSignIn.instance.initialize();
  }

  /// Initialize Hive for local storage.
  final appDocumentDir = await getApplicationDocumentsDirectory();
  Hive.init(appDocumentDir.path);

  /// Register core services for network, location, and geocoding.
  sl.registerLazySingleton<NetworkInfo>(
    () => NetworkInfoImpl(internetConnectionChecker),
  );

  sl.registerLazySingleton(() => http.Client());
  sl.registerLazySingleton(() => LocationService());
  sl.registerLazySingleton(() => GeocodingService(client: sl()));

  /// Configure Dio with interceptors for HTTP requests.
  final dio = Dio(
    BaseOptions(
      connectTimeout: const Duration(seconds: 30),
      receiveTimeout: const Duration(seconds: 60),
      sendTimeout: const Duration(seconds: 30),
      headers: {'Content-Type': 'application/json'},
    ),
  );

  dio.interceptors.add(
    InterceptorsWrapper(
      onRequest: (options, handler) async {
        final token = sl<SharedPreferences>().getString(
          AppConstants.prefsAuthTokenKey,
        );
        if (token != null && token.isNotEmpty) {
          options.headers['Authorization'] = 'Bearer $token';
        }
        return handler.next(options);
      },
      onResponse: (response, handler) {
        return handler.next(response);
      },
      onError: (error, handler) {
        if (error.response?.statusCode == 401) {
          sl<SharedPreferences>().remove(AppConstants.prefsAuthTokenKey);
          sl<SharedPreferences>().remove(AppConstants.prefsIsAdminKey);
          sl<SharedPreferences>().remove(AppConstants.prefsAdminLoggedInKey);
        }
        return handler.next(error);
      },
    ),
  );

  dio.interceptors.add(ProtoInterceptor());
  sl.registerLazySingleton(() => dio);
  sl.registerLazySingleton<ProtoApiClient>(() => ProtoApiClient(dio: sl()));

  /// Configure Cloudinary for image uploads.
  sl.registerLazySingleton(
    () => CloudinaryPublic(
      AppConstants.cloudinaryCloudName,
      AppConstants.cloudinaryUploadPreset,
      cache: false,
    ),
  );

  /// Register Firebase Cloud Messaging (FCM) service.
  sl.registerLazySingleton(() => FCMService.instance);

  /// Register core cubits for navigation, theme, and localization.
  sl.registerLazySingleton(() => BottomNavCubit());
  sl.registerFactory(() => ThemeCubit());
  sl.registerFactory(() => LocalizationCubit());
  sl.registerFactory(() => VideoPlayerCubit());
  sl.registerFactoryParam<FormCubit, BuildContext, void>(
    (context, _) => FormCubit(context),
  );

  /// Register customer authentication dependencies.
  sl.registerLazySingleton<customer_auth_local.AuthLocalDataSource>(
    () => customer_auth_local.AuthLocalDataSourceImpl(sharedPreferences: sl()),
  );

  sl.registerLazySingleton<AuthRemoteDataSource>(
    () => AuthRemoteDataSourceImpl(
      firebaseAuth: sl(),
      facebookAuth: sl(),
      dio: sl(),
      localDataSource: sl<customer_auth_local.AuthLocalDataSource>(),
    ),
  );

  sl.registerLazySingleton<AuthRepository>(
    () => AuthRepositoryImpl(
      remoteDataSource: sl<AuthRemoteDataSource>(),
      localDataSource: sl<customer_auth_local.AuthLocalDataSource>(),
    ),
  );

  sl.registerLazySingleton(() => GetAuthState(sl()));
  sl.registerLazySingleton(() => SignInWithEmailPassword(sl()));
  sl.registerLazySingleton(() => SignUpWithEmailPassword(sl()));
  sl.registerLazySingleton(() => SignInWithGoogle(sl()));
  sl.registerLazySingleton(() => SignInWithFacebook(sl()));
  sl.registerLazySingleton(() => ResetPassword(sl()));
  sl.registerLazySingleton(() => SignOut(sl()));
  sl.registerLazySingleton(() => VerifyPhoneNumber(sl()));
  sl.registerLazySingleton(() => VerifyOTP(sl()));

  sl.registerFactory(
    () => AuthBloc(
      getAuthState: sl(),
      signInWithEmailPassword: sl(),
      signUpWithEmailPassword: sl(),
      signInWithGoogle: sl(),
      signInWithFacebook: sl(),
      resetPassword: sl(),
      signOut: sl(),
      verifyPhoneNumber: sl(),
      verifyOTP: sl(),
    ),
  );

  sl.registerLazySingleton<UserProfileCubit>(
    () => UserProfileCubit(
      localDataSource: sl<customer_auth_local.AuthLocalDataSource>(),
    ),
  );

  /// Initialize admin-specific dependencies.
  await initAdminDependencies();
}

/// Initializes dependencies specific to admin features, including authentication,
/// dashboard, categories, products, and other admin-related modules.
Future<void> initAdminDependencies() async {
  /// Admin authentication dependencies.
  final authLocalDataSource = await AuthLocalDataSourceImpl.create();
  sl.registerSingleton<AuthLocalDataSource>(authLocalDataSource);

  sl.registerLazySingleton<admin_auth_remote.AuthRemoteDataSource>(
    () => admin_auth_remote.AuthRemoteDataSourceImpl(dio: sl()),
  );

  sl.registerLazySingleton<admin_auth.AuthRepository>(
    () => admin_auth_repo.AuthRepositoryImpl(
      remoteDataSource: sl<admin_auth_remote.AuthRemoteDataSource>(),
      localDataSource: sl<AuthLocalDataSource>(),
      networkInfo: sl<NetworkInfo>(),
    ),
  );

  sl.registerLazySingleton(() => AuthUseCases(sl<admin_auth.AuthRepository>()));
  sl.registerFactory(
    () => admin_auth_bloc.AuthBloc(authUseCases: sl<AuthUseCases>()),
  );

  /// Admin dashboard dependencies.
  final dashboardLocalDataSource = await DashboardLocalDataSourceImpl.create();
  sl.registerSingleton<DashboardLocalDataSource>(dashboardLocalDataSource);

  sl.registerLazySingleton<DashboardRemoteDataSource>(
    () => DashboardRemoteDataSourceImpl(dio: sl()),
  );

  sl.registerLazySingleton<DashboardRepository>(
    () => DashboardRepositoryImpl(
      remoteDataSource: sl<DashboardRemoteDataSource>(),
      localDataSource: sl<DashboardLocalDataSource>(),
      networkInfo: sl<NetworkInfo>(),
    ),
  );

  sl.registerLazySingleton(() => DashboardUseCases(sl<DashboardRepository>()));
  sl.registerFactory(
    () => DashboardBloc(dashboardUseCases: sl<DashboardUseCases>()),
  );

  /// Category dependencies.
  sl.registerLazySingleton<CategoryLocalDataSource>(
    () => CategoryLocalDataSourceImpl(),
  );
  sl.registerLazySingleton<CategoryRemoteDataSource>(
    () => CategoryRemoteDataSourceImpl(dio: sl()),
  );
  sl.registerLazySingleton<CategoryRepository>(
    () => CategoryRepositoryImpl(
      remoteDataSource: sl<CategoryRemoteDataSource>(),
      localDataSource: sl<CategoryLocalDataSource>(),
      networkInfo: sl<NetworkInfo>(),
    ),
  );
  sl.registerLazySingleton(() => CategoryUseCases(sl<CategoryRepository>()));
  sl.registerFactory(
    () => CategoryBloc(categoryUseCases: sl<CategoryUseCases>()),
  );

  /// Product dependencies.
  sl.registerLazySingleton<ProductLocalDataSource>(
    () => ProductLocalDataSourceImpl(),
  );
  sl.registerLazySingleton<ProductRemoteDataSource>(
    () => ProductRemoteDataSourceImpl(dio: sl()),
  );
  sl.registerLazySingleton<ProductRepository>(
    () => ProductRepositoryImpl(
      remoteDataSource: sl<ProductRemoteDataSource>(),
      networkInfo: sl<NetworkInfo>(),
      localDataSource: sl<ProductLocalDataSource>(),
    ),
  );
  sl.registerLazySingleton(() => ProductUseCases(sl<ProductRepository>()));
  sl.registerFactory(() => ProductBloc(productUseCases: sl<ProductUseCases>()));

  /// Banner dependencies.
  sl.registerLazySingleton<BannerLocalDataSource>(
    () => BannerLocalDataSourceImpl(),
  );
  sl.registerLazySingleton<BannerRemoteDataSource>(
    () => BannerRemoteDataSourceImpl(dio: sl()),
  );
  sl.registerLazySingleton<BannerRepository>(
    () => BannerRepositoryImpl(
      remoteDataSource: sl<BannerRemoteDataSource>(),
      localDataSource: sl<BannerLocalDataSource>(),
      networkInfo: sl<NetworkInfo>(),
    ),
    instanceName: 'admin_banner_repository',
  );
  sl.registerLazySingleton(
    () => BannerUseCases(
      sl<BannerRepository>(instanceName: 'admin_banner_repository'),
    ),
  );
  sl.registerFactory(() => BannerBloc(bannerUseCases: sl<BannerUseCases>()));

  /// Order dependencies.
  sl.registerLazySingleton<OrderLocalDataSource>(
    () => OrderLocalDataSourceImpl(),
  );
  sl.registerLazySingleton<OrderRemoteDataSource>(
    () => OrderRemoteDataSourceImpl(dio: sl()),
  );
  sl.registerLazySingleton<OrderRepository>(
    () => OrderRepositoryImpl(
      remoteDataSource: sl<OrderRemoteDataSource>(),
      localDataSource: sl<OrderLocalDataSource>(),
      networkInfo: sl<NetworkInfo>(),
    ),
  );
  sl.registerLazySingleton(() => OrderUseCases(sl<OrderRepository>()));

  // Update OrderBloc registration
  sl.registerFactory(
    () => OrderBloc(
      orderUseCases: sl(),
      notificationUseCases: sl(),
    ),
  );

  /// User dependencies.
  sl.registerLazySingleton<UserLocalDataSource>(
    () => UserLocalDataSourceImpl(),
  );
  sl.registerLazySingleton<UserRemoteDataSource>(
    () => UserRemoteDataSourceImpl(dio: sl()),
  );
  sl.registerLazySingleton<admin_user_repo.UserRepository>(
    () => UserRepositoryImpl(
      remoteDataSource: sl<UserRemoteDataSource>(),
      localDataSource: sl<UserLocalDataSource>(),
      networkInfo: sl<NetworkInfo>(),
    ),
  );
  sl.registerLazySingleton(
    () => UserUseCases(sl<admin_user_repo.UserRepository>()),
  );
  sl.registerFactory(() => UserBloc(userUseCases: sl<UserUseCases>()));

  /// Review dependencies.
  sl.registerLazySingleton<ReviewLocalDataSource>(
    () => ReviewLocalDataSourceImpl(),
  );
  sl.registerLazySingleton<ReviewRemoteDataSource>(
    () => ReviewRemoteDataSourceImpl(dio: sl()),
  );
  sl.registerLazySingleton<ReviewRepository>(
    () => ReviewRepositoryImpl(
      remoteDataSource: sl<ReviewRemoteDataSource>(),
      localDataSource: sl<ReviewLocalDataSource>(),
      networkInfo: sl<NetworkInfo>(),
    ),
  );
  sl.registerLazySingleton(() => ReviewUseCases(sl<ReviewRepository>()));
  sl.registerFactory(() => ReviewBloc(reviewUseCases: sl<ReviewUseCases>()));

  /// Admin shorts dependencies.
  sl.registerLazySingleton<ShortLocalDataSource>(
    () => ShortLocalDataSourceImpl(),
  );
  sl.registerLazySingleton<ShortRemoteDataSource>(
    () => ShortRemoteDataSourceImpl(dio: sl()),
  );
  sl.registerLazySingleton<ShortRepository>(
    () => ShortRepositoryImpl(
      remoteDataSource: sl<ShortRemoteDataSource>(),
      localDataSource: sl<ShortLocalDataSource>(),
      networkInfo: sl<NetworkInfo>(),
    ),
  );
  sl.registerLazySingleton(() => ShortUseCases(sl<ShortRepository>()));
  sl.registerFactory(() => ShortBloc(shortUseCases: sl<ShortUseCases>()));
  sl.registerFactory(() => VideoUploadCubit());

  /// Content dependencies.
  sl.registerLazySingleton<ContentLocalDataSource>(
    () => ContentLocalDataSourceImpl(),
  );
  sl.registerLazySingleton<ContentRemoteDataSource>(
    () => ContentRemoteDataSourceImpl(dio: sl()),
  );
  sl.registerLazySingleton<ContentRepository>(
    () => ContentRepositoryImpl(
      remoteDataSource: sl<ContentRemoteDataSource>(),
      localDataSource: sl<ContentLocalDataSource>(),
      networkInfo: sl<NetworkInfo>(),
    ),
  );
  sl.registerLazySingleton(
    () => ContentUseCases(repository: sl(), localDataSource: sl()),
  );
  sl.registerFactory(
    () => ContentBloc(
      contentUseCases: sl<ContentUseCases>(),
      adminDataBloc: sl<AdminDataBloc>(),
    ),
  );

  /// Settings dependencies.
  sl.registerLazySingleton<SettingsLocalDataSource>(
    () => SettingsLocalDataSourceImpl(sharedPreferences: sl()),
  );
  sl.registerLazySingleton<SettingsRepository>(
    () =>
        SettingsRepositoryImpl(localDataSource: sl<SettingsLocalDataSource>()),
  );
  sl.registerLazySingleton(() => SettingsUseCases(sl<SettingsRepository>()));
  sl.registerFactory(
    () => SettingsBloc(settingsUseCases: sl<SettingsUseCases>()),
  );

  /// Notification dependencies.
  sl.registerLazySingleton<NotificationLocalDataSource>(
    () => NotificationLocalDataSourceImpl(),
  );
  sl.registerLazySingleton<NotificationRemoteDataSource>(
    () => NotificationRemoteDataSourceImpl(dio: sl()),
  );
  sl.registerLazySingleton<NotificationRepository>(
    () => NotificationRepositoryImpl(
      remoteDataSource: sl<NotificationRemoteDataSource>(),
      localDataSource: sl<NotificationLocalDataSource>(),
      networkInfo: sl<NetworkInfo>(),
    ),
  );
  sl.registerLazySingleton(
    () => NotificationUseCases(sl<NotificationRepository>()),
  );
  sl.registerFactory(
    () => NotificationBloc(notificationUseCases: sl<NotificationUseCases>()),
  );

  /// Transaction dependencies.
  sl.registerLazySingleton<TransactionLocalDataSource>(
    () => TransactionLocalDataSourceImpl(),
  );
  sl.registerLazySingleton<TransactionRemoteDataSource>(
    () => TransactionRemoteDataSourceImpl(dio: sl()),
  );
  sl.registerLazySingleton<TransactionRepository>(
    () => TransactionRepositoryImpl(
      remoteDataSource: sl<TransactionRemoteDataSource>(),
      localDataSource: sl<TransactionLocalDataSource>(),
      networkInfo: sl<NetworkInfo>(),
    ),
  );
  sl.registerLazySingleton(
    () => TransactionUseCases(sl<TransactionRepository>()),
  );
  sl.registerFactory(
    () => TransactionBloc(transactionUseCases: sl<TransactionUseCases>()),
  );

  /// Report dependencies.
  sl.registerLazySingleton<ReportLocalDataSource>(
    () => ReportLocalDataSourceImpl(),
  );
  sl.registerLazySingleton<ReportRemoteDataSource>(
    () => ReportRemoteDataSourceImpl(dio: sl()),
  );
  sl.registerLazySingleton<ReportRepository>(
    () => ReportRepositoryImpl(
      remoteDataSource: sl<ReportRemoteDataSource>(),
      localDataSource: sl<ReportLocalDataSource>(),
      networkInfo: sl<NetworkInfo>(),
    ),
  );
  sl.registerLazySingleton(() => ReportUseCases(sl<ReportRepository>()));
  sl.registerFactory(() => ReportBloc(reportUseCases: sl<ReportUseCases>()));

  /// Wishlist dependencies.
  sl.registerLazySingleton<WishlistLocalDataSource>(
    () => WishlistLocalDataSourceImpl(),
  );
  sl.registerLazySingleton<WishlistRemoteDataSource>(
    () => WishlistRemoteDataSourceImpl(dio: sl()),
  );
  sl.registerLazySingleton<WishlistRepository>(
    () => WishlistRepositoryImpl(
      remoteDataSource: sl<WishlistRemoteDataSource>(),
      localDataSource: sl<WishlistLocalDataSource>(),
      networkInfo: sl<NetworkInfo>(),
    ),
  );
  sl.registerLazySingleton(() => WishlistUseCases(sl<WishlistRepository>()));

  /// Cart dependencies.
  sl.registerLazySingleton<CartLocalDataSource>(
    () => CartLocalDataSourceImpl(),
  );
  sl.registerLazySingleton<CartRemoteDataSource>(
    () => CartRemoteDataSourceImpl(dio: sl()),
  );
  sl.registerLazySingleton<CartRepository>(
    () => CartRepositoryImpl(
      remoteDataSource: sl<CartRemoteDataSource>(),
      localDataSource: sl<CartLocalDataSource>(),
      networkInfo: sl<NetworkInfo>(),
    ),
  );
  sl.registerLazySingleton(() => CartUseCases(sl<CartRepository>()));

  /// Image upload cubit.
  sl.registerFactory(() => ImageUploadCubit());

  /// Admin data BLoC for centralized data management.
  sl.registerFactory(
    () => AdminDataBloc(
      categoryUseCases: sl(),
      userUseCases: sl(),
      bannerUseCases: sl(),
      productUseCases: sl(),
      orderUseCases: sl(),
      reviewUseCases: sl(),
      shortUseCases: sl(),
      transactionUseCases: sl(),
      dashboardUseCases: sl(),
      contentUseCases: sl(),
      orderLocalDataSource: sl(),
    ),
  );

  /// Customer feature dependencies.
  sl.registerLazySingleton<BannerRepository>(
    () => CustomerBannerRepositoryImpl(
      remoteDataSource: sl<BannerRemoteDataSource>(),
      localDataSource: sl<BannerLocalDataSource>(),
      networkInfo: sl<NetworkInfo>(),
    ),
    instanceName: 'customer_banner_repository',
  );
  sl.registerLazySingleton(
    () => CustomerBannerUseCases(
      sl<BannerRepository>(instanceName: 'customer_banner_repository'),
    ),
  );
  sl.registerLazySingleton<CustomerCategoryRepositoryImpl>(
    () => CustomerCategoryRepositoryImpl(
      remoteDataSource: sl<CategoryRemoteDataSource>(),
      localDataSource: sl<CategoryLocalDataSource>(),
      networkInfo: sl<NetworkInfo>(),
    ),
  );
  sl.registerLazySingleton<CustomerCategoryUseCases>(
    () => CustomerCategoryUseCases(sl<CustomerCategoryRepositoryImpl>()),
  );
  sl.registerLazySingleton<CustomerProductRepositoryImpl>(
    () => CustomerProductRepositoryImpl(
      remoteDataSource: sl<ProductRemoteDataSource>(),
      localDataSource: sl<ProductLocalDataSource>(),
      networkInfo: sl<NetworkInfo>(),
    ),
  );
  sl.registerLazySingleton<CustomerProductUseCases>(
    () => CustomerProductUseCases(sl<CustomerProductRepositoryImpl>()),
  );
  sl.registerLazySingleton(
    () => CustomerReviewUseCases(reviewRepository: sl(), orderRepository: sl()),
  );
  sl.registerFactory(
    () => HomeBloc(
      bannerUseCases: sl<CustomerBannerUseCases>(),
      categoryUseCases: sl<CustomerCategoryUseCases>(),
      productUseCases: sl<CustomerProductUseCases>(),
    ),
  );

  /// Search dependencies.
  sl.registerLazySingleton<SearchHistoryLocalDataSource>(
    () => SearchHistoryLocalDataSourceImpl(),
  );
  sl.registerLazySingleton(
    () => SearchUseCases(
      repository: sl<CustomerProductRepositoryImpl>(),
      historyDataSource: sl<SearchHistoryLocalDataSource>(),
    ),
  );
  sl.registerFactory(() => SearchBloc(searchUseCases: sl<SearchUseCases>()));

  /// Wishlist and cart BLoCs.
  sl.registerLazySingleton(
    () => WishlistBloc(
      wishlistUseCases: sl(),
      productUseCases: sl<CustomerProductUseCases>(),
    ),
  );
  sl.registerLazySingleton(
    () => CartBloc(
      cartUseCases: sl(),
      productUseCases: sl<CustomerProductUseCases>(),
    ),
  );

  /// Payment and checkout dependencies.
  sl.registerLazySingleton<EsewaPaymentService>(() => EsewaPaymentService());
  sl.registerLazySingleton<CheckoutRemoteDataSource>(
    () => CheckoutRemoteDataSourceImpl(dio: sl()),
  );
  sl.registerLazySingleton<CheckoutRepository>(
    () => CheckoutRepositoryImpl(remoteDataSource: sl(), networkInfo: sl()),
  );
  sl.registerLazySingleton(() => CheckoutUseCases(sl()));
  sl.registerLazySingleton(() => AddressUseCases(sl<CheckoutRepository>()));
  sl.registerFactory(
    () => CheckoutBloc(
      checkoutUseCases: sl(),
      cartUseCases: sl(),
      esewaPaymentService: sl(),
    ),
  );
  sl.registerFactory(
    () => MapLocationBloc(locationService: sl(), geocodingService: sl()),
  );

  /// Customer data BLoC for centralized data management.
  sl.registerLazySingleton(
    () => CustomerDataBloc(
      bannerUseCases: sl<CustomerBannerUseCases>(),
      categoryUseCases: sl<CustomerCategoryUseCases>(),
      productUseCases: sl<CustomerProductUseCases>(),
      notificationUseCases: sl<NotificationUseCases>(),
      wishlistUseCases: sl<WishlistUseCases>(),
      cartUseCases: sl<CartUseCases>(),
      reviewUseCases: sl<ReviewUseCases>(),
      customerReviewUseCases: sl(),
      addressUseCases: sl(),
    ),
  );

  /// Category and product BLoCs.
  sl.registerFactory(
    () => CategoriesBloc(
      categoryUseCases: sl<CustomerCategoryUseCases>(),
      customerDataBloc: sl<CustomerDataBloc>(),
    ),
  );
  sl.registerFactory(
    () => CategoryDetailBloc(
      productUseCases: sl<CustomerProductUseCases>(),
      categoryUseCases: sl<CustomerCategoryUseCases>(),
      customerDataBloc: sl<CustomerDataBloc>(),
    ),
  );
  sl.registerFactory(
    () => ProductsListBloc(
      productUseCases: sl<CustomerProductUseCases>(),
      customerDataBloc: sl<CustomerDataBloc>(),
    ),
  );
  sl.registerFactoryParam<ProductDetailBloc, CustomerDataBloc, void>(
    (customerDataBloc, _) => ProductDetailBloc(
      productUseCases: sl(),
      cartUseCases: sl(),
      wishlistUseCases: sl(),
      reviewUseCases: sl(),
      customerDataBloc: customerDataBloc,
    ),
  );

  /// Explore BLoC.
  sl.registerFactory(
    () => ExploreBloc(
      productUseCases: sl(),
      categoryUseCases: sl(),
      customerDataBloc: sl(),
    ),
  );

  /// Customer profile dependencies.
  sl.registerLazySingleton<ProfileRemoteDataSource>(
    () => ProfileRemoteDataSourceImpl(
      firebaseAuth: sl<firebase_auth.FirebaseAuth>(),
      dio: sl<Dio>(),
    ),
  );
  sl.registerLazySingleton<ProfileRepository>(
    () => ProfileRepositoryImpl(
      remoteDataSource: sl<ProfileRemoteDataSource>(),
      localDataSource: sl<customer_auth_local.AuthLocalDataSource>(),
      firebaseAuth: sl<firebase_auth.FirebaseAuth>(),
    ),
  );
  sl.registerLazySingleton(() => UploadProfilePicture(sl<ProfileRepository>()));
  sl.registerLazySingleton(() => UpdateUserProfile(sl<ProfileRepository>()));
  sl.registerLazySingleton(() => AddPassword(sl<ProfileRepository>()));
  sl.registerLazySingleton(() => UpdatePassword(sl<ProfileRepository>()));
  sl.registerLazySingleton(
    () => CheckPasswordProvider(sl<ProfileRepository>()),
  );
  sl.registerFactory(
    () => ProfileEditBloc(
      uploadProfilePicture: sl<UploadProfilePicture>(),
      updateUserProfile: sl<UpdateUserProfile>(),
      addPassword: sl<AddPassword>(),
      updatePassword: sl<UpdatePassword>(),
      checkPasswordProvider: sl<CheckPasswordProvider>(),
    ),
  );

  /// Customer order and transaction BLoCs.
  sl.registerLazySingleton<CustomerOrderRepository>(
    () => CustomerOrderRepository(dio: sl()),
  );
  sl.registerFactory(() => CustomerOrderBloc(repository: sl()));
  sl.registerFactory(
    () => CustomerTransactionBloc(
      transactionUseCases: sl(),
      userProfileCubit: sl(),
    ),
  );

  /// Customer shorts dependencies.
  sl.registerLazySingleton<ShortsLocalDataSource>(
    () => ShortsLocalDataSourceImpl(),
  );
  sl.registerLazySingleton<ShortsRemoteDataSource>(
    () => ShortsRemoteDataSourceImpl(dio: sl()),
  );
  sl.registerLazySingleton<DownloadLocalDataSource>(
    () => DownloadLocalDataSourceImpl(),
  );
  sl.registerLazySingleton<DownloadService>(
    () => DownloadService(
      localDataSource: sl(),
      shortsLocalDataSource: sl(),
      dio: sl(),
    ),
  );
  sl.registerLazySingleton<CustomerShortsRepository>(
    () => CustomerShortsRepositoryImpl(
      remoteDataSource: sl(),
      localDataSource: sl(),
      networkInfo: sl(),
    ),
  );
  sl.registerLazySingleton<DownloadRepository>(
    () => DownloadRepositoryImpl(
      localDataSource: sl(),
      shortsLocalDataSource: sl(),
      downloadService: sl(),
    ),
  );
  sl.registerLazySingleton(() => GetShortsUseCase(sl()));
  sl.registerLazySingleton(() => LikeShortUseCase(sl()));
  sl.registerLazySingleton(() => DownloadShortUseCase(sl()));

  sl.registerFactory(
    () => ShortsBloc(
      getShortsUseCase: sl(),
      likeShortUseCase: sl(),
      downloadShortUseCase: sl(),
    ),
  );
  sl.registerFactory(() => DownloadBloc(repository: sl()));
}
