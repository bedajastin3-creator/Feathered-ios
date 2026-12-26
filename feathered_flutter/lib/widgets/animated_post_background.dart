import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import '../models/feed_extras_model.dart';

/// Renders Feathered solid, gradient, and Reality (`reality:<id>|...`) post backgrounds.
class AnimatedPostBackground extends StatelessWidget {
  final String backgroundStyle;
  final String text;
  final List<RealityBackground> realityBackgrounds;

  const AnimatedPostBackground({
    super.key,
    required this.backgroundStyle,
    required this.text,
    this.realityBackgrounds = const [],
  });

  static const Map<String, List<Color>> presetGradients = {
    'blue': [Color(0xFF1877F2), Color(0xFF0A47A9)],
    'ocean': [Color(0xFF0EA5E9), Color(0xFF1D4ED8)],
    'sunset': [Color(0xFFF97316), Color(0xFFEF4444)],
    'purple': [Color(0xFF7C3AED), Color(0xFFEC4899)],
    'emerald': [Color(0xFF10B981), Color(0xFF047857)],
    'midnight': [Color(0xFF0F172A), Color(0xFF1E3A8A)],
    'gold': [Color(0xFFF59E0B), Color(0xFFD97706)],
    'crimson': [Color(0xFFDC2626), Color(0xFF7F1D1D)],
  };

  List<Color> _resolveGradient() {
    final key = backgroundStyle.toLowerCase();
    for (final entry in presetGradients.entries) {
      if (key.contains(entry.key)) return entry.value;
    }
    final hexMatch = RegExp(r'#([0-9a-fA-F]{6})').allMatches(backgroundStyle).toList();
    if (hexMatch.length >= 2) {
      return [
        Color(int.parse('FF${hexMatch[0].group(1)}', radix: 16)),
        Color(int.parse('FF${hexMatch[1].group(1)}', radix: 16)),
      ];
    }
    if (hexMatch.length == 1) {
      final c = Color(int.parse('FF${hexMatch[0].group(1)}', radix: 16));
      return [c, c.withValues(alpha: 0.78)];
    }
    return presetGradients['blue']!;
  }

  RealityBackground? _findReality() {
    if (!backgroundStyle.startsWith('reality:')) return null;
    final parts = backgroundStyle.split('|');
    final id = parts.first.replaceFirst('reality:', '').trim();
    for (final b in realityBackgrounds) {
      if (b.id == id) return b;
    }
    return null;
  }

  @override
  Widget build(BuildContext context) {
    final reality = _findReality();
    final imageUrl = reality?.feedUrl.isNotEmpty == true
        ? reality!.feedUrl
        : (backgroundStyle.startsWith('http') ? backgroundStyle : null);

    return Container(
      width: double.infinity,
      constraints: const BoxConstraints(minHeight: 240),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: _resolveGradient(),
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
      ),
      child: Stack(
        alignment: Alignment.center,
        children: [
          if (imageUrl != null && !imageUrl.toLowerCase().contains('.mp4'))
            Positioned.fill(
              child: CachedNetworkImage(
                imageUrl: imageUrl,
                fit: BoxFit.cover,
                errorWidget: (_, __, ___) => const SizedBox.shrink(),
              ),
            ),
          if (imageUrl != null)
            Positioned.fill(
              child: Container(color: Colors.black.withValues(alpha: 0.28)),
            ),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 32),
            child: Text(
              text,
              textAlign: TextAlign.center,
              style: TextStyle(
                color: Colors.white,
                fontSize: text.length < 80 ? 24 : 19,
                height: 1.32,
                fontWeight: FontWeight.w700,
                shadows: const [
                  Shadow(color: Colors.black54, blurRadius: 8, offset: Offset(0, 2)),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
