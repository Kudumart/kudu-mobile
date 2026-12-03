import 'package:flutter/material.dart';
import 'package:kudu/core/design_system/design_system.dart';

/// Sticky primary action at the bottom of a screen (legacy name).
class ElevatedButtonAsButtonNavBar extends StatelessWidget {
  final String text;
  final Function() onPressed;
  const ElevatedButtonAsButtonNavBar(
      {required this.text, required this.onPressed, super.key});

  @override
  Widget build(BuildContext context) {
    return KuduBottomBar(
      child: KuduButton(label: text, onPressed: onPressed),
    );
  }
}
