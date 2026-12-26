import 'package:flutter/material.dart';
import '../core/theme/feathered_colors.dart';
import '../models/user_model.dart';
import 'feathered_avatar.dart';

/// Exact reproduction of Kotlin `FeatheredTopBar.kt`:
/// - 56dp height + status bar inset
/// - Horizontal gradient headerBg -> headerBgEnd
/// - Left: bold 27sp "feathered" wordmark
/// - Right: 44dp circular MarketPoint, Search, Notifications (with #E41E3F badges) + 40dp Profile avatar or Log In pill
class FeatheredTopBar extends StatelessWidget {
  final User currentUser;
  final bool isGuest;
  final int unreadNotificationsCount;
  final int marketplaceBadgeCount;
  final bool isMarketplaceActive;
  final VoidCallback onHomeTap;
  final VoidCallback onMarketplaceTap;
  final VoidCallback onSearchTap;
  final VoidCallback onNotificationsTap;
  final VoidCallback onProfileTap;
  final VoidCallback onLoginTap;

  const FeatheredTopBar({
    super.key,
    required this.currentUser,
    this.isGuest = false,
    this.unreadNotificationsCount = 0,
    this.marketplaceBadgeCount = 0,
    this.isMarketplaceActive = false,
    required this.onHomeTap,
    required this.onMarketplaceTap,
    required this.onSearchTap,
    required this.onNotificationsTap,
    required this.onProfileTap,
    required this.onLoginTap,
  });

  @override
  Widget build(BuildContext context) {
    final c = context.appColors;
    final topPad = MediaQuery.of(context).padding.top;

    return Container(
      padding: EdgeInsets.only(top: topPad),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [c.headerBg, c.headerBgEnd],
          begin: Alignment.centerLeft,
          end: Alignment.centerRight,
        ),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          SizedBox(
            height: 56,
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 12),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  GestureDetector(
                    onTap: onHomeTap,
                    child: Padding(
                      padding: const EdgeInsets.only(left: 2),
                      child: Text(
                        'feathered',
                        style: TextStyle(
                          fontSize: 27,
                          fontWeight: FontWeight.w700,
                          letterSpacing: -0.5,
                          color: c.headerText,
                        ),
                      ),
                    ),
                  ),
                  Row(
                    children: [
                      _HeaderCircleBtn(
                        icon: Icons.storefront_rounded,
                        isActive: isMarketplaceActive,
                        badgeCount: marketplaceBadgeCount > 99 ? 99 : marketplaceBadgeCount,
                        badgeCap: '99+',
                        onTap: onMarketplaceTap,
                      ),
                      const SizedBox(width: 8),
                      _HeaderCircleBtn(
                        icon: Icons.search_rounded,
                        onTap: onSearchTap,
                      ),
                      const SizedBox(width: 8),
                      _HeaderCircleBtn(
                        icon: Icons.notifications_rounded,
                        badgeCount: unreadNotificationsCount,
                        badgeCap: unreadNotificationsCount > 99
                            ? '99+'
                            : (unreadNotificationsCount > 15 ? '15+' : '9+'),
                        onTap: onNotificationsTap,
                      ),
                      const SizedBox(width: 8),
                      if (isGuest || currentUser.id <= 0)
                        SizedBox(
                          height: 38,
                          child: ElevatedButton(
                            onPressed: onLoginTap,
                            style: ElevatedButton.styleFrom(
                              backgroundColor: c.isLight ? Colors.white : c.primaryBlue,
                              foregroundColor: c.isLight ? c.primaryBlue : Colors.white,
                              elevation: 0,
                              padding: const EdgeInsets.symmetric(horizontal: 16),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(20),
                              ),
                            ),
                            child: const Text(
                              'Log In',
                              style: TextStyle(fontSize: 14.5, fontWeight: FontWeight.w700),
                            ),
                          ),
                        )
                      else
                        FeatheredAvatar(
                          name: currentUser.name,
                          imageUrl: currentUser.profileImageUrl,
                          size: 40,
                          borderWidth: 2,
                          borderColor: c.isLight
                              ? Colors.white.withValues(alpha: 0.85)
                              : const Color(0xFF334155).withValues(alpha: 0.80),
                          onTap: onProfileTap,
                        ),
                    ],
                  ),
                ],
              ),
            ),
          ),
          Divider(height: 1, thickness: 1, color: c.headerDivider),
        ],
      ),
    );
  }
}

class _HeaderCircleBtn extends StatelessWidget {
  final IconData icon;
  final bool isActive;
  final int badgeCount;
  final String badgeCap;
  final VoidCallback onTap;

  const _HeaderCircleBtn({
    required this.icon,
    this.isActive = false,
    this.badgeCount = 0,
    this.badgeCap = '99+',
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final c = context.appColors;
    final badgeText = badgeCount > 99
        ? '99+'
        : (badgeCount > 15 && badgeCap == '15+' ? '15+' : '$badgeCount');

    return Stack(
      clipBehavior: Clip.none,
      children: [
        GestureDetector(
          onTap: onTap,
          child: Container(
            width: 44,
            height: 44,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: isActive ? c.headerIconBgActive : c.headerIconBg,
              border: c.isLight ? Border.all(color: c.headerIconBorder, width: 1) : null,
            ),
            child: Icon(icon, size: 24, color: c.headerIconTint),
          ),
        ),
        if (badgeCount > 0)
          Positioned(
            right: -2,
            top: -2,
            child: Container(
              constraints: const BoxConstraints(minWidth: 19, minHeight: 19),
              padding: EdgeInsets.symmetric(horizontal: badgeText.length > 1 ? 4.5 : 0),
              decoration: BoxDecoration(
                color: FeatheredColors.badgeRed,
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: c.headerBadgeBorder, width: 1.5),
              ),
              alignment: Alignment.center,
              child: Text(
                badgeText,
                style: const TextStyle(
                  fontSize: 10,
                  fontWeight: FontWeight.w600,
                  color: Colors.white,
                ),
              ),
            ),
          ),
      ],
    );
  }
}
