/// Exact Cloudflare backend configuration preserved from the existing Kotlin Android app.
/// DO NOT replace, rename, or reroute any URL or header.
class ApiConfig {
  ApiConfig._();

  static const String baseUrl = 'https://featheredsocial.site';
  static const String mediaBaseUrl = 'https://media.featheredsocial.site';
  static const String nominatimBaseUrl = 'https://nominatim.openstreetmap.org';

  static const String defaultMusicCover =
      'https://media.featheredsocial.site/task_01kftb3024ed7bm84gy6j485fh_1769336848_img_0.webp';

  static const String defaultAvatarUrl =
      'https://images.unsplash.com/photo-1535713875002-d1d0cf377fde?w=800';

  static const String defaultSponsorAvatarUrl =
      'https://images.unsplash.com/photo-1572021335469-31706a17aaef?w=400';

  static const String userAgent =
      'Mozilla/5.0 (iPhone; CPU iPhone OS 17_0 like Mac OS X) AppleWebKit/605.1.15 (KHTML, like Gecko) Feathered/1.0 Mobile/15E148';

  static const Duration connectTimeout = Duration(seconds: 12);
  static const Duration receiveTimeout = Duration(seconds: 20);
  static const Duration uploadTimeout = Duration(seconds: 120);

  // Android/iOS shared package & FCM channel identifiers
  static const String bundleId = 'co.feathered.ap.dglnyy';
  static const String fcmChannelId = 'feathered_social';
  static const String fcmChannelName = 'Feathered Social';
  static const String fcmChannelDescription =
      'Likes, comments, follows, messages, and group updates';
}
