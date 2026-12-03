import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import '../tokens/kudu_colors.dart';
import '../tokens/kudu_spacing.dart';
import '../tokens/kudu_typography.dart';
import 'kudu_button.dart';
import 'kudu_pressable.dart';

// ---------------------------------------------------------------------------
// Section header
// ---------------------------------------------------------------------------

/// Title row used above every content block ("Trending now", "Order items"…).
class KuduSectionHeader extends StatelessWidget {
  final String title;
  final String? eyebrow;
  final String? subtitle;
  final String? actionLabel;
  final VoidCallback? onAction;
  final EdgeInsetsGeometry padding;

  const KuduSectionHeader({
    super.key,
    required this.title,
    this.eyebrow,
    this.subtitle,
    this.actionLabel,
    this.onAction,
    this.padding = EdgeInsets.zero,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: padding,
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.end,
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                if (eyebrow != null) ...[
                  Text(
                    eyebrow!.toUpperCase(),
                    style: KuduTypography.eyebrow.copyWith(fontSize: 10.5),
                  ),
                  const SizedBox(height: 4),
                ],
                Text(title, style: KuduTypography.headlineMedium),
                if (subtitle != null) ...[
                  const SizedBox(height: 2),
                  Text(subtitle!, style: KuduTypography.bodySmall),
                ],
              ],
            ),
          ),
          if (actionLabel != null && onAction != null)
            KuduPressable(
              onTap: onAction,
              child: Padding(
                padding: const EdgeInsets.only(left: 12, bottom: 2),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      actionLabel!,
                      style: KuduTypography.labelMedium.copyWith(
                        color: KuduColors.primaryDark,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    const SizedBox(width: 2),
                    const Icon(Icons.chevron_right_rounded,
                        size: 18, color: KuduColors.primaryDark),
                  ],
                ),
              ),
            ),
        ],
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// Menu groups (profile, settings, store management…)
// ---------------------------------------------------------------------------

/// White rounded card grouping [KuduMenuTile]s with inset dividers.
class KuduMenuGroup extends StatelessWidget {
  final String? title;
  final List<Widget> children;
  final EdgeInsetsGeometry margin;

  const KuduMenuGroup({
    super.key,
    this.title,
    required this.children,
    this.margin = EdgeInsets.zero,
  });

  @override
  Widget build(BuildContext context) {
    final items = <Widget>[];
    for (var i = 0; i < children.length; i++) {
      if (i > 0) {
        items.add(const Divider(
          height: 1,
          indent: 66,
          endIndent: 16,
          color: KuduColors.borderSubtle,
        ));
      }
      items.add(children[i]);
    }
    return Padding(
      padding: margin,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (title != null) ...[
            Padding(
              padding: const EdgeInsets.only(left: 4, bottom: 10),
              child: Text(
                title!.toUpperCase(),
                style: KuduTypography.eyebrow.copyWith(
                  color: KuduColors.muted,
                  fontSize: 10.5,
                ),
              ),
            ),
          ],
          Container(
            decoration: BoxDecoration(
              color: KuduColors.surface,
              borderRadius: KuduRadii.circular(KuduRadii.xl),
              border: Border.all(color: KuduColors.borderSubtle),
            ),
            clipBehavior: Clip.antiAlias,
            child: Column(children: items),
          ),
        ],
      ),
    );
  }
}

/// A single row inside a [KuduMenuGroup].
class KuduMenuTile extends StatelessWidget {
  final IconData? icon;
  final String? svgIcon;
  final String title;
  final String? subtitle;
  final Widget? trailing;
  final VoidCallback? onTap;
  final Color? tint;
  final bool destructive;
  final String? badge;

  const KuduMenuTile({
    super.key,
    this.icon,
    this.svgIcon,
    required this.title,
    this.subtitle,
    this.trailing,
    this.onTap,
    this.tint,
    this.destructive = false,
    this.badge,
  });

