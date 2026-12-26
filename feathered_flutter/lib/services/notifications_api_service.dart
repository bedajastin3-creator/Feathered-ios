import 'dart:convert';
import '../core/network/api_client.dart';
import '../models/messaging_and_notifications_model.dart';

class NotificationsApiService {
  NotificationsApiService._();
  static final NotificationsApiService instance = NotificationsApiService._();
  final ApiClient _api = ApiClient.instance;

  Future<List<AppNotification>> fetchNotifications({int limit = 50, int offset = 0}) async {
    try {
      final res = await _api.get('/api/notifications', queryParams: {
        'limit': '$limit',
        'offset': '$offset',
      });
      if (res.statusCode < 200 || res.statusCode > 299) return const [];
      final decoded = jsonDecode(res.body);
      final arr = decoded is List
          ? decoded
          : (decoded is Map<String, dynamic> ? (decoded['notifications'] ?? decoded['data'] ?? []) : []);
      if (arr is! List) return const [];
      return arr.whereType<Map<String, dynamic>>().map(AppNotification.fromJson).toList();
    } catch (_) {
      return const [];
    }
  }

  Future<bool> markAllRead() async {
    try {
      final res = await _api.patch('/api/notifications', body: {'mark_all_read': true});
      return res.statusCode >= 200 && res.statusCode <= 299;
    } catch (_) {
      return false;
    }
  }

  Future<bool> markRead(int notificationId) async {
    try {
      final res = await _api.patch('/api/notifications', queryParams: {'id': '$notificationId'});
      if (res.statusCode >= 200 && res.statusCode <= 299) return true;
    } catch (_) {}
    try {
      final res = await _api.post('/api/notifications/$notificationId/read', body: {});
      return res.statusCode >= 200 && res.statusCode <= 299;
    } catch (_) {
      return false;
    }
  }

  Future<bool> deleteNotification(int notificationId) async {
    try {
      final res = await _api.delete('/api/notifications', queryParams: {'id': '$notificationId'});
      return res.statusCode >= 200 && res.statusCode <= 299;
    } catch (_) {
      return false;
    }
  }

  Future<void> dispatchMentionNotification({
    required int targetUserId,
    required int postId,
    required String message,
  }) async {
    try {
      await _api.post('/api/notifications', body: {
        'user_id': targetUserId,
        'type': 'mention',
        'post_id': postId,
        'message': message,
      });
    } catch (_) {}
  }
}
