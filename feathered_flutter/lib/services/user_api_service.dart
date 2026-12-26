import 'dart:convert';
import '../core/network/api_client.dart';
import '../models/user_model.dart';

class AuthResult {
  final bool success;
  final User? user;
  final String? token;
  final String? error;
  final int statusCode;
  final int? retryAfterSeconds;

  const AuthResult({
    required this.success,
    this.user,
    this.token,
    this.error,
    this.statusCode = 0,
    this.retryAfterSeconds,
  });
}

class UserApiService {
  UserApiService._();
  static final UserApiService instance = UserApiService._();
  final ApiClient _api = ApiClient.instance;

  Future<AuthResult> login({required String email, required String password}) async {
    try {
      final res = await _api.post('/api/users/login', body: {
        'email': email.trim(),
        'password': password,
      });
      final body = await _api.decodeBody(res);
      final result = ApiActionResult.fromResponse(res.statusCode, body, defaultError: 'Login failed');
      if (!result.success) {
        return AuthResult(success: false, error: result.error, statusCode: res.statusCode);
      }
      final json = result.dataJson ?? {};
      final token = json['token']?.toString();
      final userMap = json['user'] is Map<String, dynamic> ? json['user'] as Map<String, dynamic> : json;
      var user = User.fromJson(userMap);
      if (user.id > 0) {
        final hydrated = await fetchUserById(user.id, token: token);
        if (hydrated != null) user = hydrated;
      }
      return AuthResult(success: true, user: user, token: token, statusCode: res.statusCode);
    } catch (e) {
      return AuthResult(success: false, error: 'Network error during login: $e');
    }
  }

  Future<AuthResult> signup({
    required String username,
    required String email,
    required String password,
    String nationality = '',
    String location = '',
    String birthDate = '',
    String gender = 'Male',
  }) async {
    try {
      final res = await _api.post('/api/users/signup', body: {
        'username': username.trim(),
        'email': email.trim(),
        'password': password,
        'nationality': nationality.trim(),
        'location': location.trim(),
        'birth_date': birthDate.trim(),
        'gender': gender.trim(),
      });
      final body = await _api.decodeBody(res);
      final result = ApiActionResult.fromResponse(res.statusCode, body, defaultError: 'Signup failed');
      if (!result.success) {
        return AuthResult(success: false, error: result.error, statusCode: res.statusCode);
      }
      final json = result.dataJson ?? {};
      final token = json['token']?.toString();
      final userMap = json['user'] is Map<String, dynamic> ? json['user'] as Map<String, dynamic> : json;
      return AuthResult(
        success: true,
        user: User.fromJson(userMap),
        token: token,
        statusCode: res.statusCode,
      );
    } catch (e) {
      return AuthResult(success: false, error: 'Network error during signup: $e');
    }
  }

  Future<ApiActionResult> forgotPassword(String email) async {
    try {
      final res = await _api.post('/api/users/forgot-password', body: {'email': email.trim()});
      final body = await _api.decodeBody(res);
      return ApiActionResult.fromResponse(
        res.statusCode,
        body,
        defaultError: 'Could not send reset email',
        headers: res.headers,
      );
    } catch (e) {
      return ApiActionResult(success: false, error: 'Network error: $e');
    }
  }

  Future<ApiActionResult> validateResetToken(String token) async {
    try {
      final res = await _api.get('/api/users/reset-password', queryParams: {'token': token.trim()});
      return ApiActionResult.fromResponse(res.statusCode, res.body, defaultError: 'Invalid or expired reset link');
    } catch (e) {
      return ApiActionResult(success: false, error: 'Network error: $e');
    }
  }

  Future<ApiActionResult> resetPassword({
    required String token,
    required String password,
    required String confirmPassword,
  }) async {
    if (password.length < 8) {
      return const ApiActionResult(success: false, error: 'Password must be at least 8 characters');
    }
    try {
      final res = await _api.post('/api/users/reset-password', body: {
        'token': token.trim(),
        'password': password,
        'confirmPassword': confirmPassword,
      });
      final body = await _api.decodeBody(res);
      return ApiActionResult.fromResponse(res.statusCode, body, defaultError: 'Password reset failed');
    } catch (e) {
      return ApiActionResult(success: false, error: 'Network error: $e');
    }
  }

