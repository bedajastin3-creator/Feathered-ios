import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';
import '../core/theme/feathered_colors.dart';
import '../models/feed_extras_model.dart';
import '../services/posts_api_service.dart';
import '../state/app_controller.dart';
import '../widgets/comments_sheet.dart';
import '../widgets/create_post_modal.dart';
import '../widgets/empty_state.dart';
import '../widgets/feathered_avatar.dart';
import '../widgets/post_card.dart';

class FeedScreen extends StatelessWidget {
  final AppController controller;

  const FeedScreen({super.key, required this.controller});

  @override
  Widget build(BuildContext context) {
    final c = context.appColors;
    final posts = controller.posts;
    final ads = controller.feedAds;

    return RefreshIndicator(
      color: c.primaryBlue,
      onRefresh: () async {
        await Future.wait([
          controller.refreshFeed(forceRefresh: true),
          controller.refreshStories(),
        ]);
      },
      child: ListView(
        physics: const AlwaysScrollableScrollPhysics(),
        padding: const EdgeInsets.only(bottom: 100),
        children: [
          // Upload Progress Banner
          if (controller.uploadProgress != null)
            Container(
              color: c.bgBlueTint,
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    controller.uploadStatusLabel ?? 'Uploading...',
                    style: TextStyle(fontSize: 12.5, fontWeight: FontWeight.w600, color: c.primaryBlue),
                  ),
                  const SizedBox(height: 6),
                  ClipRRect(
                    borderRadius: BorderRadius.circular(8),
                    child: LinearProgressIndicator(
                      value: controller.uploadProgress,
                      backgroundColor: c.border,
                      valueColor: AlwaysStoppedAnimation(c.primaryBlue),
                    ),
                  ),
                ],
              ),
            ),

          // Composer Card
          Container(
            color: c.bgCard,
            padding: const EdgeInsets.fromLTRB(12, 12, 12, 10),
            margin: const EdgeInsets.only(bottom: 8),
            child: Column(
              children: [
                Row(
                  children: [
                    FeatheredAvatar(
                      name: controller.currentUser.name,
                      imageUrl: controller.currentUser.profileImageUrl,
                      size: 40,
                      onTap: controller.openMyProfile,
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: GestureDetector(
                        onTap: () => CreatePostModal.show(context, controller),
                        child: Container(
                          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 11),
                          decoration: BoxDecoration(
                            color: c.bgInput,
                            borderRadius: BorderRadius.circular(24),
                            border: Border.all(color: c.border),
                          ),
                          child: Text(
                            "What's on your mind?",
                            style: TextStyle(fontSize: 14.5, color: c.textSecondary),
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 10),
                Divider(height: 1, color: c.border),
                const SizedBox(height: 6),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                  children: [
                    _ComposerAction(
                      icon: Icons.photo_library_rounded,
                      color: const Color(0xFF10B981),
                      label: 'Photo',
                      onTap: () => CreatePostModal.show(context, controller, mode: 'photo'),
                    ),
                    _ComposerAction(
                      icon: Icons.videocam_rounded,
                      color: const Color(0xFFEF4444),
                      label: 'Video',
                      onTap: () => CreatePostModal.show(context, controller, mode: 'video'),
                    ),
                    _ComposerAction(
                      icon: Icons.auto_stories_rounded,
                      color: const Color(0xFFF59E0B),
                      label: 'Story',
                      onTap: () {
                        if (controller.stories.isNotEmpty) {
                          controller.openStory(controller.stories.first);
                        } else {
                          CreatePostModal.show(context, controller, mode: 'photo');
                        }
                      },
                    ),
                  ],
                ),
              ],
            ),
          ),

          // Stories Tray
          SizedBox(
            height: 176,
            child: ListView.builder(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
              itemCount: controller.stories.length + 1,
              itemBuilder: (_, idx) {
                if (idx == 0) {
                  return GestureDetector(
                    onTap: () => CreatePostModal.show(context, controller, mode: 'photo'),
                    child: Container(
                      width: 104,
                      margin: const EdgeInsets.only(right: 8),
                      decoration: BoxDecoration(
                        color: c.bgCard,
                        borderRadius: BorderRadius.circular(14),
                        border: Border.all(color: c.border),
                      ),
                      child: Column(
                        children: [
                          Expanded(
                            child: ClipRRect(
                              borderRadius: const BorderRadius.vertical(top: Radius.circular(14)),
                              child: controller.currentUser.profileImageUrl.isNotEmpty
                                  ? CachedNetworkImage(
                                      imageUrl: controller.currentUser.profileImageUrl,
                                      width: double.infinity,
                                      fit: BoxFit.cover,
                                    )
                                  : Container(color: c.bgBlueTint, child: Icon(Icons.person_rounded, size: 42, color: c.primaryBlue)),
                            ),
                          ),
                          Padding(
                            padding: const EdgeInsets.symmetric(vertical: 8),
                            child: Column(
                              children: [
                                Container(
                                  width: 28,
                                  height: 28,
                                  decoration: BoxDecoration(color: c.primaryBlue, shape: BoxShape.circle),
                                  child: const Icon(Icons.add_rounded, color: Colors.white, size: 18),
                                ),
                                const SizedBox(height: 3),
                                Text('Add Story', style: TextStyle(fontSize: 11.5, fontWeight: FontWeight.w600, color: c.textPrimary)),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                  );
                }

                final story = controller.stories[idx - 1];
                return GestureDetector(
                  onTap: () => controller.openStory(story),
                  child: Container(
                    width: 104,
                    margin: const EdgeInsets.only(right: 8),
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(14),
                      border: Border.all(
                        color: story.isViewed ? c.borderStrong : c.primaryBlue,
                        width: story.isViewed ? 1.5 : 2.5,
                      ),
                    ),
                    clipBehavior: Clip.antiAlias,
                    child: Stack(
                      fit: StackFit.expand,
                      children: [
                        if (story.mediaUrl.isNotEmpty)
                          CachedNetworkImage(imageUrl: story.mediaUrl, fit: BoxFit.cover)
                        else
                          Container(color: c.primaryBlue),
                        Container(
                          decoration: const BoxDecoration(
                            gradient: LinearGradient(
                              colors: [Colors.transparent, Colors.black87],
                              begin: Alignment.center,
                              end: Alignment.bottomCenter,
                            ),
                          ),
                        ),
                        Positioned(
                          left: 8,
                          top: 8,
                          child: FeatheredAvatar(
                            name: story.author.name,
                            imageUrl: story.author.profileImageUrl,
                            size: 32,
                            borderWidth: 2,
                            borderColor: c.primaryBlue,
                          ),
                        ),
                        Positioned(
                          left: 8,
                          right: 6,
                          bottom: 8,
                          child: Text(
                            story.author.name,
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(color: Colors.white, fontSize: 11.5, fontWeight: FontWeight.w700),
                          ),
                        ),
                      ],
                    ),
                  ),
                );
              },
            ),
          ),

          const SizedBox(height: 6),

          if (controller.isFeedLoading && posts.isEmpty)
            const Padding(
              padding: EdgeInsets.all(40),
              child: Center(child: CircularProgressIndicator()),
            )
          else if (posts.isEmpty)
            EmptyStateWidget(
              icon: Icons.dynamic_feed_rounded,
              title: 'No posts yet',
              subtitle: 'Pull down to refresh or share your first update with Feathered.',
              actionLabel: 'Refresh Feed',
              onAction: () => controller.refreshFeed(forceRefresh: true),
            )
          else
            ...List.generate(posts.length, (i) {
              final post = posts[i];
              final showAdAfter = ads.isNotEmpty && i > 0 && i % 5 == 0;
              final ad = showAdAfter ? ads[(i ~/ 5) % ads.length] : null;
              return Column(
                children: [
                  PostCard(
                    post: post,
                    currentUser: controller.currentUser,
                    realityBackgrounds: controller.realityBackgrounds,
                    onReact: (type) => controller.reactToPost(post, type),
                    onCommentTap: () => CommentsSheet.show(context, post, controller.currentUser),
                    onShareTap: () => controller.sharePost(post),
                    onSaveTap: () => controller.toggleSavePost(post),
                    onAuthorTap: controller.openUserProfile,
                    onHashtagTap: controller.openHashtag,
                    onVideoTap: () => controller.openVideoReel(post),
                    onDeleteTap: () => controller.deletePost(post),
                    onReportTap: () => PostsApiService.instance.reportPost(
                      post.id,
                      controller.currentUser.id,
                    ),
                  ),
                  if (ad != null) _SponsoredAdCard(ad: ad),
                ],
              );
            }),
        ],
      ),
    );
  }
}

class _ComposerAction extends StatelessWidget {
  final IconData icon;
  final Color color;
  final String label;
  final VoidCallback onTap;

  const _ComposerAction({
    required this.icon,
    required this.color,
    required this.label,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final c = context.appColors;
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(10),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
        child: Row(
          children: [
            Icon(icon, color: color, size: 20),
            const SizedBox(width: 6),
            Text(label, style: TextStyle(fontSize: 13.5, fontWeight: FontWeight.w600, color: c.textSecondary)),
          ],
        ),
      ),
    );
  }
}

class _SponsoredAdCard extends StatelessWidget {
  final SponsoredFeedAd ad;

  const _SponsoredAdCard({required this.ad});

  @override
  Widget build(BuildContext context) {
    final c = context.appColors;
    return Container(
      margin: const EdgeInsets.only(bottom: 8),
      color: c.bgCard,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          ListTile(
            leading: FeatheredAvatar(name: ad.sponsorName, imageUrl: ad.sponsorAvatar, size: 40),
            title: Text(ad.sponsorName, style: TextStyle(fontWeight: FontWeight.w700, color: c.textPrimary)),
            subtitle: Text('Sponsored • ${ad.location}', style: TextStyle(fontSize: 12, color: c.textMuted)),
          ),
          if (ad.headline.isNotEmpty)
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 14),
              child: Text(ad.headline, style: TextStyle(fontSize: 14.5, color: c.textBody)),
            ),
          if (ad.imageUrl != null && ad.imageUrl!.isNotEmpty) ...[
            const SizedBox(height: 8),
            CachedNetworkImage(imageUrl: ad.imageUrl!, width: double.infinity, fit: BoxFit.cover),
          ],
          Padding(
            padding: const EdgeInsets.all(12),
            child: SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: () async {
                  final uri = Uri.tryParse(ad.ctaUrl);
                  if (uri != null) await launchUrl(uri, mode: LaunchMode.externalApplication);
                },
                style: ElevatedButton.styleFrom(
                  backgroundColor: c.bgBlueTint,
                  foregroundColor: c.primaryBlue,
                  elevation: 0,
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                ),
                child: Text(ad.ctaText, style: const TextStyle(fontWeight: FontWeight.w700)),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
