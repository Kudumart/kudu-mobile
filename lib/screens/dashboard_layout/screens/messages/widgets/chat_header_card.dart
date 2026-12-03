part of '../screen.dart';

class _ChatHeaderCard extends StatelessWidget {
  final ConversationListData chatHeader;
  final ChatViewModel chatViewModel;
  final VoidCallback onTap;
  const _ChatHeaderCard(this.chatHeader, this.chatViewModel,
      {required this.onTap});

  @override
  Widget build(BuildContext context) {
    final unread = unreadMessagesCount > 0;
    return KuduPressable(
      onTap: onTap,
      pressedScale: 0.98,
      child: Container(
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: KuduColors.surface,
          borderRadius: KuduRadii.circular(KuduRadii.lg),
          border: Border.all(
            color: unread ? KuduColors.primaryBorder : KuduColors.borderSubtle,
          ),
        ),
        child: Row(
          children: [
            Stack(
              clipBehavior: Clip.none,
              children: [
                Container(
                  width: 50,
                  height: 50,
                  decoration: const BoxDecoration(
                    color: KuduColors.pastelPeach,
                    shape: BoxShape.circle,
                  ),
                  child: ClipOval(
                    child: getUserAvatar.isNotEmpty
                        ? AppImage(
                            imgUrl: getUserAvatar,
                            width: 50,
                            height: 50,
                            radius: 25,
                            fit: BoxFit.cover)
                        : Center(
                            child: Text(
                              userDisplayName.isNotEmpty
                                  ? userDisplayName.substring(0, 1).toUpperCase()
                                  : "U",
                              style: KuduTypography.headlineMedium
                                  .copyWith(color: KuduColors.primaryDark),
                            ),
                          ),
                  ),
                ),
                if (unread)
                  Positioned(
                    right: 0,
                    top: 0,
                    child: Container(
                      width: 13,
                      height: 13,
                      decoration: BoxDecoration(
                        color: KuduColors.primary,
                        shape: BoxShape.circle,
                        border: Border.all(color: KuduColors.surface, width: 2),
                      ),
                    ),
                  ),
              ],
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
                          userDisplayName.isNotEmpty ? userDisplayName : "User",
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: KuduTypography.titleLarge.copyWith(fontSize: 15),
                        ),
                      ),
                      if (timeLabel.isNotEmpty)
                        Text(
                          timeLabel,
                          style: KuduTypography.bodySmall.copyWith(
                            fontSize: 11,
                            color: unread ? KuduColors.primaryDark : KuduColors.muted,
                            fontWeight: unread ? FontWeight.w700 : FontWeight.w400,
                          ),
                        ),
                    ],
                  ),
                  if (productName.isNotEmpty) ...[
                    const SizedBox(height: 3),
                    Row(
                      children: [
                        const Icon(Icons.sell_outlined,
                            size: 12, color: KuduColors.primaryDark),
                        const SizedBox(width: 4),
                        Flexible(
                          child: Text(
                            productName,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: KuduTypography.labelMedium.copyWith(
                              fontSize: 11.5,
                              color: KuduColors.primaryDark,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ],
                  const SizedBox(height: 4),
                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          lastMessageContent.isNotEmpty
                              ? lastMessageContent
                              : (hasAttachment ? "Photo" : "No messages yet"),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: KuduTypography.bodyMedium.copyWith(
                            fontSize: 13,
                            color: unread ? KuduColors.ink : KuduColors.muted,
                            fontWeight: unread ? FontWeight.w600 : FontWeight.w400,
                          ),
                        ),
                      ),
                      if (unread) ...[
                        const SizedBox(width: 8),
                        _UnreadMessagesCountView(unreadMessagesCount),
                      ],
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  String get timeLabel {
    final raw = chatHeader.message?.firstOrNull?.createdAt ?? chatHeader.updatedAt;
    final dt = DateTime.tryParse(raw?.toString() ?? '')?.toLocal();
    if (dt == null) return '';
    final now = DateTime.now();
    if (dt.year == now.year && dt.month == now.month && dt.day == now.day) {
      return DateFormat.jm().format(dt);
    }
    if (now.difference(dt).inDays < 7) return DateFormat.E().format(dt);
    return DateFormat('d MMM').format(dt);
  }

  String get getUserAvatar{
    var currentUser = chatViewModel.userDataService.userData;
    if(currentUser?.id != chatHeader.receiverId){
      return chatHeader.receiverUser?.photo ?? "";
    }

    if(currentUser?.id != chatHeader.senderId){
      return chatHeader.senderUser?.photo ?? "";
    }
    return "";
  }

  String get userDisplayName{
    var currentUser = chatViewModel.userDataService.userData;
    if(currentUser?.id != chatHeader.receiverId){
      return chatHeader.receiverUser?.fullName ?? "";
    }

    if(currentUser?.id != chatHeader.senderId){
      return chatHeader.senderUser?.fullName ?? "";
    }
    return "";
  }

  int get unreadMessagesCount{
    return int.tryParse(chatHeader.unreadMessagesCount?.toString() ?? "") ?? 0;
  }

  String get productName{
    return chatHeader.product?.name ?? "";
  }

  String get lastMessageContent{
    return chatHeader.message?.firstOrNull?.content ?? "";
  }

  bool get hasAttachment{
    return (chatHeader.message?.firstOrNull?.fileUrl?.trim() ?? "").isNotEmpty;
  }
}
