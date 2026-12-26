import 'dart:async';
import 'dart:io';
import 'package:flutter/foundation.dart';
import '../core/storage/session_manager.dart';
import '../models/commerce_and_community_model.dart';
import '../models/enums_and_helpers.dart';
import '../models/feed_extras_model.dart';
import '../models/messaging_and_notifications_model.dart';
import '../models/music_and_ads_model.dart';
import '../models/post_model.dart';
import '../models/user_model.dart';
import '../services/ads_api_service.dart';
import '../services/analytics_api_service.dart';
import '../services/backgrounds_api_service.dart';
import '../services/events_api_service.dart';
import '../services/fcm_service.dart';
import '../services/feed_interaction_api_service.dart';
import '../services/groups_api_service.dart';
import '../services/marketplace_api_service.dart';
import '../services/media_upload_service.dart';
import '../services/messages_api_service.dart';
import '../services/notifications_api_service.dart';
import '../services/posts_api_service.dart';
import '../services/saved_posts_service.dart';
import '../services/songs_api_service.dart';
import '../services/stories_api_service.dart';
import '../services/user_api_service.dart';

/// Central app state mirroring Kotlin `FeatheredViewModel.kt`.
class AppController extends ChangeNotifier {
  // Theme & Splash
  bool _isLightMode = false;
  bool _showSplash = true;
  bool _isNavLoading = false;

  // Auth & Session
  User _currentUser = User.guest;
  bool _isLoggedIn = false;

  // Navigation stack
  AppScreen _currentScreen = AppScreen.feed;
  final List<AppScreen> _backStack = [];
  bool _showMenuOverlay = false;
  String _activeHashtag = '';
  String _searchQuery = '';
  User? _selectedProfileUser;
  int? _activeGroupId;
  Conversation? _activeConversation;
  Story? _selectedStory;
  Post? _selectedVideoPost;
  ActiveCallState? _activeCall;

  // Feed & Social Data
  List<Post> _posts = [];
  List<Post> _videoPosts = [];
  List<Post> _savedPosts = [];
  List<Story> _stories = [];
  List<SponsoredFeedAd> _feedAds = [];
  List<RealityBackground> _realityBackgrounds = [];
  List<User> _users = [];
  List<User> _suggestions = [];
  List<User> _followingUsers = [];
  List<Conversation> _conversations = [];
  List<AppNotification> _notifications = [];
  List<Product> _products = [];
  List<Event> _events = [];
  List<Group> _groups = [];
  List<Group> _groupSuggestions = [];
  List<GroupInvite> _groupInvites = [];
  List<Song> _songs = [];
  List<AdCampaign> _adCampaigns = [];
  AnalyticsOverview _analytics = const AnalyticsOverview();

  // Loading & upload indicators
  bool _isFeedLoading = false;
  bool _isVideosLoading = false;
  bool _isConversationsLoading = false;
  bool _isNotificationsLoading = false;
  bool _isMarketplaceLoading = false;
  bool _isEventsLoading = false;
  bool _isGroupsLoading = false;
  bool _isMusicLoading = false;
  bool _isAdsLoading = false;
  bool _isAnalyticsLoading = false;
  double? _uploadProgress;
  String? _uploadStatusLabel;

  Timer? _presenceTimer;
  Timer? _callPollTimer;

  // Getters
  bool get isLightMode => _isLightMode;
  bool get showSplash => _showSplash;
  bool get isNavLoading => _isNavLoading;
  User get currentUser => _currentUser;
  bool get isLoggedIn => _isLoggedIn;
  bool get isGuest => !_isLoggedIn || _currentUser.isGuest;
  AppScreen get currentScreen => _currentScreen;
  bool get canGoBack => _backStack.isNotEmpty || _activeConversation != null || _currentScreen != AppScreen.feed;
  bool get showMenuOverlay => _showMenuOverlay;
  String get activeHashtag => _activeHashtag;
  String get searchQuery => _searchQuery;
  User get profileUser => _selectedProfileUser ?? _currentUser;
  int? get activeGroupId => _activeGroupId;
  Conversation? get activeConversation => _activeConversation;
  Story? get selectedStory => _selectedStory;
  Post? get selectedVideoPost => _selectedVideoPost;
  ActiveCallState? get activeCall => _activeCall;

