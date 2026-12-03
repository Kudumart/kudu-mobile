part of 'overlay.dart';

class _CustomInfoDialog extends StatelessWidget {
  final String title;
  final String info;
  const _CustomInfoDialog({
    required this.title,
    required this.info,
  });

  @override
  Widget build(BuildContext context) {
    return _DialogBody(
      icon: Icons.info_outline_rounded,
      tint: KuduColors.info,
      title: title,
      info: info,
    );
  }
}
