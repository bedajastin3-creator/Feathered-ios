import 'package:flutter/material.dart';
import '../core/theme/feathered_colors.dart';
import '../core/utils/time_formatter.dart';
import '../models/enums_and_helpers.dart';
import '../services/notifications_api_service.dart';
import '../state/app_controller.dart';
import '../widgets/empty_state.dart';
import '../widgets/feathered_avatar.dart';

class NotificationsScreen extends StatelessWidget {
  final AppController controller;

  const NotificationsScreen({super.key, required this.controller});

  IconData _iconFor(NotificationType type) => switch (type) {
        NotificationType.like || NotificationType.reaction => Icons.favorite_rounded,
        NotificationType.comment || NotificationType.reply => Icons.chat_bubble_rounded,
        NotificationType.follow => Icons.person_add_rounded,
        NotificationType.mention => Icons.alternate_email_rounded,
        NotificationType.share => Icons.share_rounded,
        NotificationType.message => Icons.mark_chat_unread_rounded,
        NotificationType.groupInvite || NotificationType.groupPost => Icons.groups_rounded,
        NotificationType.event => Icons.event_rounded,
        NotificationType.marketplace => Icons.storefront_rounded,
        NotificationType.system => Icons.notifications_rounded,
      };

  @override
  Widget build(BuildContext context) {
    final c = context.appColors;
    final items = controller.notifications;

    return Scaffold(
      backgroundColor: c.bgScreen,
      appBar: AppBar(
        leading: IconButton(icon: const Icon(Icons.arrow_back_ios_new_rounded), onPressed: controller.navigateBack),
        title: const Text('Notifications', style: TextStyle(fontWeight: FontWeight.w700)),
        actions: [
          if (items.any((n) => !n.isRead))
            TextButton(
              onPressed: controller.markAllNotificationsRead,
              child: const Text('Mark all read', style: TextStyle(color: Colors.white, fontWeight: FontWeight.w600)),
            ),
        ],
      ),
      body: RefreshIndicator(
        onRefresh: controller.refreshNotifications,
        child: controller.isNotificationsLoading && items.isEmpty
            ? const Center(child: CircularProgressIndicator())
            : items.isEmpty
                ? const EmptyStateWidget(
                    icon: Icons.notifications_none_rounded,
                    title: 'All caught up',
                    subtitle: 'Likes, comments, follows, and group updates will show up here.',
                  )
                : ListView.builder(
                    itemCount: items.length,
                    itemBuilder: (_, i) {
                      final n = items[i];
                      return Dismissible(
                        key: ValueKey('notif_${n.id}'),
                        direction: DismissDirection.endToStart,
                        background: Container(
                          color: c.likeRed,
                          alignment: Alignment.centerRight,
                          padding: const EdgeInsets.only(right: 20),
                          child: const Icon(Icons.delete_rounded, color: Colors.white),
                        ),
                        onDismissed: (_) => NotificationsApiService.instance.deleteNotification(n.id),
                        child: Container(
                          color: n.isRead ? Colors.transparent : c.bgBlueTint,
                          child: ListTile(
                            onTap: () {
                              controller.markNotificationRead(n);
                              if (n.targetGroupId != null) {
                                controller.openGroup(n.targetGroupId!);
                              } else if (n.type == NotificationType.follow) {
                                controller.openUserProfile(n.actor);
                              } else if (n.type == NotificationType.message) {
                                controller.startChatWith(n.actor);
                              }
                            },
                            leading: Stack(
                              clipBehavior: Clip.none,
                              children: [
                                FeatheredAvatar(name: n.actor.name, imageUrl: n.actor.profileImageUrl, size: 46),
                                Positioned(
                                  right: -2,
                                  bottom: -2,
                                  child: Container(
                                    width: 20,
                                    height: 20,
                                    decoration: BoxDecoration(
                                      color: c.primaryBlue,
                                      shape: BoxShape.circle,
                                      border: Border.all(color: c.bgSurface, width: 1.5),
                                    ),
                                    child: Icon(_iconFor(n.type), size: 11, color: Colors.white),
                                  ),
                                ),
                              ],
                            ),
                            title: Text(
                              n.message.isNotEmpty ? n.message : '${n.actor.name} interacted with you',
                              style: TextStyle(
                                fontSize: 14,
                                color: c.textPrimary,
                                fontWeight: n.isRead ? FontWeight.w400 : FontWeight.w600,
                              ),
                            ),
                            subtitle: Text(
                              TimeFormatter.formatRelativeTime(n.timestamp),
                              style: TextStyle(fontSize: 12, color: n.isRead ? c.textMuted : c.primaryBlue),
                            ),
                          ),
                        ),
                      );
                    },
                  ),
      ),
    );
  }
}
