import 'dart:io';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import '../core/theme/feathered_colors.dart';
import '../core/utils/time_formatter.dart';
import '../models/post_model.dart';
import '../services/media_upload_service.dart';
import '../services/posts_api_service.dart';
import '../services/user_api_service.dart';
import '../state/app_controller.dart';
import '../widgets/comments_sheet.dart';
import '../widgets/feathered_avatar.dart';
import '../widgets/post_card.dart';

class ProfileScreen extends StatefulWidget {
  final AppController controller;

  const ProfileScreen({super.key, required this.controller});

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  List<Post> _userPosts = [];
  bool _loadingPosts = true;
  final _picker = ImagePicker();

  @override
  void initState() {
    super.initState();
    _loadPosts();
  }

  Future<void> _loadPosts() async {
    final target = widget.controller.profileUser;
    final posts = await PostsApiService.instance.fetchUserPosts(
      target.id,
      viewerId: widget.controller.currentUser.id,
    );
    if (mounted) {
      setState(() {
        _userPosts = posts;
        _loadingPosts = false;
      });
    }
  }

  Future<void> _pickAndUpload({required bool isCover}) async {
    final file = await _picker.pickImage(source: ImageSource.gallery, imageQuality: 90);
    if (file == null) return;
    final url = isCover
        ? await MediaUploadService.instance.uploadCoverImage(File(file.path))
        : await MediaUploadService.instance.uploadProfileAvatar(File(file.path));
    if (url != null) {
      final me = widget.controller.currentUser;
      await UserApiService.instance.updateUser(
        me.id,
        isCover ? {'cover_image_url': url} : {'profile_image_url': url},
      );
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(isCover ? 'Cover photo updated' : 'Profile photo updated')),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final c = context.appColors;
    final user = widget.controller.profileUser;
    final isMe = user.id == widget.controller.currentUser.id && !user.isGuest;

    return Scaffold(
      backgroundColor: c.bgScreen,
      body: CustomScrollView(
        slivers: [
          SliverAppBar(
            expandedHeight: 200,
            pinned: true,
            leading: IconButton(
              icon: const CircleAvatar(
                backgroundColor: Colors.black45,
                child: Icon(Icons.arrow_back_ios_new_rounded, color: Colors.white, size: 18),
              ),
              onPressed: widget.controller.navigateBack,
            ),
            flexibleSpace: FlexibleSpaceBar(
              background: GestureDetector(
                onTap: isMe ? () => _pickAndUpload(isCover: true) : null,
                child: user.coverImageUrl.isNotEmpty
                    ? CachedNetworkImage(imageUrl: user.coverImageUrl, fit: BoxFit.cover)
                    : Container(
                        decoration: const BoxDecoration(
                          gradient: LinearGradient(
                            colors: [Color(0xFF0A1734), Color(0xFF1877F2)],
                            begin: Alignment.topLeft,
                            end: Alignment.bottomRight,
                          ),
                        ),
                      ),
              ),
            ),
          ),
          SliverToBoxAdapter(
            child: Container(
              color: c.bgCard,
              padding: const EdgeInsets.fromLTRB(16, 14, 16, 16),
              margin: const EdgeInsets.only(bottom: 8),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.end,
                    children: [
                      GestureDetector(
                        onTap: isMe ? () => _pickAndUpload(isCover: false) : null,
                        child: FeatheredAvatar(
                          name: user.name,
                          imageUrl: user.profileImageUrl,
                          size: 88,
                          borderWidth: 3.5,
                          borderColor: c.bgCard,
                        ),
                      ),
                      const Spacer(),
                      if (isMe)
                        OutlinedButton.icon(
                          onPressed: () => _pickAndUpload(isCover: false),
                          icon: const Icon(Icons.camera_alt_outlined, size: 17),
                          label: const Text('Edit Photo'),
                        )
                      else ...[
                        ElevatedButton(
                          onPressed: () => widget.controller.toggleFollowUser(user),
                          style: ElevatedButton.styleFrom(
                            backgroundColor: user.isFollowing ? c.bgChip : c.primaryBlue,
                            foregroundColor: user.isFollowing ? c.textPrimary : Colors.white,
                          ),
                          child: Text(user.isFollowing ? 'Following' : 'Follow', style: const TextStyle(fontWeight: FontWeight.w700)),
                        ),
                        const SizedBox(width: 8),
                        IconButton.filledTonal(
                          onPressed: () => widget.controller.startChatWith(user),
                          icon: const Icon(Icons.chat_bubble_outline_rounded),
                        ),
                      ],
                    ],
                  ),
                  const SizedBox(height: 12),
                  Row(
                    children: [
                      Flexible(
                        child: Text(
                          user.name,
                          style: TextStyle(fontSize: 22, fontWeight: FontWeight.w700, color: c.textPrimary),
                        ),
                      ),
                      if (user.isVerified) ...[
                        const SizedBox(width: 6),
                        const VerifiedBadge(size: 19),
                      ],
                    ],
                  ),
                  Text('@${user.username.replaceFirst('@', '')}', style: TextStyle(color: c.textSecondary, fontSize: 13.5)),
                  if (user.bio.isNotEmpty) ...[
                    const SizedBox(height: 8),
                    Text(user.bio, style: TextStyle(color: c.textBody, fontSize: 14.5)),
                  ],
                  const SizedBox(height: 12),
                  Row(
                    children: [
                      Text('${TimeFormatter.formatCount(user.followersCount)}', style: TextStyle(fontWeight: FontWeight.w700, color: c.textPrimary)),
                      Text(' Followers   ', style: TextStyle(color: c.textSecondary)),
                      Text('${TimeFormatter.formatCount(user.followingCount)}', style: TextStyle(fontWeight: FontWeight.w700, color: c.textPrimary)),
                      Text(' Following', style: TextStyle(color: c.textSecondary)),
                    ],
                  ),
                  if (user.location.isNotEmpty || user.work.isNotEmpty || user.education.isNotEmpty) ...[
                    const SizedBox(height: 10),
                    if (user.work.isNotEmpty) _InfoLine(Icons.work_outline_rounded, user.work),
                    if (user.education.isNotEmpty) _InfoLine(Icons.school_outlined, user.education),
                    if (user.location.isNotEmpty) _InfoLine(Icons.location_on_outlined, user.location),
                  ],
                ],
              ),
            ),
          ),
          if (_loadingPosts)
            const SliverToBoxAdapter(
              child: Padding(padding: EdgeInsets.all(32), child: Center(child: CircularProgressIndicator())),
            )
          else
            SliverList(
              delegate: SliverChildBuilderDelegate(
                (_, i) {
                  final post = _userPosts[i];
                  return PostCard(
                    post: post,
                    currentUser: widget.controller.currentUser,
                    realityBackgrounds: widget.controller.realityBackgrounds,
                    onReact: (t) => widget.controller.reactToPost(post, t),
                    onCommentTap: () => CommentsSheet.show(context, post, widget.controller.currentUser),
                    onShareTap: () => widget.controller.sharePost(post),
                    onSaveTap: () => widget.controller.toggleSavePost(post),
                    onAuthorTap: widget.controller.openUserProfile,
                    onHashtagTap: widget.controller.openHashtag,
                    onVideoTap: () => widget.controller.openVideoReel(post),
                    onDeleteTap: () => widget.controller.deletePost(post),
                  );
                },
                childCount: _userPosts.length,
              ),
            ),
        ],
      ),
    );
  }
}

class _InfoLine extends StatelessWidget {
  final IconData icon;
  final String text;

  const _InfoLine(this.icon, this.text);

  @override
  Widget build(BuildContext context) {
    final c = context.appColors;
    return Padding(
      padding: const EdgeInsets.only(bottom: 4),
      child: Row(
        children: [
          Icon(icon, size: 16, color: c.textMuted),
          const SizedBox(width: 8),
          Expanded(child: Text(text, style: TextStyle(fontSize: 13.5, color: c.textSecondary))),
        ],
      ),
    );
  }
}