  @override
  Widget build(BuildContext context) {
    final accent =
        destructive ? KuduColors.danger : (tint ?? KuduColors.primary);
    final bg = destructive
        ? KuduColors.dangerSoft
        : (tint != null ? tint!.withValues(alpha: 0.12) : KuduColors.primarySoft);

    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap,
        splashColor: KuduColors.primarySoft,
        highlightColor: KuduColors.surfaceMuted,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(14, 13, 14, 13),
          child: Row(
            children: [
              Container(
                width: 38,
                height: 38,
                decoration: BoxDecoration(
                  color: bg,
                  borderRadius: KuduRadii.circular(12),
                ),
                alignment: Alignment.center,
                child: svgIcon != null
                    ? SvgPicture.asset(
                        svgIcon!,
                        width: 18,
                        height: 18,
                        colorFilter: ColorFilter.mode(accent, BlendMode.srcIn),
                      )
                    : Icon(icon ?? Icons.circle_outlined,
                        size: 19, color: accent),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      title,
                      style: KuduTypography.titleMedium.copyWith(
                        color: destructive ? KuduColors.danger : KuduColors.ink,
                      ),
                    ),
                    if (subtitle != null) ...[
                      const SizedBox(height: 1),
                      Text(
                        subtitle!,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: KuduTypography.bodySmall,
                      ),
                    ],
                  ],
                ),
              ),
              if (badge != null) ...[
                Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                  decoration: BoxDecoration(
                    color: KuduColors.primary,
                    borderRadius: BorderRadius.circular(999),
                  ),
                  child: Text(
                    badge!,
                    style: KuduTypography.labelMedium.copyWith(
                      color: Colors.white,
                      fontSize: 10.5,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                ),
                const SizedBox(width: 6),
              ],
              trailing ??
                  (onTap != null && !destructive
                      ? const Icon(Icons.chevron_right_rounded,
                          size: 22, color: KuduColors.textLight)
                      : const SizedBox.shrink()),
            ],
          ),
        ),
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// Illustrated states (empty, success, gated)
// ---------------------------------------------------------------------------

/// Empty / success / info state anchored by one of the 3D clay illustrations.
class KuduIllustratedState extends StatelessWidget {
  final String illustration;
  final String title;
  final String message;
  final String? actionLabel;
  final VoidCallback? onAction;
  final String? secondaryLabel;
  final VoidCallback? onSecondary;
  final double illustrationHeight;
  final bool compact;

  const KuduIllustratedState({
    super.key,
    required this.illustration,
    required this.title,
    required this.message,
    this.actionLabel,
    this.onAction,
    this.secondaryLabel,
    this.onSecondary,
    this.illustrationHeight = 170,
    this.compact = false,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.symmetric(
        horizontal: KuduSpacing.xl,
        vertical: compact ? KuduSpacing.base : KuduSpacing.xxl,
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Stack(
            alignment: Alignment.center,
            children: [
              Container(
                width: illustrationHeight * 1.05,
                height: illustrationHeight * 1.05,
                decoration: const BoxDecoration(
                  shape: BoxShape.circle,
                  gradient: RadialGradient(
                    colors: [KuduColors.primarySoft, Color(0x00FFF0E8)],
                  ),
                ),
              ),
              Image.asset(
                illustration,
                height: illustrationHeight,
                fit: BoxFit.contain,
              ),
            ],
          ),
          SizedBox(height: compact ? 12 : 20),
          Text(
            title,
            textAlign: TextAlign.center,
            style: KuduTypography.headlineLarge,
          ),
          const SizedBox(height: 8),
          ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 320),
            child: Text(
              message,
              textAlign: TextAlign.center,
              style: KuduTypography.bodyMedium,
            ),
          ),
          if (actionLabel != null && onAction != null) ...[
            const SizedBox(height: 24),
            KuduButton(
              label: actionLabel!,
              isFullWidth: false,
              size: KuduButtonSize.md,
              trailingIcon: Icons.arrow_forward_rounded,
              onPressed: onAction,
            ),
          ],
          if (secondaryLabel != null && onSecondary != null) ...[
            const SizedBox(height: 6),
            KuduButton(
              label: secondaryLabel!,
              isFullWidth: false,
              size: KuduButtonSize.sm,
              variant: KuduButtonVariant.ghost,
              onPressed: onSecondary,
            ),
          ],
        ],
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// Feature banner: navy card with an illustration bleeding off the edge
// ---------------------------------------------------------------------------

class KuduFeatureBanner extends StatelessWidget {
  final String eyebrow;
  final String title;
  final String? message;
  final String illustration;
  final String? actionLabel;
  final VoidCallback? onTap;
  final bool light;

  const KuduFeatureBanner({
    super.key,
    required this.eyebrow,
    required this.title,
    required this.illustration,
    this.message,
    this.actionLabel,
    this.onTap,
    this.light = false,
  });

