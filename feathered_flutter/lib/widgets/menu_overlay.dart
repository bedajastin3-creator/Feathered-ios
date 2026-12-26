import 'package:flutter/material.dart';
import '../core/theme/feathered_colors.dart';
import '../models/enums_and_helpers.dart';
import '../models/user_model.dart';
import 'feathered_avatar.dart';

class _MenuItemData {
  final AppScreen screen;
  final String title;
  final String subtitle;
  final IconData icon;
  final Color accent;
  final int badge;

  const _MenuItemData(
    this.screen,
    this.title,
    this.subtitle,
    this.icon,
    this.accent, {
    this.badge = 0,
  });
}

/// Faithful recreation of Kotlin `MenuOverlay.kt` ("Your Space" deep navy overlay).
class MenuOverlay extends StatelessWidget {
  final User currentUser;
  final bool isGuest;
  final int unreadNotificationsCount;
  final VoidCallback onClose;
  final ValueChanged<AppScreen> onNavigate;
  final VoidCallback onLogout;
  final VoidCallback onSearchTap;

  const MenuOverlay({
    super.key,
    required this.currentUser,
    required this.isGuest,
    required this.unreadNotificationsCount,
    required this.onClose,
    required this.onNavigate,
    required this.onLogout,
    required this.onSearchTap,
  });

  int? _profileCompletion() {
    if (isGuest || currentUser.id <= 0) return null;
    final checks = [
      currentUser.name.isNotEmpty && currentUser.name != 'Guest',
      currentUser.username.isNotEmpty && currentUser.username != '@guest',
      currentUser.profileImageUrl.isNotEmpty,
      currentUser.coverImageUrl.isNotEmpty,
      currentUser.bio.isNotEmpty,
      currentUser.location.isNotEmpty,
      currentUser.work.isNotEmpty,
      currentUser.education.isNotEmpty,
      currentUser.website.isNotEmpty,
      (currentUser.birthDate?.isNotEmpty ?? false) || currentUser.email.isNotEmpty,
    ];
    return (checks.where((x) => x).length * 100) ~/ checks.length;
  }

