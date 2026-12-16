import 'package:flutter/material.dart';
import 'package:flutter_spinkit/flutter_spinkit.dart';
import '../AppFunctions/app_colors.dart';
import '../AppFunctions/app_dimensions.dart';
import '../AppFunctions/app_theme.dart';

enum ButtonVariant { primary, secondary, outline, text, danger }

class AppButton extends StatelessWidget {
  final String? label;
  final String? text;
  final VoidCallback? onPressed;
  final VoidCallback? onTap;
  final ButtonVariant variant;
  final bool isLoading;
  final Widget? widget;
  final IconData? icon;
  final double? width;
  final double height;
  final Color? buttonColor;
  final Color? textColor;

  const AppButton({
    super.key,
    this.label,
    this.text,
    this.onPressed,
    this.onTap,
    this.variant = ButtonVariant.primary,
    this.isLoading = false,
    this.widget,
    this.icon,
    this.width,
    this.height = AppDimensions.buttonHeight,
    this.buttonColor,
    this.textColor,
  });

  String get _effectiveLabel => label ?? text ?? '';
  VoidCallback? get _effectiveCallback => onPressed ?? onTap;

  @override
  Widget build(BuildContext context) {
    if (variant == ButtonVariant.outline) {
      return SizedBox(
        width: width ?? double.infinity,
        height: height,
        child: OutlinedButton(
          onPressed: isLoading ? null : _effectiveCallback,
          style: OutlinedButton.styleFrom(
            side: const BorderSide(color: AppColors.border, width: 1.5),
            shape: RoundedRectangleBorder(borderRadius: AppDimensions.roundedMd),
          ),
          child: _buildChild(context, textColor ?? AppColors.textPrimary),
        ),
      );
    }

    if (variant == ButtonVariant.text) {
      return SizedBox(
        width: width,
        height: height,
        child: TextButton(
          onPressed: isLoading ? null : _effectiveCallback,
          child: _buildChild(context, textColor ?? AppColors.primary),
        ),
      );
    }

    Color bgColor = buttonColor ?? AppColors.primary;
    Color fgColor = textColor ?? Colors.white;

    if (variant == ButtonVariant.secondary) {
      bgColor = buttonColor ?? AppColors.primaryContainer;
      fgColor = textColor ?? AppColors.primary;
    } else if (variant == ButtonVariant.danger) {
      bgColor = buttonColor ?? AppColors.error;
      fgColor = textColor ?? Colors.white;
    }

    return SizedBox(
      width: width ?? double.infinity,
      height: height,
      child: ElevatedButton(
        onPressed: isLoading ? null : _effectiveCallback,
        style: ElevatedButton.styleFrom(
          backgroundColor: bgColor,
          foregroundColor: fgColor,
          elevation: 0,
          shape: RoundedRectangleBorder(borderRadius: AppDimensions.roundedMd),
        ),
        child: _buildChild(context, fgColor),
      ),
    );
  }

  Widget _buildChild(BuildContext context, Color fgColor) {
    if (widget != null) {
      return widget!;
    }
    if (isLoading) {
      return SpinKitCircle(size: 24, color: fgColor);
    }

    if (icon != null) {
      return Row(
        mainAxisSize: MainAxisSize.min,
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(icon, size: 18, color: fgColor),
          const SizedBox(width: 8),
          Text(
            _effectiveLabel,
            style: AppTypography.labelLarge.copyWith(color: fgColor),
          ),
        ],
      );
    }

    return Text(
      _effectiveLabel,
      style: AppTypography.labelLarge.copyWith(color: fgColor),
    );
  }
}
