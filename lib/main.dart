import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'AppData/local/constants.dart';
import 'AppData/local/shared_pref_helper.dart';
import 'AppData/remote/supabase_config.dart';
import 'AppFunctions/app_strings.dart';
import 'AppFunctions/app_theme.dart';
import 'AppFunctions/get_device_details.dart';
import 'AppServices/navigation_service.dart';
import 'Modules/Auth/splash_screen.dart';

void main() {
  runZonedGuarded(
    () async {
      WidgetsFlutterBinding.ensureInitialized();
      GoogleFonts.config.allowRuntimeFetching = true;

      await SharedPreferencesHelper.init();

      if (SupabaseConfig.isConfigured) {
        try {
          await Supabase.initialize(
            url: SupabaseConfig.supabaseUrl,
            // ignore: deprecated_member_use
            anonKey: SupabaseConfig.supabaseAnonKey,
          );
        } catch (e) {
          debugPrint('Supabase initialization warning: $e');
        }
      }

      await getDeviceDetailsForEvents();

      constant.userId = SharedPreferencesHelper.getUserId();
      constant.userToken = SharedPreferencesHelper.getUserToken();
      constant.userName = SharedPreferencesHelper.getUserName();
      constant.userEmail = SharedPreferencesHelper.getUserEmail();
      constant.userProfilePic = SharedPreferencesHelper.getUserProfilePic();
      constant.isLoggedIn = SharedPreferencesHelper.getIsLoggedIn();

      runApp(const InvoicifyApp());
    },
    (error, stack) {
      debugPrint('Uncaught zone error: $error');
    },
  );
}

class InvoicifyApp extends StatelessWidget {
  const InvoicifyApp({super.key});

  @override
  Widget build(BuildContext context) {
    final screenWidth = MediaQuery.sizeOf(context).width;
    constant.isTablet = screenWidth >= 600;

    return ScreenUtilInit(
      designSize: constant.isTablet ? const Size(834, 1194) : const Size(390, 844),
      minTextAdapt: true,
      splitScreenMode: true,
      builder: (context, child) {
        return MaterialApp(
          navigatorKey: NavigationService().navigatorKey,
          title: AppStrings.appName,
          debugShowCheckedModeBanner: false,
          theme: AppTheme.lightTheme,
          themeMode: ThemeMode.light,
          builder: (context, widget) {
            return MediaQuery(
              data: MediaQuery.of(context).copyWith(textScaler: const TextScaler.linear(1.0)),
              child: widget ?? const SizedBox.shrink(),
            );
          },
          home: child,
        );
      },
      child: const SplashScreen(),
    );
  }
}
