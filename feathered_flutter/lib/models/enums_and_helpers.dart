/// Mirrors all 20 destinations in Kotlin `enum class Screen`.
enum AppScreen {
  auth,
  feed,
  reels,
  marketplace,
  events,
  messages,
  notifications,
  profile,
  groups,
  music,
  storyFeed,
  adsManager,
  analytics,
  search,
  hashtag,
  savedPosts,
  discoverPeople,
  birthdays,
  memories,
  settings,
  helpSupport,
  terms,
}

enum NotificationType {
  like,
  reaction,
  comment,
  reply,
  follow,
  mention,
  share,
  message,
  groupInvite,
  groupPost,
  event,
  marketplace,
  system,
}

NotificationType parseNotificationType(String? raw) {
  final t = (raw ?? '').toLowerCase();
  if (t.contains('react')) return NotificationType.reaction;
  if (t.contains('like')) return NotificationType.like;
  if (t.contains('reply')) return NotificationType.reply;
  if (t.contains('comment')) return NotificationType.comment;
  if (t.contains('follow')) return NotificationType.follow;
  if (t.contains('mention') || t.contains('tag')) return NotificationType.mention;
  if (t.contains('share')) return NotificationType.share;
  if (t.contains('message') || t.contains('chat')) return NotificationType.message;
  if (t.contains('invite')) return NotificationType.groupInvite;
  if (t.contains('group')) return NotificationType.groupPost;
  if (t.contains('event')) return NotificationType.event;
  if (t.contains('market') || t.contains('product')) return NotificationType.marketplace;
  return NotificationType.system;
}

int parseInt(dynamic v, [int fallback = 0]) {
  if (v == null) return fallback;
  if (v is int) return v;
  if (v is num) return v.toInt();
  return int.tryParse(v.toString().trim()) ?? fallback;
}

int? parseIntOrNull(dynamic v) {
  if (v == null) return null;
  if (v is int) return v;
  if (v is num) return v.toInt();
  final s = v.toString().trim();
  if (s.isEmpty || s == 'null') return null;
  return int.tryParse(s);
}

double parseDouble(dynamic v, [double fallback = 0.0]) {
  if (v == null) return fallback;
  if (v is double) return v;
  if (v is num) return v.toDouble();
  return double.tryParse(v.toString().trim()) ?? fallback;
}

double? parseDoubleOrNull(dynamic v) {
  if (v == null) return null;
  if (v is double) return v;
  if (v is num) return v.toDouble();
  final s = v.toString().trim();
  if (s.isEmpty || s == 'null') return null;
  return double.tryParse(s);
}

bool parseBool(dynamic v, [bool fallback = false]) {
  if (v == null) return fallback;
  if (v is bool) return v;
  if (v is num) return v != 0;
  final s = v.toString().trim().toLowerCase();
  if (s == 'true' || s == '1' || s == 'yes') return true;
  if (s == 'false' || s == '0' || s == 'no') return false;
  return fallback;
}

String? parseNullableString(dynamic v) {
  if (v == null) return null;
  final s = v.toString().trim();
  if (s.isEmpty || s == 'null' || s == 'undefined') return null;
  return s;
}

List<String> parseStringList(dynamic v) {
  if (v == null) return const [];
  if (v is List) {
    return v
        .map((e) => e?.toString().trim() ?? '')
        .where((s) => s.isNotEmpty && s != 'null')
        .toList();
  }
  if (v is String) {
    final s = v.trim();
    if (s.isEmpty || s == 'null') return const [];
    return [s];
  }
  return const [];
}
