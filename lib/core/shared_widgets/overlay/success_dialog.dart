part of 'overlay.dart';

class _CustomSuccessDialog extends StatelessWidget {
  final String? title;
  final String info;
  final Function() onPressedOkayButton;
  final String? okayButtonText;
  const _CustomSuccessDialog({
    this.title,
    required this.info,
    required this.onPressedOkayButton,
    this.okayButtonText,
  });

  @override
  Widget build(BuildContext context) {
    return _DialogBody(
      icon: Icons.check_rounded,
      tint: KuduColors.success,
      title: title ?? "Done",
      info: info,
      actions: [
        KuduButton(
          label: okayButtonText ?? "Okay",
          size: KuduButtonSize.md,
          onPressed: onPressedOkayButton,
        ),
      ],
    );
  }
}
