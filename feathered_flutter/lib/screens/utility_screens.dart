import 'package:flutter/material.dart';
import '../core/theme/feathered_colors.dart';
import '../models/enums_and_helpers.dart';
import '../state/app_controller.dart';
import '../widgets/comments_sheet.dart';
import '../widgets/empty_state.dart';
import '../widgets/feathered_avatar.dart';
import '../widgets/post_card.dart';

class SavedPostsScreen extends StatelessWidget {
  final AppController controller;

  const SavedPostsScreen({super.key, required this.controller});

  @override
  Widget build(BuildContext context) {
    final c = context.appColors;
    final posts = controller.savedPosts;
    return Scaffold(
      backgroundColor: c.bgScreen,
      appBar: AppBar(
        leading: IconButton(icon: const Icon(Icons.arrow_back_ios_new_rounded), onPressed: controller.navigateBack),
        title: const Text('Saved Posts', style: TextStyle(fontWeight: FontWeight.w700)),
      ),
      body: posts.isEmpty
          ? const EmptyStateWidget(
              icon: Icons.bookmark_border_rounded,
              title: 'No saved posts',
              subtitle: 'Bookmark posts from your feed to revisit them anytime.',
            )
          : ListView.builder(
              itemCount: posts.length,
              itemBuilder: (_, i) {
                final post = posts[i];
                return PostCard(
                  post: post,
                  currentUser: controller.currentUser,
                  onReact: (t) => controller.reactToPost(post, t),
                  onCommentTap: () => CommentsSheet.show(context, post, controller.currentUser),
                  onShareTap: () => controller.sharePost(post),
                  onSaveTap: () => controller.toggleSavePost(post),
                  onAuthorTap: controller.openUserProfile,
                  onHashtagTap: controller.openHashtag,
                );
              },
            ),
    );
  }
}

class DiscoverPeopleScreen extends StatelessWidget {
  final AppController controller;

  const DiscoverPeopleScreen({super.key, required this.controller});

  @override
  Widget build(BuildContext context) {
    final c = context.appColors;
    final users = controller.suggestions.isNotEmpty ? controller.suggestions : controller.users;
    return Scaffold(
      backgroundColor: c.bgScreen,
      appBar: AppBar(
        leading: IconButton(icon: const Icon(Icons.arrow_back_ios_new_rounded), onPressed: controller.navigateBack),
        title: const Text('Discover People', style: TextStyle(fontWeight: FontWeight.w700)),
      ),
      body: users.isEmpty
          ? const EmptyStateWidget(icon: Icons.people_outline_rounded, title: 'No suggestions right now')
          : ListView.builder(
              itemCount: users.length,
              itemBuilder: (_, i) {
                final u = users[i];
                return ListTile(
                  onTap: () => controller.openUserProfile(u),
                  leading: FeatheredAvatar(name: u.name, imageUrl: u.profileImageUrl, size: 48),
                  title: Row(
                    children: [
                      Flexible(child: Text(u.name, maxLines: 1, overflow: TextOverflow.ellipsis, style: TextStyle(fontWeight: FontWeight.w700, color: c.textPrimary))),
                      if (u.isVerified) ...[const SizedBox(width: 4), const VerifiedBadge(size: 14)],
                    ],
                  ),
                  subtitle: Text(u.location.isNotEmpty ? u.location : '@${u.username.replaceFirst('@', '')}', style: TextStyle(color: c.textSecondary)),
                  trailing: ElevatedButton(
                    onPressed: () => controller.toggleFollowUser(u),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: u.isFollowing ? c.bgChip : c.primaryBlue,
                      foregroundColor: u.isFollowing ? c.textPrimary : Colors.white,
                      elevation: 0,
                    ),
                    child: Text(u.isFollowing ? 'Following' : 'Follow'),
                  ),
                );
              },
            ),
    );
  }
}

class BirthdaysScreen extends StatelessWidget {
  final AppController controller;

  const BirthdaysScreen({super.key, required this.controller});

  @override
  Widget build(BuildContext context) {
    final c = context.appColors;
    final withDates = controller.followingUsers.where((u) => (u.birthDate?.isNotEmpty ?? false)).toList();
    return Scaffold(
      backgroundColor: c.bgScreen,
      appBar: AppBar(
        leading: IconButton(icon: const Icon(Icons.arrow_back_ios_new_rounded), onPressed: controller.navigateBack),
        title: const Text('Birthdays', style: TextStyle(fontWeight: FontWeight.w700)),
      ),
      body: withDates.isEmpty
          ? const EmptyStateWidget(icon: Icons.cake_outlined, title: 'No upcoming birthdays', subtitle: 'Your friends’ upcoming birthdays will appear here.')
          : ListView.builder(
              itemCount: withDates.length,
              itemBuilder: (_, i) {
                final u = withDates[i];
                return ListTile(
                  leading: FeatheredAvatar(name: u.name, imageUrl: u.profileImageUrl, size: 46),
                  title: Text(u.name, style: TextStyle(fontWeight: FontWeight.w700, color: c.textPrimary)),
                  subtitle: Text('Birthday: ${u.birthDate}', style: TextStyle(color: c.textSecondary)),
                  trailing: ElevatedButton(
                    onPressed: () => controller.startChatWith(u),
                    child: const Text('Wish'),
                  ),
                );
              },
            ),
    );
  }
}