  List<Post> get posts => _posts;
  List<Post> get videoPosts => _videoPosts;
  List<Post> get savedPosts => _savedPosts;
  List<Story> get stories => _stories;
  List<SponsoredFeedAd> get feedAds => _feedAds;
  List<RealityBackground> get realityBackgrounds => _realityBackgrounds;
  List<User> get users => _users;
  List<User> get suggestions => _suggestions;
  List<User> get followingUsers => _followingUsers;
  List<Conversation> get conversations => _conversations;
  List<AppNotification> get notifications => _notifications;
  List<Product> get products => _products;
  List<Event> get events => _events;
  List<Group> get groups => _groups;
  List<Group> get groupSuggestions => _groupSuggestions;
  List<GroupInvite> get groupInvites => _groupInvites;
  List<Song> get songs => _songs;
  List<AdCampaign> get adCampaigns => _adCampaigns;
  AnalyticsOverview get analytics => _analytics;

  int get unreadNotificationsCount => _notifications.where((n) => !n.isRead).length;
  int get unreadMessagesCount => _conversations.fold(0, (s, c) => s + c.unreadCount);

  bool get isFeedLoading => _isFeedLoading;
  bool get isVideosLoading => _isVideosLoading;
  bool get isConversationsLoading => _isConversationsLoading;
  bool get isNotificationsLoading => _isNotificationsLoading;
  bool get isMarketplaceLoading => _isMarketplaceLoading;
  bool get isEventsLoading => _isEventsLoading;
  bool get isGroupsLoading => _isGroupsLoading;
  bool get isMusicLoading => _isMusicLoading;
  bool get isAdsLoading => _isAdsLoading;
  bool get isAnalyticsLoading => _isAnalyticsLoading;
  double? get uploadProgress => _uploadProgress;
  String? get uploadStatusLabel => _uploadStatusLabel;

  Future<void> bootstrap() async {
    _isLightMode = await SessionManager.instance.getIsLightMode();
    await SessionManager.instance.init();
    final saved = await SessionManager.instance.getSavedUser();
    if (saved != null && saved.id > 0) {
      _currentUser = saved;
      _isLoggedIn = true;
      _startBackgroundSync();
      unawaited(FcmService.instance.registerTokenWithBackend(userId: saved.id));
    }
    notifyListeners();

    await Future.wait([
      refreshFeed(),
      refreshStories(),
      refreshProducts(),
      refreshRealityBackgrounds(),
      if (_isLoggedIn) ...[
        refreshConversations(),
        refreshNotifications(),
        refreshSavedPosts(),
        refreshFollowing(),
        refreshSuggestions(),
      ],
    ]);

    await Future.delayed(const Duration(milliseconds: 500));
    _showSplash = false;
    notifyListeners();
  }

  void dismissSplash() {
    _showSplash = false;
    notifyListeners();
  }

  void _startBackgroundSync() {
    _presenceTimer?.cancel();
    _callPollTimer?.cancel();
    if (!_isLoggedIn) return;
    MessagesApiService.instance.sendPresenceHeartbeat();
    _presenceTimer = Timer.periodic(const Duration(seconds: 45), (_) {
      MessagesApiService.instance.sendPresenceHeartbeat();
    });
    _callPollTimer = Timer.periodic(const Duration(seconds: 8), (_) async {
      if (_activeCall != null) return;
      final incoming = await MessagesApiService.instance.checkIncomingCall();
      if (incoming != null && incoming['call_id'] != null) {
        final peer = User.fromJson(
          incoming['caller'] is Map<String, dynamic>
              ? incoming['caller'] as Map<String, dynamic>
              : {'id': incoming['caller_id'] ?? 0, 'name': 'Caller'},
        );
        _activeCall = ActiveCallState(
          callId: incoming['call_id'].toString(),
          peer: peer,
          mode: (incoming['mode'] ?? 'audio').toString(),
          phase: 'incoming',
        );
        notifyListeners();
      }
    });
  }

  Future<void> toggleTheme() async {
    _isLightMode = !_isLightMode;
    await SessionManager.instance.setIsLightMode(_isLightMode);
    notifyListeners();
  }

