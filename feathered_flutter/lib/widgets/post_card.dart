import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';
import '../core/theme/feathered_colors.dart';
import '../core/utils/time_formatter.dart';
import '../models/feed_extras_model.dart';
import '../models/post_model.dart';
import '../models/user_model.dart';
import 'animated_post_background.dart';
import 'facebook_reaction_dock.dart';
import 'feathered_avatar.dart';

class PostCard extends StatefulWidget {
  final Post post;
  final User currentUser;
  final List<RealityBackground> realityBackgrounds;
  final ValueChanged<String> onReact;
  final VoidCallback onCommentTap;
  final VoidCallback onShareTap;
  final VoidCallback onSaveTap;
  final ValueChanged<User> onAuthorTap;
  final ValueChanged<String> onHashtagTap;
  final VoidCallback? onVideoTap;
  final VoidCallback? onDeleteTap;
  final VoidCallback? onReportTap;

  const PostCard({
    super.key,
    required this.post,
    required this.currentUser,
    this.realityBackgrounds = const [],
    required this.onReact,
    required this.onCommentTap,
    required this.onShareTap,
    required this.onSaveTap,
    required this.onAuthorTap,
    required this.onHashtagTap,
    this.onVideoTap,
    this.onDeleteTap,
    this.onReportTap,
  });

  @override
  State<PostCard> createState() => _PostCardState();
}

class _PostCardState extends State<PostCard> {
  bool _showDock = false;
  bool _expanded = false;