class MemoriesScreen extends StatelessWidget {
  final AppController controller;

  const MemoriesScreen({super.key, required this.controller});

  @override
  Widget build(BuildContext context) {
    final c = context.appColors;
    final mine = controller.posts.where((p) => p.userId == controller.currentUser.id).toList();
    return Scaffold(
      backgroundColor: c.bgScreen,
      appBar: AppBar(
        leading: IconButton(icon: const Icon(Icons.arrow_back_ios_new_rounded), onPressed: controller.navigateBack),
        title: const Text('Memories', style: TextStyle(fontWeight: FontWeight.w700)),
      ),
      body: mine.isEmpty
          ? const EmptyStateWidget(icon: Icons.history_rounded, title: 'No memories yet', subtitle: 'Share moments and revisit them here over time.')
          : ListView.builder(
              itemCount: mine.length,
              itemBuilder: (_, i) {
                final post = mine[i];
                return PostCard(
                  post: post,
                  currentUser: controller.currentUser,
                  onReact: (t) => controller.reactToPost(post, t),
                  onCommentTap: () => CommentsSheet.show(context, post, controller.currentUser),
                  onShareTap: () => controller.sharePost(post),
                  onSaveTap: () => controller.toggleSavePost(post),
                  onAuthorTap: controller.openUserProfile,
                  onHashtagTap: controller.openHashtag,
                );
              },
            ),
    );
  }
}

class SettingsScreen extends StatelessWidget {
  final AppController controller;

  const SettingsScreen({super.key, required this.controller});

  @override
  Widget build(BuildContext context) {
    final c = context.appColors;
    return Scaffold(
      backgroundColor: c.bgScreen,
      appBar: AppBar(
        leading: IconButton(icon: const Icon(Icons.arrow_back_ios_new_rounded), onPressed: controller.navigateBack),
        title: const Text('Settings & Privacy', style: TextStyle(fontWeight: FontWeight.w700)),
      ),
      body: ListView(
        children: [
          SwitchListTile(
            value: controller.isLightMode,
            onChanged: (_) => controller.toggleTheme(),
            secondary: Icon(controller.isLightMode ? Icons.light_mode_rounded : Icons.dark_mode_rounded, color: c.primaryBlue),
            title: Text('Light Theme', style: TextStyle(color: c.textPrimary, fontWeight: FontWeight.w600)),
            subtitle: Text('Switch between Feathered Dark Navy and Light theme', style: TextStyle(color: c.textSecondary, fontSize: 12.5)),
          ),
          Divider(color: c.border),
          ListTile(
            leading: Icon(Icons.help_outline_rounded, color: c.textSecondary),
            title: Text('Help & Support', style: TextStyle(color: c.textPrimary)),
            onTap: () => controller.navigateTo(AppScreen.helpSupport),
          ),
          if (!controller.isGuest)
            ListTile(
              leading: Icon(Icons.logout_rounded, color: c.likeRed),
              title: Text('Log Out', style: TextStyle(color: c.likeRed, fontWeight: FontWeight.w700)),
              onTap: controller.logout,
            ),
        ],
      ),
    );
  }
}

class HelpSupportScreen extends StatelessWidget {
  final AppController controller;

  const HelpSupportScreen({super.key, required this.controller});

  @override
  Widget build(BuildContext context) {
    final c = context.appColors;
    return Scaffold(
      backgroundColor: c.bgScreen,
      appBar: AppBar(
        leading: IconButton(icon: const Icon(Icons.arrow_back_ios_new_rounded), onPressed: controller.navigateBack),
        title: const Text('Help & Support', style: TextStyle(fontWeight: FontWeight.w700)),
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Text('Feathered Support', style: TextStyle(fontSize: 20, fontWeight: FontWeight.w700, color: c.textPrimary)),
          const SizedBox(height: 8),
          Text(
            'Need help with your account, posts, MarketPoint listings, or F-Music uploads? Visit featheredsocial.site/support or contact support@featheredsocial.site.',
            style: TextStyle(fontSize: 14.5, height: 1.5, color: c.textSecondary),
          ),
        ],
      ),
    );
  }
}

class TermsOfServiceScreen extends StatelessWidget {
  final AppController controller;

  const TermsOfServiceScreen({super.key, required this.controller});

  @override
  Widget build(BuildContext context) {
    final c = context.appColors;
    return Scaffold(
      backgroundColor: c.bgScreen,
      appBar: AppBar(
        leading: IconButton(icon: const Icon(Icons.arrow_back_ios_new_rounded), onPressed: controller.navigateBack),
        title: const Text('Terms of Service', style: TextStyle(fontWeight: FontWeight.w700)),
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Text('Feathered Terms & Privacy', style: TextStyle(fontSize: 20, fontWeight: FontWeight.w700, color: c.textPrimary)),
          const SizedBox(height: 8),
          Text(
            'By using Feathered on iOS or Android, you agree to our community guidelines and privacy policy hosted at featheredsocial.site/terms.',
            style: TextStyle(fontSize: 14.5, height: 1.5, color: c.textSecondary),
          ),
        ],
      ),
    );
  }
}