  @override
  Widget build(BuildContext context) {
    final bg = light ? KuduColors.primarySoft : KuduColors.navy;
    final fg = light ? KuduColors.ink : Colors.white;
    final sub = light ? KuduColors.textSecondary : KuduColors.textOnDarkMuted;

    return KuduPressable(
      onTap: onTap,
      pressedScale: 0.98,
      child: Container(
        constraints: const BoxConstraints(minHeight: 150),
        decoration: BoxDecoration(
          color: bg,
          borderRadius: KuduRadii.circular(KuduRadii.xl),
          border: light ? Border.all(color: KuduColors.primaryBorder) : null,
        ),
        clipBehavior: Clip.antiAlias,
        child: Stack(
          children: [
            if (!light)
              Positioned(
                right: -40,
                top: -40,
                child: Container(
                  width: 170,
                  height: 170,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: KuduColors.primary.withValues(alpha: 0.18),
                  ),
                ),
              ),
            Positioned(
              right: -8,
              bottom: -6,
              width: 128,
              height: 128,
              child: Image.asset(illustration, fit: BoxFit.contain),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(18, 18, 124, 16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  KuduEyebrowLabel(eyebrow,
                      color: light ? KuduColors.primaryDark : KuduColors.primaryLight),
                  const SizedBox(height: 6),
                  Text(
                    title,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: KuduTypography.headlineMedium.copyWith(color: fg),
                  ),
                  if (message != null) ...[
                    const SizedBox(height: 4),
                    Text(
                      message!,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: KuduTypography.bodySmall.copyWith(color: sub),
                    ),
                  ],
                  if (actionLabel != null) ...[
                    const SizedBox(height: 14),
                    Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(
                          actionLabel!,
                          style: KuduTypography.labelMedium.copyWith(
                            color: light ? KuduColors.primaryDark : Colors.white,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                        const SizedBox(width: 4),
                        Icon(Icons.arrow_forward_rounded,
                            size: 16,
                            color: light ? KuduColors.primaryDark : Colors.white),
                      ],
                    ),
                  ],
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Tracked uppercase text without the dot (for use on dark cards).
class KuduEyebrowLabel extends StatelessWidget {
  final String text;
  final Color? color;
  const KuduEyebrowLabel(this.text, {super.key, this.color});

  @override
  Widget build(BuildContext context) => Text(
        text.toUpperCase(),
        style: KuduTypography.eyebrow.copyWith(
          color: color ?? KuduColors.primary,
          fontSize: 10.5,
        ),
      );
}

// ---------------------------------------------------------------------------
// Stat tile & key-value rows
// ---------------------------------------------------------------------------

class KuduStatTile extends StatelessWidget {
  final String label;
  final String value;
  final IconData icon;
  final Color? tint;
  final bool dark;

  const KuduStatTile({
    super.key,
    required this.label,
    required this.value,
    required this.icon,
    this.tint,
    this.dark = false,
  });

  @override
  Widget build(BuildContext context) {
    final accent = tint ?? KuduColors.primary;
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: dark ? KuduColors.navy : KuduColors.surface,
        borderRadius: KuduRadii.circular(KuduRadii.lg),
        border: dark ? null : Border.all(color: KuduColors.borderSubtle),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 34,
            height: 34,
            decoration: BoxDecoration(
              color: dark
                  ? Colors.white.withValues(alpha: 0.1)
                  : accent.withValues(alpha: 0.12),
              borderRadius: KuduRadii.circular(10),
            ),
            alignment: Alignment.center,
            child: Icon(icon, size: 18, color: dark ? KuduColors.primaryLight : accent),
          ),
          const SizedBox(height: 12),
          FittedBox(
            fit: BoxFit.scaleDown,
            alignment: Alignment.centerLeft,
            child: Text(
              value,
              style: KuduTypography.headlineLarge.copyWith(
                color: dark ? Colors.white : KuduColors.ink,
              ),
            ),
          ),
          const SizedBox(height: 2),
          Text(
            label,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: KuduTypography.bodySmall.copyWith(
              color: dark ? KuduColors.textOnDarkMuted : KuduColors.muted,
            ),
          ),
        ],
      ),
    );
  }
}

class KuduInfoRow extends StatelessWidget {
  final String label;
  final String value;
  final bool emphasize;
  final Color? valueColor;

  const KuduInfoRow({
    super.key,
    required this.label,
    required this.value,
    this.emphasize = false,
    this.valueColor,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(
            child: Text(
              label,
              style: emphasize
                  ? KuduTypography.titleMedium
                  : KuduTypography.bodyMedium,
            ),
          ),
          const SizedBox(width: 12),
          Flexible(
            child: Text(
              value,
              textAlign: TextAlign.right,
              style: (emphasize
                      ? KuduTypography.titleLarge
                      : KuduTypography.titleMedium)
                  .copyWith(color: valueColor ?? KuduColors.ink),
            ),
          ),
        ],
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// Pill tabs & filter chips
// ---------------------------------------------------------------------------

/// Pill-shaped TabBar used for every in-page tab set (orders, bids, store…).
class KuduTabBar extends StatelessWidget implements PreferredSizeWidget {
  final List<String> tabs;
  final TabController? controller;
  final bool scrollable;
  final EdgeInsetsGeometry margin;
  final ValueChanged<int>? onTap;

  const KuduTabBar({
    super.key,
    required this.tabs,
    this.controller,
    this.scrollable = false,
    this.margin = const EdgeInsets.fromLTRB(20, 4, 20, 10),
    this.onTap,
  });

  @override
  Size get preferredSize => const Size.fromHeight(62);

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: margin,
      child: Container(
        height: 46,
        padding: const EdgeInsets.all(4),
        decoration: BoxDecoration(
          color: KuduColors.surface,
          borderRadius: KuduRadii.circular(KuduRadii.pill),
          border: Border.all(color: KuduColors.borderSubtle),
        ),
        child: TabBar(
          controller: controller,
          isScrollable: scrollable,
          tabAlignment: scrollable ? TabAlignment.start : TabAlignment.fill,
          onTap: onTap,
          dividerColor: Colors.transparent,
          indicatorSize: TabBarIndicatorSize.tab,
          splashBorderRadius: KuduRadii.circular(KuduRadii.pill),
          indicator: BoxDecoration(
            color: KuduColors.navy,
            borderRadius: KuduRadii.circular(KuduRadii.pill),
          ),
          labelColor: Colors.white,
          unselectedLabelColor: KuduColors.textSecondary,
          labelStyle: KuduTypography.labelMedium.copyWith(
            fontWeight: FontWeight.w700,
          ),
          unselectedLabelStyle: KuduTypography.labelMedium,
          labelPadding: const EdgeInsets.symmetric(horizontal: 14),
          tabs: [for (final t in tabs) Tab(text: t, height: 38)],
        ),
      ),
    );
  }
}

class KuduChip extends StatelessWidget {
  final String label;
  final bool selected;
  final VoidCallback? onTap;
  final IconData? icon;

  const KuduChip({
    super.key,
    required this.label,
    this.selected = false,
    this.onTap,
    this.icon,
  });

  @override
  Widget build(BuildContext context) {
    return KuduPressable(
      onTap: onTap,
      pressedScale: 0.95,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 180),
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 9),
        decoration: BoxDecoration(
          color: selected ? KuduColors.navy : KuduColors.surface,
          borderRadius: KuduRadii.circular(KuduRadii.pill),
          border: Border.all(
            color: selected ? KuduColors.navy : KuduColors.border,
          ),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            if (icon != null) ...[
              Icon(icon,
                  size: 15,
                  color: selected ? Colors.white : KuduColors.textSecondary),
              const SizedBox(width: 6),
            ],
            Text(
              label,
              style: KuduTypography.labelMedium.copyWith(
                color: selected ? Colors.white : KuduColors.textSecondary,
                fontWeight: selected ? FontWeight.w700 : FontWeight.w600,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// Search field (pill, white) used on every list/search screen
// ---------------------------------------------------------------------------

class KuduSearchField extends StatelessWidget {
  final TextEditingController? controller;
  final String hint;
  final ValueChanged<String>? onChanged;
  final ValueChanged<String>? onSubmitted;
  final VoidCallback? onTap;
  final bool readOnly;
  final bool autofocus;
  final Widget? trailing;
  final FocusNode? focusNode;

  const KuduSearchField({
    super.key,
    this.controller,
    this.hint = 'Search',
    this.onChanged,
    this.onSubmitted,
    this.onTap,
    this.readOnly = false,
    this.autofocus = false,
    this.trailing,
    this.focusNode,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 50,
      decoration: BoxDecoration(
        color: KuduColors.surface,
        borderRadius: KuduRadii.circular(KuduRadii.pill),
        border: Border.all(color: KuduColors.border),
      ),
      padding: const EdgeInsets.only(left: 16, right: 6),
      child: Row(
        children: [
          const Icon(Icons.search_rounded, size: 21, color: KuduColors.muted),
          const SizedBox(width: 10),
          Expanded(
            child: TextField(
              controller: controller,
              focusNode: focusNode,
              readOnly: readOnly,
              autofocus: autofocus,
              onTap: onTap,
              onChanged: onChanged,
              onSubmitted: onSubmitted,
              textInputAction: TextInputAction.search,
              style: KuduTypography.bodyLarge.copyWith(
                color: KuduColors.ink,
                fontSize: 14.5,
              ),
              decoration: InputDecoration(
                hintText: hint,
                isDense: true,
                filled: false,
                border: InputBorder.none,
                enabledBorder: InputBorder.none,
                focusedBorder: InputBorder.none,
                contentPadding: EdgeInsets.zero,
                hintStyle: KuduTypography.bodyMedium.copyWith(
                  color: KuduColors.muted,
                  fontSize: 14.5,
                ),
              ),
            ),
          ),
          if (trailing != null) trailing!,
        ],
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// Status pill mapping for orders / bids / installments
// ---------------------------------------------------------------------------

class KuduStatusPill extends StatelessWidget {
  final String status;
  const KuduStatusPill(this.status, {super.key});

  static (Color, Color) toneFor(String status) {
    final s = status.toLowerCase();
    if (s.contains('deliver') ||
        s.contains('complete') ||
        s.contains('paid') ||
        s.contains('success') ||
        s.contains('active') ||
        s.contains('accept') ||
        s.contains('won') ||
        s.contains('approved')) {
      return (KuduColors.successSoft, KuduColors.success);
    }
    if (s.contains('cancel') ||
        s.contains('fail') ||
        s.contains('reject') ||
        s.contains('declin') ||
        s.contains('expired') ||
        s.contains('lost')) {
      return (KuduColors.dangerSoft, KuduColors.danger);
    }
    if (s.contains('ship') || s.contains('transit') || s.contains('process')) {
      return (KuduColors.infoSoft, KuduColors.info);
    }
    if (s.contains('pend') || s.contains('await') || s.contains('counter')) {
      return (KuduColors.warningSoft, const Color(0xFF9A6700));
    }
    return (KuduColors.surfaceMuted, KuduColors.textSecondary);
  }

  @override
  Widget build(BuildContext context) {
    final (bg, fg) = toneFor(status);
    final label = status.isEmpty
        ? '—'
        : status[0].toUpperCase() + status.substring(1).replaceAll('_', ' ');
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: KuduRadii.circular(KuduRadii.pill),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 6,
            height: 6,
            decoration: BoxDecoration(color: fg, shape: BoxShape.circle),
          ),
          const SizedBox(width: 6),
          Text(
            label,
            style: KuduTypography.labelMedium.copyWith(
              color: fg,
              fontSize: 11,
              fontWeight: FontWeight.w700,
            ),
          ),
        ],
      ),
    );
  }
}

/// Sticky bottom action area (checkout, place bid, save…). White, top hairline,
/// safe-area aware.
class KuduBottomBar extends StatelessWidget {
  final Widget child;
  const KuduBottomBar({super.key, required this.child});

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: const BoxDecoration(
        color: KuduColors.surface,
        border: Border(top: BorderSide(color: KuduColors.borderSubtle)),
      ),
      child: SafeArea(
        top: false,
        minimum: const EdgeInsets.only(bottom: 12),
        child: Padding(
          padding: const EdgeInsets.fromLTRB(20, 12, 20, 0),
          child: child,
        ),
      ),
    );
  }
}

/// Centred loader used for full-page loading states.
class KuduLoader extends StatelessWidget {
  final String? message;
  const KuduLoader({super.key, this.message});

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          const SizedBox(
            width: 28,
            height: 28,
            child: CircularProgressIndicator(
              strokeWidth: 2.6,
              color: KuduColors.primary,
            ),
          ),
          if (message != null) ...[
            const SizedBox(height: 14),
            Text(message!, style: KuduTypography.bodySmall),
          ],
        ],
      ),
    );
  }
}