  // Navigation
  void navigateTo(AppScreen screen, {bool pushStack = true}) {
    if (screen == _currentScreen) return;
    _showMenuOverlay = false;
    if (pushStack && _currentScreen != AppScreen.auth) {
      _backStack.add(_currentScreen);
      if (_backStack.length > 20) _backStack.removeAt(0);
    }
    _currentScreen = screen;
    _pulseNavLoader();
    notifyListeners();
    _lazyLoadForScreen(screen);
  }

  void _pulseNavLoader() {
    _isNavLoading = true;
    Future.delayed(const Duration(milliseconds: 420), () {
      _isNavLoading = false;
      notifyListeners();
    });
  }

  void _lazyLoadForScreen(AppScreen screen) {
    switch (screen) {
      case AppScreen.reels:
        if (_videoPosts.isEmpty) refreshVideos();
        break;
      case AppScreen.marketplace:
        if (_products.isEmpty) refreshProducts();
        break;
      case AppScreen.events:
        if (_events.isEmpty) refreshEvents();
        break;
      case AppScreen.groups:
        if (_groups.isEmpty) refreshGroups();
        break;
      case AppScreen.music:
        if (_songs.isEmpty) refreshSongs();
        break;
      case AppScreen.messages:
        refreshConversations();
        break;
      case AppScreen.notifications:
        refreshNotifications();
        break;
      case AppScreen.adsManager:
        refreshAds();
        break;
      case AppScreen.analytics:
        refreshAnalytics();
        break;
      case AppScreen.discoverPeople:
        refreshSuggestions();
        break;
      default:
        break;
    }
  }

  void navigateBack() {
    if (_showMenuOverlay) {
      _showMenuOverlay = false;
      notifyListeners();
      return;
    }
    if (_activeConversation != null) {
      _activeConversation = null;
      notifyListeners();
      return;
    }
    if (_backStack.isNotEmpty) {
      _currentScreen = _backStack.removeLast();
    } else {
      _currentScreen = AppScreen.feed;
    }
    notifyListeners();
  }

  void setShowMenuOverlay(bool show) {
    _showMenuOverlay = show;
    notifyListeners();
  }

  void openHashtag(String tag) {
    _activeHashtag = tag.replaceFirst('#', '').trim();
    navigateTo(AppScreen.hashtag);
  }

  void openUserProfile(User user) {
    _selectedProfileUser = user;
    navigateTo(AppScreen.profile);
  }

  void openMyProfile() {
    if (isGuest) {
      navigateTo(AppScreen.auth);
      return;
    }
    _selectedProfileUser = _currentUser;
    navigateTo(AppScreen.profile);
  }

  void openVideoReel(Post post) {
    _selectedVideoPost = post;
    navigateTo(AppScreen.reels);
  }

  void openStory(Story story) {
    _selectedStory = story;
    navigateTo(AppScreen.storyFeed);
    if (_isLoggedIn) {
      StoriesApiService.instance.recordView(story.id, _currentUser.id);
    }
  }

  void openGroup(int groupId) {
    _activeGroupId = groupId;
    navigateTo(AppScreen.groups);
  }

  void openConversation(Conversation conv) {
    _activeConversation = conv;
    navigateTo(AppScreen.messages);
    if (_isLoggedIn && conv.id > 0) {
      MessagesApiService.instance.markRead(conversationId: conv.id, userId: _currentUser.id);
      _conversations = _conversations
          .map((c) => c.id == conv.id ? c.copyWith(unreadCount: 0) : c)
          .toList();
      notifyListeners();
    }
  }

  void startChatWith(User peer) {
    if (isGuest) {
      navigateTo(AppScreen.auth);
      return;
    }
    final existing = _conversations.where((c) => c.participant.id == peer.id);
    final conv = existing.isNotEmpty
        ? existing.first
        : Conversation(id: 0, participant: peer);
    openConversation(conv);
  }

  void closeConversation() {
    _activeConversation = null;
    notifyListeners();
  }

  // Auth actions
  Future<void> completeLogin(User user, String? token) async {
    _currentUser = user;
    _isLoggedIn = true;
    await SessionManager.instance.saveSession(user: user, token: token);
    _startBackgroundSync();
    unawaited(FcmService.instance.registerTokenWithBackend(userId: user.id));
    _backStack.clear();
    _currentScreen = AppScreen.feed;
    notifyListeners();
    await Future.wait([
      refreshFeed(forceRefresh: true),
      refreshStories(),
      refreshConversations(),
      refreshNotifications(),
      refreshSavedPosts(),
      refreshFollowing(),
      refreshSuggestions(),
    ]);
  }