  @override
  Widget build(BuildContext context) {
    final completion = _profileCompletion();
    final pad = MediaQuery.of(context).padding;

    return Material(
      color: Colors.transparent,
      child: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            colors: [
              FeatheredColors.spaceBgTop,
              FeatheredColors.spaceBgMid,
              FeatheredColors.spaceBgBottom,
            ],
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
          ),
        ),
        padding: EdgeInsets.only(top: pad.top, bottom: pad.bottom),
        child: Column(
          children: [
            // Header
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 10, 12, 8),
              child: Row(
                children: [
                  Container(
                    width: 38,
                    height: 38,
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(10),
                      gradient: const LinearGradient(
                        colors: [
                          FeatheredColors.spaceAccentBlueBright,
                          FeatheredColors.spaceAccentBlueDeep,
                        ],
                      ),
                    ),
                    child: const Icon(Icons.grid_view_rounded, color: Colors.white, size: 21),
                  ),
                  const SizedBox(width: 12),
                  const Expanded(
                    child: Text(
                      'Your Space',
                      style: TextStyle(
                        fontSize: 23,
                        fontWeight: FontWeight.w700,
                        letterSpacing: -0.3,
                        color: Color(0xFFF8FAFC),
                      ),
                    ),
                  ),
                  _SpaceCircleBtn(icon: Icons.search_rounded, onTap: () {
                    onClose();
                    onSearchTap();
                  }),
                  const SizedBox(width: 6),
                  _SpaceCircleBtn(icon: Icons.close_rounded, onTap: onClose),
                ],
              ),
            ),
            Expanded(
              child: ListView(
                padding: const EdgeInsets.fromLTRB(16, 6, 16, 28),
                children: [
                  _HeroProfileCard(
                    user: currentUser,
                    completion: completion,
                    onTap: () {
                      onClose();
                      onNavigate(isGuest ? AppScreen.auth : AppScreen.profile);
                    },
                  ),
                  const SizedBox(height: 18),
                  _SectionHeader(title: 'Your Social Space', icon: Icons.groups_rounded),
                  const SizedBox(height: 10),
                  _GridPair(
                    left: const _MenuItemData(AppScreen.discoverPeople, 'Profiles', 'Discover people', Icons.people_rounded, Color(0xFF0EA5E9)),
                    right: const _MenuItemData(AppScreen.groups, 'Groups', 'Your communities', Icons.groups_rounded, Color(0xFF7C5CFF)),
                    onTap: _go,
                  ),
                  const SizedBox(height: 10),
                  _GridPair(
                    left: const _MenuItemData(AppScreen.savedPosts, 'Saved Posts', 'Your collections', Icons.bookmark_rounded, Color(0xFFF59E0B)),
                    right: const _MenuItemData(AppScreen.memories, 'Memories', 'Your moments', Icons.history_rounded, Color(0xFF3B82F6)),
                    onTap: _go,
                  ),
                  const SizedBox(height: 18),
                  _SectionHeader(title: 'Discover & Explore', icon: Icons.explore_rounded),
                  const SizedBox(height: 10),
                  _FullRow(const _MenuItemData(AppScreen.marketplace, 'MarketPoint', 'Explore marketplace', Icons.storefront_rounded, Color(0xFF0EA5E9)), onTap: _go),
                  const SizedBox(height: 8),
                  _FullRow(const _MenuItemData(AppScreen.events, 'Events', 'Upcoming activities', Icons.calendar_month_rounded, Color(0xFF10B981)), onTap: _go),
                  const SizedBox(height: 8),
                  _FullRow(const _MenuItemData(AppScreen.birthdays, 'Birthdays', 'Celebrate your friends', Icons.cake_rounded, Color(0xFFF59E0B)), onTap: _go),
                  const SizedBox(height: 18),
                  _SectionHeader(title: 'Entertainment & Media', icon: Icons.play_arrow_rounded),
                  const SizedBox(height: 10),
                  _GridPair(
                    left: const _MenuItemData(AppScreen.music, 'F-Music', 'Listen to music', Icons.music_note_rounded, Color(0xFF0EA5E9)),
                    right: const _MenuItemData(AppScreen.reels, 'Videos', 'Watch videos', Icons.play_circle_rounded, Color(0xFF2563EB)),
                    onTap: _go,
                  ),
                  const SizedBox(height: 10),
                  _GridPair(
                    left: const _MenuItemData(AppScreen.storyFeed, 'Story Feed', 'View stories', Icons.layers_rounded, Color(0xFF10B981)),
                    right: _MenuItemData(AppScreen.notifications, 'Notifications', 'Stay updated', Icons.notifications_rounded, const Color(0xFF2563EB), badge: unreadNotificationsCount),
                    onTap: _go,
                  ),
                  const SizedBox(height: 18),
                  _SectionHeader(title: 'Creator & Business Tools', icon: Icons.work_rounded),
                  const SizedBox(height: 10),
                  _GridPair(
                    left: const _MenuItemData(AppScreen.analytics, 'Analytics', 'Creator insights', Icons.bar_chart_rounded, Color(0xFF2563EB)),
                    right: const _MenuItemData(AppScreen.adsManager, 'Ad Manager', 'Manage ads', Icons.trending_up_rounded, Color(0xFF10B981)),
                    onTap: _go,
                  ),
                  const SizedBox(height: 18),
                  _SectionHeader(title: 'Account & Support', icon: Icons.verified_user_rounded),
                  const SizedBox(height: 10),
                  _CompactRow(title: 'Settings & Privacy', icon: Icons.settings_rounded, onTap: () => _go(AppScreen.settings)),
                  const SizedBox(height: 6),
                  _CompactRow(title: 'Help & Support', icon: Icons.help_outline_rounded, onTap: () => _go(AppScreen.helpSupport)),
                  const SizedBox(height: 6),
                  _CompactRow(title: 'Terms of Service', icon: Icons.description_rounded, onTap: () => _go(AppScreen.terms)),
                  if (!isGuest && currentUser.id > 0) ...[
                    const SizedBox(height: 14),
                    GestureDetector(
                      onTap: () {
                        onClose();
                        onLogout();
                      },
                      child: Container(
                        height: 50,
                        decoration: BoxDecoration(
                          gradient: const LinearGradient(
                            colors: [
                              FeatheredColors.spaceLogoutStart,
                              FeatheredColors.spaceLogoutMid,
                              FeatheredColors.spaceLogoutStart,
                            ],
                          ),
                          borderRadius: BorderRadius.circular(14),
                          border: Border.all(color: FeatheredColors.spaceLogoutBorder),
                        ),
                        alignment: Alignment.center,
                        child: const Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Icon(Icons.logout_rounded, color: FeatheredColors.spaceLogoutText, size: 20),
                            SizedBox(width: 8),
                            Text(
                              'Log Out',
                              style: TextStyle(
                                color: FeatheredColors.spaceLogoutText,
                                fontSize: 15,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ],
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  void _go(AppScreen screen) {
    onClose();
    onNavigate(screen);
  }
}

class _SpaceCircleBtn extends StatelessWidget {
  final IconData icon;
  final VoidCallback onTap;

  const _SpaceCircleBtn({required this.icon, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: 42,
        height: 42,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          color: const Color(0xFF1E2E4D).withValues(alpha: 0.55),
        ),
        child: Icon(icon, color: const Color(0xFFE2E8F0), size: 20),
      ),
    );
  }
}

class _HeroProfileCard extends StatelessWidget {
  final User user;
  final int? completion;
  final VoidCallback onTap;

  const _HeroProfileCard({required this.user, this.completion, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(18),
          gradient: const LinearGradient(
            colors: [
              FeatheredColors.spaceProfileStart,
              FeatheredColors.spaceProfileMid,
              FeatheredColors.spaceProfileEnd,
            ],
          ),
          border: Border.all(color: FeatheredColors.spaceProfileBorder.withValues(alpha: 0.8)),
        ),
        child: Row(
          children: [
            FeatheredAvatar(
              name: user.name,
              imageUrl: user.profileImageUrl,
              size: 68,
              borderWidth: 2,
              borderColor: Colors.white.withValues(alpha: 0.9),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Flexible(
                        child: Text(
                          user.name,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(
                            color: Color(0xFFF8FAFC),
                            fontSize: 19,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ),
                      if (user.isVerified) ...[
                        const SizedBox(width: 6),
                        const VerifiedBadge(size: 18),
                      ],
                    ],
                  ),
                  const SizedBox(height: 2),
                  const Text(
                    'Explore • Connect • Share',
                    style: TextStyle(color: Color(0xFFB7C7E4), fontSize: 12.5, fontWeight: FontWeight.w500),
                  ),
                  const SizedBox(height: 8),
                  Row(
                    children: [
                      if (completion != null) ...[
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              ClipRRect(
                                borderRadius: BorderRadius.circular(10),
                                child: LinearProgressIndicator(
                                  value: (completion! / 100.0).clamp(0.06, 1.0),
                                  minHeight: 6,
                                  backgroundColor: const Color(0xFF182A4F),
                                  valueColor: const AlwaysStoppedAnimation(Color(0xFF42A5FF)),
                                ),
                              ),
                              const SizedBox(height: 3),
                              Text(
                                '$completion% Profile Complete',
                                style: const TextStyle(
                                  color: Color(0xFFE2ECFF),
                                  fontSize: 10.5,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(width: 8),
                      ] else
                        const Spacer(),
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 7),
                        decoration: BoxDecoration(
                          gradient: const LinearGradient(
                            colors: [FeatheredColors.spaceAccentBlueBright, FeatheredColors.spaceAccentBlue],
                          ),
                          borderRadius: BorderRadius.circular(50),
                        ),
                        child: Text(
                          user.isGuest ? 'Sign In' : 'View Profile',
                          style: const TextStyle(color: Colors.white, fontSize: 12.5, fontWeight: FontWeight.w700),
                        ),
                      ),
                    ],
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

class _SectionHeader extends StatelessWidget {
  final String title;
  final IconData icon;

  const _SectionHeader({required this.title, required this.icon});

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Container(
          width: 28,
          height: 28,
          decoration: const BoxDecoration(
            shape: BoxShape.circle,
            gradient: LinearGradient(
              colors: [FeatheredColors.spaceAccentBlueBright, FeatheredColors.spaceAccentBlueDeep],
            ),
          ),
          child: Icon(icon, color: Colors.white, size: 15),
        ),
        const SizedBox(width: 10),
        Text(
          title,
          style: const TextStyle(
            color: Color(0xFFF8FAFC),
            fontSize: 16,
            fontWeight: FontWeight.w700,
          ),
        ),
        const SizedBox(width: 10),
        Expanded(
          child: Container(
            height: 1,
            decoration: const BoxDecoration(
              gradient: LinearGradient(colors: [Color(0xFF294A85), Color(0x40122140)]),
            ),
          ),
        ),
      ],
    );
  }
}

class _GridPair extends StatelessWidget {
  final _MenuItemData left;
  final _MenuItemData right;
  final ValueChanged<AppScreen> onTap;

  const _GridPair({required this.left, required this.right, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Expanded(child: _GridCard(left, onTap: () => onTap(left.screen))),
        const SizedBox(width: 10),
        Expanded(child: _GridCard(right, onTap: () => onTap(right.screen))),
      ],
    );
  }
}

class _GridCard extends StatelessWidget {
  final _MenuItemData item;
  final VoidCallback onTap;

  const _GridCard(this.item, {required this.onTap});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        constraints: const BoxConstraints(minHeight: 64),
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 11),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(14),
          gradient: LinearGradient(
            colors: [
              const Color(0xFF1E2E4D).withValues(alpha: 0.44),
              const Color(0xFF15223B).withValues(alpha: 0.34),
            ],
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
          ),
        ),
        child: Row(
          children: [
            _GlowingIcon(icon: item.icon, accent: item.accent, badge: item.badge),
            const SizedBox(width: 9),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text(
                    item.title,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(color: Color(0xFFF8FAFC), fontSize: 13.5, fontWeight: FontWeight.w600),
                  ),
                  Text(
                    item.subtitle,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(color: Color(0xFF8FA3C4), fontSize: 11),
                  ),
                ],
              ),
            ),
            const Icon(Icons.chevron_right_rounded, color: Color(0xFF8EA3C7), size: 18),
          ],
        ),
      ),
    );
  }
}

