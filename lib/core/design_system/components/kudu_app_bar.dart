import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:go_router/go_router.dart';
import '../tokens/kudu_colors.dart';
import '../tokens/kudu_spacing.dart';
import '../tokens/kudu_typography.dart';
import 'kudu_button.dart';

/// The one back button used on every pushed screen: a round white chip with
/// a hairline border. Pops the current route, or returns home when there is
/// nothing to pop (e.g. the screen was opened from a deep link).
class KuduBackButton extends StatelessWidget {
  final VoidCallback? onPressed;
  final bool onDark;
  final IconData icon;

  const KuduBackButton({
    super.key,
    this.onPressed,
    this.onDark = false,
    this.icon = Icons.arrow_back_rounded,
  });

  static void defaultBack(BuildContext context) {
    final navigator = Navigator.of(context);
    if (navigator.canPop()) {
      navigator.pop();
    } else {
      GoRouter.maybeOf(context)?.go('/home');
    }
  }

  @override
  Widget build(BuildContext context) {
    return KuduIconButton(
      icon: icon,
      size: 42,
      iconSize: 20,
      backgroundColor:
          onDark ? Colors.white.withValues(alpha: 0.16) : KuduColors.surface,
      borderColor:
          onDark ? Colors.white.withValues(alpha: 0.22) : KuduColors.border,
      iconColor: onDark ? Colors.white : KuduColors.ink,
      tooltip: 'Back',
      onPressed: onPressed ?? () => defaultBack(context),
    );
  }
}

/// Unified app bar for every screen in the app.
///
/// * Pushed screens: round back chip + left-aligned title (+ optional subtitle).
/// * Tab roots ([isRoot]): no back chip, larger title with an optional eyebrow.
///
/// Always sits on the cream canvas with no elevation so pages read as one
/// continuous surface; pass [backgroundColor] for white pages.
class KuduAppBar extends StatelessWidget implements PreferredSizeWidget {
  final String? title;
  final String? subtitle;
  final String? eyebrow;
  final Widget? titleWidget;
  final List<Widget>? actions;
  final bool? showBack;
  final VoidCallback? onBack;
  final Color? backgroundColor;
  final bool isRoot;
  final bool onDark;
  final PreferredSizeWidget? bottom;

  const KuduAppBar({
    super.key,
    this.title,
    this.subtitle,
    this.eyebrow,
    this.titleWidget,
    this.actions,
    this.showBack,
    this.onBack,
    this.backgroundColor,
    this.isRoot = false,
    this.onDark = false,
    this.bottom,
  });

  /// Larger header for bottom-nav tab roots (Home, Chat, Cart, Store, Profile).
  const KuduAppBar.root({
    super.key,
    required String this.title,
    this.eyebrow,
    this.subtitle,
    this.actions,
    this.backgroundColor,
    this.bottom,
  })  : isRoot = true,
        titleWidget = null,
        showBack = false,
        onBack = null,
        onDark = false;

  double get _toolbarHeight => isRoot ? (eyebrow != null ? 84 : 72) : 64;

  @override
  Size get preferredSize =>
      Size.fromHeight(_toolbarHeight + (bottom?.preferredSize.height ?? 0));

  @override
  Widget build(BuildContext context) {
    final canPop = Navigator.of(context).canPop();
    final showBackChip = showBack ?? (!isRoot && canPop);
    final fg = onDark ? Colors.white : KuduColors.ink;

    Widget? heading = titleWidget;
    if (heading == null && title != null) {
      heading = Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (eyebrow != null) ...[
            KuduEyebrowText(eyebrow!),
            const SizedBox(height: 4),
          ],
          Text(
            title!,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: (isRoot
                    ? KuduTypography.displayMedium.copyWith(fontSize: 26)
                    : KuduTypography.headlineMedium)
                .copyWith(color: fg),
          ),
          if (subtitle != null) ...[
            const SizedBox(height: 2),
            Text(
              subtitle!,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: KuduTypography.bodySmall.copyWith(
                color: onDark ? KuduColors.textOnDarkMuted : KuduColors.muted,
              ),
            ),
          ],
        ],
      );
    }

    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: onDark ? SystemUiOverlayStyle.light : SystemUiOverlayStyle.dark,
      child: Material(
        color: backgroundColor ?? KuduColors.cream,
        child: SafeArea(
          bottom: false,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              SizedBox(
                height: _toolbarHeight,
                child: Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: KuduSpacing.screenX - 4,
                  ),
                  child: Row(
                    children: [
                      if (showBackChip) ...[
                        KuduBackButton(onPressed: onBack, onDark: onDark),
                        const SizedBox(width: 12),
                      ] else
                        const SizedBox(width: 4),
                      Expanded(child: heading ?? const SizedBox.shrink()),
                      if (actions != null)
                        for (final action in actions!) ...[
                          const SizedBox(width: 8),
                          action,
                        ],
                    ],
                  ),
                ),
              ),
              if (bottom != null) bottom!,
            ],
          ),
        ),
      ),
    );
  }
}

/// Small orange tracked label used above titles.
class KuduEyebrowText extends StatelessWidget {
  final String text;
  final Color? color;
  const KuduEyebrowText(this.text, {super.key, this.color});

  @override
  Widget build(BuildContext context) {
    return Text(
      text.toUpperCase(),
      style: KuduTypography.eyebrow.copyWith(
        color: color ?? KuduColors.primary,
        fontSize: 10.5,
      ),
    );
  }
}

/// Round action chip for app bars (notifications, search, filters…).
/// Shows an optional orange count badge.
class KuduAppBarAction extends StatelessWidget {
  final IconData icon;
  final VoidCallback? onPressed;
  final int badgeCount;
  final String? tooltip;
  final bool onDark;

  const KuduAppBarAction({
    super.key,
    required this.icon,
    this.onPressed,
    this.badgeCount = 0,
    this.tooltip,
    this.onDark = false,
  });

  @override
  Widget build(BuildContext context) {
    return Stack(
      clipBehavior: Clip.none,
      children: [
        KuduIconButton(
          icon: icon,
          size: 42,
          iconSize: 20,
          tooltip: tooltip,
          backgroundColor:
              onDark ? Colors.white.withValues(alpha: 0.16) : KuduColors.surface,
          borderColor:
              onDark ? Colors.white.withValues(alpha: 0.22) : KuduColors.border,
          iconColor: onDark ? Colors.white : KuduColors.ink,
          onPressed: onPressed,
        ),
        if (badgeCount > 0)
          Positioned(
            right: -2,
            top: -2,
            child: Container(
              constraints: const BoxConstraints(minWidth: 18),
              height: 18,
              padding: const EdgeInsets.symmetric(horizontal: 5),
              decoration: BoxDecoration(
                color: KuduColors.primary,
                borderRadius: BorderRadius.circular(999),
                border: Border.all(
                    color: onDark ? KuduColors.navy : KuduColors.cream,
                    width: 2),
              ),
              alignment: Alignment.center,
              child: Text(
                badgeCount > 99 ? '99+' : '$badgeCount',
                style: KuduTypography.labelMedium.copyWith(
                  fontSize: 9.5,
                  fontWeight: FontWeight.w800,
                  color: Colors.white,
                  height: 1,
                ),
              ),
            ),
          ),
      ],
    );
  }
}
