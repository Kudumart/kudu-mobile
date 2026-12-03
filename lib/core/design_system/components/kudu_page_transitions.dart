import 'package:flutter/material.dart';

/// App-wide page motion (Android/Linux/Windows; iOS uses the native
/// Cupertino transition for its edge swipe-back).
///
/// Kept deliberately cheap so both push and back stay at 60/120fps:
/// * incoming page slides fully in from the right — no opacity layer;
/// * the page underneath drifts 25% left (parallax) under a light scrim —
///   no scaling, which used to force the heavy Home tab to re-render each
///   frame and made going back feel janky;
/// * the same curve drives both directions, so back is the exact mirror of
///   forward instead of a different, snappier curve.
class KuduPageTransitionsBuilder extends PageTransitionsBuilder {
  const KuduPageTransitionsBuilder();

  @override
  Duration get transitionDuration => const Duration(milliseconds: 340);

  @override
  Duration get reverseTransitionDuration => const Duration(milliseconds: 300);

  @override
  Widget buildTransitions<T>(
    PageRoute<T> route,
    BuildContext context,
    Animation<double> animation,
    Animation<double> secondaryAnimation,
    Widget child,
  ) {
    const curve = Curves.easeOutCubic;

    final slideIn = Tween<Offset>(
      begin: const Offset(1.0, 0.0),
      end: Offset.zero,
    ).animate(CurvedAnimation(parent: animation, curve: curve));

    final slideOut = Tween<Offset>(
      begin: Offset.zero,
      end: const Offset(-0.25, 0.0),
    ).animate(CurvedAnimation(parent: secondaryAnimation, curve: curve));

    return SlideTransition(
      position: slideOut,
      child: _ScrimOverlay(
        animation: secondaryAnimation,
        child: SlideTransition(
          position: slideIn,
          child: DecoratedBox(
            // Soft leading-edge shadow so the incoming page reads as a sheet
            // sliding over the previous one.
            decoration: const BoxDecoration(
              boxShadow: [
                BoxShadow(
                  color: Color(0x1A172642),
                  blurRadius: 18,
                  offset: Offset(-6, 0),
                ),
              ],
            ),
            child: child,
          ),
        ),
      ),
    );
  }
}

/// Dims the covered page slightly while another page slides over it.
class _ScrimOverlay extends AnimatedWidget {
  final Widget child;
  const _ScrimOverlay({required Animation<double> animation, required this.child})
      : super(listenable: animation);

  @override
  Widget build(BuildContext context) {
    final t = (listenable as Animation<double>).value;
    // Constant tree shape (no early return) so the covered page keeps its
    // element and state when the overlay appears or disappears.
    return Stack(
      fit: StackFit.passthrough,
      children: [
        child,
        Positioned.fill(
          child: IgnorePointer(
            child: ColoredBox(color: Color.fromRGBO(23, 38, 66, 0.10 * t)),
          ),
        ),
      ],
    );
  }
}
