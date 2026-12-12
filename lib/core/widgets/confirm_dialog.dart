import 'package:flutter/material.dart';
import 'package:ironpulse/core/theme/app_theme.dart';
import 'package:ironpulse/core/widgets/app_button.dart';
import 'package:ironpulse/core/widgets/app_text.dart';

class ConfirmDialog extends StatelessWidget {
  final String title;
  final String message;
  final String confirmText;
  final String cancelText;
  final Color confirmColor;

  const ConfirmDialog({
    super.key,
    required this.title,
    required this.message,
    this.confirmText = 'Confirm',
    this.cancelText = 'Cancel',
    this.confirmColor = AppColors.errorRed,
  });

  // Dark confirmation popup dialog screen-il kaanikkanum user choice (true/false) return cheyyanum.
  static Future<bool> show(
    BuildContext context, {
    required String title,
    required String message,
    String confirmText = 'Confirm',
    String cancelText = 'Cancel',
    Color confirmColor = AppColors.errorRed,
  }) async {
    final result = await showDialog<bool>(
      context: context,
      builder: (_) => ConfirmDialog(
        title: title,
        message: message,
        confirmText: confirmText,
        cancelText: cancelText,
        confirmColor: confirmColor,
      ),
    );
    return result ?? false;
  }

  // AppText, AppButton upayogichu confirmation AlertDialog UI build cheyyan.
  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      backgroundColor: AppColors.cardSurface,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(14),
        side: const BorderSide(color: AppColors.border),
      ),
      title: AppText(
        title,
        fontSize: 18,
        fontWeight: FontWeight.bold,
      ),
      content: AppText(
        message,
        fontSize: 14,
        color: AppColors.textSecondary,
      ),
      actions: [
        Row(
          children: [
            Expanded(
              child: AppButton(
                text: cancelText,
                isOutlined: true,
                color: AppColors.border,
                textColor: AppColors.textSecondary,
                height: 44,
                onPressed: () => Navigator.pop(context, false),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: AppButton(
                text: confirmText,
                color: confirmColor,
                height: 44,
                onPressed: () => Navigator.pop(context, true),
              ),
            ),
          ],
        ),
      ],
    );
  }
}
