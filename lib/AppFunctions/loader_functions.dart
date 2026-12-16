import 'package:flutter/material.dart';
import 'package:flutter_spinkit/flutter_spinkit.dart';
import 'app_colors.dart';

Widget getScreenLoader({Color color = AppColors.primary, double size = 44}) {
  return Center(
    child: SpinKitCircle(
      color: color,
      size: size,
    ),
  );
}

Future<void> showDialogLoadingFunction(String text, BuildContext context) {
  return showDialog<void>(
    context: context,
    barrierDismissible: false,
    builder: (ctx) => PopScope(
      canPop: false,
      child: AlertDialog(
        content: Row(
          children: [
            const SpinKitCircle(color: AppColors.primary, size: 36),
            const SizedBox(width: 16),
            Expanded(child: Text(text)),
          ],
        ),
      ),
    ),
  );
}
