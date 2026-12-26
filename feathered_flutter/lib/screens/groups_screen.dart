import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import '../core/theme/feathered_colors.dart';
import '../services/groups_api_service.dart';
import '../state/app_controller.dart';
import '../widgets/empty_state.dart';

class GroupsScreen extends StatelessWidget {
  final AppController controller;

  const GroupsScreen({super.key, required this.controller});

  @override
  Widget build(BuildContext context) {
    final c = context.appColors;
    final groups = controller.groups;
    final invites = controller.groupInvites;

    return RefreshIndicator(
      onRefresh: controller.refreshGroups,
      child: ListView(
        padding: const EdgeInsets.fromLTRB(12, 12, 12, 100),
        children: [
          if (invites.isNotEmpty) ...[
            Text('Group Invites', style: TextStyle(fontSize: 16, fontWeight: FontWeight.w700, color: c.textPrimary)),
            const SizedBox(height: 8),
            ...invites.map((inv) => Card(
                  color: c.bgCard,
                  child: ListTile(
                    title: Text(inv.groupName, style: TextStyle(fontWeight: FontWeight.w700, color: c.textPrimary)),
                    subtitle: Text('Invited by ${inv.inviterName}', style: TextStyle(color: c.textSecondary)),
                    trailing: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        TextButton(
                          onPressed: () async {
                            await GroupsApiService.instance.respondInvite(inviteId: inv.id, groupId: inv.groupId, accept: false);
                            controller.refreshGroups();
                          },
                          child: const Text('Decline'),
                        ),
                        ElevatedButton(
                          onPressed: () async {
                            await GroupsApiService.instance.respondInvite(inviteId: inv.id, groupId: inv.groupId, accept: true);
                            controller.refreshGroups();
                          },
                          child: const Text('Join'),
                        ),
                      ],
                    ),
                  ),
                )),
            const SizedBox(height: 16),
          ],
          Text('Communities', style: TextStyle(fontSize: 16, fontWeight: FontWeight.w700, color: c.textPrimary)),
          const SizedBox(height: 8),
          if (controller.isGroupsLoading && groups.isEmpty)
            const Padding(padding: EdgeInsets.all(40), child: Center(child: CircularProgressIndicator()))
          else if (groups.isEmpty)
            const EmptyStateWidget(
              icon: Icons.groups_outlined,
              title: 'No groups yet',
              subtitle: 'Join or create communities around your interests.',
            )
          else
            ...groups.map((g) => Container(
                  margin: const EdgeInsets.only(bottom: 10),
                  decoration: BoxDecoration(
                    color: c.bgCard,
                    borderRadius: BorderRadius.circular(14),
                    border: Border.all(color: c.border),
                  ),
                  child: ListTile(
                    leading: ClipRRect(
                      borderRadius: BorderRadius.circular(10),
                      child: g.avatarUrl.isNotEmpty
                          ? CachedNetworkImage(imageUrl: g.avatarUrl, width: 52, height: 52, fit: BoxFit.cover)
                          : Container(width: 52, height: 52, color: c.bgBlueTint, child: Icon(Icons.groups_rounded, color: c.primaryBlue)),
                    ),
                    title: Text(g.name, style: TextStyle(fontWeight: FontWeight.w700, color: c.textPrimary)),
                    subtitle: Text('${g.membersCount} members • ${g.privacy}', style: TextStyle(fontSize: 12, color: c.textSecondary)),
                    trailing: ElevatedButton(
                      onPressed: () async {
                        if (g.isMember) {
                          await GroupsApiService.instance.leaveGroup(groupId: g.id, userId: controller.currentUser.id);
                        } else {
                          await GroupsApiService.instance.joinGroup(groupId: g.id, userId: controller.currentUser.id);
                        }
                        controller.refreshGroups();
                      },
                      style: ElevatedButton.styleFrom(
                        backgroundColor: g.isMember ? c.bgChip : c.primaryBlue,
                        foregroundColor: g.isMember ? c.textPrimary : Colors.white,
                        elevation: 0,
                      ),
                      child: Text(g.isMember ? 'Joined' : 'Join'),
                    ),
                  ),
                )),
        ],
      ),
    );
  }
}
