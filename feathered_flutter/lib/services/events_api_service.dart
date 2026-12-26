import 'dart:convert';
import '../core/network/api_client.dart';
import '../models/commerce_and_community_model.dart';

class EventsApiService {
  EventsApiService._();
  static final EventsApiService instance = EventsApiService._();
  final ApiClient _api = ApiClient.instance;

  Future<List<Event>> fetchEvents({int viewerId = 0}) async {
    try {
      final res = await _api.get('/api/events', queryParams: {
        if (viewerId > 0) 'viewerId': '$viewerId',
      });
      if (res.statusCode < 200 || res.statusCode > 299) return const [];
      final decoded = jsonDecode(res.body);
      final arr = decoded is List
          ? decoded
          : (decoded is Map<String, dynamic> ? (decoded['events'] ?? decoded['data'] ?? []) : []);
      if (arr is! List) return const [];
      return arr.whereType<Map<String, dynamic>>().map(Event.fromJson).toList();
    } catch (_) {
      return const [];
    }
  }

  Future<ApiActionResult> createEvent(Map<String, dynamic> payload) async {
    try {
      final res = await _api.post('/api/events', body: payload);
      final body = await _api.decodeBody(res);
      return ApiActionResult.fromResponse(res.statusCode, body, defaultError: 'Failed to create event');
    } catch (e) {
      return ApiActionResult(success: false, error: 'Network error: $e');
    }
  }

  Future<ApiActionResult> updateEvent(int eventId, Map<String, dynamic> fields) async {
    try {
      final res = await _api.patch('/api/events/$eventId', body: fields);
      final body = await _api.decodeBody(res);
      return ApiActionResult.fromResponse(res.statusCode, body, defaultError: 'Failed to update event');
    } catch (e) {
      return ApiActionResult(success: false, error: 'Network error: $e');
    }
  }

  Future<bool> deleteEvent(int eventId, int userId) async {
    try {
      final res = await _api.delete('/api/events/$eventId', queryParams: {'user_id': '$userId'});
      return res.statusCode >= 200 && res.statusCode <= 299;
    } catch (_) {
      return false;
    }
  }

  Future<bool> rsvpEvent({
    required int eventId,
    required int userId,
    required String action, // attend | interested
  }) async {
    try {
      final res = await _api.post('/api/events/$eventId/$action', body: {'user_id': userId});
      return res.statusCode >= 200 && res.statusCode <= 299;
    } catch (_) {
      return false;
    }
  }
}
