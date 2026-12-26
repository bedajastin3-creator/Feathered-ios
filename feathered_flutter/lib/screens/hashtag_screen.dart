import 'package:flutter/material.dart';
import '../core/theme/feathered_colors.dart';
import '../models/post_model.dart';
import '../services/posts_api_service.dart';
import '../state/app_controller.dart';
import '../widgets/comments_sheet.dart';
import '../widgets/empty_state.dart';
import '../widgets/post_card.dart';

class HashtagScreen extends StatefulWidget {
  final AppController controller;

  const HashtagScreen({super.key, required this.controller});

  @override
  State<HashtagScreen> createState() => _HashtagScreenState();
}

class _HashtagScreenState extends State<HashtagScreen> {
  List<Post> _posts = [];
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    final list = await PostsApiService.instance.fetchPostsByHashtag(widget.controller.activeHashtag);
    if (mounted) {
      setState(() {
        _posts = list;
        _loading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final c = context.appColors;
    return Scaffold(
      backgroundColor: c.bgScreen,
      appBar: AppBar(
        leading: IconButton(icon: const Icon(Icons.arrow_back_ios_new_rounded), onPressed: widget.controller.navigateBack),
        title: Text('#${widget.controller.activeHashtag}', style: const TextStyle(fontWeight: FontWeight.w700)),
      ),
      body: _loading
          ? const Center(child: CircularProgressIndicator())
          : _posts.isEmpty
              ? EmptyStateWidget(
                  icon: Icons.tag_rounded,
                  title: 'No posts for #${widget.controller.activeHashtag}',
                )
              : ListView.builder(
                  itemCount: _posts.length,
                  itemBuilder: (_, i) {
                    final post = _posts[i];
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
                    );
                  },
                ),
    );
  }
}
