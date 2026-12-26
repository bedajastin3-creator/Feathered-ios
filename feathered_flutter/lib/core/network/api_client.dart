import 'dart:convert';
import 'dart:io';
import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;
import '../config/api_config.dart';

class ApiActionResult {
  final bool success;
  final int statusCode;
  final String? error;
  final Map<String, dynamic>? dataJson;
  final String rawBody;
  final int? retryAfterSeconds;

  const ApiActionResult({
    required this.success,
    this.statusCode = 0,
    this.error,
    this.dataJson,
    this.rawBody = '',
    this.retryAfterSeconds,
  });

  factory ApiActionResult.fromResponse(
    int statusCode,
    String responseBody, {
    String defaultError = 'Request failed',
    Map<String, String>? headers,
  }) {
    Map<String, dynamic>? json;
    final trimmed = responseBody.trim();
    if (trimmed.startsWith('{')) {
      try {
        final decoded = jsonDecode(trimmed);
        if (decoded is Map<String, dynamic>) {
          json = decoded;
        }
      } catch (_) {}
    }
    final isHttpOk = statusCode >= 200 && statusCode <= 299;
    final isBodyOk = json == null || json['success'] != false;
    final ok = isHttpOk && isBodyOk;

    int? retryAfter;
    final rawRetry = headers?['retry-after'] ?? headers?['Retry-After'];
    if (rawRetry != null) {
      retryAfter = int.tryParse(rawRetry.trim());
    }

    String? errMsg;
    if (!ok) {
      final rawErr = (json?['error'] ?? json?['message'])?.toString();
      if (rawErr != null && rawErr.trim().isNotEmpty && rawErr != 'null') {
        errMsg = rawErr.trim();
      } else {
        switch (statusCode) {
          case 401:
            errMsg = 'Please sign in to perform this action';
            break;
          case 403:
            errMsg = "You don't have permission to modify this item";
            break;
          case 404:
            errMsg = 'This item was not found or already deleted';
            break;
          case 400:
            errMsg = 'Invalid details provided. Please check your entries.';
            break;
          case 429:
            errMsg = retryAfter != null
                ? 'Too many requests. Please try again in $retryAfter seconds.'
                : 'Too many requests. Please wait a moment and try again.';
            break;
          default:
            if (statusCode >= 500) {
              errMsg = 'Server error ($statusCode). Please try again.';
            } else {
              errMsg = '$defaultError ($statusCode)';
            }
        }
      }
    }

    return ApiActionResult(
      success: ok,
      statusCode: statusCode,
      error: errMsg,
      dataJson: json,
      rawBody: trimmed,
      retryAfterSeconds: retryAfter,
    );
  }
}

class CachedHttpResponse {
  final int statusCode;
  final String body;
  final Map<String, String> headers;
  final bool notModified;

  const CachedHttpResponse({
    required this.statusCode,
    required this.body,
    required this.headers,
    this.notModified = false,
  });
}

/// Centralized HTTP client preserving exact Feathered Cloudflare request headers:
/// - Accept: application/json
/// - Content-Type: application/json; charset=utf-8
/// - x-user-id: <userId>
/// - Authorization: Bearer <token>
/// Supports ETag / If-Modified-Since conditional GET caching (304 Not Modified).
class ApiClient {
  ApiClient._();
  static final ApiClient instance = ApiClient._();

  final http.Client _client = http.Client();
  final Map<String, String> _etagCache = {};
  final Map<String, String> _lastModifiedCache = {};
  final Map<String, String> _bodyCache = {};

  int currentUserId = 0;
  String? currentToken;

  void updateSession({required int userId, String? token}) {
    currentUserId = userId;
    currentToken = (token != null && token.trim().isNotEmpty) ? token.trim() : null;
  }

  void clearSession() {
    currentUserId = 0;
    currentToken = null;
    _etagCache.clear();
    _lastModifiedCache.clear();
    _bodyCache.clear();
  }

  void clearCacheForUrl(String urlPrefix) {
    _etagCache.removeWhere((k, _) => k.startsWith(urlPrefix));
    _lastModifiedCache.removeWhere((k, _) => k.startsWith(urlPrefix));
    _bodyCache.removeWhere((k, _) => k.startsWith(urlPrefix));
  }

  Map<String, String> buildHeaders({
    int? userId,
    String? token,
    bool jsonContentType = true,
    Map<String, String>? extra,
  }) {
    final headers = <String, String>{
      'Accept': 'application/json',
      'User-Agent': ApiConfig.userAgent,
    };
    if (jsonContentType) {
      headers['Content-Type'] = 'application/json; charset=utf-8';
    }
    final resolvedUserId = userId ?? currentUserId;
    if (resolvedUserId > 0) {
      headers['x-user-id'] = resolvedUserId.toString();
    }
    final resolvedToken = (token != null && token.trim().isNotEmpty)
        ? token.trim()
        : currentToken;
    if (resolvedToken != null && resolvedToken.isNotEmpty) {
      headers['Authorization'] = 'Bearer $resolvedToken';
    }
    if (extra != null) {
      headers.addAll(extra);
    }
    return headers;
  }

