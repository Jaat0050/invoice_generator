import 'package:flutter/material.dart';
import '../../AppFunctions/app_colors.dart';

void showStatusFalse(BuildContext context, {String message = 'Something went wrong on the server. Please try again.'}) {
  if (!context.mounted) return;
  showDialog<void>(
    context: context,
    builder: (ctx) => AlertDialog(
      title: const Row(
        children: [
          Icon(Icons.error_outline_rounded, color: AppColors.error),
          SizedBox(width: 8),
          Text('Request Failed'),
        ],
      ),
      content: Text(message),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(ctx),
          child: const Text('OK'),
        ),
      ],
    ),
  );
}
