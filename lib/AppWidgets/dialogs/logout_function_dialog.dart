import 'package:flutter/material.dart';
import '../../AppData/remote/api_value.dart';
import '../../AppFunctions/app_colors.dart';
import '../../AppFunctions/app_navigation_methods.dart';
import '../../Modules/Auth/Login/view/login_screen.dart';

Future<void> showLogoutDialog(BuildContext context) async {
  final confirmed = await showDialog<bool>(
    context: context,
    builder: (ctx) => AlertDialog(
      title: const Text('Sign Out?'),
      content: const Text('Are you sure you want to sign out of your Invoicify account?'),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(ctx, false),
          child: const Text('Cancel'),
        ),
        ElevatedButton(
          style: ElevatedButton.styleFrom(backgroundColor: AppColors.error, foregroundColor: Colors.white),
          onPressed: () => Navigator.pop(ctx, true),
          child: const Text('Sign Out'),
        ),
      ],
    ),
  );

  if (confirmed == true && context.mounted) {
    await apiValue.signOutUser();
    if (context.mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Logged out successfully')),
      );
      await appNavigationMethods.pushAndRemoveUntilNavigation(context, const LoginScreen());
    }
  }
}
