import 'dart:convert';
import '../core/network/api_client.dart';
import '../models/commerce_and_community_model.dart';
import '../models/post_model.dart';

class GroupsApiService {
  GroupsApiService._();
  static final GroupsApiService instance = GroupsApiService._();
  final ApiClient _api = ApiClient.instance;

  Future<List<Group>> fetchGroups({int viewerId = 0}) async {
    try {
      final res = await _api.get('/api/groups', queryParams: {'viewerId': '$viewerId'});
      if (res.statusCode < 200 || res.statusCode > 299) return const [];
      return _parseGroups(res.body);
    } catch (_) {
      return const [];
    }
  }

  Future<List<Group>> fetchSuggestions(int userId, {int limit = 15}) async {
    try {
      final res = await _api.get('/api/group-suggestions', queryParams: {
        'user_id': '$userId',
        'limit': '$limit',
      });
      if (res.statusCode < 200 || res.statusCode > 299) return const [];
      return _parseGroups(res.body);
    } catch (_) {
      return const [];
    }
  }

  Future<ApiActionResult> createGroup({
    required String name,
    required String description,
    String category = 'Community',
    String privacy = 'public',
    String? coverImageUrl,
  }) async {
    try {
      final res = await _api.post('/api/groups', body: {
        'name': name.trim(),
        'description': description.trim(),
        'category': category,
        'privacy': privacy,
        if (coverImageUrl != null && coverImageUrl.isNotEmpty) 'cover_image_url': coverImageUrl,
      });
      final body = await _api.decodeBody(res);
      return ApiActionResult.fromResponse(res.statusCode, body, defaultError: 'Failed to create group');
    } catch (e) {
      return ApiActionResult(success: false, error: 'Network error: $e');
    }
  }

  Future<bool> joinGroup({required int groupId, required int userId}) async {
    try {
      final res = await _api.post('/api/group-members', body: {
        'group_id': groupId,
        'user_id': userId,
      });
      if (res.statusCode >= 200 && res.statusCode <= 299) return true;
    } catch (_) {}
    try {
      final res = await _api.post('/api/groups/$groupId/join', body: {'user_id': userId});
      return res.statusCode >= 200 && res.statusCode <= 299;
    } catch (_) {
      return false;
    }
  }

  Future<bool> leaveGroup({required int groupId, required int userId}) async {
    try {
      final res = await _api.delete('/api/group-members', queryParams: {
        'group_id': '$groupId',
        'user_id': '$userId',
        'actor_id': '$userId',
      });
      return res.statusCode >= 200 && res.statusCode <= 299;
    } catch (_) {
      return false;
    }
  }

  Future<List<Post>> fetchGroupPosts(int groupId, {int viewerId = 0, int limit = 30, int offset = 0}) async {
    try {
      final res = await _api.get('/api/group-posts', queryParams: {
        'group_id': '$groupId',
        'viewerId': '$viewerId',
        'limit': '$limit',
        'offset': '$offset',
      });
      if (res.statusCode < 200 || res.statusCode > 299) return const [];
      final decoded = jsonDecode(res.body);
      final arr = decoded is List
          ? decoded
          : (decoded is Map<String, dynamic> ? (decoded['posts'] ?? decoded['data'] ?? []) : []);
      if (arr is! List) return const [];
      return arr.whereType<Map<String, dynamic>>().map(Post.fromJson).toList();
    } catch (_) {
      return const [];
    }
  }

  Future<ApiActionResult> createGroupPost(Map<String, dynamic> payload) async {
    try {
      final res = await _api.post('/api/group-posts', body: payload);
      final body = await _api.decodeBody(res);
      return ApiActionResult.fromResponse(res.statusCode, body, defaultError: 'Failed to post in group');
    } catch (e) {
      return ApiActionResult(success: false, error: 'Network error: $e');
    }
  }

  /// Preserves Kotlin contract: PUT /api/group-posts?post_id= MUST resend all 12 job fields.
  Future<ApiActionResult> updateGroupPost(int postId, Map<String, dynamic> fields) async {
    final payload = {
      'job_title': '',
      'company': '',
      'job_type': '',
      'salary': '',
      'street': '',
      'district': '',
      'region': '',
      'country': '',
      'location': '',
      'application_type': '',
      'application_value': '',
      'expiry_date': '',
      ...fields,
    };
    try {
      final res = await _api.put('/api/group-posts', queryParams: {'post_id': '$postId'}, body: payload);
      final body = await _api.decodeBody(res);
      return ApiActionResult.fromResponse(res.statusCode, body, defaultError: 'Failed to update group post');
    } catch (e) {
      return ApiActionResult(success: false, error: 'Network error: $e');
    }
  }

  Future<bool> deleteGroupPost(int postId, int userId) async {
    try {
      final res = await _api.delete('/api/group-posts', queryParams: {
        'post_id': '$postId',
        'user_id': '$userId',
      });
      return res.statusCode >= 200 && res.statusCode <= 299;
    } catch (_) {
      return false;
    }
  }

  Future<List<GroupInvite>> fetchInvites(int userId) async {
    try {
      final res = await _api.get('/api/group-invites', queryParams: {'user_id': '$userId'});
      if (res.statusCode < 200 || res.statusCode > 299) return const [];
      final decoded = jsonDecode(res.body);
      final arr = decoded is List
          ? decoded
          : (decoded is Map<String, dynamic> ? (decoded['invites'] ?? decoded['data'] ?? []) : []);
      if (arr is! List) return const [];
      return arr.whereType<Map<String, dynamic>>().map(GroupInvite.fromJson).toList();
    } catch (_) {
      return const [];
    }
  }

  Future<bool> respondInvite({
    required int inviteId,
    required int groupId,
    required bool accept,
  }) async {
    try {
      final res = await _api.put(
        '/api/group-invites',
        queryParams: {'id': '$inviteId', 'group_id': '$groupId'},
        body: {'status': accept ? 'accepted' : 'declined'},
      );
      return res.statusCode >= 200 && res.statusCode <= 299;
    } catch (_) {
      return false;
    }
  }

  List<Group> _parseGroups(String body) {
    final decoded = jsonDecode(body);
    final arr = decoded is List
        ? decoded
        : (decoded is Map<String, dynamic>
            ? (decoded['groups'] ?? decoded['suggestions'] ?? decoded['data'] ?? [])
            : []);
    if (arr is! List) return const [];
    return arr.whereType<Map<String, dynamic>>().map(Group.fromJson).toList();
  }
}