class _FullRow extends StatelessWidget {
  final _MenuItemData item;
  final ValueChanged<AppScreen> onTap;

  const _FullRow(this.item, {required this.onTap});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () => onTap(item.screen),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(14),
          gradient: LinearGradient(
            colors: [
              const Color(0xFF1E2E4D).withValues(alpha: 0.44),
              const Color(0xFF15223B).withValues(alpha: 0.34),
            ],
          ),
        ),
        child: Row(
          children: [
            _GlowingIcon(icon: item.icon, accent: item.accent),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(item.title, style: const TextStyle(color: Color(0xFFF8FAFC), fontSize: 14.5, fontWeight: FontWeight.w600)),
                  Text(item.subtitle, style: const TextStyle(color: Color(0xFF8FA3C4), fontSize: 12)),
                ],
              ),
            ),
            const Icon(Icons.chevron_right_rounded, color: Color(0xFF8EA3C7), size: 19),
          ],
        ),
      ),
    );
  }
}

class _CompactRow extends StatelessWidget {
  final String title;
  final IconData icon;
  final VoidCallback onTap;

  const _CompactRow({required this.title, required this.icon, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        height: 48,
        padding: const EdgeInsets.symmetric(horizontal: 14),
        decoration: BoxDecoration(
          color: const Color(0xFF1A2844).withValues(alpha: 0.36),
          borderRadius: BorderRadius.circular(11),
        ),
        child: Row(
          children: [
            Icon(icon, color: const Color(0xFF9FB2D1), size: 20),
            const SizedBox(width: 12),
            Expanded(
              child: Text(title, style: const TextStyle(color: Color(0xFFF8FAFC), fontSize: 14, fontWeight: FontWeight.w500)),
            ),
            const Icon(Icons.chevron_right_rounded, color: Color(0xFF8EA3C7), size: 18),
          ],
        ),
      ),
    );
  }
}

