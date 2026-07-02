// lib/core/utils/snackbar_helper.dart
import 'package:flutter/material.dart';
import 'package:nexspace/core/ui.dart';
import 'package:nexspace/core/app_design_system.dart';

class SnackbarHelper {
  SnackbarHelper._();

  static void showError(BuildContext context, String message, {SnackBarAction? action}) {
    _show(context, message, LColors.red, Icons.error_outline_rounded, action: action);
  }

  static void showSuccess(BuildContext context, String message) {
    _show(context, message, LColors.teal, Icons.check_circle_rounded);
  }

  static void showInfo(BuildContext context, String message) {
    _show(context, message, const Color(0xFFFFC107), Icons.info_outline_rounded);
  }

  static void _show(BuildContext context, String message, Color color, IconData icon, {SnackBarAction? action}) {
    if (!context.mounted) return;
    ScaffoldMessenger.of(context)
      ..clearSnackBars()
      ..showSnackBar(
        SnackBar(
          content: Row(
            children: [
              Icon(icon, color: Colors.white, size: 18),
              const SizedBox(width: 10),
              Expanded(
                child: Text(
                  message,
                  style: TextStyles.body2.copyWith(color: Colors.white),
                ),
              ),
            ],
          ),
          action: action,
          backgroundColor: color,
          behavior: SnackBarBehavior.floating,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
          margin: const EdgeInsets.all(16),
          duration: const Duration(seconds: 3),
        ),
      );
  }
}
