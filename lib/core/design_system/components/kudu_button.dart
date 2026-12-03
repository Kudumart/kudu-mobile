import 'package:flutter/material.dart';
import '../tokens/kudu_colors.dart';
import '../tokens/kudu_spacing.dart';
import '../tokens/kudu_typography.dart';
import 'kudu_pressable.dart';

enum KuduButtonVariant {
  primary,
  dark,
  outline,
  soft,
  ghost,
  danger,
  success,
}

enum KuduButtonSize { sm, md, lg }

/// Single reusable button for KuduMart Mobile.
/// Features a tactile press-scale animation and well-rounded pill corners.
class KuduButton extends StatelessWidget {
  final String label;
  final VoidCallback? onPressed;
  final KuduButtonVariant variant;
  final KuduButtonSize size;
  final bool isLoading;
  final bool isFullWidth;
  final IconData? leadingIcon;
  final IconData? trailingIcon;
  final Widget? leadingWidget;
  final double? borderRadius;
  final bool enableHaptics;

  const KuduButton({
    super.key,
    required this.label,
    this.onPressed,
    this.variant = KuduButtonVariant.primary,
    this.size = KuduButtonSize.lg,
    this.isLoading = false,
    this.isFullWidth = true,
    this.leadingIcon,
    this.trailingIcon,
    this.leadingWidget,
    this.borderRadius,
    this.enableHaptics = true,
  });

  double get _height => switch (size) {
        KuduButtonSize.sm => 40,
        KuduButtonSize.md => 48,
        KuduButtonSize.lg => 54,
      };

  double get _fontSize => switch (size) {
        KuduButtonSize.sm => 12.5,
        KuduButtonSize.md => 14,
        KuduButtonSize.lg => 15,
      };

  double get _iconSize => switch (size) {
        KuduButtonSize.sm => 16,
        KuduButtonSize.md => 18,
        KuduButtonSize.lg => 20,
      };

  EdgeInsets get _padding => switch (size) {
        KuduButtonSize.sm => const EdgeInsets.symmetric(horizontal: 16),
        KuduButtonSize.md => const EdgeInsets.symmetric(horizontal: 20),
        KuduButtonSize.lg => const EdgeInsets.symmetric(horizontal: 24),
      };

  Color _backgroundColor(bool enabled) {
    if (!enabled) {
      if (variant == KuduButtonVariant.ghost) return Colors.transparent;
      if (variant == KuduButtonVariant.outline) return KuduColors.surfaceAlt;
      return KuduColors.border;
    }
    return switch (variant) {
      KuduButtonVariant.primary => KuduColors.primary,
      KuduButtonVariant.dark => KuduColors.navy,
      KuduButtonVariant.outline => KuduColors.surface,
      KuduButtonVariant.soft => KuduColors.primarySoft,
      KuduButtonVariant.ghost => Colors.transparent,
      KuduButtonVariant.danger => KuduColors.danger,
      KuduButtonVariant.success => KuduColors.success,
    };
  }

  Color _foregroundColor(bool enabled) {
    if (!enabled) return KuduColors.textLight;
    return switch (variant) {
      KuduButtonVariant.primary => Colors.white,
      KuduButtonVariant.dark => Colors.white,
      KuduButtonVariant.outline => KuduColors.navy,
      KuduButtonVariant.soft => KuduColors.primaryDark,
      KuduButtonVariant.ghost => KuduColors.navy,
      KuduButtonVariant.danger => Colors.white,
      KuduButtonVariant.success => Colors.white,
    };
  }

  Border? _border(bool enabled) {
    if (variant == KuduButtonVariant.outline) {
      return Border.all(
        color: enabled ? KuduColors.border : KuduColors.borderSubtle,
        width: 1.4,
      );
    }
    if (variant == KuduButtonVariant.soft) {
      return Border.all(
        color: enabled ? KuduColors.primaryBorder : KuduColors.borderSubtle,
        width: 1,
      );
    }
    return null;
  }

  @override
  Widget build(BuildContext context) {
    final enabled = !isLoading && onPressed != null;
    final fg = _foregroundColor(enabled);
    final radius = borderRadius ?? KuduRadii.button;

    final body = AnimatedContainer(
      duration: const Duration(milliseconds: 180),
      curve: Curves.easeOut,
      height: _height,
      width: isFullWidth ? double.infinity : null,
      padding: _padding,
      decoration: BoxDecoration(
        color: _backgroundColor(enabled),
        borderRadius: BorderRadius.circular(radius),
        border: _border(enabled),
      ),
      child: Row(
        mainAxisSize: isFullWidth ? MainAxisSize.max : MainAxisSize.min,
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          if (isLoading)
            SizedBox(
              width: 18,
              height: 18,
              child: CircularProgressIndicator(
                strokeWidth: 2.2,
                color: fg,
              ),
            )
          else ...[
            if (leadingWidget != null) ...[
              leadingWidget!,
              const SizedBox(width: 8),
            ] else if (leadingIcon != null) ...[
              Icon(leadingIcon, size: _iconSize, color: fg),
              const SizedBox(width: 8),
            ],
            Flexible(
              child: Text(
                label,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: KuduTypography.labelLarge.copyWith(
                  fontSize: _fontSize,
                  color: fg,
                ),
              ),
            ),
            if (trailingIcon != null) ...[
              const SizedBox(width: 8),
              Icon(trailingIcon, size: _iconSize, color: fg),
            ],
          ],
        ],
      ),
    );

    return KuduPressable(
      onTap: onPressed,
      enabled: enabled,
      enableHaptics: enableHaptics,
      child: body,
    );
  }
}

/// Reusable tactile press-scale circular/rounded icon button.
class KuduIconButton extends StatelessWidget {
  final IconData icon;
  final VoidCallback? onPressed;
  final double size;
  final double iconSize;
  final Color? backgroundColor;
  final Color? iconColor;
  final Color? borderColor;
  final String? tooltip;

  const KuduIconButton({
    super.key,
    required this.icon,
    this.onPressed,
    this.size = 42,
    this.iconSize = 20,
    this.backgroundColor,
    this.iconColor,
    this.borderColor,
    this.tooltip,
  });

  @override
  Widget build(BuildContext context) {
    final btn = KuduPressable(
      onTap: onPressed,
      pressedScale: 0.92,
      child: Container(
        width: size,
        height: size,
        decoration: BoxDecoration(
          color: backgroundColor ?? KuduColors.surface,
          shape: BoxShape.circle,
          border: Border.all(
            color: borderColor ?? KuduColors.border,
            width: 1,
          ),
        ),
        alignment: Alignment.center,
        child: Icon(
          icon,
          size: iconSize,
          color: iconColor ?? KuduColors.ink,
        ),
      ),
    );

    if (tooltip != null) {
      return Tooltip(message: tooltip!, child: btn);
    }
    return btn;
  }
}
