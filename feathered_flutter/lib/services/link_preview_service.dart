import 'dart:convert';
import '../core/network/api_client.dart';
import '../core/utils/media_url_helpers.dart';
import '../models/feed_extras_model.dart';

class LinkPreviewService {
  LinkPreviewService._();
  static final LinkPreviewService instance = LinkPreviewService._();
  final ApiClient _api = ApiClient.instance;
  final Map<String, LinkPreview> _memoryCache = {};

  Future<LinkPreview?> fetchPreview(String url) async {
    final clean = url.trim();
    if (clean.isEmpty) return null;
    if (_memoryCache.containsKey(clean)) return _memoryCache[clean];
    try {
      final res = await _api.get('/api/link-preview', queryParams: {'url': clean});
      if (res.statusCode >= 200 && res.statusCode <= 299 && res.body.trim().startsWith('{')) {
        final json = jsonDecode(res.body) as Map<String, dynamic>;
        final data = json['preview'] is Map<String, dynamic>
            ? json['preview'] as Map<String, dynamic>
            : (json['data'] is Map<String, dynamic> ? json['data'] as Map<String, dynamic> : json);
        final preview = LinkPreview.fromJson({
          ...data,
          'url': data['url'] ?? clean,
          'domain': data['domain'] ?? MediaUrlHelpers.extractDomain(clean),
        });
        if (preview.title.isNotEmpty || (preview.image?.isNotEmpty ?? false)) {
          _memoryCache[clean] = preview;
          return preview;
        }
      }
    } catch (_) {}
    return LinkPreview(
      url: clean,
      title: MediaUrlHelpers.extractDomain(clean),
      domain: MediaUrlHelpers.extractDomain(clean),
      isFaviconOnly: true,
    );
  }
}