class _GlowingIcon extends StatelessWidget {
  final IconData icon;
  final Color accent;
  final int badge;

  const _GlowingIcon({required this.icon, required this.accent, this.badge = 0});

  @override
  Widget build(BuildContext context) {
    return Stack(
      clipBehavior: Clip.none,
      children: [
        Container(
          width: 38,
          height: 38,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            gradient: RadialGradient(
              colors: [
                accent.withValues(alpha: 0.24),
                accent.withValues(alpha: 0.08),
                const Color(0xFF0A1324),
              ],
            ),
            border: Border.all(color: accent.withValues(alpha: 0.26)),
          ),
          child: Icon(icon, color: accent, size: 20),
        ),
        if (badge > 0)
          Positioned(
            right: -2,
            top: -2,
            child: Container(
              constraints: const BoxConstraints(minWidth: 17, minHeight: 17),
              padding: const EdgeInsets.symmetric(horizontal: 4),
              decoration: BoxDecoration(
                color: const Color(0xFFEF4444),
                borderRadius: BorderRadius.circular(10),
              ),
              alignment: Alignment.center,
              child: Text(
                badge > 99 ? '99+' : '$badge',
                style: const TextStyle(color: Colors.white, fontSize: 9, fontWeight: FontWeight.w700),
              ),
            ),
          ),
      ],
    );
  }
}
