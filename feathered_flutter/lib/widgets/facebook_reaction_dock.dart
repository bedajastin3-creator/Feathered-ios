import 'package:flutter/material.dart';
import '../core/theme/feathered_colors.dart';
import '../core/utils/time_formatter.dart';

class FeatheredReaction {
  final String type;
  final String label;
  final String gifAsset;
  final String pngAsset;
  final Color color;

  const FeatheredReaction({
    required this.type,
    required this.label,
    required this.gifAsset,
    required this.pngAsset,
    required this.color,
  });
}

const List<FeatheredReaction> featheredReactions = [
  FeatheredReaction(
    type: 'like',
    label: 'Like',
    gifAsset: 'assets/reactions/reaction_like.gif',
    pngAsset: 'assets/reactions/reaction_fb_3d_like.png',
    color: Color(0xFF1877F2),
  ),
  FeatheredReaction(
    type: 'love',
    label: 'Love',
    gifAsset: 'assets/reactions/reaction_love.gif',
    pngAsset: 'assets/reactions/reaction_fb_3d_love.png',
    color: Color(0xFFF43F5E),
  ),
  FeatheredReaction(
    type: 'care',
    label: 'Care',
    gifAsset: 'assets/reactions/reaction_care.gif',
    pngAsset: 'assets/reactions/reaction_fb_3d_love.png',
    color: Color(0xFFF59E0B),
  ),
  FeatheredReaction(
    type: 'haha',
    label: 'Haha',
    gifAsset: 'assets/reactions/reaction_haha.gif',
    pngAsset: 'assets/reactions/reaction_fb_3d_haha.png',
    color: Color(0xFFFBBF24),
  ),
  FeatheredReaction(
    type: 'wow',
    label: 'Wow',
    gifAsset: 'assets/reactions/reaction_wow.gif',
    pngAsset: 'assets/reactions/reaction_fb_3d_wow.png',
    color: Color(0xFFFBBF24),
  ),
  FeatheredReaction(
    type: 'sad',
    label: 'Sad',
    gifAsset: 'assets/reactions/reaction_sad.gif',
    pngAsset: 'assets/reactions/reaction_fb_3d_sad.png',
    color: Color(0xFFFBBF24),
  ),
  FeatheredReaction(
    type: 'angry',
    label: 'Angry',
    gifAsset: 'assets/reactions/reaction_angry.gif',
    pngAsset: 'assets/reactions/reaction_fb_3d_angry.png',
    color: Color(0xFFEA580C),
  ),
];

FeatheredReaction? getReactionByType(String? type) {
  if (type == null || type.isEmpty) return null;
  final lower = type.toLowerCase();
  for (final r in featheredReactions) {
    if (r.type == lower) return r;
  }
  return null;
}

/// Floating 3D Animated Reactions Dock matching Kotlin `FacebookReactionDock.kt`.
class FacebookReactionDock extends StatefulWidget {
  final ValueChanged<String> onSelect;
  final VoidCallback onDismiss;

  const FacebookReactionDock({
    super.key,
    required this.onSelect,
    required this.onDismiss,
  });

  @override
  State<FacebookReactionDock> createState() => _FacebookReactionDockState();
}

class _FacebookReactionDockState extends State<FacebookReactionDock> {
  int? _hoveredIndex;

  @override
  Widget build(BuildContext context) {
    final c = context.appColors;
    return Material(
      color: Colors.transparent,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
        decoration: BoxDecoration(
          color: c.bgCard.withValues(alpha: 0.98),
          borderRadius: BorderRadius.circular(36),
          border: Border.all(color: c.borderStrong, width: 1.2),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.35),
              blurRadius: 22,
              offset: const Offset(0, 8),
            ),
          ],
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.end,
          children: List.generate(featheredReactions.length, (i) {
            final reaction = featheredReactions[i];
            final isHovered = _hoveredIndex == i;
            return GestureDetector(
              onTapDown: (_) => setState(() => _hoveredIndex = i),
              onTap: () {
                widget.onSelect(reaction.type);
                widget.onDismiss();
              },
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 4),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    if (isHovered)
                      Container(
                        margin: const EdgeInsets.only(bottom: 4),
                        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                        decoration: BoxDecoration(
                          color: const Color(0xFF020617),
                          borderRadius: BorderRadius.circular(10),
                          border: Border.all(color: const Color(0xFF334155)),
                        ),
                        child: Text(
                          reaction.label,
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 11,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                    AnimatedScale(
                      scale: isHovered ? 1.55 : 1.0,
                      duration: const Duration(milliseconds: 140),
                      curve: Curves.easeOutBack,
                      child: Image.asset(
                        reaction.gifAsset,
                        width: 36,
                        height: 36,
                        fit: BoxFit.contain,
                        errorBuilder: (_, __, ___) => Image.asset(
                          reaction.pngAsset,
                          width: 36,
                          height: 36,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            );
          }),
        ),
      ),
    );
  }
}

class ReactionSummaryRow extends StatelessWidget {
  final int count;
  final VoidCallback onTap;

  const ReactionSummaryRow({
    super.key,
    required this.count,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final c = context.appColors;
    final sample = [
      featheredReactions[0],
      featheredReactions[1],
      featheredReactions[3],
    ];
    return GestureDetector(
      onTap: onTap,
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          SizedBox(
            width: 48,
            height: 20,
            child: Stack(
              children: List.generate(sample.length, (i) {
                return Positioned(
                  left: i * 14.0,
                  child: Container(
                    width: 20,
                    height: 20,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: c.bgCard,
                      border: Border.all(color: c.bgSurface, width: 1.2),
                    ),
                    child: ClipOval(
                      child: Image.asset(sample[i].pngAsset, fit: BoxFit.cover),
                    ),
                  ),
                );
              }),
            ),
          ),
          const SizedBox(width: 6),
          Text(
            count == 1 ? '1 Reaction' : '${TimeFormatter.formatCount(count)} Reactions',
            style: TextStyle(
              fontSize: 13,
              fontWeight: FontWeight.w600,
              color: c.textPrimary,
            ),
          ),
        ],
      ),
    );
  }
}
