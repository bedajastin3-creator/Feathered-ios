import 'dart:io';
import 'package:dio/dio.dart';
import 'package:flutter_image_compress/flutter_image_compress.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';
import '../core/config/api_config.dart';
import '../core/network/api_client.dart';

class UploadedMediaResult {
  final String url;
  final String? thumbnailUrl;
  final String? feedUrl;
  final String? originalUrl;
  final String mediaType; // image | video | audio | file

  const UploadedMediaResult({
    required this.url,
    this.thumbnailUrl,
    this.feedUrl,
    this.originalUrl,
    required this.mediaType,
  });

  Map<String, dynamic> toMediaMeta() => {
        if (originalUrl != null) 'original': originalUrl,
        if (feedUrl != null) 'feed': feedUrl,
        if (feedUrl != null) 'full': originalUrl ?? feedUrl,
        if (thumbnailUrl != null) 'thumb': thumbnailUrl,
        if (thumbnailUrl != null) 'thumbnailUrl': thumbnailUrl,
        'type': mediaType,
      };
}

/// Uploads images, videos, audio, and chat attachments via POST /api/upload
/// using multipart/form-data to Cloudflare R2 storage, matching Kotlin MediaUploadHelper.
class MediaUploadService {
  MediaUploadService._();
  static final MediaUploadService instance = MediaUploadService._();

  final Dio _dio = Dio(BaseOptions(
    baseUrl: ApiConfig.baseUrl,
    connectTimeout: ApiConfig.connectTimeout,
    receiveTimeout: ApiConfig.uploadTimeout,
    sendTimeout: ApiConfig.uploadTimeout,
  ));

  Future<String?> uploadRawFile(
    File file, {
    String folder = 'posts',
    void Function(double progress)? onProgress,
  }) async {
    try {
      final api = ApiClient.instance;
      final fileName = p.basename(file.path);
      final formData = FormData.fromMap({
        'file': await MultipartFile.fromFile(file.path, filename: fileName),
        'folder': folder,
      });

      final res = await _dio.post(
        '/api/upload',
        data: formData,
        options: Options(
          headers: api.buildHeaders(jsonContentType: false),
        ),
        onSendProgress: (sent, total) {
          if (total > 0 && onProgress != null) {
            onProgress((sent / total).clamp(0.0, 1.0));
          }
        },
      );

      final data = res.data;
      if (data is Map) {
        final url = (data['url'] ?? data['media_url'] ?? data['file_url'] ?? data['data']?['url'])?.toString();
        if (url != null && url.isNotEmpty) return url;
      }
    } catch (e) {
      ApiClient.instance.logError('MediaUpload.uploadRawFile', e);
    }
    return null;
  }

  /// Uploads 3-variant image bundle matching Kotlin MediaUploadHelper:
  /// - thumbnail (320px / 72%)
  /// - feed (1080px / 82%)
  /// - original (1600px / 86%)
  Future<UploadedMediaResult?> uploadImageBundle(
    File source, {
    String folder = 'posts',
    void Function(double progress)? onProgress,
  }) async {
    try {
      onProgress?.call(0.08);
      final tmp = await getTemporaryDirectory();
      final ts = DateTime.now().millisecondsSinceEpoch;

      final thumbFile = await _compressImage(source, p.join(tmp.path, 'thumb_$ts.jpg'), 320, 72);
      final feedFile = await _compressImage(source, p.join(tmp.path, 'feed_$ts.jpg'), 1080, 82);
      final origFile = await _compressImage(source, p.join(tmp.path, 'orig_$ts.jpg'), 1600, 86);

      onProgress?.call(0.25);
      final thumbUrl = await uploadRawFile(thumbFile ?? source, folder: '$folder/thumbs');
      onProgress?.call(0.50);
      final feedUrl = await uploadRawFile(feedFile ?? source, folder: '$folder/feed');
      onProgress?.call(0.75);
      final origUrl = await uploadRawFile(origFile ?? source, folder: '$folder/original');
      onProgress?.call(1.0);

      final primary = feedUrl ?? origUrl ?? thumbUrl;
      if (primary == null) return null;
      return UploadedMediaResult(
        url: primary,
        thumbnailUrl: thumbUrl ?? primary,
        feedUrl: feedUrl ?? primary,
        originalUrl: origUrl ?? primary,
        mediaType: 'image',
      );
    } catch (e) {
      ApiClient.instance.logError('MediaUpload.uploadImageBundle', e);
      return null;
    }
  }

  Future<String?> uploadProfileAvatar(File source) async {
    final tmp = await getTemporaryDirectory();
    final target = p.join(tmp.path, 'avatar_${DateTime.now().millisecondsSinceEpoch}.jpg');
    final compressed = await _compressImage(source, target, 720, 86);
    return uploadRawFile(compressed ?? source, folder: 'avatars');
  }

  Future<String?> uploadCoverImage(File source) async {
    final tmp = await getTemporaryDirectory();
    final target = p.join(tmp.path, 'cover_${DateTime.now().millisecondsSinceEpoch}.jpg');
    final compressed = await _compressImage(source, target, 1920, 88);
    return uploadRawFile(compressed ?? source, folder: 'covers');
  }

  Future<UploadedMediaResult?> uploadVideo(
    File source, {
    void Function(double progress)? onProgress,
  }) async {
    final url = await uploadRawFile(
      source,
      folder: 'posts/videos/720p',
      onProgress: onProgress,
    );
    if (url == null) return null;
    return UploadedMediaResult(
      url: url,
      feedUrl: url,
      originalUrl: url,
      mediaType: 'video',
    );
  }

  Future<File?> _compressImage(File source, String targetPath, int maxDim, int quality) async {
    try {
      final result = await FlutterImageCompress.compressAndGetFile(
        source.absolute.path,
        targetPath,
        minWidth: maxDim,
        minHeight: maxDim,
        quality: quality,
        format: CompressFormat.jpeg,
      );
      if (result == null) return null;
      return File(result.path);
    } catch (_) {
      return null;
    }
  }
}
