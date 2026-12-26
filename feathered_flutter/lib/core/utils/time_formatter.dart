import 'package:intl/intl.dart';

class TimeFormatter {
  TimeFormatter._();

  static DateTime? tryParseServerDate(String? raw) {
    if (raw == null) return null;
    final clean = raw.trim();
    if (clean.isEmpty || clean == 'null' || clean == 'undefined') return null;

    // Handle Unix millis or seconds
    final numVal = int.tryParse(clean);
    if (numVal != null && numVal > 100000000) {
      final ms = numVal > 100000000000 ? numVal : numVal * 1000;
      return DateTime.fromMillisecondsSinceEpoch(ms, isUtc: true).toLocal();
    }

    // Handle SQLite "YYYY-MM-DD HH:MM:SS" -> UTC ISO
    final normalized = clean.contains('T')
        ? clean
        : '${clean.replaceFirst(' ', 'T')}${clean.endsWith('Z') ? '' : 'Z'}';
    final parsed = DateTime.tryParse(normalized) ?? DateTime.tryParse(clean);
    return parsed?.toLocal();
  }

  static String formatRelativeTime(String? raw) {
    if (raw == null || raw.trim().isEmpty || raw == 'null') return 'Just now';
    final dt = tryParseServerDate(raw);
    if (dt == null) return raw;

    final diff = DateTime.now().difference(dt);
    if (diff.isNegative || diff.inSeconds < 60) return 'Just now';
    if (diff.inMinutes < 60) return '${diff.inMinutes}m';
    if (diff.inHours < 24) return '${diff.inHours}h';
    if (diff.inDays == 1) return 'Yesterday';
    if (diff.inDays < 7) return '${diff.inDays}d';
    if (diff.inDays < 30) return '${(diff.inDays / 7).floor()}w';
    if (diff.inDays < 365) return DateFormat('MMM d').format(dt);
    return DateFormat('MMM d, y').format(dt);
  }

  static String formatChatTimestamp(String? raw) {
    final dt = tryParseServerDate(raw);
    if (dt == null) return raw ?? '';
    final now = DateTime.now();
    final sameDay = dt.year == now.year && dt.month == now.month && dt.day == now.day;
    if (sameDay) return DateFormat('HH:mm').format(dt);
    final yesterday = now.subtract(const Duration(days: 1));
    if (dt.year == yesterday.year && dt.month == yesterday.month && dt.day == yesterday.day) {
      return 'Yesterday ${DateFormat('HH:mm').format(dt)}';
    }
    return DateFormat('MMM d, HH:mm').format(dt);
  }

  static String formatLastSeen(String? raw) {
    final dt = tryParseServerDate(raw);
    if (dt == null) return 'Offline';
    final diff = DateTime.now().difference(dt);
    if (diff.inMinutes < 2) return 'Active now';
    if (diff.inMinutes < 60) return 'Active ${diff.inMinutes}m ago';
    if (diff.inHours < 24) return 'Active ${diff.inHours}h ago';
    if (diff.inDays < 7) return 'Active ${diff.inDays}d ago';
    return 'Last seen ${DateFormat('MMM d').format(dt)}';
  }

  static String formatCount(int count) {
    if (count >= 1000000) {
      final v = count / 1000000.0;
      return '${v >= 10 ? v.toStringAsFixed(0) : v.toStringAsFixed(1)}M';
    }
    if (count >= 1000) {
      final v = count / 1000.0;
      return '${v >= 10 ? v.toStringAsFixed(0) : v.toStringAsFixed(1)}K';
    }
    return count.toString();
  }

  static String formatDuration(int seconds) {
    final safe = seconds < 0 ? 0 : seconds;
    final m = safe ~/ 60;
    final s = safe % 60;
    return '$m:${s.toString().padLeft(2, '0')}';
  }
}
