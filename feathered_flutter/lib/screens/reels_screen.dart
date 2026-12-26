import 'package:flutter/material.dart';
import 'package:video_player/video_player.dart';
import '../core/utils/time_formatter.dart';
import '../models/post_model.dart';
import '../state/app_controller.dart';
import '../widgets/comments_sheet.dart';
import '../widgets/empty_state.dart';
import '../widgets/feathered_avatar.dart';

class ReelsScreen extends StatelessWidget {
  final AppController controller;

  const ReelsScreen({super.key, required this.controller});

  @override
  Widget build(BuildContext context) {
    final videos = controller.videoPosts.isNotEmpty
        ? controller.videoPosts
        : controller.posts.where((p) => p.isVideoPost).toList();

    return Scaffold(
      backgroundColor: Colors.black,
      body: Stack(
        children: [
          if (controller.isVideosLoading && videos.isEmpty)
            const Center(child: CircularProgressIndicator(color: Colors.white))
          else if (videos.isEmpty)
            const EmptyStateWidget(
              icon: Icons.play_circle_outline_rounded,
              title: 'No videos yet',
              subtitle: 'Video posts and reels will appear here.',
            )
          else
            PageView.builder(
              scrollDirection: Axis.vertical,
              itemCount: videos.length,
              itemBuilder: (_, i) => _ReelPage(post: videos[i], controller: controller),
            ),
          Positioned(
            top: MediaQuery.of(context).padding.top + 8,
            left: 8,
            child: IconButton(
              icon: const Icon(Icons.arrow_back_ios_new_rounded, color: Colors.white),
              onPressed: controller.navigateBack,
            ),
          ),
        ],
      ),
    );
  }
}

class _ReelPage extends StatefulWidget {
  final Post post;
  final AppController controller;

  const _ReelPage({required this.post, required this.controller});

  @override
  State<_ReelPage> createState() => _ReelPageState();
}

class _ReelPageState extends State<_ReelPage> {
  VideoPlayerController? _vc;
  bool _ready = false;

  @override
  void initState() {
    super.initState();
    final url = widget.post.getDefaultPlayableVideoUrl();
    if (url.isNotEmpty) {
      _vc = VideoPlayerController.networkUrl(Uri.parse(url))
        ..setLooping(true)
        ..initialize().then((_) {
          if (mounted) {
            setState(() => _ready = true);
            _vc?.play();
          }
        });
    }
  }

  @override
  void dispose() {
    _vc?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final p = widget.post;
    return GestureDetector(
      onTap: () {
        if (_vc == null || !_ready) return;
        setState(() {
          _vc!.value.isPlaying ? _vc!.pause() : _vc!.play();
        });
      },
      child: Stack(
        fit: StackFit.expand,
        children: [
          if (_ready && _vc != null)
            FittedBox(
              fit: BoxFit.cover,
              child: SizedBox(
                width: _vc!.value.size.width,
                height: _vc!.value.size.height,
                child: VideoPlayer(_vc!),
              ),
            )
          else
            const Center(child: CircularProgressIndicator(color: Colors.white)),
          Positioned(
            right: 12,
            bottom: 88,
            child: Column(
              children: [
                _ReelAction(
                  icon: p.isLiked ? Icons.favorite_rounded : Icons.favorite_border_rounded,
                  color: p.isLiked ? const Color(0xFFF43F5E) : Colors.white,
                  label: TimeFormatter.formatCount(p.likesCount),
                  onTap: () => widget.controller.reactToPost(p, 'like'),
                ),
                const SizedBox(height: 18),
                _ReelAction(
                  icon: Icons.chat_bubble_rounded,
                  label: TimeFormatter.formatCount(p.commentsCount),
                  onTap: () => CommentsSheet.show(context, p, widget.controller.currentUser),
                ),
                const SizedBox(height: 18),
                _ReelAction(
                  icon: Icons.share_rounded,
                  label: TimeFormatter.formatCount(p.sharesCount),
                  onTap: () => widget.controller.sharePost(p),
                ),
                const SizedBox(height: 18),
                _ReelAction(
                  icon: p.isSaved ? Icons.bookmark_rounded : Icons.bookmark_border_rounded,
                  color: p.isSaved ? const Color(0xFFF59E0B) : Colors.white,
                  label: 'Save',
                  onTap: () => widget.controller.toggleSavePost(p),
                ),
              ],
            ),
          ),
          Positioned(
            left: 14,
            right: 76,
            bottom: 36,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    FeatheredAvatar(name: p.author.name, imageUrl: p.author.profileImageUrl, size: 36, borderWidth: 1.5, borderColor: Colors.white),
                    const SizedBox(width: 8),
                    Text(p.author.name, style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w700, fontSize: 15)),
                    if (p.author.isVerified) ...[
                      const SizedBox(width: 4),
                      const VerifiedBadge(size: 14),
                    ],
                  ],
                ),
                if (p.content.isNotEmpty) ...[
                  const SizedBox(height: 8),
                  Text(p.content, maxLines: 3, overflow: TextOverflow.ellipsis, style: const TextStyle(color: Colors.white, fontSize: 13.5)),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _ReelAction extends StatelessWidget {
  final IconData icon;
  final Color color;
  final String label;
  final VoidCallback onTap;

  const _ReelAction({
    required this.icon,
    this.color = Colors.white,
    required this.label,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Column(
        children: [
          Icon(icon, color: color, size: 32),
          const SizedBox(height: 2),
          Text(label, style: const TextStyle(color: Colors.white, fontSize: 12, fontWeight: FontWeight.w600)),
        ],
      ),
    );
  }
}
