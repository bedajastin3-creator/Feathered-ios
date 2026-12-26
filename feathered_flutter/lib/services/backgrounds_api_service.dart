import 'dart:convert';
import '../core/network/api_client.dart';
import '../models/feed_extras_model.dart';

class BackgroundsApiService {
  BackgroundsApiService._();
  static final BackgroundsApiService instance = BackgroundsApiService._();
  final ApiClient _api = ApiClient.instance;

  Future<List<RealityBackground>> fetchAnimatedBackgrounds({int page = 1, int perPage = 100}) async {
    try {
      final ts = DateTime.now().millisecondsSinceEpoch;
      final res = await _api.get('/api/backgrounds/animated', queryParams: {
        'page': '$page',
        'per_page': '$perPage',
        '_t': '$ts',
      });
      if (res.statusCode < 200 || res.statusCode > 299) return const [];
      final decoded = jsonDecode(res.body);
      final arr = decoded is List
          ? decoded
          : (decoded is Map<String, dynamic>
              ? (decoded['backgrounds'] ?? decoded['items'] ?? decoded['data'] ?? [])
              : []);
      if (arr is! List) return const [];
      return arr.whereType<Map<String, dynamic>>().map(RealityBackground.fromJson).toList();
    } catch (_) {
      return const [];
    }
  }

  Future<RealityBackground?> fetchById(String id) async {
    try {
      final ts = DateTime.now().millisecondsSinceEpoch;
      final res = await _api.get('/api/backgrounds/animated/$id', queryParams: {'_t': '$ts'});
      if (res.statusCode >= 200 && res.statusCode <= 299 && res.body.trim().startsWith('{')) {
        final json = jsonDecode(res.body) as Map<String, dynamic>;
        final obj = json['background'] ?? json['data'] ?? json;
        if (obj is Map<String, dynamic>) return RealityBackground.fromJson(obj);
      }
    } catch (_) {}
    return null;
  }
}
