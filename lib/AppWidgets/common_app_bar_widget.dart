import 'package:flutter/material.dart';
import '../AppFunctions/app_colors.dart';
import '../AppFunctions/app_navigation_methods.dart';
import '../AppFunctions/app_theme.dart';

PreferredSizeWidget appBarBuilder({
  required BuildContext context,
  required String title,
  bool showBack = true,
  List<Widget>? actions,
  PreferredSizeWidget? bottom,
  Color? backgroundColor,
  Color? foregroundColor,
}) {
  return AppBar(
    backgroundColor: backgroundColor ?? AppColors.surface,
    foregroundColor: foregroundColor ?? AppColors.textPrimary,
    leading: showBack
        ? IconButton(
            tooltip: 'Back',
            icon: Icon(Icons.arrow_back_rounded, color: foregroundColor ?? AppColors.textPrimary),
            onPressed: () => appNavigationMethods.goBack(context),
          )
        : null,
    title: Text(
      title,
      style: AppTypography.headingMedium.copyWith(
        color: foregroundColor ?? AppColors.textPrimary,
      ),
    ),
    actions: actions,
    bottom: bottom,
  );
}
