/// Extracts hashtags, @mentions, and URLs matching Feathered's Kotlin SocialEntityParser.
class SocialEntityParser {
  SocialEntityParser._();

  static final RegExp hashtagRegex = RegExp(r'(?:^|\s)(#[a-zA-Z0-9_]{2,50})');
  static final RegExp mentionRegex = RegExp(r'(?:^|\s)(@[a-zA-Z0-9_.-]{2,40})');
  static final RegExp urlRegex = RegExp(
    r'https?://[^\s<>"\)\]]+',
    caseSensitive: false,
  );

  static List<String> extractHashtags(String text) {
    final seen = <String>{};
    for (final m in hashtagRegex.allMatches(text)) {
      final tag = m.group(1)?.replaceFirst('#', '').toLowerCase();
      if (tag != null && tag.isNotEmpty) {
        seen.add(tag);
      }
    }
    return seen.toList();
  }

  static List<String> extractMentions(String text) {
    final seen = <String>{};
    for (final m in mentionRegex.allMatches(text)) {
      final handle = m.group(1)?.replaceFirst('@', '').toLowerCase();
      if (handle != null && handle.isNotEmpty) {
        seen.add(handle);
      }
    }
    return seen.toList();
  }

  static String? extractFirstUrl(String text) {
    final match = urlRegex.firstMatch(text);
    return match?.group(0);
  }
}
