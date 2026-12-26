import 'dart:convert';
import '../core/network/api_client.dart';
import '../models/post_model.dart';
import '../models/feed_extras_model.dart';
import '../core/utils/social_entity_parser.dart';

class PostsApiService {
  PostsApiService._();
  static final PostsApiService instance = PostsApiService._();
  final ApiClient _api = ApiClient.instance;

  Future<List<Post>> fetchFeedPosts({int userId = 0, int limit = 50, bool forceRefresh = false}) async {
    try {
      final params = <String, String>{'limit': '$limit'};
      if (userId > 0) params['userId'] = '$userId';
      final res = await _api.get(
        '/api/feeds',
        queryParams: params,
        useConditionalCache: true,
        forceRefresh: forceRefresh,
      );
      if (res.statusCode >= 200 && res.statusCode <= 299) {
        final posts = _parsePostList(res.body);
        if (posts.isNotEmpty) return posts;
      }
    } catch (e) {
      _api.logError('PostsApi.fetchFeed', e);
    }
    return fetchPublicPosts(limit: limit);
  }

  Future<List<Post>> fetchPublicPosts({int limit = 40}) async {
    try {
      final res = await _api.get('/api/posts', queryParams: {'limit': '$limit'});
      if (res.statusCode >= 200 && res.statusCode <= 299) {
        return _parsePostList(res.body);
      }
    } catch (_) {}
    return const [];
  }

  Future<List<Post>> fetchVideos({int userId = 0, int limit = 50}) async {
    final feed = await fetchFeedPosts(userId: userId, limit: limit);
    final videos = feed.where((p) => p.isVideoPost).toList();
    if (videos.isNotEmpty) return videos;
    final pub = await fetchPublicPosts(limit: limit);
    return pub.where((p) => p.isVideoPost).toList();
  }

  Future<List<Post>> fetchUserPosts(int targetUserId, {int viewerId = 0, int limit = 50}) async {
    try {
      final res = await _api.get('/api/posts/by-user', queryParams: {
        'user_id': '$targetUserId',
        'limit': '$limit',
        if (viewerId > 0) 'viewer_id': '$viewerId',
        if (viewerId > 0) 'viewerId': '$viewerId',
      });
      if (res.statusCode >= 200 && res.statusCode <= 299) {
        final list = _parsePostList(res.body);
        if (list.isNotEmpty) return list;
      }
    } catch (_) {}
    try {
      final res = await _api.get('/api/posts', queryParams: {
        'user_id': '$targetUserId',
        'limit': '$limit',
      });
      if (res.statusCode >= 200 && res.statusCode <= 299) {
        return _parsePostList(res.body);
      }
    } catch (_) {}
    return const [];
  }

  Future<List<Post>> fetchPostsByHashtag(String tag, {int limit = 30, int offset = 0, String sort = 'recent'}) async {
    try {
      final clean = tag.replaceFirst('#', '').trim().toLowerCase();
      final res = await _api.get('/api/posts', queryParams: {
        'hashtag': clean,
        'limit': '$limit',
        'offset': '$offset',
        'sort': sort,
      });
      if (res.statusCode >= 200 && res.statusCode <= 299) {
        return _parsePostList(res.body);
      }
    } catch (_) {}
    return const [];
  }

  Future<Post?> fetchPostById(int postId, {int viewerId = 0}) async {
    if (postId <= 0) return null;
    for (final url in [
      '/api/posts/$postId?viewerId=$viewerId',
      '/api/posts?id=$postId&viewerId=$viewerId',
    ]) {
      try {
        final res = await _api.get(url);
        if (res.statusCode < 200 || res.statusCode > 299) continue;
        final trimmed = res.body.trim();
        if (trimmed.startsWith('{')) {
          final root = jsonDecode(trimmed) as Map<String, dynamic>;
          final single = root['post'] ?? root['data'];
          if (single is Map<String, dynamic>) return Post.fromJson(single);
          final list = _parsePostList(trimmed);
          final match = list.where((p) => p.id == postId);
          if (match.isNotEmpty) return match.first;
        }
      } catch (_) {}
    }
    return null;
  }