  Future<void> logout() async {
    _presenceTimer?.cancel();
    _callPollTimer?.cancel();
    await SessionManager.instance.clearSession();
    _currentUser = User.guest;
    _isLoggedIn = false;
    _conversations = [];
    _notifications = [];
    _savedPosts = [];
    _activeConversation = null;
    _selectedProfileUser = null;
    _showMenuOverlay = false;
    _backStack.clear();
    _currentScreen = AppScreen.auth;
    notifyListeners();
  }

  // Refreshers
  Future<void> refreshFeed({bool forceRefresh = false}) async {
    _isFeedLoading = true;
    notifyListeners();
    try {
      final results = await Future.wait([
        PostsApiService.instance.fetchFeedPosts(
          userId: _currentUser.id,
          forceRefresh: forceRefresh,
        ),
        AdsApiService.instance.fetchFeedAds(),
      ]);
      final loaded = results[0] as List<Post>;
      final savedIds = _savedPosts.map((p) => p.id).toSet();
      _posts = loaded.map((p) => savedIds.contains(p.id) ? p.copyWith(isSaved: true) : p).toList();
      _feedAds = results[1] as List<SponsoredFeedAd>;
    } finally {
      _isFeedLoading = false;
      notifyListeners();
    }
  }

  Future<void> refreshVideos() async {
    _isVideosLoading = true;
    notifyListeners();
    try {
      _videoPosts = await PostsApiService.instance.fetchVideos(userId: _currentUser.id);
    } finally {
      _isVideosLoading = false;
      notifyListeners();
    }
  }

  Future<void> refreshStories() async {
    _stories = await StoriesApiService.instance.fetchStories(viewerId: _currentUser.id);
    notifyListeners();
  }

  Future<void> refreshRealityBackgrounds() async {
    _realityBackgrounds = await BackgroundsApiService.instance.fetchAnimatedBackgrounds();
    notifyListeners();
  }

  Future<void> refreshConversations() async {
    if (!_isLoggedIn) return;
    _isConversationsLoading = true;
    notifyListeners();
    try {
      _conversations = await MessagesApiService.instance.fetchConversations();
      _followingUsers = await MessagesApiService.instance.fetchFollowingForMessages();
    } finally {
      _isConversationsLoading = false;
      notifyListeners();
    }
  }

  Future<void> refreshNotifications() async {
    if (!_isLoggedIn) return;
    _isNotificationsLoading = true;
    notifyListeners();
    try {
      _notifications = await NotificationsApiService.instance.fetchNotifications();
    } finally {
      _isNotificationsLoading = false;
      notifyListeners();
    }
  }

  Future<void> refreshProducts({String? category, String? country}) async {
    _isMarketplaceLoading = true;
    notifyListeners();
    try {
      _products = await MarketplaceApiService.instance.fetchProducts(
        category: category,
        country: country,
      );
    } finally {
      _isMarketplaceLoading = false;
      notifyListeners();
    }
  }

  Future<void> refreshEvents() async {
    _isEventsLoading = true;
    notifyListeners();
    try {
      _events = await EventsApiService.instance.fetchEvents(viewerId: _currentUser.id);
    } finally {
      _isEventsLoading = false;
      notifyListeners();
    }
  }

  Future<void> refreshGroups() async {
    _isGroupsLoading = true;
    notifyListeners();
    try {
      final results = await Future.wait([
        GroupsApiService.instance.fetchGroups(viewerId: _currentUser.id),
        GroupsApiService.instance.fetchSuggestions(_currentUser.id),
        if (_isLoggedIn) GroupsApiService.instance.fetchInvites(_currentUser.id),
      ]);
      _groups = results[0] as List<Group>;
      _groupSuggestions = results[1] as List<Group>;
      if (_isLoggedIn && results.length > 2) {
        _groupInvites = results[2] as List<GroupInvite>;
      }
    } finally {
      _isGroupsLoading = false;
      notifyListeners();
    }
  }

  Future<void> refreshSongs() async {
    _isMusicLoading = true;
    notifyListeners();
    try {
      _songs = await SongsApiService.instance.fetchSongs();
    } finally {
      _isMusicLoading = false;
      notifyListeners();
    }
  }

