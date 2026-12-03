import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:kudu/core/design_system/design_system.dart';
import 'package:provider/provider.dart';

import '../../models/home/notifications_model.dart';
import '../../models/notification.dart';
import '../../core/images.dart';
import '../../providers/home_provider.dart';

part 'widgets/notification_data_card.dart';

class NotificationsScreen extends StatefulWidget {
  const NotificationsScreen({super.key});

  @override
  State<NotificationsScreen> createState() => _NotificationsScreenState();
}

class _NotificationsScreenState extends State<NotificationsScreen> {
  bool loading = true;
  List<NotificationDataFromApi> notifications = [];

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => fetchNotifications());
  }

  Future<void> fetchNotifications() async {
    var response = await Provider.of<HomeViewModel>(context, listen: false)
        .fetchNotifications();
    if (!mounted) return;
    setState(() {
      notifications = response?.data ?? [];
      loading = false;
    });
  }

  String _bucket(DateTime d) {
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final day = DateTime(d.year, d.month, d.day);
    final diff = today.difference(day).inDays;
    if (diff <= 0) return "Today";
    if (diff == 1) return "Yesterday";
    if (diff < 7) return "This week";
    return "Earlier";
  }

  @override
  Widget build(BuildContext context) {
    final items = notifications
        .map((n) => NotificationData(
              id: n.id ?? "",
              content: n.message ?? "",
              title: n.title ?? "Update",
              created:
                  DateTime.tryParse(n.createdAt ?? "")?.toLocal() ?? DateTime.now(),
              isRead: true,
            ))
        .toList()
      ..sort((a, b) => b.created.compareTo(a.created));

    final children = <Widget>[];
    String? last;
    for (final n in items) {
      final b = _bucket(n.created);
      if (b != last) {
        children.add(Padding(
          padding: EdgeInsets.only(top: last == null ? 0 : 18, bottom: 10, left: 4),
          child: Text(b.toUpperCase(),
              style: KuduTypography.eyebrow
                  .copyWith(color: KuduColors.muted, fontSize: 10.5)),
        ));
        last = b;
      }
      children
        ..add(_NotificationDataCard(n))
        ..add(const SizedBox(height: 10));
    }

    return Scaffold(
      backgroundColor: KuduColors.cream,
      appBar: KuduAppBar(
        title: "Notifications",
        subtitle: items.isEmpty ? null : "${items.length} updates",
      ),
      body: loading
          ? const KuduLoader(message: "Fetching updates…")
          : RefreshIndicator(
              color: KuduColors.primary,
              onRefresh: fetchNotifications,
              child: ListView(
                physics: const AlwaysScrollableScrollPhysics(
                    parent: BouncingScrollPhysics()),
                padding: const EdgeInsets.fromLTRB(20, 4, 20, 32),
                children: items.isEmpty
                    ? const [
                        KuduIllustratedState(
                          illustration: AppUiImage.illoBag,
                          title: "You're all caught up",
                          message:
                              "Order updates, bid alerts and messages from sellers will appear here.",
                        ),
                      ]
                    : children,
              ),
            ),
    );
  }
}
