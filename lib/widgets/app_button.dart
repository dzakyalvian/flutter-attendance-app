import 'package:material_ui/material_ui.dart';

import '../utils/app_theme.dart';

/// Jenis tampilan tombol yang tersedia.
enum AppButtonVariant { primary, secondary, outline, danger }

/// Tombol reusable dengan state loading dan beberapa varian warna.
class AppButton extends StatelessWidget {
  const AppButton({
    super.key,
    required this.label,
    this.onPressed,
    this.icon,
    this.isLoading = false,
    this.fullWidth = true,
    this.variant = AppButtonVariant.primary,
  });

  final String label;
  final VoidCallback? onPressed;
  final IconData? icon;
  final bool isLoading;
  final bool fullWidth;
  final AppButtonVariant variant;

  @override
  Widget build(BuildContext context) {
    final bool disabled = onPressed == null || isLoading;
    final bool lightText =
        variant == AppButtonVariant.primary || variant == AppButtonVariant.danger;

    final Widget content;
    if (isLoading) {
      content = SizedBox(
        width: 20,
        height: 20,
        child: CircularProgressIndicator(
          strokeWidth: 2,
          color: lightText ? Colors.white : AppColors.primary,
        ),
      );
    } else {
      content = Row(
        mainAxisSize: MainAxisSize.min,
        mainAxisAlignment: MainAxisAlignment.center,
        children: <Widget>[
          if (icon != null) ...<Widget>[
            Icon(icon, size: 20),
            const SizedBox(width: 8),
          ],
          Text(label),
        ],
      );
    }

    const RoundedRectangleBorder shape = RoundedRectangleBorder(
      borderRadius: BorderRadius.all(Radius.circular(12)),
    );
    const TextStyle textStyle = TextStyle(
      fontSize: 15,
      fontWeight: FontWeight.w600,
    );

    final Widget button;
    switch (variant) {
      case AppButtonVariant.primary:
        button = FilledButton(
          onPressed: disabled ? null : onPressed,
          style: FilledButton.styleFrom(
            backgroundColor: AppColors.primary,
            foregroundColor: Colors.white,
            disabledBackgroundColor: AppColors.primary.withValues(alpha: 0.35),
            disabledForegroundColor: Colors.white.withValues(alpha: 0.9),
            shape: shape,
            textStyle: textStyle,
          ),
          child: content,
        );
      case AppButtonVariant.secondary:
        button = FilledButton(
          onPressed: disabled ? null : onPressed,
          style: FilledButton.styleFrom(
            backgroundColor: AppColors.primary.withValues(alpha: 0.1),
            foregroundColor: AppColors.primary,
            disabledBackgroundColor: AppColors.primary.withValues(alpha: 0.05),
            disabledForegroundColor: AppColors.primary.withValues(alpha: 0.4),
            shape: shape,
            textStyle: textStyle,
          ),
          child: content,
        );
      case AppButtonVariant.outline:
        button = OutlinedButton(
          onPressed: disabled ? null : onPressed,
          style: OutlinedButton.styleFrom(
            foregroundColor: AppColors.primary,
            disabledForegroundColor: AppColors.primary.withValues(alpha: 0.4),
            side: const BorderSide(color: AppColors.border),
            shape: shape,
            textStyle: textStyle,
          ),
          child: content,
        );
      case AppButtonVariant.danger:
        button = FilledButton(
          onPressed: disabled ? null : onPressed,
          style: FilledButton.styleFrom(
            backgroundColor: AppColors.danger,
            foregroundColor: Colors.white,
            disabledBackgroundColor: AppColors.danger.withValues(alpha: 0.35),
            disabledForegroundColor: Colors.white.withValues(alpha: 0.9),
            shape: shape,
            textStyle: textStyle,
          ),
          child: content,
        );
    }

    return SizedBox(
      width: fullWidth ? double.infinity : null,
      height: 52,
      child: button,
    );
  }
}
