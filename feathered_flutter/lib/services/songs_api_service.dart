import 'dart:convert';
import '../core/network/api_client.dart';
import '../models/music_and_ads_model.dart';

class SongsApiService {
  SongsApiService._();
  static final SongsApiService instance = SongsApiService._();
  final ApiClient _api = ApiClient.instance;

  Future<List<Song>> fetchSongs() async {
    try {
      final res = await _api.get('/api/songs');
      if (res.statusCode < 200 || res.statusCode > 299) return const [];
      final decoded = jsonDecode(res.body);
      final arr = decoded is List
          ? decoded
          : (decoded is Map<String, dynamic> ? (decoded['songs'] ?? decoded['data'] ?? []) : []);
      if (arr is! List) return const [];
      return arr.whereType<Map<String, dynamic>>().map(Song.fromJson).toList();
    } catch (_) {
      return const [];
    }
  }

  Future<ApiActionResult> uploadSong(Map<String, dynamic> payload) async {
    try {
      final res = await _api.post('/api/songs', body: payload);
      final body = await _api.decodeBody(res);
      return ApiActionResult.fromResponse(res.statusCode, body, defaultError: 'Failed to publish song');
    } catch (e) {
      return ApiActionResult(success: false, error: 'Network error: $e');
    }
  }

  Future<bool> deleteSong(String songId, int userId) async {
    try {
      final res = await _api.delete('/api/songs', queryParams: {
        'id': songId,
        'user_id': '$userId',
      });
      return res.statusCode >= 200 && res.statusCode <= 299;
    } catch (_) {
      return false;
    }
  }
}
