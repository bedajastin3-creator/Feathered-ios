import 'dart:convert';
import '../core/network/api_client.dart';
import '../models/feed_extras_model.dart';
import '../models/music_and_ads_model.dart';

class AdsApiService {
  AdsApiService._();
  static final AdsApiService instance = AdsApiService._();
  final ApiClient _api = ApiClient.instance;

  Future<List<SponsoredFeedAd>> fetchFeedAds() async {
    for (final path in ['/api/ads/feeds', '/api/ads/feed']) {
      try {
        final res = await _api.get(path);
        if (res.statusCode < 200 || res.statusCode > 299) continue;
        final decoded = jsonDecode(res.body);
        final arr = decoded is List
            ? decoded
            : (decoded is Map<String, dynamic> ? (decoded['ads'] ?? decoded['data'] ?? []) : []);
        if (arr is List && arr.isNotEmpty) {
          return arr.whereType<Map<String, dynamic>>().map(SponsoredFeedAd.fromJson).toList();
        }
      } catch (_) {}
    }
    return const [];
  }

  Future<List<AdCampaign>> fetchMyCampaigns() async {
    try {
      final res = await _api.get('/api/ads/my');
      if (res.statusCode < 200 || res.statusCode > 299) return const [];
      final decoded = jsonDecode(res.body);
      final arr = decoded is List
          ? decoded
          : (decoded is Map<String, dynamic> ? (decoded['ads'] ?? decoded['campaigns'] ?? decoded['data'] ?? []) : []);
      if (arr is! List) return const [];
      return arr.whereType<Map<String, dynamic>>().map(AdCampaign.fromJson).toList();
    } catch (_) {
      return const [];
    }
  }

  Future<ApiActionResult> pushAd(Map<String, dynamic> payload) async {
    try {
      final res = await _api.post('/api/ads/push', body: payload);
      final body = await _api.decodeBody(res);
      return ApiActionResult.fromResponse(res.statusCode, body, defaultError: 'Failed to launch ad');
    } catch (e) {
      return ApiActionResult(success: false, error: 'Network error: $e');
    }
  }

  Future<bool> pauseAd(int adId, {bool pause = true}) async {
    try {
      final res = await _api.post('/api/ads/pause', body: {'ad_id': adId, 'id': adId, 'paused': pause});
      return res.statusCode >= 200 && res.statusCode <= 299;
    } catch (_) {
      return false;
    }
  }

  Future<bool> deleteAd(int adId) async {
    try {
      final res = await _api.post('/api/ads/delete', body: {'ad_id': adId, 'id': adId});
      return res.statusCode >= 200 && res.statusCode <= 299;
    } catch (_) {
      return false;
    }
  }
}
