import '../core/config/api_config.dart';
import 'enums_and_helpers.dart';

class SongStats {
  final int plays;
  final int likes;
  final int shares;
  final int downloads;
  final int reelsUse;

  const SongStats({
    this.plays = 0,
    this.likes = 0,
    this.shares = 0,
    this.downloads = 0,
    this.reelsUse = 0,
  });

  factory SongStats.fromJson(Map<String, dynamic>? json) {
    if (json == null) return const SongStats();
    return SongStats(
      plays: parseInt(json['plays']),
      likes: parseInt(json['likes']),
      shares: parseInt(json['shares']),
      downloads: parseInt(json['downloads']),
      reelsUse: parseInt(json['reels_use'] ?? json['reelsUse']),
    );
  }
}

class Song {
  final String id;
  final String title;
  final String artist;
  final String cover;
  final String audioUrl;
  final String duration;
  final int durationSeconds;
  final int uploaderId;
  final String uploadDate;
  final String genre;
  final String album;
  final bool isVerified;
  final SongStats stats;

  const Song({
    required this.id,
    required this.title,
    required this.artist,
    this.cover = ApiConfig.defaultMusicCover,
    required this.audioUrl,
    this.duration = '3:24',
    this.durationSeconds = 204,
    this.uploaderId = 0,
    this.uploadDate = '',
    this.genre = 'Afrobeats',
    this.album = 'Single',
    this.isVerified = false,
    this.stats = const SongStats(),
  });

  factory Song.fromJson(Map<String, dynamic> json) => Song(
        id: (json['id'] ?? json['song_id'] ?? '').toString(),
        title: parseNullableString(json['title']) ?? 'Untitled Track',
        artist: parseNullableString(json['artist']) ?? 'Unknown Artist',
        cover: parseNullableString(json['cover'] ?? json['cover_url'] ?? json['artwork']) ??
            ApiConfig.defaultMusicCover,
        audioUrl: parseNullableString(json['audio_url'] ?? json['audioUrl'] ?? json['url']) ?? '',
        duration: parseNullableString(json['duration']) ?? '3:24',
        durationSeconds: parseInt(json['duration_seconds'] ?? json['durationSeconds'], 204),
        uploaderId: parseInt(json['uploader_id'] ?? json['user_id']),
        uploadDate: parseNullableString(json['upload_date'] ?? json['created_at']) ?? '',
        genre: parseNullableString(json['genre']) ?? 'Afrobeats',
        album: parseNullableString(json['album']) ?? 'Single',
        isVerified: parseBool(json['is_verified'] ?? json['isVerified']),
        stats: SongStats.fromJson(
          json['stats'] is Map<String, dynamic> ? json['stats'] as Map<String, dynamic> : null,
        ),
      );
}

class AdCampaign {
  final int id;
  final String title;
  final String status; // active | paused | completed
  final String budget;
  final int impressions;
  final int clicks;
  final int conversions;
  final String imageUrl;
  final String ctaText;
  final String ctaUrl;
  final String createdAt;

  const AdCampaign({
    required this.id,
    required this.title,
    this.status = 'active',
    this.budget = '0',
    this.impressions = 0,
    this.clicks = 0,
    this.conversions = 0,
    this.imageUrl = '',
    this.ctaText = 'Learn More',
    this.ctaUrl = '',
    this.createdAt = '',
  });

  double get ctr => impressions == 0 ? 0 : (clicks / impressions) * 100.0;

  AdCampaign copyWith({String? status}) => AdCampaign(
        id: id,
        title: title,
        status: status ?? this.status,
        budget: budget,
        impressions: impressions,
        clicks: clicks,
        conversions: conversions,
        imageUrl: imageUrl,
        ctaText: ctaText,
        ctaUrl: ctaUrl,
        createdAt: createdAt,
      );

  factory AdCampaign.fromJson(Map<String, dynamic> json) => AdCampaign(
        id: parseInt(json['id'] ?? json['ad_id']),
        title: parseNullableString(json['title'] ?? json['headline'] ?? json['name']) ?? 'Campaign',
        status: parseNullableString(json['status']) ?? 'active',
        budget: (json['budget'] ?? '0').toString(),
        impressions: parseInt(json['impressions'] ?? json['views']),
        clicks: parseInt(json['clicks']),
        conversions: parseInt(json['conversions']),
        imageUrl: parseNullableString(json['image_url'] ?? json['media_url']) ?? '',
        ctaText: parseNullableString(json['cta_text'] ?? json['cta']) ?? 'Learn More',
        ctaUrl: parseNullableString(json['cta_url'] ?? json['link']) ?? '',
        createdAt: parseNullableString(json['created_at']) ?? '',
      );
}

class AnalyticsPoint {
  final String label;
  final double value;

  const AnalyticsPoint({required this.label, required this.value});
}

class AnalyticsOverview {
  final String period;
  final int totalViews;
  final int totalReach;
  final int totalEngagement;
  final int totalFollowers;
  final double estimatedEarnings;
  final double engagementRate;
  final List<AnalyticsPoint> viewsSeries;
  final List<AnalyticsPoint> engagementSeries;
  final List<Map<String, dynamic>> topPosts;

  const AnalyticsOverview({
    this.period = '28d',
    this.totalViews = 0,
    this.totalReach = 0,
    this.totalEngagement = 0,
    this.totalFollowers = 0,
    this.estimatedEarnings = 0,
    this.engagementRate = 0,
    this.viewsSeries = const [],
    this.engagementSeries = const [],
    this.topPosts = const [],
  });

  factory AnalyticsOverview.fromJson(Map<String, dynamic> json, String period) {
    final viewsRaw = json['views_series'] ?? json['daily_views'] ?? [];
    final series = <AnalyticsPoint>[];
    if (viewsRaw is List) {
      for (final p in viewsRaw) {
        if (p is Map<String, dynamic>) {
          series.add(AnalyticsPoint(
            label: (p['label'] ?? p['date'] ?? '').toString(),
            value: parseDouble(p['value'] ?? p['views']),
          ));
        }
      }
    }
    return AnalyticsOverview(
      period: period,
      totalViews: parseInt(json['total_views'] ?? json['views']),
      totalReach: parseInt(json['total_reach'] ?? json['reach']),
      totalEngagement: parseInt(json['total_engagement'] ?? json['engagement']),
      totalFollowers: parseInt(json['total_followers'] ?? json['followers']),
      estimatedEarnings: parseDouble(json['estimated_earnings'] ?? json['earnings']),
      engagementRate: parseDouble(json['engagement_rate']),
      viewsSeries: series,
      topPosts: (json['top_posts'] is List)
          ? (json['top_posts'] as List).whereType<Map<String, dynamic>>().toList()
          : const [],
    );
  }
}
