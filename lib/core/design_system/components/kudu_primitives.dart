import 'package:flutter/material.dart';
import '../tokens/kudu_colors.dart';
import '../tokens/kudu_spacing.dart';
import '../tokens/kudu_typography.dart';
import 'kudu_button.dart';
import 'kudu_pressable.dart';

/// Unified surface card matching Kudumart_next's crisp white bordered card.
class KuduCard extends StatelessWidget {
  final Widget child;
  final EdgeInsetsGeometry? padding;
  final Color? color;
  final Color? borderColor;
  final double borderRadius;
  final bool elevated;
  final VoidCallback? onTap;

  const KuduCard({
    super.key,
    required this.child,
    this.padding,
    this.color,
    this.borderColor,
    this.borderRadius = KuduRadii.lg,
    this.elevated = false,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final container = Container(
      padding: padding ?? const EdgeInsets.all(KuduSpacing.base),
      decoration: BoxDecoration(
        color: color ?? KuduColors.surface,
        borderRadius: KuduRadii.circular(borderRadius),
        border: Border.all(
          color: borderColor ?? KuduColors.borderSubtle,
          width: 1,
        ),
        boxShadow: elevated ? KuduShadows.card : null,
      ),
      child: child,
    );

    if (onTap != null) {
      return KuduPressable(
        onTap: onTap,
        pressedScale: 0.98,
        child: container,
      );
    }
    return container;
  }
}

enum KuduBadgeTone { primary, navy, neutral, success, warning, danger, light }

/// Compact pill badge matching Kudumart_next badges.
class KuduBadge extends StatelessWidget {
  final String label;
  final KuduBadgeTone tone;
  final IconData? icon;

  const KuduBadge({
    super.key,
    required this.label,
    this.tone = KuduBadgeTone.neutral,
    this.icon,
  });

  (Color bg, Color fg) get _palette => switch (tone) {
        KuduBadgeTone.primary => (KuduColors.primarySoft, KuduColors.primaryDark),
        KuduBadgeTone.navy => (KuduColors.navy, Colors.white),
        KuduBadgeTone.neutral => (KuduColors.surfaceMuted, KuduColors.textSecondary),
        KuduBadgeTone.success => (KuduColors.successSoft, KuduColors.success),
        KuduBadgeTone.warning => (KuduColors.warningSoft, const Color(0xFF9A6700)),
        KuduBadgeTone.danger => (KuduColors.dangerSoft, KuduColors.danger),
        KuduBadgeTone.light => (Colors.white, KuduColors.ink),
      };

  @override
  Widget build(BuildContext context) {
    final (bg, fg) = _palette;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: KuduRadii.circular(KuduRadii.pill),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (icon != null) ...[
            Icon(icon, size: 13, color: fg),
            const SizedBox(width: 5),
          ],
          Text(
            label,
            style: KuduTypography.labelMedium.copyWith(
              fontSize: 11,
              fontWeight: FontWeight.w700,
              color: fg,
            ),
          ),
        ],
      ),
    );
  }
}

/// Editorial eyebrow label (orange dot + tracked uppercase text).
class KuduEyebrow extends StatelessWidget {
  final String text;
  final Color? color;
  final bool showDot;

  const KuduEyebrow(
    this.text, {
    super.key,
    this.color,
    this.showDot = true,
  });

  @override
  Widget build(BuildContext context) {
    final effectiveColor = color ?? KuduColors.primary;
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        if (showDot) ...[
          Container(
            width: 7,
            height: 7,
            decoration: BoxDecoration(
              color: effectiveColor,
              shape: BoxShape.circle,
            ),
          ),
          const SizedBox(width: 8),
        ],
        Text(
          text.toUpperCase(),
          style: KuduTypography.eyebrow.copyWith(color: effectiveColor),
        ),
      ],
    );
  }
}

/// Unified empty state matching Kudumart_next's EmptyState component.
class KuduEmptyState extends StatelessWidget {
  final IconData icon;
  final String title;
  final String description;
  final String? actionLabel;
  final VoidCallback? onAction;

  const KuduEmptyState({
    super.key,
    required this.icon,
    required this.title,
    required this.description,
    this.actionLabel,
    this.onAction,
  });

  @override
  Widget build(BuildContext context) {
    return KuduCard(
      padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 36),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 60,
            height: 60,
            decoration: const BoxDecoration(
              color: KuduColors.primarySoft,
              shape: BoxShape.circle,
            ),
            alignment: Alignment.center,
            child: Icon(icon, size: 28, color: KuduColors.primary),
          ),
          const SizedBox(height: 16),
          Text(
            title,
            textAlign: TextAlign.center,
            style: KuduTypography.headlineMedium,
          ),
          const SizedBox(height: 6),
          Text(
            description,
            textAlign: TextAlign.center,
            style: KuduTypography.bodyMedium,
          ),
          if (actionLabel != null && onAction != null) ...[
            const SizedBox(height: 20),
            KuduButton(
              label: actionLabel!,
              isFullWidth: false,
              size: KuduButtonSize.md,
              onPressed: onAction,
            ),
          ],
        ],
      ),
    );
  }
}

