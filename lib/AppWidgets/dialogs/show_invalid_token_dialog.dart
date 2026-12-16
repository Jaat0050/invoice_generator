import 'package:flutter/material.dart';
import '../../AppFunctions/app_colors.dart';
import '../../AppFunctions/app_navigation_methods.dart';
import '../../AppFunctions/delete_app_data.dart';
import '../../Modules/Auth/Login/view/login_screen.dart';

bool _isShowingInvalidTokenDialog = false;

void showInvalidTokenDialog(BuildContext context) {
  if (!context.mounted || _isShowingInvalidTokenDialog) return;
  _isShowingInvalidTokenDialog = true;
  showDialog<void>(
    context: context,
    barrierDismissible: false,
    builder: (ctx) => AlertDialog(
      title: const Row(
        children: [
          Icon(Icons.lock_clock_outlined, color: AppColors.warningDark),
          SizedBox(width: 8),
          Text('Session Expired'),
        ],
      ),
      content: const Text('Your login session has expired. Please sign in again to continue.'),
      actions: [
        ElevatedButton(
          onPressed: () async {
            Navigator.pop(ctx);
            _isShowingInvalidTokenDialog = false;
            await deleteAppDataFunction();
            if (context.mounted) {
              await appNavigationMethods.pushAndRemoveUntilNavigation(context, const LoginScreen());
            }
          },
          child: const Text('Sign In Again'),
        ),
      ],
    ),
  ).then((_) => _isShowingInvalidTokenDialog = false);
}