  Future<User?> fetchMe({String? token}) async {
    try {
      final res = await _api.get('/api/auth/user/me', token: token);
      if (res.statusCode < 200 || res.statusCode > 299) return null;
      final decoded = jsonDecode(res.body);
      if (decoded is Map<String, dynamic>) {
        final u = decoded['user'] is Map<String, dynamic> ? decoded['user'] as Map<String, dynamic> : decoded;
        return User.fromJson(u);
      }
    } catch (_) {}
    return null;
  }

  Future<User?> fetchUserById(int id, {String? token}) async {
    if (id <= 0) return null;
    try {
      final res = await _api.get('/api/users', queryParams: {'id': '$id'}, token: token);
      if (res.statusCode < 200 || res.statusCode > 299) return null;
      final decoded = jsonDecode(res.body);
      if (decoded is Map<String, dynamic>) {
        final u = decoded['user'] is Map<String, dynamic>
            ? decoded['user'] as Map<String, dynamic>
            : (decoded['data'] is Map<String, dynamic> ? decoded['data'] as Map<String, dynamic> : decoded);
        return User.fromJson(u);
      }
    } catch (_) {}
    return null;
  }

  Future<List<User>> fetchUsers({int limit = 50, int offset = 0, String? search}) async {
    try {
      final params = <String, String>{'limit': '$limit', 'offset': '$offset'};
      if (search != null && search.trim().isNotEmpty) {
        params['search'] = search.trim();
      }
      final res = await _api.get('/api/users', queryParams: params);
      if (res.statusCode < 200 || res.statusCode > 299) return const [];
      return _parseUserList(res.body);
    } catch (_) {
      return const [];
    }
  }

  Future<List<User>> fetchSuggestions({required int userId, int limit = 20, int offset = 0}) async {
    try {
      final res = await _api.get('/api/suggestions', queryParams: {
        'user_id': '$userId',
        'limit': '$limit',
        'offset': '$offset',
      });
      if (res.statusCode < 200 || res.statusCode > 299) return const [];
      return _parseUserList(res.body);
    } catch (_) {
      return const [];
    }
  }

  Future<ApiActionResult> updateUser(int userId, Map<String, dynamic> fields) async {
    try {
      final payload = {'id': userId, ...fields};
      final res = await _api.put('/api/users', body: payload);
      final body = await _api.decodeBody(res);
      return ApiActionResult.fromResponse(res.statusCode, body, defaultError: 'Profile update failed');
    } catch (e) {
      return ApiActionResult(success: false, error: 'Network error: $e');
    }
  }

  Future<bool> followUser({required int followerId, required int followingId}) async {
    try {
      final res = await _api.post('/api/user-follows', body: {
        'follower_id': followerId,
        'following_id': followingId,
      });
      return res.statusCode >= 200 && res.statusCode <= 299;
    } catch (_) {
      return false;
    }
  }

  Future<bool> unfollowUser({required int followerId, required int followingId}) async {
    try {
      final res = await _api.delete('/api/user-follows', queryParams: {
        'follower_id': '$followerId',
        'following_id': '$followingId',
      });
      return res.statusCode >= 200 && res.statusCode <= 299;
    } catch (_) {
      return false;
    }
  }

  Future<List<User>> fetchFollowList(int userId) async {
    try {
      final res = await _api.get('/api/user-follows/list', queryParams: {'userId': '$userId'});
      if (res.statusCode < 200 || res.statusCode > 299) return const [];
      return _parseUserList(res.body);
    } catch (_) {
      return const [];
    }
  }

  List<User> _parseUserList(String body) {
    final trimmed = body.trim();
    if (trimmed.isEmpty) return const [];
    final decoded = jsonDecode(trimmed);
    final list = decoded is List
        ? decoded
        : (decoded is Map<String, dynamic>
            ? (decoded['users'] ?? decoded['suggestions'] ?? decoded['followers'] ?? decoded['following'] ?? decoded['data'] ?? [])
            : []);
    if (list is! List) return const [];
    return list.whereType<Map<String, dynamic>>().map(User.fromJson).toList();
  }
}
