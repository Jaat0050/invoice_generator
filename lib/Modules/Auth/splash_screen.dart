import 'package:flutter/material.dart';
import '../../AppData/remote/supabase_config.dart';
import '../../AppData/userData/repo/get_user_data.dart';
import '../../AppFunctions/app_assets.dart';
import '../../AppFunctions/app_colors.dart';
import '../../AppFunctions/app_navigation_methods.dart';
import '../../AppFunctions/app_strings.dart';
import '../../AppFunctions/app_theme.dart';
import '../../AppFunctions/loader_functions.dart';
import '../BottomNav/bottom_nav.dart';
import 'Login/view/login_screen.dart';

class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => _resolveInitialRoute());
  }

  Future<void> _resolveInitialRoute() async {
    bool isAuthenticatedAndHealthy = false;
    final sb = SupabaseConfig.client;
    if (sb != null) {
      try {
        final session = sb.auth.currentSession;
        final user = sb.auth.currentUser;
        if (session != null && !session.isExpired && user != null) {
          await getUserData.getActiveBusiness();
          isAuthenticatedAndHealthy = sb.auth.currentSession != null;
        }
      } catch (_) {
        isAuthenticatedAndHealthy = false;
      }
    }

    if (!mounted) return;
    if (isAuthenticatedAndHealthy) {
      await appNavigationMethods.pushReplacementNavigation(context, const BottomNavScreen());
    } else {
      await appNavigationMethods.pushReplacementNavigation(context, const LoginScreen());
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        child: Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              ClipRRect(
                borderRadius: BorderRadius.circular(20),
                child: Image.asset(
                  AppAsset.appIcon,
                  width: 84,
                  height: 84,
                  semanticLabel: 'Invoicify logo',
                  errorBuilder: (_, __, ___) => Container(
                    width: 84,
                    height: 84,
                    decoration: const BoxDecoration(gradient: AppColors.primaryGradient),
                    child: const Icon(Icons.receipt_long_rounded, color: Colors.white, size: 40),
                  ),
                ),
              ),
              const SizedBox(height: 16),
              Text(AppStrings.appName, style: AppTypography.displayMedium),
              const SizedBox(height: 6),
              Text(AppStrings.appTagline, style: AppTypography.bodySmall),
              const SizedBox(height: 28),
              SizedBox(height: 44, child: getScreenLoader(size: 32)),
            ],
          ),
        ),
      ),
    );
  }
}