  Future<void> refreshAds() async {
    if (!_isLoggedIn) return;
    _isAdsLoading = true;
    notifyListeners();
    try {
      _adCampaigns = await AdsApiService.instance.fetchMyCampaigns();
    } finally {
      _isAdsLoading = false;
      notifyListeners();
    }
  }

  Future<void> refreshAnalytics({String period = '28d'}) async {
    if (!_isLoggedIn) return;
    _isAnalyticsLoading = true;
    notifyListeners();
    try {
      _analytics = await AnalyticsApiService.instance.fetchOverview(period: period);
    } finally {
      _isAnalyticsLoading = false;
      notifyListeners();
    }
  }

  Future<void> refreshSavedPosts() async {
    _savedPosts = await SavedPostsService.instance.loadSavedPosts(_currentUser.id);
    notifyListeners();
  }

  Future<void> refreshFollowing() async {
    if (!_isLoggedIn) return;
    _followingUsers = await UserApiService.instance.fetchFollowList(_currentUser.id);
    notifyListeners();
  }

  Future<void> refreshSuggestions() async {
    _suggestions = await UserApiService.instance.fetchSuggestions(userId: _currentUser.id);
    if (_users.isEmpty) {
      _users = await UserApiService.instance.fetchUsers(limit: 40);
    }
    notifyListeners();
  }

  // Post Interactions
  Future<void> reactToPost(Post post, String reactionType) async {
    if (isGuest) {
      navigateTo(AppScreen.auth);
      return;
    }
    final isSame = post.myReaction?.toLowerCase() == reactionType.toLowerCase();
    final optimisticLiked = !isSame;
    final optimisticCount = isSame
        ? (post.likesCount - 1).clamp(0, 99999999)
        : (post.myReaction == null ? post.likesCount + 1 : post.likesCount);

    _replacePost(post.copyWith(
      isLiked: optimisticLiked,
      myReaction: optimisticLiked ? reactionType : null,
      clearMyReaction: !optimisticLiked,
      likesCount: optimisticCount,
    ));

    final (ok, serverCount) = await FeedInteractionApiService.instance.reactToPost(
      post: post,
      userId: _currentUser.id,
      type: reactionType,
    );
    if (ok) {
      _replacePost(post.copyWith(
        isLiked: optimisticLiked,
        myReaction: optimisticLiked ? reactionType : null,
        clearMyReaction: !optimisticLiked,
        likesCount: serverCount > 0 ? serverCount : optimisticCount,
      ));
    } else {
      _replacePost(post);
    }
  }

  Future<void> toggleSavePost(Post post) async {
    final (saved, list) = await SavedPostsService.instance.toggleSave(_currentUser.id, post);
    _savedPosts = list;
    _replacePost(post.copyWith(isSaved: saved));
  }

  Future<void> sharePost(Post post, {String destination = 'feed'}) async {
    if (isGuest) {
      navigateTo(AppScreen.auth);
      return;
    }
    final (ok, count) = await FeedInteractionApiService.instance.sharePost(
      post: post,
      userId: _currentUser.id,
      destination: destination,
    );
    if (ok) {
      _replacePost(post.copyWith(sharesCount: count));
    }
  }

  Future<bool> deletePost(Post post) async {
    final res = await PostsApiService.instance.deletePost(post.id, _currentUser.id);
    if (res.success) {
      _posts = _posts.where((p) => p.id != post.id).toList();
      _videoPosts = _videoPosts.where((p) => p.id != post.id).toList();
      notifyListeners();
    }
    return res.success;
  }

