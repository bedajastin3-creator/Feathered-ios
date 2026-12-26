import '../config/api_config.dart';

class MediaUrlHelpers {
  MediaUrlHelpers._();

  static String resolveUrl(String? raw) {
    if (raw == null) return '';
    final clean = raw.trim();
    if (clean.isEmpty || clean == 'null' || clean == 'undefined') return '';
    if (clean.startsWith('http://') ||
        clean.startsWith('https://') ||
        clean.startsWith('data:') ||
        clean.startsWith('file:')) {
      return clean;
    }
    if (clean.startsWith('//')) return 'https:$clean';
    if (clean.startsWith('/')) return '${ApiConfig.baseUrl}$clean';
    return '${ApiConfig.mediaBaseUrl}/$clean';
  }

  static bool isVideoUrl(String? url) {
    if (url == null || url.trim().isEmpty) return false;
    final clean = url.split('?').first.split('#').first.trim().toLowerCase();
    final lower = url.toLowerCase();
    return clean.endsWith('.mp4') ||
        clean.endsWith('.mov') ||
        clean.endsWith('.webm') ||
        clean.endsWith('.m4v') ||
        clean.endsWith('.ogg') ||
        clean.endsWith('.m3u8') ||
        clean.endsWith('.mkv') ||
        lower.contains('/videos/') ||
        lower.contains('/video/') ||
        lower.contains('1080p') ||
        lower.contains('720p');
  }

  static bool isAudioUrl(String? url) {
    if (url == null || url.trim().isEmpty) return false;
    final clean = url.split('?').first.split('#').first.trim().toLowerCase();
    return clean.endsWith('.mp3') ||
        clean.endsWith('.m4a') ||
        clean.endsWith('.aac') ||
        clean.endsWith('.wav') ||
        clean.endsWith('.ogg') ||
        clean.endsWith('.flac') ||
        clean.endsWith('.opus');
  }

  static String extractDomain(String url) {
    try {
      final uri = Uri.parse(url.startsWith('http') ? url : 'https://$url');
      return uri.host.replaceFirst('www.', '');
    } catch (_) {
      return url;
    }
  }
}
