import 'package:flutter/material.dart';
import 'package:kudu/core/design_system/design_system.dart';

/// Legacy alias — renders the unified round [KuduBackButton].
class AppBackButton extends StatelessWidget {
  final Function()? onPressed;
  const AppBackButton({this.onPressed, super.key});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(left: 12),
      child: Center(
        child: KuduBackButton(
          onPressed: onPressed == null ? null : () => onPressed!(),
        ),
      ),
    );
  }
}