  Future<bool> createPost({
    required String content,
    File? imageFile,
    File? videoFile,
    String? backgroundStyle,
    String? feeling,
    String? location,
    String visibility = 'public',
  }) async {
    if (isGuest) {
      navigateTo(AppScreen.auth);
      return false;
    }
    _uploadProgress = 0.05;
    _uploadStatusLabel = 'Preparing post...';
    notifyListeners();

    try {
      final mediaUrls = <String>[];
      final mediaTypes = <String>[];
      final mediaMeta = <Map<String, dynamic>>[];

      if (imageFile != null) {
        _uploadStatusLabel = 'Uploading photo...';
        notifyListeners();
        final uploaded = await MediaUploadService.instance.uploadImageBundle(
          imageFile,
          onProgress: (p) {
            _uploadProgress = 0.1 + p * 0.7;
            notifyListeners();
          },
        );
        if (uploaded != null) {
          mediaUrls.add(uploaded.url);
          mediaTypes.add('image');
          mediaMeta.add(uploaded.toMediaMeta());
        }
      } else if (videoFile != null) {
        _uploadStatusLabel = 'Uploading video...';
        notifyListeners();
        final uploaded = await MediaUploadService.instance.uploadVideo(
          videoFile,
          onProgress: (p) {
            _uploadProgress = 0.1 + p * 0.7;
            notifyListeners();
          },
        );
        if (uploaded != null) {
          mediaUrls.add(uploaded.url);
          mediaTypes.add('video');
          mediaMeta.add(uploaded.toMediaMeta());
        }
      }

      _uploadProgress = 0.88;
      _uploadStatusLabel = 'Publishing...';
      notifyListeners();

      final res = await PostsApiService.instance.createPost(
        userId: _currentUser.id,
        content: content,
        mediaUrls: mediaUrls,
        mediaTypes: mediaTypes,
        mediaMeta: mediaMeta,
        backgroundStyle: backgroundStyle,
        feeling: feeling,
        location: location,
        visibility: visibility,
      );
      if (res.success) {
        await refreshFeed(forceRefresh: true);
      }
      return res.success;
    } finally {
      _uploadProgress = null;
      _uploadStatusLabel = null;
      notifyListeners();
    }
  }

  Future<bool> toggleFollowUser(User user) async {
    if (isGuest) {
      navigateTo(AppScreen.auth);
      return false;
    }
    final isFollowing = user.isFollowing;
    final ok = isFollowing
        ? await UserApiService.instance.unfollowUser(
            followerId: _currentUser.id,
            followingId: user.id,
          )
        : await UserApiService.instance.followUser(
            followerId: _currentUser.id,
            followingId: user.id,
          );
    if (ok) {
      final updated = user.copyWith(
        isFollowing: !isFollowing,
        followersCount: (user.followersCount + (isFollowing ? -1 : 1)).clamp(0, 99999999),
      );
      _suggestions = _suggestions.map((u) => u.id == user.id ? updated : u).toList();
      _users = _users.map((u) => u.id == user.id ? updated : u).toList();
      if (_selectedProfileUser?.id == user.id) _selectedProfileUser = updated;
      notifyListeners();
    }
    return ok;
  }

  Future<void> markAllNotificationsRead() async {
    final ok = await NotificationsApiService.instance.markAllRead();
    if (ok) {
      _notifications = _notifications.map((n) => n.copyWith(isRead: true)).toList();
      notifyListeners();
    }
  }

  Future<void> markNotificationRead(AppNotification notif) async {
    if (notif.isRead) return;
    _notifications = _notifications
        .map((n) => n.id == notif.id ? n.copyWith(isRead: true) : n)
        .toList();
    notifyListeners();
    await NotificationsApiService.instance.markRead(notif.id);
  }

  // Calls
  Future<void> startCall(User peer, String mode) async {
    if (isGuest) return;
    final created = await MessagesApiService.instance.createCall(
      callerId: _currentUser.id,
      calleeId: peer.id,
      mode: mode,
    );
    final callId = created?['call_id']?.toString() ??
        'local_${DateTime.now().millisecondsSinceEpoch}';
    _activeCall = ActiveCallState(
      callId: callId,
      peer: peer,
      mode: mode,
      phase: 'outgoing',
    );
    notifyListeners();
  }

  void updateCallState(ActiveCallState? next) {
    _activeCall = next;
    notifyListeners();
  }

  Future<void> endCall() async {
    final call = _activeCall;
    _activeCall = null;
    notifyListeners();
    if (call != null) {
      await MessagesApiService.instance.sendCallSignal(callId: call.callId, type: 'hangup');
    }
  }

  void _replacePost(Post updated) {
    _posts = _posts.map((p) => p.id == updated.id ? updated : p).toList();
    _videoPosts = _videoPosts.map((p) => p.id == updated.id ? updated : p).toList();
    notifyListeners();
  }

  @override
  void dispose() {
    _presenceTimer?.cancel();
    _callPollTimer?.cancel();
    super.dispose();
  }
}
