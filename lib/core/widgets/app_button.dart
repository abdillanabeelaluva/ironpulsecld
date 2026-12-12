import 'package:flutter/material.dart';
import 'package:ironpulse/core/theme/app_theme.dart';
import 'package:ironpulse/core/widgets/app_text.dart';

class AppButton extends StatelessWidget {
  final String text;
  final VoidCallback? onPressed;
  final double? width;
  final double height;
  final double borderRadius;
  final IconData? icon;
  final IconData? trailingIcon;
  final double iconSize;
  final Color color;
  final Color? iconColor;
  final Color? textColor;
  final double fontSize;
  final FontWeight fontWeight;
  final EdgeInsetsGeometry? padding;
  final bool isOutlined;
  final bool isLoading;

  const AppButton({
    super.key,
    required this.text,
    required this.onPressed,
    this.width = double.infinity,
    this.height = 50,
    this.borderRadius = 12,
    this.icon,
    this.trailingIcon,
    this.iconSize = 20,
    this.color = AppColors.primaryOrange,
    this.iconColor,
    this.textColor,
    this.fontSize = 15,
    this.fontWeight = FontWeight.w600,
    this.padding,
    this.isOutlined = false,
    this.isLoading = false,
  });

  // Filled allenkil outlined custom button (loading, icon support-ode) build cheyyan.
  @override
  Widget build(BuildContext context) {
    final bool isDarkSurface =
        color == AppColors.cardSurface ||
        color == AppColors.background ||
        color == AppColors.border;

    final Color resolvedTextColor =
        textColor ?? (isOutlined ? color : AppColors.textPrimary);

    final Color resolvedIconColor =
        iconColor ??
        (isOutlined
            ? (isDarkSurface ? AppColors.primaryOrange : color)
            : (isDarkSurface ? AppColors.primaryOrange : AppColors.textPrimary));

    final Widget content = isLoading
        ? SizedBox(
            height: iconSize,
            width: iconSize,
            child: CircularProgressIndicator(
              strokeWidth: 2,
              color: resolvedTextColor,
            ),
          )
        : Row(
            mainAxisAlignment: MainAxisAlignment.center,
            mainAxisSize: MainAxisSize.min,
            children: [
              if (icon != null) ...[
                Icon(icon, size: iconSize, color: resolvedIconColor),
                const SizedBox(width: 8),
              ],
              Flexible(
                child: AppText(
                  text,
                  fontSize: fontSize,
                  fontWeight: fontWeight,
                  color: resolvedTextColor,
                  maxLines: 1,
                ),
              ),
              if (trailingIcon != null) ...[
                const SizedBox(width: 8),
                Icon(trailingIcon, size: iconSize, color: resolvedIconColor),
              ],
            ],
          );

    final shape = RoundedRectangleBorder(
      borderRadius: BorderRadius.circular(borderRadius),
    );
    final resolvedPadding =
        padding ?? const EdgeInsets.symmetric(horizontal: 16, vertical: 10);

    // System font size koodumbol button text clip/overflow aakathirikkan minHeight use cheyyunnu.
    return ConstrainedBox(
      constraints: BoxConstraints(minHeight: height),
      child: SizedBox(
        width: width,
        child: isOutlined
            ? OutlinedButton(
                onPressed: isLoading ? null : onPressed,
                style: OutlinedButton.styleFrom(
                  foregroundColor: resolvedTextColor,
                  side: BorderSide(color: color),
                  padding: resolvedPadding,
                  minimumSize: Size(0, height),
                  shape: shape,
                ),
                child: content,
              )
            : ElevatedButton(
                onPressed: isLoading ? null : onPressed,
                style: ElevatedButton.styleFrom(
                  backgroundColor: color,
                  foregroundColor: resolvedTextColor,
                  elevation: 0,
                  padding: resolvedPadding,
                  minimumSize: Size(0, height),
                  side: color == AppColors.cardSurface
                      ? const BorderSide(color: AppColors.border)
                      : null,
                  shape: shape,
                ),
                child: content,
              ),
      ),
    );
  }
}
