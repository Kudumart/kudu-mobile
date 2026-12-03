part of 'overlay.dart';

class _CustomErrorDialog extends StatelessWidget {
  final String? title;
  final String info;
  final Function()? onPressedOkayButton;
  final String? okayButtonText;
  const _CustomErrorDialog(
      {this.title,
      required this.info,
      this.onPressedOkayButton,
      this.okayButtonText});

  @override
  Widget build(BuildContext context) {
    return _DialogBody(
      icon: Icons.error_outline_rounded,
      tint: KuduColors.danger,
      title: title ?? "Something went wrong",
      info: info,
      actions: [
        KuduButton(
          label: okayButtonText ?? "Okay",
          size: KuduButtonSize.md,
          variant: KuduButtonVariant.dark,
          onPressed: onPressedOkayButton,
        ),
      ],
    );
  }
}