  @override
  Widget build(BuildContext context) {
    final c = context.appColors;
    final p = widget.post;
    final reaction = getReactionByType(p.myReaction);
    final images = p.getFeedImageUrls();
    final hasBg = (p.backgroundStyle?.isNotEmpty ?? false) && images.isEmpty && !p.isVideoPost;
    final isOwner = widget.currentUser.id > 0 && widget.currentUser.id == (p.userId > 0 ? p.userId : p.author.id);

    return Container(
      margin: const EdgeInsets.only(bottom: 8),
      decoration: BoxDecoration(
        color: c.bgCard,
        border: Border(
          top: BorderSide(color: c.sectionDivider, width: 0.6),
          bottom: BorderSide(color: c.sectionDivider, width: 0.6),
        ),
      ),
      child: Stack(
        clipBehavior: Clip.none,
        children: [
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Header
              Padding(
                padding: const EdgeInsets.fromLTRB(12, 12, 6, 8),
                child: Row(
                  children: [
                    FeatheredAvatar(
                      name: p.author.name,
                      imageUrl: p.author.profileImageUrl,
                      size: 42,
                      showOnlineDot: p.author.isOnline,
                      onTap: () => widget.onAuthorTap(p.author),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: GestureDetector(
                        onTap: () => widget.onAuthorTap(p.author),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              children: [
                                Flexible(
                                  child: Text(
                                    p.author.name,
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    style: TextStyle(
                                      fontSize: 15,
                                      fontWeight: FontWeight.w700,
                                      color: c.textPrimary,
                                    ),
                                  ),
                                ),
                                if (p.author.isVerified) ...[
                                  const SizedBox(width: 4),
                                  const VerifiedBadge(size: 15),
                                ],
                                if (p.feeling != null && p.feeling!.isNotEmpty) ...[
                                  Flexible(
                                    child: Text(
                                      ' is feeling ${p.feeling}',
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                      style: TextStyle(fontSize: 13, color: c.textSecondary),
                                    ),
                                  ),
                                ],
                              ],
                            ),
                            const SizedBox(height: 1),
                            Row(
                              children: [
                                Text(
                                  TimeFormatter.formatRelativeTime(p.createdAt ?? p.timestamp),
                                  style: TextStyle(fontSize: 12, color: c.textMuted),
                                ),
                                const SizedBox(width: 5),
                                Icon(
                                  p.visibility == 'private'
                                      ? Icons.lock_outline_rounded
                                      : Icons.public_rounded,
                                  size: 13,
                                  color: c.textMuted,
                                ),
                                if (p.location != null && p.location!.isNotEmpty) ...[
                                  const SizedBox(width: 6),
                                  Flexible(
                                    child: Text(
                                      '• ${p.location}',
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                      style: TextStyle(fontSize: 12, color: c.textMuted),
                                    ),
                                  ),
                                ],
                              ],
                            ),
                          ],
                        ),
                      ),
                    ),
                    IconButton(
                      onPressed: widget.onSaveTap,
                      icon: Icon(
                        p.isSaved ? Icons.bookmark_rounded : Icons.bookmark_border_rounded,
                        color: p.isSaved ? c.brandAmber : c.textSecondary,
                        size: 22,
                      ),
                    ),
                    PopupMenuButton<String>(
                      icon: Icon(Icons.more_horiz_rounded, color: c.textSecondary),
                      color: c.bgCardElevated,
                      onSelected: (val) {
                        if (val == 'delete') widget.onDeleteTap?.call();
                        if (val == 'report') widget.onReportTap?.call();
                        if (val == 'save') widget.onSaveTap();
                      },
                      itemBuilder: (_) => [
                        PopupMenuItem(
                          value: 'save',
                          child: Text(p.isSaved ? 'Remove bookmark' : 'Save post'),
                        ),
                        if (isOwner)
                          const PopupMenuItem(
                            value: 'delete',
                            child: Text('Delete post', style: TextStyle(color: Color(0xFFEF4444))),
                          )
                        else
                          const PopupMenuItem(value: 'report', child: Text('Report post')),
                      ],
                    ),
                  ],
                ),
              ),

              // Text or Colored/Reality Background
              if (hasBg)
                AnimatedPostBackground(
                  backgroundStyle: p.backgroundStyle!,
                  text: p.content,
                  realityBackgrounds: widget.realityBackgrounds,
                )
              else if (p.content.isNotEmpty)
                Padding(
                  padding: const EdgeInsets.fromLTRB(12, 2, 12, 10),
                  child: GestureDetector(
                    onTap: () => setState(() => _expanded = !_expanded),
                    child: _RichContentText(
                      text: p.content,
                      maxLines: _expanded ? null : 6,
                      onHashtagTap: widget.onHashtagTap,
                    ),
                  ),
                ),

              // Job card metadata (Groups Careers)
              if (p.jobTitle != null && p.jobTitle!.isNotEmpty)
                Container(
                  margin: const EdgeInsets.fromLTRB(12, 0, 12, 10),
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: c.bgCardElevated,
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(color: c.border),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        p.jobTitle!,
                        style: TextStyle(fontSize: 15, fontWeight: FontWeight.w700, color: c.textPrimary),
                      ),
                      if (p.company != null && p.company!.isNotEmpty)
                        Text(p.company!, style: TextStyle(fontSize: 13, color: c.primaryBlue)),
                      if (p.salary != null && p.salary!.isNotEmpty)
                        Padding(
                          padding: const EdgeInsets.only(top: 4),
                          child: Text('Salary: ${p.salary}', style: TextStyle(fontSize: 12.5, color: c.successText)),
                        ),
                    ],
                  ),
                ),

              // Video Poster
              if (p.isVideoPost)
                GestureDetector(
                  onTap: widget.onVideoTap,
                  child: Container(
                    width: double.infinity,
                    height: 280,
                    color: Colors.black,
                    child: Stack(
                      alignment: Alignment.center,
                      children: [
                        if (p.getPosterUrl().isNotEmpty)
                          Positioned.fill(
                            child: CachedNetworkImage(
                              imageUrl: p.getPosterUrl(),
                              fit: BoxFit.cover,
                              errorWidget: (_, __, ___) => const ColoredBox(color: Color(0xFF0F172A)),
                            ),
                          ),
                        Container(
                          width: 62,
                          height: 62,
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            color: Colors.black.withValues(alpha: 0.60),
                            border: Border.all(color: Colors.white70, width: 2),
                          ),
                          child: const Icon(Icons.play_arrow_rounded, color: Colors.white, size: 36),
                        ),
                        Positioned(
                          right: 10,
                          top: 10,
                          child: Container(
                            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                            decoration: BoxDecoration(
                              color: Colors.black.withValues(alpha: 0.65),
                              borderRadius: BorderRadius.circular(12),
                            ),
                            child: const Text(
                              'HD VIDEO',
                              style: TextStyle(color: Colors.white, fontSize: 10, fontWeight: FontWeight.w700),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                )
              else if (images.isNotEmpty)
                _MediaGrid(urls: images),

              // Link preview card
              if (p.linkPreview != null && p.linkPreview!.url.isNotEmpty)
                _LinkPreviewCard(preview: p.linkPreview!),

              // Stats row
              Padding(
                padding: const EdgeInsets.fromLTRB(12, 10, 12, 8),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    if (p.likesCount > 0)
                      ReactionSummaryRow(count: p.likesCount, onTap: widget.onCommentTap)
                    else
                      const SizedBox.shrink(),
                    Row(
                      children: [
                        if (p.commentsCount > 0)
                          Text(
                            '${TimeFormatter.formatCount(p.commentsCount)} comments',
                            style: TextStyle(fontSize: 12.5, color: c.textSecondary),
                          ),
                        if (p.commentsCount > 0 && p.sharesCount > 0)
                          Text('  •  ', style: TextStyle(color: c.textMuted)),
                        if (p.sharesCount > 0)
                          Text(
                            '${TimeFormatter.formatCount(p.sharesCount)} shares',
                            style: TextStyle(fontSize: 12.5, color: c.textSecondary),
                          ),
                      ],
                    ),
                  ],
                ),
              ),

              Divider(height: 1, thickness: 0.8, color: c.border),

              // Actions Row
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    GestureDetector(
                      onTap: () {
                        if (_showDock) {
                          setState(() => _showDock = false);
                        } else {
                          widget.onReact(p.myReaction ?? 'like');
                        }
                      },
                      onLongPress: () => setState(() => _showDock = true),
                      child: Container(
                        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
                        decoration: BoxDecoration(
                          color: c.postActionPillBg,
                          borderRadius: BorderRadius.circular(20),
                        ),
                        child: Row(
                          children: [
                            if (reaction != null)
                              Image.asset(reaction.pngAsset, width: 20, height: 20)
                            else
                              Icon(
                                p.isLiked ? Icons.favorite_rounded : Icons.favorite_border_rounded,
                                size: 20,
                                color: p.isLiked ? const Color(0xFFF43F5E) : c.textPrimary,
                              ),
                            const SizedBox(width: 6),
                            Text(
                              reaction?.label ?? 'Like',
                              style: TextStyle(
                                fontSize: 13.5,
                                fontWeight: FontWeight.w700,
                                color: reaction?.color ?? (p.isLiked ? const Color(0xFFF43F5E) : c.textPrimary),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                    _ActionPill(
                      icon: Icons.chat_bubble_outline_rounded,
                      label: 'Comment',
                      onTap: widget.onCommentTap,
                    ),
                    _ActionPill(
                      icon: Icons.share_outlined,
                      label: 'Share',
                      onTap: widget.onShareTap,
                    ),
                  ],
                ),
              ),
            ],
          ),

          // Floating 3D Animated Reaction Dock
          if (_showDock)
            Positioned(
              left: 10,
              bottom: 54,
              child: FacebookReactionDock(
                onSelect: (type) => widget.onReact(type),
                onDismiss: () => setState(() => _showDock = false),
              ),
            ),
        ],
      ),
    );
  }
}