enum KuduToastType { info, success, error, warning }

/// The app's single toast: a navy pill that slides down from the top with a
/// coloured status icon. One at a time; tap or swipe up to dismiss.
abstract class KuduToast {
  static OverlayEntry? _current;
  static GlobalKey<_KuduToastViewState>? _currentKey;

  static void show(
    BuildContext context,
    String message, {
    KuduToastType type = KuduToastType.info,
    Duration duration = const Duration(milliseconds: 3200),
  }) {
    if (!context.mounted) return;
    final OverlayState? overlay;
    try {
      overlay = Overlay.maybeOf(context, rootOverlay: true);
    } catch (_) {
      return;
    }
    if (overlay == null) return;
    _remove();
    final key = GlobalKey<_KuduToastViewState>();
    late final OverlayEntry entry;
    entry = OverlayEntry(
      builder: (_) => _KuduToastView(
        key: key,
        message: message,
        type: type,
        duration: duration,
        onDismissed: () {
          if (_current == entry) _remove();
        },
      ),
    );
    _current = entry;
    _currentKey = key;
    overlay.insert(entry);
  }

  static void _remove() {
    _current?.remove();
    _current = null;
    _currentKey = null;
  }

  /// Animates the current toast away (e.g. when navigating).
  static void dismiss() => _currentKey?.currentState?._hide();
}

class _KuduToastView extends StatefulWidget {
  final String message;
  final KuduToastType type;
  final Duration duration;
  final VoidCallback onDismissed;

  const _KuduToastView({
    super.key,
    required this.message,
    required this.type,
    required this.duration,
    required this.onDismissed,
  });

  @override
  State<_KuduToastView> createState() => _KuduToastViewState();
}

class _KuduToastViewState extends State<_KuduToastView>
    with SingleTickerProviderStateMixin {
  late final AnimationController _c = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 320),
    reverseDuration: const Duration(milliseconds: 220),
  );
  bool _hiding = false;

  @override
  void initState() {
    super.initState();
    _c.forward();
    Future.delayed(widget.duration, _hide);
  }

  Future<void> _hide() async {
    if (_hiding || !mounted) return;
    _hiding = true;
    await _c.reverse();
    widget.onDismissed();
  }

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  (Color, IconData) get _style => switch (widget.type) {
        KuduToastType.success => (KuduColors.success, Icons.check_rounded),
        KuduToastType.error => (KuduColors.danger, Icons.priority_high_rounded),
        KuduToastType.warning => (KuduColors.warning, Icons.info_outline_rounded),
        KuduToastType.info => (KuduColors.primary, Icons.notifications_none_rounded),
      };

  @override
  Widget build(BuildContext context) {
    final (accent, icon) = _style;
    final top = MediaQuery.paddingOf(context).top;
    final curved = CurvedAnimation(
        parent: _c, curve: Curves.easeOutBack, reverseCurve: Curves.easeIn);
    return Positioned(
      top: top + 10,
      left: 16,
      right: 16,
      child: SlideTransition(
        position: Tween(begin: const Offset(0, -1.4), end: Offset.zero)
            .animate(curved),
        child: FadeTransition(
          opacity: _c,
          child: GestureDetector(
            onTap: _hide,
            onVerticalDragEnd: (d) {
              if ((d.primaryVelocity ?? 0) < 0) _hide();
            },
            child: Material(
              color: Colors.transparent,
              child: Center(
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 480),
                  child: Container(
                    padding: const EdgeInsets.fromLTRB(10, 10, 16, 10),
                    decoration: BoxDecoration(
                      color: KuduColors.navy,
                      borderRadius: BorderRadius.circular(22),
                      border: Border.all(
                          color: Colors.white.withValues(alpha: 0.08)),
                      boxShadow: [
                        BoxShadow(
                          color: KuduColors.navyDark.withValues(alpha: 0.3),
                          blurRadius: 24,
                          offset: const Offset(0, 10),
                        ),
                      ],
                    ),
                    child: Row(
                      children: [
                        Container(
                          width: 32,
                          height: 32,
                          decoration: BoxDecoration(
                            color: accent,
                            shape: BoxShape.circle,
                          ),
                          child: Icon(icon, size: 18, color: Colors.white),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Text(
                            widget.message,
                            maxLines: 3,
                            overflow: TextOverflow.ellipsis,
                            style: KuduTypography.labelMedium.copyWith(
                              color: Colors.white,
                              fontSize: 13.5,
                              fontWeight: FontWeight.w600,
                              height: 1.35,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// Small inline spinner for buttons and steppers.
class KuduSpinner extends StatelessWidget {
  final double size;
  final Color color;
  final double stroke;
  const KuduSpinner(
      {super.key,
      this.size = 18,
      this.color = KuduColors.primary,
      this.stroke = 2.2});

  @override
  Widget build(BuildContext context) => SizedBox(
        width: size,
        height: size,
        child: CircularProgressIndicator(strokeWidth: stroke, color: color),
      );
}
