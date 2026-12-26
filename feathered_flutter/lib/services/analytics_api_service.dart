import 'dart:convert';
import '../core/network/api_client.dart';
import '../models/music_and_ads_model.dart';

class AnalyticsApiService {
  AnalyticsApiService._();
  static final AnalyticsApiService instance = AnalyticsApiService._();
  final ApiClient _api = ApiClient.instance;

  Future<AnalyticsOverview> fetchOverview({String period = '28d'}) async {
    try {
      final res = await _api.get('/api/analytics/overview', queryParams: {'period': period});
      if (res.statusCode >= 200 && res.statusCode <= 299 && res.body.trim().startsWith('{')) {
        final json = jsonDecode(res.body) as Map<String, dynamic>;
        final data = json['data'] is Map<String, dynamic> ? json['data'] as Map<String, dynamic> : json;
        return AnalyticsOverview.fromJson(data, period);
      }
    } catch (_) {}
    return AnalyticsOverview(period: period);
  }
}
