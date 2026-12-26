import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/post_model.dart';

/// Local persistence for Saved Posts matching Kotlin `SavedPostsManager.kt`.
class SavedPostsService {
  SavedPostsService._();
  static final SavedPostsService instance = SavedPostsService._();

  static const String _keyPrefix = 'saved_posts_json_';

  Future<List<Post>> loadSavedPosts(int userId) async {
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getString('$_keyPrefix$userId');
    if (raw == null || raw.isEmpty) return const [];
    try {
      final list = jsonDecode(raw) as List;
      return list
          .whereType<Map<String, dynamic>>()
          .map((entry) => Post.fromJson(entry['post'] is Map<String, dynamic>
              ? entry['post'] as Map<String, dynamic>
              : entry))
          .map((p) => p.copyWith(isSaved: true))
          .toList();
    } catch (_) {
      return const [];
    }
  }

  Future<(bool, List<Post>)> toggleSave(int userId, Post post) async {
    final current = List<Post>.from(await loadSavedPosts(userId));
    final idx = current.indexWhere((p) => p.id == post.id);
    bool isNowSaved;
    if (idx >= 0) {
      current.removeAt(idx);
      isNowSaved = false;
    } else {
      current.insert(0, post.copyWith(isSaved: true));
      isNowSaved = true;
    }
    await _persist(userId, current);
    return (isNowSaved, current);
  }

  Future<void> _persist(int userId, List<Post> posts) async {
    final prefs = await SharedPreferences.getInstance();
    final encoded = jsonEncode(
      posts
          .map((p) => {
                'savedAt': DateTime.now().millisecondsSinceEpoch,
                'post': p.toJson(),
              })
          .toList(),
    );
    await prefs.setString('$_keyPrefix$userId', encoded);
  }
}
