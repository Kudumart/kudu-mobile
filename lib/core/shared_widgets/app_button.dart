import 'package:flutter/material.dart';
import 'package:kudu/core/design_system/design_system.dart';

enum AppButtonVariant { primary, secondary, outline, ghost, text, danger, success }

/// Legacy API kept for older screens — renders the unified [KuduButton]
/// (pill shape, press-scale, haptics) so every button in the app matches.
/// Prefer [KuduButton] in new code.
class AppButton extends StatelessWidget {
  final String text;
  final VoidCallback? onPressed;
  final AppButtonVariant variant;
  final bool isLoading;
  final bool isFullWidth;
  final Widget? icon;
  final double? height;
  final double? fontSize;
  final double borderRadius;
  final Color? textColor;

  const AppButton({
    super.key,
    required this.text,
    this.onPressed,
    this.variant = AppButtonVariant.primary,
    this.isLoading = false,
    this.isFullWidth = true,
    this.icon,
    this.height,
    this.fontSize,
    this.borderRadius = KuduRadii.pill,
    this.textColor,
  });

  KuduButtonVariant get _variant => switch (variant) {
        AppButtonVariant.primary => KuduButtonVariant.primary,
        AppButtonVariant.secondary => KuduButtonVariant.soft,
        AppButtonVariant.outline => KuduButtonVariant.outline,
        AppButtonVariant.ghost => KuduButtonVariant.ghost,
        AppButtonVariant.text => KuduButtonVariant.ghost,
        AppButtonVariant.danger => KuduButtonVariant.danger,
        AppButtonVariant.success => KuduButtonVariant.success,
      };

  KuduButtonSize get _size {
    final h = height ?? 50;
    if (h < 44) return KuduButtonSize.sm;
    if (h < 52) return KuduButtonSize.md;
    return KuduButtonSize.lg;
  }

  @override
  Widget build(BuildContext context) {
    return KuduButton(
      label: text,
      onPressed: onPressed,
      variant: _variant,
      size: _size,
      isLoading: isLoading,
      isFullWidth: isFullWidth,
      leadingWidget: icon,
    );
  }
}
