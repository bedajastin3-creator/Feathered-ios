import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'core/theme/feathered_theme.dart';
import 'models/enums_and_helpers.dart';
import 'screens/ads_manager_screen.dart';
import 'screens/analytics_dashboard_screen.dart';
import 'screens/auth_screen.dart';
import 'screens/call_screen.dart';
import 'screens/events_screen.dart';
import 'screens/feed_screen.dart';
import 'screens/groups_screen.dart';
import 'screens/hashtag_screen.dart';
import 'screens/marketplace_screen.dart';
import 'screens/messages_screen.dart';
import 'screens/music_system_screen.dart';
import 'screens/notifications_screen.dart';
import 'screens/profile_screen.dart';
import 'screens/reels_screen.dart';
import 'screens/search_screen.dart';
import 'screens/story_feed_screen.dart';
import 'screens/utility_screens.dart';
import 'state/app_controller.dart';
import 'state/audio_player_controller.dart';
import 'widgets/create_post_modal.dart';
import 'widgets/feathered_bottom_nav.dart';
import 'widgets/feathered_splash_screen.dart';
import 'widgets/feathered_top_bar.dart';
import 'widgets/global_audio_player.dart';
import 'widgets/menu_overlay.dart';

class FeatheredApp extends StatelessWidget {
  const FeatheredApp({super.key});

  @override
  Widget build(BuildContext context) {
    final app = context.watch<AppController>();
    final player = context.watch<AudioPlayerController>();

    return MaterialApp(
      title: 'Feathered',
      debugShowCheckedModeBanner: false,
      theme: FeatheredTheme.build(isLight: true),
      darkTheme: FeatheredTheme.build(isLight: false),
      themeMode: app.isLightMode ? ThemeMode.light : ThemeMode.dark,
      home: app.showSplash
          ? const FeatheredSplashScreen()
          : _FeatheredShell(controller: app, player: player),
    );
  }
}

class _FeatheredShell extends StatelessWidget {
  final AppController controller;
  final AudioPlayerController player;

  const _FeatheredShell({required this.controller, required this.player});

  bool get _showTopBar =>
      controller.activeConversation == null &&
      const {
        AppScreen.feed,
        AppScreen.events,
        AppScreen.groups,
        AppScreen.messages,
      }.contains(controller.currentScreen);

  bool get _showBottomNav =>
      controller.activeConversation == null &&
      const {
        AppScreen.feed,
        AppScreen.marketplace,
        AppScreen.events,
        AppScreen.groups,
        AppScreen.messages,
      }.contains(controller.currentScreen);

  @override
  Widget build(BuildContext context) {
    final c = controller;
    return PopScope(
      canPop: !c.canGoBack && !c.showMenuOverlay,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) c.navigateBack();
      },
      child: Stack(
        children: [
          Scaffold(
            body: Column(
              children: [
                if (_showTopBar)
                  FeatheredTopBar(
                    currentUser: c.currentUser,
                    isGuest: c.isGuest,
                    unreadNotificationsCount: c.unreadNotificationsCount,
                    marketplaceBadgeCount: c.products.length,
                    isMarketplaceActive: c.currentScreen == AppScreen.marketplace,
                    onHomeTap: () => c.navigateTo(AppScreen.feed),
                    onMarketplaceTap: () => c.navigateTo(AppScreen.marketplace),
                    onSearchTap: () => c.navigateTo(AppScreen.search),
                    onNotificationsTap: () => c.isGuest
                        ? c.navigateTo(AppScreen.auth)
                        : c.navigateTo(AppScreen.notifications),
                    onProfileTap: c.openMyProfile,
                    onLoginTap: () => c.navigateTo(AppScreen.auth),
                  ),
                Expanded(child: _buildCurrentScreen(c)),
                if (player.currentSong != null && c.currentScreen != AppScreen.auth)
                  GlobalAudioPlayerBar(player: player),
                if (_showBottomNav)
                  FeatheredBottomNav(
                    currentScreen: c.currentScreen,
                    unreadMessagesCount: c.unreadMessagesCount,
                    isLoading: c.isNavLoading,
                    onTabSelected: (screen) {
                      if (screen == AppScreen.messages && c.isGuest) {
                        c.navigateTo(AppScreen.auth);
                      } else {
                        c.navigateTo(screen);
                      }
                    },
                    onPostTap: () {
                      if (c.isGuest) {
                        c.navigateTo(AppScreen.auth);
                      } else {
                        CreatePostModal.show(context, c);
                      }
                    },
                    onMenuTap: () => c.setShowMenuOverlay(true),
                  ),
              ],
            ),
          ),
          if (c.showMenuOverlay)
            Positioned.fill(
              child: MenuOverlay(
                currentUser: c.currentUser,
                isGuest: c.isGuest,
                unreadNotificationsCount: c.unreadNotificationsCount,
                onClose: () => c.setShowMenuOverlay(false),
                onNavigate: c.navigateTo,
                onLogout: c.logout,
                onSearchTap: () => c.navigateTo(AppScreen.search),
              ),
            ),
          if (c.activeCall != null)
            Positioned.fill(
              child: CallScreen(controller: c, call: c.activeCall!),
            ),
        ],
      ),
    );
  }

  Widget _buildCurrentScreen(AppController c) {
    return switch (c.currentScreen) {
      AppScreen.auth => AuthScreen(controller: c),
      AppScreen.feed => FeedScreen(controller: c),
      AppScreen.reels => ReelsScreen(controller: c),
      AppScreen.marketplace => MarketplaceScreen(controller: c),
      AppScreen.events => EventsScreen(controller: c),
      AppScreen.messages => MessagesScreen(controller: c),
      AppScreen.notifications => NotificationsScreen(controller: c),
      AppScreen.profile => ProfileScreen(controller: c),
      AppScreen.groups => GroupsScreen(controller: c),
      AppScreen.music => MusicSystemScreen(controller: c, player: player),
      AppScreen.storyFeed => StoryFeedScreen(controller: c),
      AppScreen.adsManager => AdsManagerScreen(controller: c),
      AppScreen.analytics => AnalyticsDashboardScreen(controller: c),
      AppScreen.search => SearchScreen(controller: c),
      AppScreen.hashtag => HashtagScreen(controller: c),
      AppScreen.savedPosts => SavedPostsScreen(controller: c),
      AppScreen.discoverPeople => DiscoverPeopleScreen(controller: c),
      AppScreen.birthdays => BirthdaysScreen(controller: c),
      AppScreen.memories => MemoriesScreen(controller: c),
      AppScreen.settings => SettingsScreen(controller: c),
      AppScreen.helpSupport => HelpSupportScreen(controller: c),
      AppScreen.terms => TermsOfServiceScreen(controller: c),
    };
  }
}