  Uri resolveUri(String pathOrUrl, [Map<String, String>? queryParams]) {
    final base = pathOrUrl.startsWith('http://') || pathOrUrl.startsWith('https://')
        ? pathOrUrl
        : '${ApiConfig.baseUrl}$pathOrUrl';
    final uri = Uri.parse(base);
    if (queryParams == null || queryParams.isEmpty) return uri;
    final merged = Map<String, String>.from(uri.queryParameters)..addAll(queryParams);
    return uri.replace(queryParameters: merged);
  }

  Future<CachedHttpResponse> get(
    String pathOrUrl, {
    Map<String, String>? queryParams,
    int? userId,
    String? token,
    bool useConditionalCache = false,
    bool forceRefresh = false,
    Duration? timeout,
    Map<String, String>? extraHeaders,
  }) async {
    final uri = resolveUri(pathOrUrl, queryParams);
    final cacheKey = uri.toString();
    final headers = buildHeaders(
      userId: userId,
      token: token,
      jsonContentType: false,
      extra: extraHeaders,
    );

    if (useConditionalCache && !forceRefresh) {
      final etag = _etagCache[cacheKey];
      final lastMod = _lastModifiedCache[cacheKey];
      if (etag != null && etag.isNotEmpty) {
        headers['If-None-Match'] = etag;
      }
      if (lastMod != null && lastMod.isNotEmpty) {
        headers['If-Modified-Since'] = lastMod;
      }
    } else if (forceRefresh) {
      headers['Cache-Control'] = 'no-cache';
    }

    final response = await _client
        .get(uri, headers: headers)
        .timeout(timeout ?? ApiConfig.receiveTimeout);

    if (response.statusCode == 304 && _bodyCache.containsKey(cacheKey)) {
      return CachedHttpResponse(
        statusCode: 200,
        body: _bodyCache[cacheKey]!,
        headers: response.headers,
        notModified: true,
      );
    }

    final body = utf8.decode(response.bodyBytes, allowMalformed: true);
    if (useConditionalCache && response.statusCode >= 200 && response.statusCode <= 299) {
      final etag = response.headers['etag'];
      final lastMod = response.headers['last-modified'];
      if (etag != null && etag.isNotEmpty) _etagCache[cacheKey] = etag;
      if (lastMod != null && lastMod.isNotEmpty) _lastModifiedCache[cacheKey] = lastMod;
      _bodyCache[cacheKey] = body;
    }

    return CachedHttpResponse(
      statusCode: response.statusCode,
      body: body,
      headers: response.headers,
    );
  }

  Future<http.Response> post(
    String pathOrUrl, {
    Object? body,
    Map<String, String>? queryParams,
    int? userId,
    String? token,
    Duration? timeout,
    Map<String, String>? extraHeaders,
  }) async {
    final uri = resolveUri(pathOrUrl, queryParams);
    final headers = buildHeaders(
      userId: userId,
      token: token,
      jsonContentType: true,
      extra: extraHeaders,
    );
    final encoded = body == null
        ? null
        : (body is String ? body : jsonEncode(body));
    return _client
        .post(uri, headers: headers, body: encoded)
        .timeout(timeout ?? ApiConfig.receiveTimeout);
  }

  Future<http.Response> put(
    String pathOrUrl, {
    Object? body,
    Map<String, String>? queryParams,
    int? userId,
    String? token,
    Duration? timeout,
    Map<String, String>? extraHeaders,
  }) async {
    final uri = resolveUri(pathOrUrl, queryParams);
    final headers = buildHeaders(
      userId: userId,
      token: token,
      jsonContentType: true,
      extra: extraHeaders,
    );
    final encoded = body == null
        ? null
        : (body is String ? body : jsonEncode(body));
    return _client
        .put(uri, headers: headers, body: encoded)
        .timeout(timeout ?? ApiConfig.receiveTimeout);
  }

  Future<http.Response> patch(
    String pathOrUrl, {
    Object? body,
    Map<String, String>? queryParams,
    int? userId,
    String? token,
    Duration? timeout,
    Map<String, String>? extraHeaders,
  }) async {
    final uri = resolveUri(pathOrUrl, queryParams);
    final headers = buildHeaders(
      userId: userId,
      token: token,
      jsonContentType: true,
      extra: extraHeaders,
    );
    final encoded = body == null
        ? null
        : (body is String ? body : jsonEncode(body));
    return _client
        .patch(uri, headers: headers, body: encoded)
        .timeout(timeout ?? ApiConfig.receiveTimeout);
  }

  Future<http.Response> delete(
    String pathOrUrl, {
    Object? body,
    Map<String, String>? queryParams,
    int? userId,
    String? token,
    Duration? timeout,
    Map<String, String>? extraHeaders,
  }) async {
    final uri = resolveUri(pathOrUrl, queryParams);
    final headers = buildHeaders(
      userId: userId,
      token: token,
      jsonContentType: body != null,
      extra: extraHeaders,
    );
    final encoded = body == null
        ? null
        : (body is String ? body : jsonEncode(body));
    return _client
        .delete(uri, headers: headers, body: encoded)
        .timeout(timeout ?? ApiConfig.receiveTimeout);
  }

  Future<String> decodeBody(http.Response response) async {
    return utf8.decode(response.bodyBytes, allowMalformed: true);
  }

  void logError(String tag, Object error) {
    if (kDebugMode) {
      debugPrint('[$tag] $error');
    }
  }

  bool isNetworkError(Object error) {
    return error is SocketException ||
        error is HttpException ||
        error is http.ClientException;
  }
}
