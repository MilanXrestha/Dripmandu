import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:quick_cart/features/customer/checkout/presentation/bloc/map_location_bloc.dart';
import '../core/di/injection_container.dart' as di;
import '../core/localization/cubit/localization_cubit.dart';
import '../core/localization/cubit/localization_state.dart';
import '../core/router/app_router.dart';
import '../core/theme/cubit/theme_cubit.dart';
import '../core/theme/cubit/theme_state.dart';
import '../features/admin/categories/presentation/bloc/category_bloc.dart';
import '../features/admin/notifications/presentation/bloc/notification_bloc.dart';
import '../features/admin/products/presentation/bloc/product_bloc.dart';
import '../features/customer/authentication/presentation/bloc/auth_bloc.dart';
import '../features/customer/authentication/presentation/bloc/auth_event.dart';
import '../features/customer/authentication/presentation/bloc/auth_state.dart';
import '../features/customer/authentication/presentation/cubits/form_cubit.dart';
import '../features/customer/cart/presentation/bloc/cart_bloc.dart';
import '../features/customer/categories/presentation/bloc/categories/categories_bloc.dart';
import '../features/customer/categories/presentation/bloc/category_detail/category_detail_bloc.dart';
import '../features/customer/checkout/presentation/bloc/checkout_bloc.dart';
import '../features/customer/explore/presentation/bloc/explore_bloc.dart';
import '../features/customer/home/presentation/bloc/home_bloc.dart';
import '../features/customer/main/presentation/bloc/customer_data_bloc.dart';
import '../features/customer/main/presentation/bloc/customer_data_event.dart';
import '../features/customer/main/presentation/cubit/bottom_nav_cubit.dart';
import '../features/customer/notification/presentation/widgets/notification_handler.dart';
import '../features/customer/order/presentation/bloc/customer_order_bloc.dart';
import '../features/customer/products/presentation/bloc/product_detail/product_detail_bloc.dart';
import '../features/customer/products/presentation/bloc/products/products_list_bloc.dart';
import '../features/customer/profile/presentation/bloc/profile/profile_edit_bloc.dart';
import '../features/customer/profile/presentation/bloc/transaction/customer_transaction_bloc.dart';
import '../features/customer/profile/presentation/cubit/user_profile_cubit.dart';
import '../features/customer/search/presentation/bloc/search_bloc.dart';
import '../features/customer/shorts/presentation/bloc/downloads/download_bloc.dart';
import '../features/customer/shorts/presentation/bloc/downloads/download_event.dart';
import '../features/customer/shorts/presentation/bloc/shorts/shorts_bloc.dart';
import '../features/customer/shorts/presentation/bloc/shorts/shorts_event.dart';
import '../features/customer/wishlist/presentation/bloc/wishlist_bloc.dart';
import '../generated/app_localizations.dart';

class CustomerApp extends StatelessWidget {
  const CustomerApp({super.key});

  @override
  Widget build(BuildContext context) {
    return ScreenUtilInit(
      designSize: const Size(375, 812),
      minTextAdapt: true,
      splitScreenMode: true,
      builder: (context, child) {
        return MultiBlocProvider(
          providers: [
            BlocProvider(create: (_) => di.sl<ThemeCubit>()),
            BlocProvider(create: (_) => di.sl<LocalizationCubit>()),

            BlocProvider(
              create: (_) => di.sl<AuthBloc>()..add(AuthCheckStatusEvent()),
            ),
            BlocProvider(
              create: (context) => di.sl<FormCubit>(param1: context),
            ),

            BlocProvider(create: (_) => di.sl<UserProfileCubit>()),
            BlocProvider(create: (_) => di.sl<CustomerDataBloc>()),
            BlocProvider(create: (_) => di.sl<NotificationBloc>()),
            BlocProvider(create: (_) => di.sl<HomeBloc>()),

            BlocProvider(create: (_) => di.sl<CategoryBloc>()),
            BlocProvider(create: (_) => di.sl<CategoriesBloc>()),
            BlocProvider(create: (_) => di.sl<CategoryDetailBloc>()),

            BlocProvider(create: (_) => di.sl<ProductBloc>()),
            BlocProvider(create: (_) => di.sl<ProductsListBloc>()),
            BlocProvider(create: (_) => di.sl<ProductDetailBloc>()),

            BlocProvider(create: (_) => di.sl<CustomerTransactionBloc>()),
            BlocProvider(create: (_) => di.sl<MapLocationBloc>()),

            BlocProvider(create: (_) => di.sl<SearchBloc>()),
            BlocProvider(create: (_) => di.sl<ExploreBloc>()),

            BlocProvider(create: (_) => di.sl<WishlistBloc>()),
            BlocProvider(create: (_) => di.sl<CartBloc>()),
            BlocProvider(create: (_) => di.sl<CheckoutBloc>()),

            BlocProvider(create: (_) => di.sl<CustomerOrderBloc>()),
            BlocProvider(create: (_) => di.sl<ProfileEditBloc>()),

            // Shorts BLoC with initial load
            BlocProvider(
              create: (_) => di.sl<ShortsBloc>()..add(const ShortsLoadEvent()),
            ),

            // Download BLoC with initial load
            BlocProvider(
              create: (_) => di.sl<DownloadBloc>()..add(const DownloadLoadEvent()),
            ),

            BlocProvider(create: (_) => di.sl<BottomNavCubit>()),
          ],
          child: const _AppWithAuthListener(),
        );
      },
    );
  }
}

class _AppWithAuthListener extends StatefulWidget {
  const _AppWithAuthListener();

  @override
  State<_AppWithAuthListener> createState() => _AppWithAuthListenerState();
}

class _AppWithAuthListenerState extends State<_AppWithAuthListener> {
  @override
  void initState() {
    super.initState();

    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;

      context.read<AuthBloc>().stream.listen((authState) {
        if (authState is AuthAuthenticated && mounted) {
          context.read<CustomerDataBloc>().add(const RefreshAllDataEvent());
        }
      });
    });
  }

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<ThemeCubit, ThemeState>(
      builder: (context, themeState) {
        final themeCubit = context.read<ThemeCubit>();

        return BlocBuilder<LocalizationCubit, LocalizationState>(
          builder: (context, localizationState) {
            return ScaffoldMessenger(
              child: NotificationHandler(
                child: MaterialApp.router(
                  title: 'QuickCart',
                  debugShowCheckedModeBanner: false,
                  themeMode: themeState.themeMode,
                  theme: themeCubit.lightTheme,
                  darkTheme: themeCubit.darkTheme,
                  locale: localizationState.locale,
                  routerConfig: AppRouter.router,
                  localizationsDelegates: const [
                    AppLocalizations.delegate,
                    GlobalMaterialLocalizations.delegate,
                    GlobalWidgetsLocalizations.delegate,
                    GlobalCupertinoLocalizations.delegate,
                  ],
                  supportedLocales: LocalizationCubit.supportedLocales,
                ),
              ),
            );
          },
        );
      },
    );
  }
}