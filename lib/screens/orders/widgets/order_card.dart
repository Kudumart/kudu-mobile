import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:kudu/core/design_system/design_system.dart';

/// One card style for every order list (my orders, customers' orders).
class KuduOrderCard extends StatelessWidget {
  final String? orderId;
  final String? title;
  final String? amount;
  final String? currencySymbol;
  final String? address;
  final String? createdAt;
  final String? status;
  final num? itemCount;
  final VoidCallback onTap;

  const KuduOrderCard({
    super.key,
    required this.orderId,
    required this.onTap,
    this.title,
    this.amount,
    this.currencySymbol,
    this.address,
    this.createdAt,
    this.status,
    this.itemCount,
  });

  String get _shortId {
    final id = orderId ?? '';
    if (id.isEmpty) return '—';
    final tail = id.length > 8 ? id.substring(id.length - 8) : id;
    return '#${tail.toUpperCase()}';
  }

  String get _date {
    final dt = DateTime.tryParse(createdAt ?? '')?.toLocal();
    return dt == null ? '' : DateFormat('d MMM yyyy · h:mm a').format(dt);
  }

  String get _amount {
    final v = double.tryParse(amount ?? '');
    if (v == null) return amount ?? '';
    return NumberFormat.currency(
      locale: 'en_US',
      symbol: currencySymbol ?? '',
      decimalDigits: v % 1 == 0 ? 0 : 2,
    ).format(v);
  }

  @override
  Widget build(BuildContext context) {
    return KuduPressable(
      onTap: onTap,
      pressedScale: 0.98,
      child: Container(
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: KuduColors.surface,
          borderRadius: KuduRadii.circular(KuduRadii.lg),
          border: Border.all(color: KuduColors.borderSubtle),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Container(
                  width: 42,
                  height: 42,
                  decoration: BoxDecoration(
                    color: KuduColors.primarySoft,
                    borderRadius: KuduRadii.circular(12),
                  ),
                  child: const Icon(Icons.receipt_long_rounded,
                      size: 20, color: KuduColors.primary),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        title ?? 'Order $_shortId',
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: KuduTypography.titleLarge.copyWith(fontSize: 15),
                      ),
                      if (_date.isNotEmpty)
                        Text(_date, style: KuduTypography.bodySmall),
                    ],
                  ),
                ),
                if ((status ?? '').isNotEmpty) KuduStatusPill(status!),
              ],
            ),
            const SizedBox(height: 12),
            const Divider(height: 1, color: KuduColors.borderSubtle),
            const SizedBox(height: 12),
            Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('Total', style: KuduTypography.bodySmall),
                      Text(_amount, style: KuduTypography.titleLarge),
                    ],
                  ),
                ),
                if (itemCount != null)
                  KuduBadge(
                    label: itemCount == 1 ? '1 item' : '$itemCount items',
                    icon: Icons.inventory_2_outlined,
                  ),
                const SizedBox(width: 6),
                const Icon(Icons.chevron_right_rounded,
                    color: KuduColors.textLight),
              ],
            ),
            if ((address ?? '').isNotEmpty) ...[
              const SizedBox(height: 10),
              Row(
                children: [
                  const Icon(Icons.location_on_outlined,
                      size: 15, color: KuduColors.muted),
                  const SizedBox(width: 4),
                  Expanded(
                    child: Text(
                      address!,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: KuduTypography.bodySmall,
                    ),
                  ),
                ],
              ),
            ],
          ],
        ),
      ),
    );
  }
}
