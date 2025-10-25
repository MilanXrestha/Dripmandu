import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_quill/flutter_quill.dart';
import 'package:quick_cart/features/admin/shorts/presentation/cubit/video_player_cubit.dart';
import 'package:quick_cart/features/admin/shorts/presentation/cubit/video_upload_cubit.dart';
import '../core/di/injection_container.dart' as di;
import '../core/localization/cubit/localization_cubit.dart';
import '../core/localization/cubit/localization_state.dart';
import '../core/router/admin_router.dart';
import '../core/theme/app_theme.dart';
import '../core/theme/cubit/theme_cubit.dart';
import '../core/theme/cubit/theme_state.dart';
import '../features/admin/authentication/presentation/widgets/auth_listener.dart';
import '../features/admin/authentication/presentation/bloc/auth_bloc.dart';
import '../features/admin/banners/presentation/bloc/banner_bloc.dart';
import '../features/admin/categories/presentation/bloc/category_bloc.dart';
import '../features/admin/contents/presentation/bloc/content_bloc.dart';
import '../features/admin/dashboard/presentation/bloc/dashboard_bloc.dart';
import '../features/admin/main/presentation/bloc/admin_data_bloc.dart';
import '../features/admin/shared/presentation/cubit/image_upload_cubit.dart';
import '../features/admin/notifications/presentation/bloc/notification_bloc.dart';
import '../features/admin/orders/presentation/bloc/order_bloc.dart';
import '../features/admin/products/presentation/bloc/product_bloc.dart';
import '../features/admin/reports/presentation/bloc/report_bloc.dart';
import '../features/admin/reviews/presentation/bloc/review_bloc.dart';
import '../features/admin/settings/presentation/bloc/settings_bloc.dart';
import '../features/admin/shorts/presentation/bloc/shorts_bloc.dart';
import '../features/admin/transactions/presentation/bloc/transaction_bloc.dart';
import '../features/admin/users/presentation/bloc/user_bloc.dart';
import '../generated/app_localizations.dart';

// The main entry point for the admin application, responsible for setting up
// the app's core configurations, including screen scaling, state management,
// theming, localization, and routing.
class AdminApp extends StatelessWidget {
  const AdminApp({super.key});

  @override
  Widget build(BuildContext context) {
    // Initialize screen scaling with ScreenUtilInit to ensure responsive design
    // across different screen sizes, using a reference design size of 1366x768.
    return ScreenUtilInit(
      designSize: const Size(1366, 768),
      minTextAdapt: true,
      splitScreenMode: true,
      builder: (context, child) {
        // Provide multiple BLoC/Cubit instances for state management across
        // various features of the admin app, utilizing dependency injection.
        return MultiBlocProvider(
          providers: [
            BlocProvider(create: (context) => di.sl<ThemeCubit>()),
            BlocProvider(create: (context) => di.sl<LocalizationCubit>()),
            BlocProvider(create: (context) => di.sl<AuthBloc>()),
            BlocProvider(create: (context) => di.sl<AdminDataBloc>()),
            BlocProvider(create: (context) => di.sl<DashboardBloc>()),
            BlocProvider(create: (context) => di.sl<CategoryBloc>()),
            BlocProvider(create: (context) => di.sl<ProductBloc>()),
            BlocProvider(create: (context) => di.sl<ImageUploadCubit>()),
            BlocProvider(create: (context) => di.sl<VideoPlayerCubit>()),
            BlocProvider(create: (context) => di.sl<VideoUploadCubit>()),
            BlocProvider(create: (context) => di.sl<BannerBloc>()),
            BlocProvider(create: (context) => di.sl<ShortBloc>()),
            BlocProvider(create: (context) => di.sl<OrderBloc>()),
            BlocProvider(create: (context) => di.sl<UserBloc>()),
            BlocProvider(create: (context) => di.sl<ReviewBloc>()),
            BlocProvider(create: (context) => di.sl<ContentBloc>()),
            BlocProvider(create: (context) => di.sl<SettingsBloc>()),
            BlocProvider(create: (context) => di.sl<NotificationBloc>()),
            BlocProvider(create: (context) => di.sl<TransactionBloc>()),
            BlocProvider(create: (context) => di.sl<ReportBloc>()),
          ],
          // Wrap the app with an AuthListener to handle authentication state changes.
          child: AuthListener(
            // Use BlocBuilder to dynamically update the UI based on theme state.
            child: BlocBuilder<ThemeCubit, ThemeState>(
              builder: (context, themeState) {
                // Use BlocBuilder to dynamically update the UI based on localization state.
                return BlocBuilder<LocalizationCubit, LocalizationState>(
                  builder: (context, localizationState) {
                    // Configure the MaterialApp with routing, theming, and localization settings.
                    return MaterialApp.router(
                      debugShowCheckedModeBanner: false,
                      title: 'Dripmandu Admin',
                      theme: AppTheme.lightTheme,
                      darkTheme: AppTheme.darkTheme,
                      themeMode: themeState.themeMode,
                      routerConfig: AdminRouter.router,
                      locale: localizationState.locale,
                      localizationsDelegates: const [
                        AppLocalizations.delegate,
                        GlobalMaterialLocalizations.delegate,
                        GlobalWidgetsLocalizations.delegate,
                        GlobalCupertinoLocalizations.delegate,
                        FlutterQuillLocalizations.delegate,
                      ],
                      supportedLocales: LocalizationCubit.supportedLocales,
                    );
                  },
                );
              },
            ),
          ),
        );
      },
    );
  }
}
