import 'dart:convert';
import '../core/network/api_client.dart';
import '../models/feed_extras_model.dart';
import '../models/post_model.dart';
import '../models/user_model.dart';

class StoriesApiService {
  StoriesApiService._();
  static final StoriesApiService instance = StoriesApiService._();
  final ApiClient _api = ApiClient.instance;

  Future<List<Story>> fetchStories({int viewerId = 0}) async {
    try {
      final res = await _api.get('/api/stories', queryParams: {'viewerId': '$viewerId'});
      if (res.statusCode < 200 || res.statusCode > 299) return const [];
      final decoded = jsonDecode(res.body);
      final arr = decoded is List
          ? decoded
          : (decoded is Map<String, dynamic> ? (decoded['stories'] ?? decoded['data'] ?? []) : []);
      if (arr is! List) return const [];
      return arr.whereType<Map<String, dynamic>>().map(Story.fromJson).where((s) => s.id > 0).toList();
    } catch (_) {
      return const [];
    }
  }

  Future<ApiActionResult> createStory({
    required int userId,
    required String mediaUrl,
    String mediaType = 'image',
    String caption = '',
    String backgroundStyle = '',
  }) async {
    try {
      final res = await _api.post('/api/stories', body: {
        'user_id': userId,
        'media_url': mediaUrl,
        'media_type': mediaType,
        'caption': caption,
        if (backgroundStyle.isNotEmpty) 'background_style': backgroundStyle,
      });
      final body = await _api.decodeBody(res);
      return ApiActionResult.fromResponse(res.statusCode, body, defaultError: 'Failed to post story');
    } catch (e) {
      return ApiActionResult(success: false, error: 'Network error: $e');
    }
  }

  Future<bool> deleteStory(int storyId, int userId) async {
    try {
      final res = await _api.delete('/api/stories/$storyId', queryParams: {'user_id': '$userId'});
      return res.statusCode >= 200 && res.statusCode <= 299;
    } catch (_) {
      return false;
    }
  }

  Future<bool> recordView(int storyId, int userId) async {
    try {
      final res = await _api.post('/api/stories/$storyId/view', body: {'user_id': userId});
      return res.statusCode >= 200 && res.statusCode <= 299;
    } catch (_) {
      return false;
    }
  }

  Future<List<StoryViewer>> fetchViewers(int storyId, {int limit = 50}) async {
    try {
      final res = await _api.get('/api/stories/$storyId/viewers', queryParams: {'limit': '$limit'});
      if (res.statusCode < 200 || res.statusCode > 299) return const [];
      final decoded = jsonDecode(res.body);
      final arr = decoded is List
          ? decoded
          : (decoded is Map<String, dynamic> ? (decoded['viewers'] ?? decoded['data'] ?? []) : []);
      if (arr is! List) return const [];
      return arr.whereType<Map<String, dynamic>>().map(StoryViewer.fromJson).toList();
    } catch (_) {
      return const [];
    }
  }

  Future<List<UserReaction>> fetchReactions(int storyId, int viewerId) async {
    try {
      final res = await _api.get('/api/stories/$storyId/reactions', queryParams: {'viewerId': '$viewerId'});
      if (res.statusCode < 200 || res.statusCode > 299) return const [];
      final decoded = jsonDecode(res.body);
      final arr = decoded is List
          ? decoded
          : (decoded is Map<String, dynamic> ? (decoded['reactions'] ?? decoded['data'] ?? []) : []);
      if (arr is! List) return const [];
      return arr.whereType<Map<String, dynamic>>().map(UserReaction.fromJson).toList();
    } catch (_) {
      return const [];
    }
  }

  Future<bool> reactToStory(int storyId, int userId, String type) async {
    try {
      final res = await _api.post('/api/stories/$storyId/react', body: {
        'user_id': userId,
        'type': type,
      });
      return res.statusCode >= 200 && res.statusCode <= 299;
    } catch (_) {
      return false;
    }
  }

  Future<List<Comment>> fetchComments(int storyId, int viewerId) async {
    try {
      final res = await _api.get('/api/stories/$storyId/comments', queryParams: {'viewerId': '$viewerId'});
      if (res.statusCode < 200 || res.statusCode > 299) return const [];
      final decoded = jsonDecode(res.body);
      final arr = decoded is List
          ? decoded
          : (decoded is Map<String, dynamic> ? (decoded['comments'] ?? decoded['data'] ?? []) : []);
      if (arr is! List) return const [];
      return arr.whereType<Map<String, dynamic>>().map((e) => Comment.fromJson(e, viewerId: viewerId)).toList();
    } catch (_) {
      return const [];
    }
  }

  Future<bool> postComment(int storyId, int userId, String content, {int? parentId}) async {
    try {
      final res = await _api.post('/api/stories/$storyId/comments', body: {
        'user_id': userId,
        'content': content,
        if (parentId != null) 'parent_id': parentId,
      });
      return res.statusCode >= 200 && res.statusCode <= 299;
    } catch (_) {
      return false;
    }
  }

  Future<bool> likeComment(int commentId, int userId) async {
    try {
      final res = await _api.post('/api/stories/comments/$commentId/like', body: {'user_id': userId});
      return res.statusCode >= 200 && res.statusCode <= 299;
    } catch (_) {
      return false;
    }
  }

  Future<bool> replyToStory(int storyId, int userId, String text) async {
    try {
      final res = await _api.post('/api/stories/$storyId/reply', body: {
        'user_id': userId,
        'text': text,
      });
      return res.statusCode >= 200 && res.statusCode <= 299;
    } catch (_) {
      return false;
    }
  }

  Future<bool> shareStory(int storyId, int userId) async {
    try {
      final res = await _api.post('/api/stories/$storyId/share', body: {'user_id': userId});
      return res.statusCode >= 200 && res.statusCode <= 299;
    } catch (_) {
      return false;
    }
  }

  Future<bool> reportStory(int storyId, int userId, String reason) async {
    try {
      final res = await _api.post('/api/stories/$storyId/report', body: {
        'user_id': userId,
        'reason': reason,
      });
      return res.statusCode >= 200 && res.statusCode <= 299;
    } catch (_) {
      return false;
    }
  }

  Future<Map<String, dynamic>?> fetchAnalytics(int storyId) async {
    try {
      final res = await _api.get('/api/stories/$storyId/analytics');
      if (res.statusCode >= 200 && res.statusCode <= 299 && res.body.trim().startsWith('{')) {
        return jsonDecode(res.body) as Map<String, dynamic>;
      }
    } catch (_) {}
    return null;
  }
}
