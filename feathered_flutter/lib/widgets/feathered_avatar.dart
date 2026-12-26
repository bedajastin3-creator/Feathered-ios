import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import '../core/theme/feathered_colors.dart';
import '../core/utils/media_url_helpers.dart';

class FeatheredAvatar extends StatelessWidget {
  final String name;
  final String imageUrl;
  final double size;
  final double borderWidth;
  final Color? borderColor;
  final bool showOnlineDot;
  final VoidCallback? onTap;

  const FeatheredAvatar({
    super.key,
    required this.name,
    this.imageUrl = '',
    this.size = 40,
    this.borderWidth = 0,
    this.borderColor,
    this.showOnlineDot = false,
    this.onTap,
  });

  String get _initials {
    final parts = name.trim().split(RegExp(r'\s+')).where((e) => e.isNotEmpty).toList();
    if (parts.isEmpty) return 'F';
    if (parts.length == 1) return parts.first[0].toUpperCase();
    return '${parts.first[0]}${parts.last[0]}'.toUpperCase();
  }

  @override
  Widget build(BuildContext context) {
    final c = context.appColors;
    final resolved = MediaUrlHelpers.resolveUrl(imageUrl);

    final avatar = Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: c.bgChip,
        border: borderWidth > 0
            ? Border.all(color: borderColor ?? c.avatarBorder, width: borderWidth)
            : null,
      ),
      child: ClipOval(
        child: resolved.isNotEmpty
            ? CachedNetworkImage(
                imageUrl: resolved,
                fit: BoxFit.cover,
                width: size,
                height: size,
                errorWidget: (_, __, ___) => _initialsWidget(c),
                placeholder: (_, __) => _initialsWidget(c),
              )
            : _initialsWidget(c),
      ),
    );

    final wrapped = showOnlineDot
        ? Stack(
            clipBehavior: Clip.none,
            children: [
              avatar,
              Positioned(
                right: 0,
                bottom: 0,
                child: Container(
                  width: size * 0.28,
                  height: size * 0.28,
                  decoration: BoxDecoration(
                    color: const Color(0xFF10B981),
                    shape: BoxShape.circle,
                    border: Border.all(color: c.bgSurface, width: 2),
                  ),
                ),
              ),
            ],
          )
        : avatar;

    if (onTap == null) return wrapped;
    return GestureDetector(onTap: onTap, child: wrapped);
  }

  Widget _initialsWidget(FeatheredColors c) => Container(
        color: c.primaryBlue.withValues(alpha: 0.22),
        alignment: Alignment.center,
        child: Text(
          _initials,
          style: TextStyle(
            color: c.primaryBlue,
            fontWeight: FontWeight.w700,
            fontSize: size * 0.36,
          ),
        ),
      );
}

/// Exact 12-point scalloped rosette verified badge from Kotlin `ic_verified_badge.xml`.
class VerifiedBadge extends StatelessWidget {
  final double size;

  const VerifiedBadge({super.key, this.size = 16});

  @override
  Widget build(BuildContext context) {
    return CustomPaint(
      size: Size(size, size),
      painter: _VerifiedBadgePainter(),
    );
  }
}

class _VerifiedBadgePainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final sx = size.width / 24.0;
    final sy = size.height / 24.0;

    final badgePath = Path()
      ..moveTo(10.85 * sx, 2.14 * sy)
      ..quadraticBezierTo(12.00 * sx, 1.00 * sy, 13.15 * sx, 2.14 * sy)
      ..quadraticBezierTo(14.30 * sx, 3.29 * sy, 15.90 * sx, 2.92 * sy)
      ..quadraticBezierTo(17.50 * sx, 2.54 * sy, 17.92 * sx, 4.10 * sy)
      ..quadraticBezierTo(18.34 * sx, 5.66 * sy, 19.90 * sx, 6.10 * sy)
      ..quadraticBezierTo(21.46 * sx, 6.54 * sy, 21.08 * sx, 8.10 * sy)
      ..quadraticBezierTo(20.71 * sx, 9.70 * sy, 21.86 * sx, 10.85 * sy)
      ..quadraticBezierTo(23.00 * sx, 12.00 * sy, 21.86 * sx, 13.15 * sy)
      ..quadraticBezierTo(20.71 * sx, 14.30 * sy, 21.08 * sx, 15.90 * sy)
      ..quadraticBezierTo(21.46 * sx, 17.50 * sy, 19.90 * sx, 17.92 * sy)
      ..quadraticBezierTo(18.34 * sx, 18.34 * sy, 17.92 * sx, 19.90 * sy)
      ..quadraticBezierTo(17.50 * sx, 21.46 * sy, 15.90 * sx, 21.08 * sy)
      ..quadraticBezierTo(14.30 * sx, 20.71 * sy, 13.15 * sx, 21.86 * sy)
      ..quadraticBezierTo(12.00 * sx, 23.00 * sy, 10.85 * sx, 21.86 * sy)
      ..quadraticBezierTo(9.70 * sx, 20.71 * sy, 8.10 * sx, 21.08 * sy)
      ..quadraticBezierTo(6.54 * sx, 21.46 * sy, 6.10 * sx, 19.90 * sy)
      ..quadraticBezierTo(5.66 * sx, 18.34 * sy, 4.10 * sx, 17.92 * sy)
      ..quadraticBezierTo(2.54 * sx, 17.50 * sy, 2.92 * sx, 15.90 * sy)
      ..quadraticBezierTo(3.29 * sx, 14.30 * sy, 2.14 * sx, 13.15 * sy)
      ..quadraticBezierTo(1.00 * sx, 12.00 * sy, 2.14 * sx, 10.85 * sy)
      ..quadraticBezierTo(3.29 * sx, 9.70 * sy, 2.92 * sx, 8.10 * sy)
      ..quadraticBezierTo(2.54 * sx, 6.54 * sy, 4.10 * sx, 6.10 * sy)
      ..quadraticBezierTo(5.66 * sx, 5.66 * sy, 6.10 * sx, 4.10 * sy)
      ..quadraticBezierTo(6.54 * sx, 2.54 * sy, 8.10 * sx, 2.92 * sy)
      ..quadraticBezierTo(9.70 * sx, 3.29 * sy, 10.85 * sx, 2.14 * sy)
      ..close();

    canvas.drawPath(
      badgePath,
      Paint()
        ..color = const Color(0xFF1877F2)
        ..style = PaintingStyle.fill,
    );

    final checkPath = Path()
      ..moveTo(7.3 * sx, 12.3 * sy)
      ..lineTo(10.4 * sx, 15.4 * sy)
      ..lineTo(16.7 * sx, 8.7 * sy);

    canvas.drawPath(
      checkPath,
      Paint()
        ..color = Colors.white
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2.5 * sx
        ..strokeCap = StrokeCap.round
        ..strokeJoin = StrokeJoin.round,
    );
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
