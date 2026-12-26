import 'dart:math' as math;
import 'package:flutter/material.dart';
import '../core/theme/feathered_colors.dart';
import '../models/enums_and_helpers.dart';

/// Exact reproduction of Kotlin `FeatheredBottomNav.kt`:
/// - 68dp bar with Home, MarketPoint, floating 56dp blue gradient POST button + animated loading ring, Message (with badge), Menu.
class FeatheredBottomNav extends StatefulWidget {
  final AppScreen currentScreen;
  final int unreadMessagesCount;
  final bool isLoading;
  final ValueChanged<AppScreen> onTabSelected;
  final VoidCallback onPostTap;
  final VoidCallback onMenuTap;

  const FeatheredBottomNav({
    super.key,
    required this.currentScreen,
    this.unreadMessagesCount = 0,
    this.isLoading = false,
    required this.onTabSelected,
    required this.onPostTap,
    required this.onMenuTap,
  });

  @override
  State<FeatheredBottomNav> createState() => _FeatheredBottomNavState();
}

class _FeatheredBottomNavState extends State<FeatheredBottomNav>
    with SingleTickerProviderStateMixin {
  late final AnimationController _ringController;

  @override
  void initState() {
    super.initState();
    _ringController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1350),
    )..repeat();
  }

  @override
  void dispose() {
    _ringController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final c = context.appColors;
    final bottomPad = MediaQuery.of(context).padding.bottom;

    return Container(
      padding: EdgeInsets.only(bottom: bottomPad),
      color: c.navBg,
      child: Stack(
        clipBehavior: Clip.none,
        alignment: Alignment.topCenter,
        children: [
          Container(
            height: 68,
            decoration: BoxDecoration(
              color: c.navBg,
              border: Border(top: BorderSide(color: c.navBorder, width: 1)),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withValues(alpha: c.isLight ? 0.12 : 0.45),
                  blurRadius: c.isLight ? 10 : 16,
                  offset: const Offset(0, -2),
                ),
              ],
            ),
            child: Row(
              children: [
                _NavTabItem(
                  label: 'Home',
                  icon: Icons.grid_view_rounded,
                  isActive: widget.currentScreen == AppScreen.feed,
                  onTap: () => widget.onTabSelected(AppScreen.feed),
                ),
                _NavTabItem(
                  label: 'MarketPoint',
                  icon: Icons.storefront_rounded,
                  isActive: widget.currentScreen == AppScreen.marketplace,
                  onTap: () => widget.onTabSelected(AppScreen.marketplace),
                ),
                Expanded(
                  child: GestureDetector(
                    onTap: widget.onPostTap,
                    behavior: HitTestBehavior.opaque,
                    child: Align(
                      alignment: Alignment.bottomCenter,
                      child: Padding(
                        padding: const EdgeInsets.only(bottom: 7),
                        child: Text(
                          'POST',
                          style: TextStyle(
                            fontSize: 13.5,
                            fontWeight: FontWeight.w600,
                            letterSpacing: 0.5,
                            color: c.primaryBlue,
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
                _NavTabItem(
                  label: 'Message',
                  icon: Icons.chat_bubble_rounded,
                  isActive: widget.currentScreen == AppScreen.messages,
                  badgeCount: widget.unreadMessagesCount,
                  onTap: () => widget.onTabSelected(AppScreen.messages),
                ),
                _NavTabItem(
                  label: 'Menu',
                  icon: Icons.menu_rounded,
                  isActive: false,
                  onTap: widget.onMenuTap,
                ),
              ],
            ),
          ),
          // Floating POST button with signature clockwise blue loading ring
          Positioned(
            top: -30,
            child: SizedBox(
              width: 72,
              height: 72,
              child: Stack(
                alignment: Alignment.center,
                children: [
                  if (widget.isLoading)
                    AnimatedBuilder(
                      animation: _ringController,
                      builder: (_, __) => CustomPaint(
                        size: const Size(72, 72),
                        painter: _PostLoadingRingPainter(_ringController.value * 2 * math.pi),
                      ),
                    ),
                  GestureDetector(
                    onTap: widget.onPostTap,
                    child: Container(
                      width: 56,
                      height: 56,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        gradient: const LinearGradient(
                          colors: [Color(0xFF166FE5), Color(0xFF1877F2), Color(0xFF3B82F6)],
                          begin: Alignment.topLeft,
                          end: Alignment.bottomRight,
                        ),
                        border: Border.all(color: c.navPostBorder, width: 3.5),
                        boxShadow: [
                          BoxShadow(
                            color: const Color(0xFF1877F2).withValues(alpha: 0.50),
                            blurRadius: 14,
                            offset: const Offset(0, 4),
                          ),
                        ],
                      ),
                      child: const Icon(Icons.add_rounded, color: Colors.white, size: 28),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _NavTabItem extends StatelessWidget {
  final String label;
  final IconData icon;
  final bool isActive;
  final int badgeCount;
  final VoidCallback onTap;

  const _NavTabItem({
    required this.label,
    required this.icon,
    required this.isActive,
    this.badgeCount = 0,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final c = context.appColors;
    final labelColor = isActive ? c.navActive : c.navInactive;
    final iconColor = isActive
        ? c.navActive
        : Color.lerp(c.navInactive, c.textPrimary, c.isLight ? 0.22 : 0.20)!;
    final badgeText = badgeCount > 15 ? '15+' : '$badgeCount';

    return Expanded(
      child: GestureDetector(
        onTap: onTap,
        behavior: HitTestBehavior.opaque,
        child: Padding(
          padding: const EdgeInsets.only(top: 8, bottom: 4),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Stack(
                clipBehavior: Clip.none,
                children: [
                  Icon(icon, size: 23, color: iconColor),
                  if (badgeCount > 0)
                    Positioned(
                      right: -10,
                      top: -6,
                      child: Container(
                        padding: const EdgeInsets.symmetric(horizontal: 4.5, vertical: 1),
                        decoration: BoxDecoration(
                          color: FeatheredColors.badgeRed,
                          borderRadius: BorderRadius.circular(10),
                        ),
                        child: Text(
                          badgeText,
                          style: const TextStyle(
                            fontSize: 9,
                            fontWeight: FontWeight.w700,
                            color: Colors.white,
                          ),
                        ),
                      ),
                    ),
                ],
              ),
              const SizedBox(height: 2),
              Text(
                label,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  fontSize: 12.5,
                  fontWeight: isActive ? FontWeight.w700 : FontWeight.w600,
                  letterSpacing: -0.1,
                  color: labelColor,
                ),
              ),
              const SizedBox(height: 2),
              if (isActive)
                Container(
                  width: 6,
                  height: 3,
                  decoration: BoxDecoration(
                    color: c.navActive,
                    borderRadius: BorderRadius.circular(3),
                  ),
                )
              else
                const SizedBox(height: 3),
            ],
          ),
        ),
      ),
    );
  }
}

class _PostLoadingRingPainter extends CustomPainter {
  final double rotationRad;

  _PostLoadingRingPainter(this.rotationRad);

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    final rect = Rect.fromCircle(center: center, radius: 31);

    canvas.drawArc(
      rect,
      0,
      math.pi * 2,
      false,
      Paint()
        ..color = const Color(0xFF3B82F6).withValues(alpha: 0.22)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 3.2,
    );

    canvas.drawArc(
      rect,
      rotationRad - math.pi / 2,
      math.pi * 1.35,
      false,
      Paint()
        ..color = const Color(0xFF38BDF8)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 3.4
        ..strokeCap = StrokeCap.round,
    );
  }

  @override
  bool shouldRepaint(covariant _PostLoadingRingPainter old) =>
      old.rotationRad != rotationRad;
}
