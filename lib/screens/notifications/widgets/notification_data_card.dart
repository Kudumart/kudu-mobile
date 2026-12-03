part of '../screen.dart';

class _NotificationDataCard extends StatelessWidget {
  final NotificationData data;
  const _NotificationDataCard(this.data);

  (IconData, Color) get _visual {
    final t = '${data.title} ${data.content}'.toLowerCase();
    if (t.contains('bid') || t.contains('auction')) {
      return (Icons.gavel_rounded, KuduColors.navy);
    }
    if (t.contains('order') || t.contains('deliver') || t.contains('ship')) {
      return (Icons.local_shipping_outlined, KuduColors.info);
    }
    if (t.contains('pay') || t.contains('wallet') || t.contains('install')) {
      return (Icons.account_balance_wallet_outlined, KuduColors.success);
    }
    if (t.contains('message') || t.contains('chat')) {
      return (Icons.chat_bubble_outline_rounded, KuduColors.primary);
    }
    if (t.contains('kyc') || t.contains('verif')) {
      return (Icons.verified_user_outlined, KuduColors.success);
    }
    return (Icons.notifications_none_rounded, KuduColors.primary);
  }

  @override
  Widget build(BuildContext context) {
    final (icon, tint) = _visual;
    final now = DateTime.now();
    final sameDay = data.created.year == now.year &&
        data.created.month == now.month &&
        data.created.day == now.day;
    final time = sameDay
        ? DateFormat.jm().format(data.created)
        : DateFormat('d MMM').format(data.created);

    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: KuduColors.surface,
        borderRadius: KuduRadii.circular(KuduRadii.lg),
        border: Border.all(
          color: data.isRead ? KuduColors.borderSubtle : KuduColors.primaryBorder,
        ),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 40,
            height: 40,
            decoration: BoxDecoration(
              color: tint.withValues(alpha: 0.1),
              borderRadius: KuduRadii.circular(12),
            ),
            child: Icon(icon, size: 20, color: tint),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        data.title,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: KuduTypography.titleMedium,
                      ),
                    ),
                    const SizedBox(width: 8),
                    Text(time,
                        style: KuduTypography.bodySmall.copyWith(fontSize: 11)),
                  ],
                ),
                if (data.content.isNotEmpty) ...[
                  const SizedBox(height: 3),
                  Text(
                    data.content,
                    maxLines: 3,
                    overflow: TextOverflow.ellipsis,
                    style: KuduTypography.bodyMedium.copyWith(fontSize: 13),
                  ),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }
}
