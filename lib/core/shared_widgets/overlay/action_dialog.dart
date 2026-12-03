part of 'overlay.dart';

class _CustomActionDialog extends StatelessWidget {
  final String title;
  final String info;
  final Function() onPressedOkayButton;
  final Function() onPressedCancelButton;
  final String? okayButtonText;
  const _CustomActionDialog({
    required this.title,
    required this.info,
    required this.onPressedCancelButton,
    required this.onPressedOkayButton,
    this.okayButtonText,
  });

  @override
  Widget build(BuildContext context) {
    return _DialogBody(
      icon: Icons.help_outline_rounded,
      tint: KuduColors.primary,
      title: title,
      info: info,
      actions: [
        KuduButton(
          label: "Cancel",
          size: KuduButtonSize.md,
          variant: KuduButtonVariant.outline,
          onPressed: onPressedCancelButton,
        ),
        KuduButton(
          label: okayButtonText ?? "Okay",
          size: KuduButtonSize.md,
          onPressed: onPressedOkayButton,
        ),
      ],
    );
  }
}
