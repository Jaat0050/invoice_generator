import 'package:flutter/foundation.dart';
import 'package:fluttertoast/fluttertoast.dart';
import 'app_colors.dart';

void showToast(String message, {ToastGravity gravity = ToastGravity.BOTTOM}) {
  if (message.trim().isEmpty) return;
  try {
    Fluttertoast.showToast(
      msg: message,
      toastLength: Toast.LENGTH_SHORT,
      gravity: gravity,
      backgroundColor: AppColors.darkSurface,
      textColor: AppColors.textInverse,
      fontSize: 14.0,
    );
  } catch (e) {
    debugPrint('Toast fallback: $message ($e)');
  }
}
