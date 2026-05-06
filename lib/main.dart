import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:provider/provider.dart';
import 'package:shebin_shop/constants/cache_helper.dart';
import 'package:shebin_shop/features/customer/screens/customer_nav_bar.dart';
import 'package:shebin_shop/core/methods/spaces.dart';
import 'package:shebin_shop/core/styles/app_colors.dart';
import 'package:shebin_shop/features/notifications/notifications_provider.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:shebin_shop/features/splash/splash_screen.dart';
import 'package:shebin_shop/features/super_admin/screens/super_admin_dashboard.dart';
import 'package:shebin_shop/features/vendor/screens/vendor_dashboard_screen.dart';
import 'package:shebin_shop/services/firebase_notification.dart';
import 'package:shebin_shop/services/local_notification_service.dart';
import 'package:shebin_shop/core/providers/theme_provider.dart';
import 'package:shebin_shop/core/styles/app_theme.dart';

var navigatorKey = GlobalKey<NavigatorState>();
void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await CacheHelper().init();

  // Check if Firebase is already initialized to prevent duplicate app error
  if (Firebase.apps.isEmpty) {
    await Firebase.initializeApp(
        options: const FirebaseOptions(
      apiKey: "AIzaSyDGzejvYSwubdXupm30cwuQOnLNze_BULE",
      appId:
          "1:827240420568:android:3ee723ac7af1a4a6e373ad", //1:827240420568:android:3ee723ac7af1a4a6e373ad
      messagingSenderId: "827240420568",
      projectId: "feinwbkam-1e708",
      storageBucket: "feinwbkam-1e708.firebasestorage.app",
    ));
  }

  await FirebaseNotification().initializeNotification();
  await LocalNotificationService.init();
  runApp(MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  /// Determines which screen to show on app start
  Widget _getHomeScreen() {
    // Check if splash was already shown
    final splashShown = CacheHelper().getData(key: 'splashShown') ?? false;

    if (!splashShown) {
      // First time opening the app - show splash
      return const SplashScreen();
    }

    // Splash already shown - go directly to home based on role
    final role = CacheHelper().getData(key: "role");

    if (role == "SuperAdmin") {
      return SuperAdminDashboard();
    } else if (role == "Admin") {
      return VendorDashboardScreen();
    } else {
      return MainScreen();
    }
  }

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        ChangeNotifierProvider(
          create: (context) =>
              NotificationsProvider()..getUnreadNotificationsCount(),
        ),
        ChangeNotifierProvider(
          create: (context) => ThemeProvider(),
        ),
      ],
      child: Consumer<ThemeProvider>(
        builder: (context, themeProvider, child) {
          return ScreenUtilInit(
            designSize: const Size(375, 812),
            child: MaterialApp(
              navigatorKey: navigatorKey,
              debugShowCheckedModeBanner: false,
              localizationsDelegates: const [
                GlobalMaterialLocalizations.delegate,
                GlobalWidgetsLocalizations.delegate,
                GlobalCupertinoLocalizations.delegate,
              ],
              supportedLocales: const [
                Locale('ar'),
              ],
              locale: const Locale("ar"),
              title: 'فين وبكام ؟',
              themeMode: themeProvider.themeMode,
              theme: AppTheme.lightTheme,
              darkTheme: AppTheme.darkTheme,
              home: _getHomeScreen(),
            ),
          );
        },
      ),
    );
  }
}

class AppLogo extends StatelessWidget {
  const AppLogo({super.key});

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          // App Logo Image
          Container(
            width: 120,
            height: 120,
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(24),
              boxShadow: [
                BoxShadow(
                  color: AppColors.primaryColor.withOpacity(0.3),
                  blurRadius: 20,
                  offset: Offset(0, 10),
                ),
              ],
            ),
            child: ClipRRect(
              borderRadius: BorderRadius.circular(24),
              child: Image.asset(
                'assets/images/app_logo.png',
                fit: BoxFit.cover,
                errorBuilder: (context, error, stackTrace) {
                  // Fallback icon if image fails to load
                  return Container(
                    decoration: BoxDecoration(
                      gradient: AppColors.primaryGradient,
                      borderRadius: BorderRadius.circular(24),
                    ),
                    child: Icon(
                      Icons.shopping_bag_rounded,
                      size: 60,
                      color: Colors.white,
                    ),
                  );
                },
              ),
            ),
          ),
          verticalSpace(20),
          // App Name
          Text(
            'فين وبكام ؟',
            style: TextStyle(
              fontSize: 28,
              fontWeight: FontWeight.bold,
              color: AppColors.primaryColor,
              letterSpacing: 0.5,
            ),
          ),
          verticalSpace(8),
          Text(
            'تسوق بذكاء',
            style: TextStyle(
              fontSize: 14,
              fontWeight: FontWeight.w500,
              color: AppColors.greyColor,
            ),
          ),
        ],
      ),
    );
  }
}
