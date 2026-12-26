import 'package:flutter/material.dart';
import '../core/theme/feathered_colors.dart';
import '../core/utils/time_formatter.dart';
import '../models/feed_extras_model.dart';
import '../models/post_model.dart';
import '../models/user_model.dart';
import '../services/feed_interaction_api_service.dart';
import 'feathered_avatar.dart';

class CommentsSheet extends StatefulWidget {
  final Post post;
  final User currentUser;

  const CommentsSheet({super.key, required this.post, required this.currentUser});

  static Future<void> show(BuildContext context, Post post, User currentUser) {
    return showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      builder: (_) => CommentsSheet(post: post, currentUser: currentUser),
    );
  }

  @override
  State<CommentsSheet> createState() => _CommentsSheetState();
}

class _CommentsSheetState extends State<CommentsSheet> {
  final _input = TextEditingController();
  List<Comment> _comments = [];
  bool _loading = true;
  bool _sending = false;
  Comment? _replyTarget;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    setState(() => _loading = true);
    final list = await FeedInteractionApiService.instance.fetchComments(
      post: widget.post,
      viewerId: widget.currentUser.id,
    );
    if (mounted) {
      setState(() {
        _comments = list;
        _loading = false;
      });
    }
  }

  Future<void> _send() async {
    final text = _input.text.trim();
    if (text.isEmpty || widget.currentUser.isGuest || _sending) return;
    setState(() => _sending = true);
    final created = await FeedInteractionApiService.instance.addComment(
      post: widget.post,
      userId: widget.currentUser.id,
      text: text,
      parentCommentId: _replyTarget?.id,
    );
    if (mounted) {
      _input.clear();
      setState(() {
        _sending = false;
        _replyTarget = null;
        if (created != null) {
          _comments = [..._comments, created];
        }
      });
      if (created == null) _load();
    }
  }

  @override
  void dispose() {
    _input.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final c = context.appColors;
    final bottomInset = MediaQuery.of(context).viewInsets.bottom;

    return Padding(
      padding: EdgeInsets.only(bottom: bottomInset),
      child: SizedBox(
        height: MediaQuery.of(context).size.height * 0.72,
        child: Column(
          children: [
            const SizedBox(height: 10),
            Container(
              width: 40,
              height: 4,
              decoration: BoxDecoration(color: c.borderStrong, borderRadius: BorderRadius.circular(4)),
            ),
            Padding(
              padding: const EdgeInsets.all(14),
              child: Text(
                'Comments (${_comments.length})',
                style: TextStyle(fontSize: 16, fontWeight: FontWeight.w700, color: c.textPrimary),
              ),
            ),
            Divider(height: 1, color: c.border),
            Expanded(
              child: _loading
                  ? const Center(child: CircularProgressIndicator())
                  : _comments.isEmpty
                      ? Center(
                          child: Text('No comments yet. Start the conversation!', style: TextStyle(color: c.textSecondary)),
                        )
                      : ListView.builder(
                          padding: const EdgeInsets.all(12),
                          itemCount: _comments.length,
                          itemBuilder: (_, i) {
                            final item = _comments[i];
                            return Padding(
                              padding: const EdgeInsets.only(bottom: 12),
                              child: Row(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  FeatheredAvatar(
                                    name: item.author.name,
                                    imageUrl: item.author.profileImageUrl,
                                    size: 36,
                                  ),
                                  const SizedBox(width: 10),
                                  Expanded(
                                    child: Column(
                                      crossAxisAlignment: CrossAxisAlignment.start,
                                      children: [
                                        Container(
                                          padding: const EdgeInsets.all(10),
                                          decoration: BoxDecoration(
                                            color: c.bgCardElevated,
                                            borderRadius: BorderRadius.circular(14),
                                          ),
                                          child: Column(
                                            crossAxisAlignment: CrossAxisAlignment.start,
                                            children: [
                                              Row(
                                                children: [
                                                  Text(
                                                    item.author.name,
                                                    style: TextStyle(
                                                      fontSize: 13.5,
                                                      fontWeight: FontWeight.w700,
                                                      color: c.textPrimary,
                                                    ),
                                                  ),
                                                  if (item.author.isVerified) ...[
                                                    const SizedBox(width: 4),
                                                    const VerifiedBadge(size: 13),
                                                  ],
                                                ],
                                              ),
                                              const SizedBox(height: 2),
                                              Text(item.text, style: TextStyle(fontSize: 14, color: c.textBody)),
                                            ],
                                          ),
                                        ),
                                        const SizedBox(height: 4),
                                        Row(
                                          children: [
                                            Text(
                                              TimeFormatter.formatRelativeTime(item.timestamp),
                                              style: TextStyle(fontSize: 11.5, color: c.textMuted),
                                            ),
                                            const SizedBox(width: 14),
                                            GestureDetector(
                                              onTap: () => FeedInteractionApiService.instance.likeComment(
                                                post: widget.post,
                                                commentId: item.id,
                                                userId: widget.currentUser.id,
                                              ),
                                              child: Text(
                                                item.likesCount > 0 ? 'Like (${item.likesCount})' : 'Like',
                                                style: TextStyle(
                                                  fontSize: 12,
                                                  fontWeight: FontWeight.w600,
                                                  color: item.isLiked ? c.primaryBlue : c.textSecondary,
                                                ),
                                              ),
                                            ),
                                            const SizedBox(width: 14),
                                            GestureDetector(
                                              onTap: () => setState(() => _replyTarget = item),
                                              child: Text(
                                                'Reply',
                                                style: TextStyle(fontSize: 12, fontWeight: FontWeight.w600, color: c.textSecondary),
                                              ),
                                            ),
                                          ],
                                        ),
                                      ],
                                    ),
                                  ),
                                ],
                              ),
                            );
                          },
                        ),
            ),
            if (_replyTarget != null)
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
                color: c.bgBlueTint,
                child: Row(
                  children: [
                    Expanded(
                      child: Text(
                        'Replying to ${_replyTarget!.author.name}',
                        style: TextStyle(fontSize: 12, color: c.primaryBlue, fontWeight: FontWeight.w600),
                      ),
                    ),
                    GestureDetector(
                      onTap: () => setState(() => _replyTarget = null),
                      child: Icon(Icons.close_rounded, size: 16, color: c.primaryBlue),
                    ),
                  ],
                ),
              ),
            SafeArea(
              top: false,
              child: Padding(
                padding: const EdgeInsets.fromLTRB(12, 8, 8, 10),
                child: Row(
                  children: [
                    FeatheredAvatar(
                      name: widget.currentUser.name,
                      imageUrl: widget.currentUser.profileImageUrl,
                      size: 34,
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: TextField(
                        controller: _input,
                        textInputAction: TextInputAction.send,
                        onSubmitted: (_) => _send(),
                        decoration: InputDecoration(
                          hintText: widget.currentUser.isGuest ? 'Sign in to comment...' : 'Write a comment...',
                          contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
                          border: OutlineInputBorder(borderRadius: BorderRadius.circular(24), borderSide: BorderSide.none),
                        ),
                      ),
                    ),
                    IconButton(
                      onPressed: _send,
                      icon: _sending
                          ? const SizedBox(width: 20, height: 20, child: CircularProgressIndicator(strokeWidth: 2))
                          : Icon(Icons.send_rounded, color: c.primaryBlue),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
