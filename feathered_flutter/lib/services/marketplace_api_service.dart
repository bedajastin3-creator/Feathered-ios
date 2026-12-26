import 'dart:convert';
import '../core/config/api_config.dart';
import '../core/network/api_client.dart';
import '../models/commerce_and_community_model.dart';

class MarketplaceApiService {
  MarketplaceApiService._();
  static final MarketplaceApiService instance = MarketplaceApiService._();
  final ApiClient _api = ApiClient.instance;

  Future<List<Product>> fetchProducts({String? category, String? country}) async {
    try {
      final params = <String, String>{};
      if (category != null && category.isNotEmpty && category != 'All') {
        params['category'] = category;
      }
      if (country != null && country.isNotEmpty && country != 'ALL') {
        params['country'] = country;
      }
      final res = await _api.get('/api/products', queryParams: params);
      if (res.statusCode < 200 || res.statusCode > 299) return const [];
      final decoded = jsonDecode(res.body);
      final arr = decoded is List
          ? decoded
          : (decoded is Map<String, dynamic> ? (decoded['products'] ?? decoded['data'] ?? []) : []);
      if (arr is! List) return const [];
      return arr.whereType<Map<String, dynamic>>().map(Product.fromJson).toList();
    } catch (_) {
      return const [];
    }
  }

  Future<ApiActionResult> createProduct(Map<String, dynamic> payload) async {
    try {
      final res = await _api.post('/api/products', body: payload);
      final body = await _api.decodeBody(res);
      return ApiActionResult.fromResponse(res.statusCode, body, defaultError: 'Failed to publish listing');
    } catch (e) {
      return ApiActionResult(success: false, error: 'Network error: $e');
    }
  }

  /// Preserves Kotlin contract: drop id/media_url/media_urls from PATCH body.
  Future<ApiActionResult> updateProduct(int productId, Map<String, dynamic> fields) async {
    final cleaned = Map<String, dynamic>.from(fields)
      ..remove('id')
      ..remove('media_url')
      ..remove('media_urls');
    try {
      final res = await _api.patch('/api/products', queryParams: {'id': '$productId'}, body: cleaned);
      final body = await _api.decodeBody(res);
      return ApiActionResult.fromResponse(res.statusCode, body, defaultError: 'Failed to update listing');
    } catch (e) {
      return ApiActionResult(success: false, error: 'Network error: $e');
    }
  }

  Future<bool> deleteProduct(int productId, int userId) async {
    try {
      final res = await _api.delete('/api/products', queryParams: {
        'id': '$productId',
        'user_id': '$userId',
      });
      return res.statusCode >= 200 && res.statusCode <= 299;
    } catch (_) {
      return false;
    }
  }

  Future<bool> reactToProduct(int productId, int userId, String type) async {
    try {
      final res = await _api.post('/api/products/$productId/react', body: {
        'user_id': userId,
        'type': type,
      });
      return res.statusCode >= 200 && res.statusCode <= 299;
    } catch (_) {
      return false;
    }
  }

  Future<List<LocationSearchResult>> searchLocations(String query) async {
    final clean = query.trim();
    if (clean.length < 2) return const [];
    try {
      final res = await _api.get(
        '${ApiConfig.nominatimBaseUrl}/search',
        queryParams: {
          'format': 'json',
          'q': clean,
          'addressdetails': '1',
          'limit': '5',
        },
        extraHeaders: {'Accept-Language': 'en'},
      );
      if (res.statusCode < 200 || res.statusCode > 299) return const [];
      final decoded = jsonDecode(res.body);
      if (decoded is! List) return const [];
      return decoded
          .whereType<Map<String, dynamic>>()
          .map(LocationSearchResult.fromNominatim)
          .toList();
    } catch (_) {
      return const [];
    }
  }
}
