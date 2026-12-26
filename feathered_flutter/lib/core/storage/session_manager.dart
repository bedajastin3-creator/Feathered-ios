import 'dart:convert';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../../models/user_model.dart';
import '../network/api_client.dart';

/// Persists authentication session on iOS Keychain (via FlutterSecureStorage)
/// and non-sensitive theme/preferences in SharedPreferences.
/// Preserves exact key names from the Kotlin UserSessionManager:
/// - user / feathered_user
/// - token / feathered_token
/// - user_id / feathered_user_id
/// - is_light_mode
class SessionManager {
  SessionManager._();
  static final SessionManager instance = SessionManager._();

  static const _secureStorage = FlutterSecureStorage(
    iOptions: IOSOptions(accessibility: KeychainAccessibility.first_unlock),
  );

  static const String _keyUser = 'feathered_user';
  static const String _keyUserAlt = 'user';
  static const String _keyToken = 'feathered_token';
  static const String _keyTokenAlt = 'token';
  static const String _keyUserId = 'feathered_user_id';
  static const String _keyUserIdAlt = 'user_id';
  static const String _keyIsLightMode = 'is_light_mode';
  static const String _keyDeviceId = 'stable_device_id';
  static const String _keyLastFcmUserId = 'last_registered_user_id';
  static const String _keyLastFcmToken = 'last_registered_fcm_token';

  User? _cachedUser;
  String? _cachedToken;

  User? get currentUser => _cachedUser;
  String? get currentToken => _cachedToken;
  int get currentUserId => _cachedUser?.id ?? 0;

  Future<void> init() async {
    try {
      final token = await _secureStorage.read(key: _keyToken) ??
          await _secureStorage.read(key: _keyTokenAlt);
      final userRaw = await _secureStorage.read(key: _keyUser) ??
          await _secureStorage.read(key: _keyUserAlt);
      if (token != null && token.trim().isNotEmpty) {
        _cachedToken = token.trim();
      }
      if (userRaw != null && userRaw.trim().isNotEmpty) {
        final decoded = jsonDecode(userRaw);
        if (decoded is Map<String, dynamic>) {
          _cachedUser = User.fromJson(decoded);
        }
      }
      if (_cachedUser != null) {
        ApiClient.instance.updateSession(
          userId: _cachedUser!.id,
          token: _cachedToken,
        );
      }
    } catch (_) {
      // Corrupt cache ignored gracefully; user can sign in again.
    }
  }

  Future<void> saveSession({required User user, String? token}) async {
    _cachedUser = user;
    if (token != null && token.trim().isNotEmpty) {
      _cachedToken = token.trim();
    }
    ApiClient.instance.updateSession(userId: user.id, token: _cachedToken);

    final userJson = jsonEncode(user.toJson());
    await Future.wait([
      _secureStorage.write(key: _keyUser, value: userJson),
      _secureStorage.write(key: _keyUserAlt, value: userJson),
      _secureStorage.write(key: _keyUserId, value: user.id.toString()),
      _secureStorage.write(key: _keyUserIdAlt, value: user.id.toString()),
      if (_cachedToken != null) ...[
        _secureStorage.write(key: _keyToken, value: _cachedToken!),
        _secureStorage.write(key: _keyTokenAlt, value: _cachedToken!),
      ],
    ]);
  }

  Future<void> updateUser(User user) async {
    await saveSession(user: user, token: _cachedToken);
  }

  Future<String?> getToken() async {
    if (_cachedToken != null && _cachedToken!.isNotEmpty) return _cachedToken;
    final token = await _secureStorage.read(key: _keyToken) ??
        await _secureStorage.read(key: _keyTokenAlt);
    _cachedToken = token?.trim();
    return _cachedToken;
  }

  Future<User?> getSavedUser() async {
    if (_cachedUser != null) return _cachedUser;
    await init();
    return _cachedUser;
  }

  Future<void> clearSession() async {
    _cachedUser = null;
    _cachedToken = null;
    ApiClient.instance.clearSession();
    await Future.wait([
      _secureStorage.delete(key: _keyUser),
      _secureStorage.delete(key: _keyUserAlt),
      _secureStorage.delete(key: _keyToken),
      _secureStorage.delete(key: _keyTokenAlt),
      _secureStorage.delete(key: _keyUserId),
      _secureStorage.delete(key: _keyUserIdAlt),
    ]);
  }

  Future<bool> getIsLightMode() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getBool(_keyIsLightMode) ?? false;
  }

  Future<void> setIsLightMode(bool isLight) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(_keyIsLightMode, isLight);
  }

  Future<String?> getDeviceId() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString(_keyDeviceId);
  }

  Future<void> saveDeviceId(String id) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_keyDeviceId, id);
  }

  Future<(String?, String?)> getLastFcmRegistration() async {
    final prefs = await SharedPreferences.getInstance();
    return (
      prefs.getString(_keyLastFcmUserId),
      prefs.getString(_keyLastFcmToken),
    );
  }

  Future<void> saveLastFcmRegistration(String userId, String token) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_keyLastFcmUserId, userId);
    await prefs.setString(_keyLastFcmToken, token);
  }
}