class _ActionPill extends StatelessWidget {
  final IconData icon;
  final String label;
  final VoidCallback onTap;

  const _ActionPill({required this.icon, required this.label, required this.onTap});

  @override
  Widget build(BuildContext context) {
    final c = context.appColors;
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
        decoration: BoxDecoration(
          color: c.postActionPillBg,
          borderRadius: BorderRadius.circular(20),
        ),
        child: Row(
          children: [
            Icon(icon, size: 19, color: c.textPrimary),
            const SizedBox(width: 6),
            Text(
              label,
              style: TextStyle(fontSize: 13.5, fontWeight: FontWeight.w600, color: c.textPrimary),
            ),
          ],
        ),
      ),
    );
  }
}

class _MediaGrid extends StatelessWidget {
  final List<String> urls;

  const _MediaGrid({required this.urls});

  @override
  Widget build(BuildContext context) {
    if (urls.length == 1) {
      return CachedNetworkImage(
        imageUrl: urls.first,
        width: double.infinity,
        fit: BoxFit.cover,
        placeholder: (_, __) => Container(height: 240, color: const Color(0xFF1E293B)),
        errorWidget: (_, __, ___) => const SizedBox.shrink(),
      );
    }
    final display = urls.take(4).toList();
    return GridView.builder(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 2,
        crossAxisSpacing: 2,
        mainAxisSpacing: 2,
        childAspectRatio: 1,
      ),
      itemCount: display.length,
      itemBuilder: (_, i) {
        final extra = i == 3 && urls.length > 4 ? urls.length - 4 : 0;
        return Stack(
          fit: StackFit.expand,
          children: [
            CachedNetworkImage(imageUrl: display[i], fit: BoxFit.cover),
            if (extra > 0)
              Container(
                color: Colors.black54,
                alignment: Alignment.center,
                child: Text(
                  '+$extra',
                  style: const TextStyle(color: Colors.white, fontSize: 26, fontWeight: FontWeight.w700),
                ),
              ),
          ],
        );
      },
    );
  }
}

