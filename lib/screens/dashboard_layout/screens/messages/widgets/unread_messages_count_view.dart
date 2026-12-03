part of '../screen.dart';

class _UnreadMessagesCountView extends StatelessWidget {
  final int unread;
  const _UnreadMessagesCountView(this.unread);

  @override
  Widget build(BuildContext context) {
    return Container(
      constraints: const BoxConstraints(minWidth: 20),
      height: 20,
      padding: const EdgeInsets.symmetric(horizontal: 6),
      alignment: Alignment.center,
      decoration: BoxDecoration(
        color: KuduColors.primary,
        borderRadius: BorderRadius.circular(999),
      ),
      child: Text(
        unread > 9 ? "9+" : "$unread",
        style: KuduTypography.labelMedium.copyWith(
          color: Colors.white,
          fontSize: 10.5,
          fontWeight: FontWeight.w800,
          height: 1,
        ),
      ),
    );
  }
}
