part of 'overlay.dart';

class _OverlayBackground extends StatelessWidget {
  final Widget child;
  final bool absorbPointer;
  final Function()? close;
  const _OverlayBackground(
      {required this.absorbPointer, required this.child, this.close});

  @override
  Widget build(BuildContext context) {
    return AbsorbPointer(
      absorbing: absorbPointer,
      child: GestureDetector(
        onTap: close,
        child: Material(
          color: KuduColors.scrim,
          child: Center(
            child: TweenAnimationBuilder<double>(
              tween: Tween(begin: 0.94, end: 1),
              duration: const Duration(milliseconds: 220),
              curve: Curves.easeOutBack,
              builder: (_, v, c) => Transform.scale(scale: v, child: c),
              child: child,
            ),
          ),
        ),
      ),
    );
  }
}

class _OverlayDialogShape extends StatelessWidget {
  final Widget child;
  const _OverlayDialogShape({required this.child});

  @override
  Widget build(BuildContext context) {
    return Center(
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 380),
        child: Container(
          margin: const EdgeInsets.symmetric(horizontal: 24),
          padding: const EdgeInsets.fromLTRB(22, 26, 22, 20),
          decoration: BoxDecoration(
            color: KuduColors.surface,
            borderRadius: KuduRadii.circular(KuduRadii.xl),
            boxShadow: KuduShadows.elevated,
          ),
          child: GestureDetector(onTap: () {}, child: child),
        ),
      ),
    );
  }
}

/// Shared body for all overlay dialogs: tinted icon badge, title, message,
/// then actions.
class _DialogBody extends StatelessWidget {
  final IconData icon;
  final Color tint;
  final String title;
  final String info;
  final List<Widget> actions;

  const _DialogBody({
    required this.icon,
    required this.tint,
    required this.title,
    required this.info,
    this.actions = const [],
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: 64,
          height: 64,
          decoration: BoxDecoration(
            color: tint.withValues(alpha: 0.12),
            shape: BoxShape.circle,
          ),
          child: Icon(icon, size: 30, color: tint),
        ),
        const SizedBox(height: 16),
        Text(title,
            textAlign: TextAlign.center, style: KuduTypography.headlineMedium),
        const SizedBox(height: 6),
        Text(info, textAlign: TextAlign.center, style: KuduTypography.bodyMedium),
        if (actions.isNotEmpty) ...[
          const SizedBox(height: 22),
          Row(
            children: [
              for (var i = 0; i < actions.length; i++) ...[
                if (i > 0) const SizedBox(width: 10),
                Expanded(child: actions[i]),
              ],
            ],
          ),
        ],
      ],
    );
  }
}
