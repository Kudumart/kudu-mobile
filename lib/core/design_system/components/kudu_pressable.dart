import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

/// Reusable tactile press-scale wrapper used by KuduButton, KuduIconButton,
/// and interactive KuduCards. Scales smoothly on press with optional haptics.
class KuduPressable extends StatefulWidget {
  final Widget child;
  final VoidCallback? onTap;
  final double pressedScale;
  final Duration duration;
  final bool enableHaptics;
  final bool enabled;

  const KuduPressable({
    super.key,
    required this.child,
    this.onTap,
    this.pressedScale = 0.96,
    this.duration = const Duration(milliseconds: 120),
    this.enableHaptics = true,
    this.enabled = true,
  });

  @override
  State<KuduPressable> createState() => _KuduPressableState();
}

class _KuduPressableState extends State<KuduPressable> {
  bool _isPressed = false;

  bool get _interactive => widget.enabled && widget.onTap != null;

  void _setPressed(bool value) {
    if (!_interactive || _isPressed == value) return;
    setState(() => _isPressed = value);
  }

  void _handleTap() {
    if (!_interactive) return;
    if (widget.enableHaptics) {
      HapticFeedback.lightImpact();
    }
    widget.onTap?.call();
  }

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTapDown: (_) => _setPressed(true),
      onTapUp: (_) => _setPressed(false),
      onTapCancel: () => _setPressed(false),
      onTap: _interactive ? _handleTap : null,
      child: AnimatedScale(
        scale: _isPressed ? widget.pressedScale : 1.0,
        duration: widget.duration,
        curve: Curves.easeOutCubic,
        child: widget.child,
      ),
    );
  }
}
