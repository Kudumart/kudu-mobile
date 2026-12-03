import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:kudu/core/design_system/design_system.dart';
import 'package:kudu/core/images.dart';
import 'package:kudu/core/shared_widgets/app_image.dart';
import 'package:kudu/models/chat/conversation_list.dart';
import 'package:kudu/app/routes/routes.dart';
import 'package:provider/provider.dart';

import '../../../../providers/chat_view_model.dart';

part 'widgets/chat_header_card.dart';
part 'widgets/unread_messages_count_view.dart';

enum _InboxFilter { all, unread, read }

class MessagesScreen extends StatefulWidget {
  const MessagesScreen({super.key});

  @override
  State<MessagesScreen> createState() => _MessagesScreenState();
}

class _MessagesScreenState extends State<MessagesScreen> {
  ConversationList? conversations;
  bool _loading = true;
  String _query = "";
  _InboxFilter _filter = _InboxFilter.all;
  final _debouncer = Debouncer(milliseconds: 150);

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => getConversations());
  }

  Future<void> getConversations() async {
    final model = Provider.of<ChatViewModel>(context, listen: false);
    final result = await model.getConversations();
    if (!mounted) return;
    setState(() {
      if (result != null) conversations = result;
      _loading = false;
    });
  }

  List<ConversationListData> get _visible {
    final q = _query.toLowerCase();
    return (conversations?.data ?? []).where((d) {
      final last = d.message?.firstOrNull;
      if (_filter == _InboxFilter.unread && last?.isRead != false) return false;
      if (_filter == _InboxFilter.read && last?.isRead != true) return false;
      if (q.isEmpty) return true;
      return (last?.content?.toLowerCase().contains(q) ?? false) ||
          (d.product?.name?.toLowerCase().contains(q) ?? false) ||
          (d.senderUser?.fullName?.toLowerCase().contains(q) ?? false) ||
          (d.receiverUser?.fullName?.toLowerCase().contains(q) ?? false);
    }).toList();
  }

  int get _unreadTotal => (conversations?.data ?? [])
      .where((d) => d.message?.firstOrNull?.isRead == false)
      .length;

  @override
  Widget build(BuildContext context) {
    final chatViewModel = Provider.of<ChatViewModel>(context, listen: false);
    final items = _visible;

    return GestureDetector(
      onTap: () => FocusScope.of(context).unfocus(),
      child: Scaffold(
        backgroundColor: KuduColors.cream,
        appBar: KuduAppBar.root(
          title: "Messages",
          eyebrow: _unreadTotal > 0 ? "$_unreadTotal unread" : "Inbox",
        ),
        body: Column(
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 4, 20, 12),
              child: KuduSearchField(
                hint: "Search people, products or messages",
                onChanged: (v) => _debouncer.run(() {
                  if (mounted) setState(() => _query = v);
                }),
              ),
            ),
            SizedBox(
              height: 40,
              child: ListView(
                scrollDirection: Axis.horizontal,
                padding: const EdgeInsets.symmetric(horizontal: 20),
                children: [
                  for (final f in _InboxFilter.values) ...[
                    KuduChip(
                      label: switch (f) {
                        _InboxFilter.all => "All",
                        _InboxFilter.unread =>
                          _unreadTotal > 0 ? "Unread · $_unreadTotal" : "Unread",
                        _InboxFilter.read => "Read",
                      },
                      selected: _filter == f,
                      onTap: () => setState(() => _filter = f),
                    ),
                    const SizedBox(width: 8),
                  ],
                ],
              ),
            ),
            const SizedBox(height: 8),
            Expanded(
              child: _loading
                  ? const KuduLoader(message: "Loading conversations…")
                  : RefreshIndicator(
                      color: KuduColors.primary,
                      onRefresh: getConversations,
                      child: items.isEmpty
                          ? ListView(
                              physics: const AlwaysScrollableScrollPhysics(),
                              children: [
                                KuduIllustratedState(
                                  illustration: AppUiImage.illoBag,
                                  title: switch (_filter) {
                                    _ when _query.isNotEmpty =>
                                      "No matches",
                                    _InboxFilter.unread => "All caught up",
                                    _ => "No conversations yet",
                                  },
                                  message: _query.isNotEmpty
                                      ? "Nothing matches “$_query”. Try a seller's name or a product."
                                      : _filter == _InboxFilter.unread
                                          ? "You've read every message. New replies from sellers will show up here."
                                          : "Message a seller from any product page to ask questions or negotiate a price.",
                                  actionLabel: _query.isEmpty &&
                                          _filter == _InboxFilter.all
                                      ? "Browse products"
                                      : null,
                                  onAction: () =>
                                      const HomeScreenRoute().go(context),
                                ),
                              ],
                            )
                          : ListView.separated(
                              physics: const AlwaysScrollableScrollPhysics(
                                  parent: BouncingScrollPhysics()),
                              padding:
                                  const EdgeInsets.fromLTRB(20, 4, 20, 120),
                              itemCount: items.length,
                              separatorBuilder: (_, __) =>
                                  const SizedBox(height: 10),
                              itemBuilder: (_, index) => _ChatHeaderCard(
                                items[index],
                                chatViewModel,
                                onTap: () async {
                                  await ChatScreenRoute(items[index])
                                      .push(context);
                                  getConversations();
                                },
                              ),
                            ),
                    ),
            ),
          ],
        ),
      ),
    );
  }
}
