import 'dart:convert';
import '../core/network/api_client.dart';
import '../models/feed_extras_model.dart';
import '../models/post_model.dart';
import '../models/user_model.dart';

/// Handles polymorphic reactions, comments, replies, likes, delete, hide, and sharing
/// across posts, group posts, songs, products, events, and stories.
class FeedInteractionApiService {
  FeedInteractionApiService._();
  static final FeedInteractionApiService instance = FeedInteractionApiService._();
  final ApiClient _api = ApiClient.instance;

  String _targetKey(Post post) {
    if (post.groupId != null && post.groupId! > 0) return 'group';
    if (post.song != null) return 'songs';
    if (post.product != null) return 'products';
    if (post.event != null) return 'events';
    return 'posts';
  }

  Future<(bool, int)> reactToPost({
    required Post post,
    required int userId,
    required String type,
  }) async {
    final kind = _targetKey(post);
    try {
      final path = switch (kind) {
        'group' => '/api/group-post-likes',
        'songs' => '/api/songs/${post.song!.id}/react',
        'products' => '/api/products/${post.product!.id}/react',
        'events' => '/api/events/${post.event!.id}/react',
        _ => '/api/posts/${post.id}/react',
      };
      final body = kind == 'group'
          ? {'user_id': userId, 'post_id': post.id, 'type': type}
          : {'user_id': userId, 'post_id': post.id, 'type': type};
      final res = await _api.post(path, body: body);
      final ok = res.statusCode >= 200 && res.statusCode <= 299;
      int newCount = post.likesCount;
      if (ok && res.body.trim().startsWith('{')) {
        final json = jsonDecode(res.body) as Map<String, dynamic>;
        final c = json['reactions_count'] ?? json['likes_count'];
        if (c is num) newCount = c.toInt();
      }
      return (ok, newCount);
    } catch (_) {
      return (false, post.likesCount);
    }
  }