  /// Creates text, image, or video post via single endpoint POST /api/posts.
  /// Preserves exact field contract: NO video_url/thumb on image posts.
  Future<ApiActionResult> createPost({
    required int userId,
    required String content,
    List<String> mediaUrls = const [],
    List<String> mediaTypes = const [],
    List<Map<String, dynamic>> mediaMeta = const [],
    String visibility = 'public',
    String? feeling,
    String? location,
    String? backgroundStyle,
    LinkPreview? linkPreview,
    List<int> taggedUsers = const [],
    List<int> mentionedUserIds = const [],
  }) async {
    final hashtags = SocialEntityParser.extractHashtags(content);
    final isVideo = mediaTypes.any((t) => t == 'video');
    final payload = <String, dynamic>{
      'user_id': userId,
      'content': content,
      'visibility': visibility,
      'feed_key': 'home',
      if (mediaUrls.isNotEmpty) 'media_urls': mediaUrls,
      if (mediaTypes.isNotEmpty) 'media_types': mediaTypes,
      if (mediaMeta.isNotEmpty) 'media_meta': mediaMeta,
      if (mediaUrls.isNotEmpty) 'media_url': mediaUrls.first,
      if (isVideo && mediaUrls.isNotEmpty) 'video_url': mediaUrls.first,
      if (feeling != null && feeling.isNotEmpty) 'feeling': feeling,
      if (location != null && location.isNotEmpty) 'location': location,
      if (backgroundStyle != null && backgroundStyle.isNotEmpty) ...{
        'background': backgroundStyle,
        'colours': backgroundStyle,
        'background_style': backgroundStyle,
      },
      if (linkPreview != null) ...{
        'link_preview': linkPreview.toJson(),
        'link_url': linkPreview.url,
        'link_title': linkPreview.title,
        'link_description': linkPreview.description,
        if (linkPreview.image != null) 'link_image': linkPreview.image,
      },
      if (taggedUsers.isNotEmpty) 'tagged_users': taggedUsers,
      if (hashtags.isNotEmpty) 'hashtags': hashtags,
      if (mentionedUserIds.isNotEmpty) 'mentioned_user_ids': mentionedUserIds,
    };

    try {
      final res = await _api.post('/api/posts', body: payload);
      final body = await _api.decodeBody(res);
      return ApiActionResult.fromResponse(res.statusCode, body, defaultError: 'Failed to publish post');
    } catch (e) {
      return ApiActionResult(success: false, error: 'Network error while creating post: $e');
    }
  }

  Future<ApiActionResult> updatePost(int postId, int userId, Map<String, dynamic> payload) async {
    try {
      final data = {'user_id': userId, ...payload};
      final res = await _api.patch('/api/posts/$postId', body: data);
      final body = await _api.decodeBody(res);
      return ApiActionResult.fromResponse(res.statusCode, body, defaultError: 'Failed to update post');
    } catch (e) {
      return ApiActionResult(success: false, error: 'Network error while updating post: $e');
    }
  }

  Future<ApiActionResult> deletePost(int postId, int userId) async {
    try {
      final res = await _api.delete('/api/posts/$postId', queryParams: {'user_id': '$userId'});
      final body = await _api.decodeBody(res);
      return ApiActionResult.fromResponse(res.statusCode, body, defaultError: 'Failed to delete post');
    } catch (e) {
      return ApiActionResult(success: false, error: 'Network error while deleting post: $e');
    }
  }

  Future<bool> recordPostView(int postId, int viewerId) async {
    if (postId <= 0 || viewerId <= 0) return false;
    try {
      final res = await _api.post('/api/posts/$postId', body: {'action': 'view'});
      return res.statusCode >= 200 && res.statusCode <= 299;
    } catch (_) {
      return false;
    }
  }

  Future<bool> reportPost(int postId, int userId, {String reason = 'Inappropriate content'}) async {
    for (final path in ['/api/posts/$postId/report', '/api/reports']) {
      try {
        final res = await _api.post(path, body: {
          'post_id': postId,
          'target_type': 'post',
          'target_id': postId,
          'user_id': userId,
          'reason': reason,
        });
        if (res.statusCode >= 200 && res.statusCode <= 299) return true;
      } catch (_) {}
    }
    return false;
  }

  List<Post> _parsePostList(String body) {
    final trimmed = body.trim();
    if (trimmed.isEmpty) return const [];
    final decoded = jsonDecode(trimmed);
    final list = decoded is List
        ? decoded
        : (decoded is Map<String, dynamic>
            ? (decoded['feed'] ?? decoded['posts'] ?? decoded['items'] ?? decoded['data'] ?? [])
            : []);
    if (list is! List) return const [];
    return list.whereType<Map<String, dynamic>>().map(Post.fromJson).where((p) => p.id > 0).toList();
  }
}
