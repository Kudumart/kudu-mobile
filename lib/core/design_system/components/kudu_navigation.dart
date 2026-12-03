import 'package:flutter/material.dart';

/// The single way to open a screen that has no typed go_router route.
///
/// * Always pushes on the ROOT navigator, so pushed screens cover the
///   bottom navigation dock (tabs show the dock, everything else doesn't).
/// * Uses [MaterialPageRoute], which picks up the app-wide page transition
///   from the theme — the same motion as every typed route.
abstract class KuduNav {
  static Future<T?> push<T>(
    BuildContext context,
    Widget page, {
    bool fullscreenDialog = false,
  }) {
    return Navigator.of(context, rootNavigator: true).push<T>(
      MaterialPageRoute<T>(
        builder: (_) => page,
        fullscreenDialog: fullscreenDialog,
      ),
    );
  }

  static Future<T?> replace<T, R>(BuildContext context, Widget page) {
    return Navigator.of(context, rootNavigator: true).pushReplacement<T, R>(
      MaterialPageRoute<T>(builder: (_) => page),
    );
  }
}
