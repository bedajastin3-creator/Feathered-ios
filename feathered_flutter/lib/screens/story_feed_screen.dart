import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import '../services/stories_api_service.dart';
import '../state/app_controller.dart';
import '../widgets/feathered_avatar.dart';

class StoryFeedScreen extends StatefulWidget {
  final AppController controller;

  const StoryFeedScreen({super.key, required this.controller});

  @override
  State<StoryFeedScreen> createState() => _StoryFeedScreenState();
}

class _StoryFeedScreenState extends State<StoryFeedScreen> {
  final _reply = TextEditingController();
  int _index = 0;

  @override
  void initState() {
    super.initState();
    final sel = widget.controller.selectedStory;
    if (sel != null) {
      final found = widget.controller.stories.indexWhere((s) => s.id == sel.id);
      if (found >= 0) _index = found;
    }
  }

  @override
  void dispose() {
    _reply.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final stories = widget.controller.stories;
    if (stories.isEmpty) {
      return Scaffold(
        backgroundColor: Colors.black,
        body: Center(
          child: TextButton(
            onPressed: widget.controller.navigateBack,
            child: const Text('No active stories. Go back', style: TextStyle(color: Colors.white)),
          ),
        ),
      );
    }
    final safeIdx = _index.clamp(0, stories.length - 1);
    final story = stories[safeIdx];

    return Scaffold(
      backgroundColor: Colors.black,
      body: SafeArea(
        child: Stack(
          fit: StackFit.expand,
          children: [
            if (story.mediaUrl.isNotEmpty)
              CachedNetworkImage(imageUrl: story.mediaUrl, fit: BoxFit.contain)
            else
              Container(color: const Color(0xFF1877F2)),
            Positioned(
              left: 12,
              right: 12,
              top: 10,
              child: Column(
                children: [
                  Row(
                    children: List.generate(stories.length, (i) {
                      return Expanded(
                        child: Container(
                          height: 3,
                          margin: const EdgeInsets.symmetric(horizontal: 2),
                          decoration: BoxDecoration(
                            color: i <= safeIdx ? Colors.white : Colors.white30,
                            borderRadius: BorderRadius.circular(3),
                          ),
                        ),
                      );
                    }),
                  ),
                  const SizedBox(height: 10),
                  Row(
                    children: [
                      FeatheredAvatar(name: story.author.name, imageUrl: story.author.profileImageUrl, size: 36),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Text(story.author.name, style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w700)),
                      ),
                      IconButton(
                        icon: const Icon(Icons.close_rounded, color: Colors.white),
                        onPressed: widget.controller.navigateBack,
                      ),
                    ],
                  ),
                ],
              ),
            ),
            if (story.caption.isNotEmpty)
              Positioned(
                left: 20,
                right: 20,
                bottom: 84,
                child: Text(
                  story.caption,
                  textAlign: TextAlign.center,
                  style: const TextStyle(color: Colors.white, fontSize: 16, fontWeight: FontWeight.w600, shadows: [Shadow(blurRadius: 8, color: Colors.black)]),
                ),
              ),
            Positioned(
              left: 12,
              right: 12,
              bottom: 16,
              child: Row(
                children: [
                  Expanded(
                    child: TextField(
                      controller: _reply,
                      style: const TextStyle(color: Colors.white),
                      decoration: InputDecoration(
                        hintText: 'Reply to story...',
                        hintStyle: const TextStyle(color: Colors.white70),
                        fillColor: Colors.white.withValues(alpha: 0.16),
                        border: OutlineInputBorder(borderRadius: BorderRadius.circular(24), borderSide: BorderSide.none),
                        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
                      ),
                      onSubmitted: (txt) async {
                        if (txt.trim().isEmpty) return;
                        _reply.clear();
                        await StoriesApiService.instance.replyToStory(story.id, widget.controller.currentUser.id, txt.trim());
                      },
                    ),
                  ),
                  IconButton(
                    icon: const Icon(Icons.favorite_border_rounded, color: Colors.white, size: 28),
                    onPressed: () => StoriesApiService.instance.reactToStory(story.id, widget.controller.currentUser.id, 'love'),
                  ),
                  IconButton(
                    icon: const Icon(Icons.chevron_right_rounded, color: Colors.white, size: 30),
                    onPressed: () {
                      if (safeIdx + 1 < stories.length) {
                        setState(() => _index = safeIdx + 1);
                      } else {
                        widget.controller.navigateBack();
                      }
                    },
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
