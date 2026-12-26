import 'package:flutter/material.dart';
import '../core/theme/feathered_colors.dart';
import '../core/utils/time_formatter.dart';
import '../state/app_controller.dart';
import '../widgets/empty_state.dart';
import '../widgets/feathered_avatar.dart';
import 'chat_window_screen.dart';

class MessagesScreen extends StatelessWidget {
  final AppController controller;

  const MessagesScreen({super.key, required this.controller});

  @override
  Widget build(BuildContext context) {
    if (controller.activeConversation != null) {
      return ChatWindowScreen(
        controller: controller,
        conversation: controller.activeConversation!,
      );
    }

    final c = context.appColors;
    final convs = controller.conversations;
    final activeNow = controller.followingUsers;

    return RefreshIndicator(
      color: c.primaryBlue,
      onRefresh: controller.refreshConversations,
      child: ListView(
        padding: const EdgeInsets.only(bottom: 100),
        children: [
          if (activeNow.isNotEmpty) ...[
            Padding(
              padding: const EdgeInsets.fromLTRB(14, 12, 14, 6),
              child: Text('Active Now', style: TextStyle(fontSize: 13, fontWeight: FontWeight.w700, color: c.textSecondary)),
            ),
            SizedBox(
              height: 86,
              child: ListView.builder(
                scrollDirection: Axis.horizontal,
                padding: const EdgeInsets.symmetric(horizontal: 10),
                itemCount: activeNow.length,
                itemBuilder: (_, i) {
                  final u = activeNow[i];
                  return GestureDetector(
                    onTap: () => controller.startChatWith(u),
                    child: SizedBox(
                      width: 68,
                      child: Column(
                        children: [
                          FeatheredAvatar(
                            name: u.name,
                            imageUrl: u.profileImageUrl,
                            size: 52,
                            showOnlineDot: u.isOnline,
                          ),
                          const SizedBox(height: 5),
                          Text(
                            u.name,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(fontSize: 11.5, color: c.textPrimary),
                          ),
                        ],
                      ),
                    ),
                  );
                },
              ),
            ),
          ],
          if (controller.isConversationsLoading && convs.isEmpty)
            const Padding(padding: EdgeInsets.all(40), child: Center(child: CircularProgressIndicator()))
          else if (convs.isEmpty)
            const EmptyStateWidget(
              icon: Icons.chat_bubble_outline_rounded,
              title: 'No conversations yet',
              subtitle: 'Message anyone you follow to start chatting.',
            )
          else
            ...convs.map((conv) => ListTile(
                  onTap: () => controller.openConversation(conv),
                  leading: FeatheredAvatar(
                    name: conv.participant.name,
                    imageUrl: conv.participant.profileImageUrl,
                    size: 50,
                    showOnlineDot: conv.participant.isOnline,
                  ),
                  title: Row(
                    children: [
                      Flexible(
                        child: Text(
                          conv.participant.name,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            fontWeight: conv.unreadCount > 0 ? FontWeight.w700 : FontWeight.w600,
                            color: c.textPrimary,
                          ),
                        ),
                      ),
                      if (conv.participant.isVerified) ...[
                        const SizedBox(width: 4),
                        const VerifiedBadge(size: 14),
                      ],
                    ],
                  ),
                  subtitle: Text(
                    conv.lastMessage.isEmpty ? 'Tap to chat' : conv.lastMessage,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      color: conv.unreadCount > 0 ? c.textPrimary : c.textSecondary,
                      fontWeight: conv.unreadCount > 0 ? FontWeight.w600 : FontWeight.w400,
                    ),
                  ),
                  trailing: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    crossAxisAlignment: CrossAxisAlignment.end,
                    children: [
                      Text(
                        TimeFormatter.formatRelativeTime(conv.lastTimestamp),
                        style: TextStyle(fontSize: 11.5, color: c.textMuted),
                      ),
                      if (conv.unreadCount > 0) ...[
                        const SizedBox(height: 4),
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                          decoration: BoxDecoration(color: c.primaryBlue, borderRadius: BorderRadius.circular(10)),
                          child: Text(
                            '${conv.unreadCount}',
                            style: const TextStyle(color: Colors.white, fontSize: 10.5, fontWeight: FontWeight.w700),
                          ),
                        ),
                      ],
                    ],
                  ),
                )),
        ],
      ),
    );
  }
}