  Future<List<UserReaction>> fetchReactions({
    required String targetType,
    required String targetId,
    required int viewerId,
  }) async {
    try {
      final res = await _api.get(
        '/api/$targetType/$targetId/reactions',
        queryParams: {'viewerId': '$viewerId', 'viewer_id': '$viewerId'},
      );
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

  Future<List<Comment>> fetchComments({required Post post, required int viewerId}) async {
    final kind = _targetKey(post);
    try {
      final path = switch (kind) {
        'group' => '/api/group-post-comments',
        'songs' => '/api/songs/${post.song!.id}/comments',
        'products' => '/api/products/${post.product!.id}/reviews',
        'events' => '/api/events/${post.event!.id}/comments',
        _ => '/api/posts/${post.id}/comments',
      };
      final params = kind == 'group'
          ? {'post_id': '${post.id}', 'viewerId': '$viewerId'}
          : {'viewerId': '$viewerId'};
      final res = await _api.get(path, queryParams: params);
      if (res.statusCode < 200 || res.statusCode > 299) return const [];
      final decoded = jsonDecode(res.body);
      final arr = decoded is List
          ? decoded
          : (decoded is Map<String, dynamic>
              ? (decoded['comments'] ?? decoded['reviews'] ?? decoded['data'] ?? [])
              : []);
      if (arr is! List) return const [];
      return arr
          .whereType<Map<String, dynamic>>()
          .map((e) => Comment.fromJson(e, viewerId: viewerId))
          .toList();
    } catch (_) {
      return const [];
    }
  }

  Future<Comment?> addComment({
    required Post post,
    required int userId,
    required String text,
    int? parentCommentId,
    String? imageUrl,
  }) async {
    final kind = _targetKey(post);
    try {
      final path = switch (kind) {
        'group' => '/api/group-post-comments',
        'songs' => '/api/songs/${post.song!.id}/comment',
        'products' => '/api/products/${post.product!.id}/review',
        'events' => '/api/events/${post.event!.id}/comment',
        _ => '/api/posts/${post.id}/comments',
      };
      final payload = <String, dynamic>{
        'user_id': userId,
        'text': text,
        'content': text,
        if (kind == 'group') 'post_id': post.id,
        if (parentCommentId != null && parentCommentId > 0) ...{
          'parent_comment_id': parentCommentId,
          'parent_id': parentCommentId,
        },
        if (imageUrl != null && imageUrl.isNotEmpty) 'image_url': imageUrl,
      };
      final res = await _api.post(path, body: payload);
      if (res.statusCode < 200 || res.statusCode > 299) return null;
      final body = await _api.decodeBody(res);
      if (body.trim().startsWith('{')) {
        final json = jsonDecode(body) as Map<String, dynamic>;
        final obj = json['comment'] ?? json['review'] ?? json['data'] ?? json;
        if (obj is Map<String, dynamic>) {
          return Comment.fromJson(obj, viewerId: userId);
        }
      }
    } catch (_) {}
    return null;
  }

  Future<bool> likeComment({
    required Post post,
    required int commentId,
    required int userId,
  }) async {
    final kind = _targetKey(post);
    try {
      final path = switch (kind) {
        'group' => '/api/group-post-comment-likes',
        'songs' => '/api/song-comments/$commentId/like',
        'products' => '/api/product-reviews/$commentId/like',
        'events' => '/api/event-comments/$commentId/like',
        _ => '/api/post-comments/$commentId/like',
      };
      final body = kind == 'group'
          ? {'user_id': userId, 'comment_id': commentId}
          : {'user_id': userId};
      final res = await _api.post(path, body: body);
      return res.statusCode >= 200 && res.statusCode <= 299;
    } catch (_) {
      return false;
    }
  }

  Future<bool> deleteComment({
    required Post post,
    required int commentId,
    required int userId,
  }) async {
    final kind = _targetKey(post);
    try {
      final path = switch (kind) {
        'songs' => '/api/songs/${post.song!.id}/comments',
        'products' => '/api/products/${post.product!.id}/reviews',
        _ => '/api/post-comments/$commentId/delete',
      };
      final params = (kind == 'songs' || kind == 'products')
          ? {'comment_id': '$commentId', 'user_id': '$userId'}
          : {'user_id': '$userId'};
      final res = await _api.delete(path, queryParams: params);
      return res.statusCode >= 200 && res.statusCode <= 299;
    } catch (_) {
      return false;
    }
  }

  Future<bool> hideComment({
    required Post post,
    required int commentId,
    required bool isHidden,
  }) async {
    final kind = _targetKey(post);
    try {
      if (kind == 'songs' || kind == 'products') {
        final path = kind == 'songs'
            ? '/api/songs/${post.song!.id}/comments'
            : '/api/products/${post.product!.id}/reviews';
        final res = await _api.patch(path, body: {
          'comment_id': commentId,
          'is_hidden': isHidden,
        });
        return res.statusCode >= 200 && res.statusCode <= 299;
      }
      final res = await _api.post('/api/post-comments/$commentId/hide', body: {
        'is_hidden': isHidden,
      });
      return res.statusCode >= 200 && res.statusCode <= 299;
    } catch (_) {
      return false;
    }
  }

  Future<(bool, int)> sharePost({
    required Post post,
    required int userId,
    String destination = 'feed',
  }) async {
    final kind = _targetKey(post);
    try {
      final path = switch (kind) {
        'group' => '/api/groups/posts/share',
        'songs' => '/api/songs/${post.song!.id}/share',
        'products' => '/api/products/${post.product!.id}/share',
        'events' => '/api/event/share',
        _ => '/api/posts/${post.id}/share',
      };
      final res = await _api.post(path, body: {
        'user_id': userId,
        'post_id': post.id,
        'destination': destination,
      });
      final ok = res.statusCode >= 200 && res.statusCode <= 299;
      int shares = post.sharesCount;
      if (ok && res.body.trim().startsWith('{')) {
        final json = jsonDecode(res.body) as Map<String, dynamic>;
        final c = json['shares_count'] ?? json['shares'];
        shares = c is num ? c.toInt() : post.sharesCount + 1;
      }
      return (ok, shares);
    } catch (_) {
      return (false, post.sharesCount);
    }
  }
}