class _LinkPreviewCard extends StatelessWidget {
  final LinkPreview preview;

  const _LinkPreviewCard({required this.preview});

  @override
  Widget build(BuildContext context) {
    final c = context.appColors;
    return GestureDetector(
      onTap: () async {
        final uri = Uri.tryParse(preview.url);
        if (uri != null) await launchUrl(uri, mode: LaunchMode.externalApplication);
      },
      child: Container(
        margin: const EdgeInsets.fromLTRB(12, 4, 12, 4),
        decoration: BoxDecoration(
          color: c.bgCardElevated,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: c.border),
        ),
        clipBehavior: Clip.antiAlias,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            if (preview.image != null && preview.image!.isNotEmpty && !preview.isFaviconOnly)
              CachedNetworkImage(
                imageUrl: preview.image!,
                width: double.infinity,
                height: 160,
                fit: BoxFit.cover,
                errorWidget: (_, __, ___) => const SizedBox.shrink(),
              ),
            Padding(
              padding: const EdgeInsets.all(10),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    preview.domain.toUpperCase(),
                    style: TextStyle(fontSize: 10.5, fontWeight: FontWeight.w700, color: c.textMuted),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    preview.title,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(fontSize: 14, fontWeight: FontWeight.w600, color: c.textPrimary),
                  ),
                  if (preview.description.isNotEmpty)
                    Text(
                      preview.description,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(fontSize: 12, color: c.textSecondary),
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

class _RichContentText extends StatelessWidget {
  final String text;
  final int? maxLines;
  final ValueChanged<String> onHashtagTap;

  const _RichContentText({required this.text, this.maxLines, required this.onHashtagTap});

  @override
  Widget build(BuildContext context) {
    final c = context.appColors;
    final words = text.split(' ');
    return Wrap(
      spacing: 4,
      runSpacing: 2,
      children: words.map((w) {
        final isTag = w.startsWith('#') && w.length > 2;
        final isMention = w.startsWith('@') && w.length > 2;
        if (isTag || isMention) {
          return GestureDetector(
            onTap: isTag ? () => onHashtagTap(w) : null,
            child: Text(
              w,
              style: TextStyle(
                fontSize: 14.5,
                height: 1.4,
                color: c.accentBlue,
                fontWeight: FontWeight.w600,
              ),
            ),
          );
        }
        return Text(
          w,
          style: TextStyle(fontSize: 14.5, height: 1.4, color: c.textBody),
        );
      }).toList(),
    );
  }
}
