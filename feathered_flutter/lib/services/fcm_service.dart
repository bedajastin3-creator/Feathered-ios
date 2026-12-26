import 'dart:io';
import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/foundation.dart';
import 'package:uuid/uuid.dart';
import '../core/network/api_client.dart';
import '../core/storage/session_manager.dart';

/// Firebase Cloud Messaging ONLY — mirrors Kotlin `FcmTokenManager.kt`.
/// Registers the iOS/Android FCM push token with the EXISTING Cloudflare endpoint:
/// POST https://featheredsocial.site/api/devices
/// Does NOT use Firebase Auth, Firestore, or Firebase Storage.
class FcmService {
  FcmService._();
  static final FcmService instance = FcmService._();
  bool _initialized = false;

  Future<void> initialize() async {
    if (_initialized) return;
    try {
      await Firebase.initializeApp();
      _initialized = true;
      await FirebaseMessaging.instance.requestPermission(
        alert: true,
        badge: true,
        sound: true,
      );
      FirebaseMessaging.instance.onTokenRefresh.listen((token) {
        final uid = SessionManager.instance.currentUserId;
        if (uid > 0) {
          registerTokenWithBackend(userId: uid, tokenOverride: token);
        }
      });
    } catch (e) {
      // Allows the app to run gracefully before GoogleService-Info.plist is added.
      if (kDebugMode) {
        debugPrint('[FcmService] Firebase init skipped (missing native plist/json?): $e');
      }
    }
  }

  Future<void> registerTokenWithBackend({required int userId, String? tokenOverride}) async {
    if (userId <= 0) return;
    try {
      if (!_initialized) return;
      final fcmToken = (tokenOverride != null && tokenOverride.trim().isNotEmpty)
          ? tokenOverride.trim()
          : await FirebaseMessaging.instance.getToken();
      if (fcmToken == null || fcmToken.isEmpty) return;

      final (lastUid, lastTok) = await SessionManager.instance.getLastFcmRegistration();
      if (lastUid == '$userId' && lastTok == fcmToken) return;

      var deviceId = await SessionManager.instance.getDeviceId();
      if (deviceId == null || deviceId.isEmpty) {
        final prefix = Platform.isIOS ? 'ios' : 'android';
        deviceId = '${prefix}_${const Uuid().v4()}';
        await SessionManager.instance.saveDeviceId(deviceId);
      }

      final res = await ApiClient.instance.post(
        '/api/devices',
        userId: userId,
        body: {
          'token': fcmToken,
          'platform': Platform.isIOS ? 'ios' : 'android',
          'device_id': deviceId,
          'deviceId': deviceId,
        },
      );
      if (res.statusCode >= 200 && res.statusCode <= 299) {
        await SessionManager.instance.saveLastFcmRegistration('$userId', fcmToken);
      }
    } catch (e) {
      if (kDebugMode) {
        debugPrint('[FcmService] Token registration failed: $e');
      }
    }
  }
}
