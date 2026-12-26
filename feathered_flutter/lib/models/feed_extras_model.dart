import 'enums_and_helpers.dart';
import 'user_model.dart';

class LinkPreview {
  final String url;
  final String title;
  final String description;
  final String? image;
  final String domain;
  final String siteName;
  final bool isFaviconOnly;

  const LinkPreview({
    required this.url,
    required this.title,
    this.description = '',
    this.image,
    this.domain = '',
    this.siteName = '',
    this.isFaviconOnly = false,
  });

  factory LinkPreview.fromJson(Map<String, dynamic> json) => LinkPreview(
        url: parseNullableString(json['url']) ?? '',
        title: parseNullableString(json['title']) ?? '',
        description: parseNullableString(json['description']) ?? '',
        image: parseNullableString(json['image'] ?? json['image_url']),
        domain: parseNullableString(json['domain']) ?? '',
        siteName: parseNullableString(json['site_name'] ?? json['siteName']) ?? '',
        isFaviconOnly: parseBool(json['is_favicon_only'] ?? json['isFaviconOnly']),
      );

  Map<String, dynamic> toJson() => {
        'url': url,
        'title': title,
        'description': description,
        if (image != null) 'image': image,
        'domain': domain,
        if (siteName.isNotEmpty) 'site_name': siteName,
        if (isFaviconOnly) 'is_favicon_only': true,
      };
}

class MediaMetaItem {
  final String? original;
  final String? resolution1080;
  final String? resolution720;
  final String? thumbnailUrl;
  final String? thumb;
  final String? feed;
  final String? full;
  final String? type;
  final int? width;
  final int? height;
  final double? duration;

  const MediaMetaItem({
    this.original,
    this.resolution1080,
    this.resolution720,
    this.thumbnailUrl,
    this.thumb,
    this.feed,
    this.full,
    this.type,
    this.width,
    this.height,
    this.duration,
  });

  factory MediaMetaItem.fromJson(Map<String, dynamic> json) => MediaMetaItem(
        original: parseNullableString(json['original']),
        resolution1080: parseNullableString(json['resolution1080'] ?? json['1080p']),
        resolution720: parseNullableString(json['resolution720'] ?? json['720p']),
        thumbnailUrl: parseNullableString(json['thumbnailUrl'] ?? json['thumbnail_url']),
        thumb: parseNullableString(json['thumb'] ?? json['thumbnail']),
        feed: parseNullableString(json['feed']),
        full: parseNullableString(json['full']),
        type: parseNullableString(json['type']),
        width: parseIntOrNull(json['width']),
        height: parseIntOrNull(json['height']),
        duration: parseDoubleOrNull(json['duration']),
      );

  Map<String, dynamic> toJson() => {
        if (original != null) 'original': original,
        if (resolution1080 != null) 'resolution1080': resolution1080,
        if (resolution720 != null) 'resolution720': resolution720,
        if (thumbnailUrl != null) 'thumbnailUrl': thumbnailUrl,
        if (thumb != null) 'thumb': thumb,
        if (feed != null) 'feed': feed,
        if (full != null) 'full': full,
        if (type != null) 'type': type,
        if (width != null) 'width': width,
        if (height != null) 'height': height,
        if (duration != null) 'duration': duration,
      };
}

class SponsoredMeta {
  final int adId;
  final int advertiserId;
  final String campaignName;
  final String headline;
  final String ctaText;
  final String ctaUrl;
  final String contactType;
  final String phoneNumber;
  final String emailAddress;

  const SponsoredMeta({
    this.adId = 0,
    this.advertiserId = 0,
    this.campaignName = 'Sponsored Product',
    this.headline = '',
    this.ctaText = 'Shop Now',
    this.ctaUrl = '',
    this.contactType = 'link',
    this.phoneNumber = '',
    this.emailAddress = '',
  });

  factory SponsoredMeta.fromJson(Map<String, dynamic> json) => SponsoredMeta(
        adId: parseInt(json['adId'] ?? json['ad_id']),
        advertiserId: parseInt(json['advertiserId'] ?? json['advertiser_id']),
        campaignName: parseNullableString(json['campaignName'] ?? json['campaign_name']) ??
            'Sponsored Product',
        headline: parseNullableString(json['headline']) ?? '',
        ctaText: parseNullableString(json['ctaText'] ?? json['cta_text']) ?? 'Shop Now',
        ctaUrl: parseNullableString(json['ctaUrl'] ?? json['cta_url']) ?? '',
        contactType: parseNullableString(json['contactType'] ?? json['contact_type']) ?? 'link',
        phoneNumber: parseNullableString(json['phoneNumber'] ?? json['phone_number']) ?? '',
        emailAddress: parseNullableString(json['emailAddress'] ?? json['email_address']) ?? '',
      );

  Map<String, dynamic> toJson() => {
        'adId': adId,
        'advertiserId': advertiserId,
        'campaignName': campaignName,
        'headline': headline,
        'ctaText': ctaText,
        'ctaUrl': ctaUrl,
        'contactType': contactType,
        'phoneNumber': phoneNumber,
        'emailAddress': emailAddress,
      };
}

class Comment {
  final int id;
  final User author;
  final String text;
  final String timestamp;
  final int likesCount;
  final bool isLiked;
  final String? myReaction;
  final String? imageUrl;
  final int? parentCommentId;
  final List<Comment> replies;
  final bool isHidden;
  final int userId;
  final String? replyToAuthorName;

  const Comment({
    required this.id,
    required this.author,
    required this.text,
    this.timestamp = 'Just now',
    this.likesCount = 0,
    this.isLiked = false,
    this.myReaction,
    this.imageUrl,
    this.parentCommentId,
    this.replies = const [],
    this.isHidden = false,
    this.userId = 0,
    this.replyToAuthorName,
  });

  Comment copyWith({
    String? text,
    int? likesCount,
    bool? isLiked,
    String? myReaction,
    List<Comment>? replies,
    bool? isHidden,
  }) =>
      Comment(
        id: id,
        author: author,
        text: text ?? this.text,
        timestamp: timestamp,
        likesCount: likesCount ?? this.likesCount,
        isLiked: isLiked ?? this.isLiked,
        myReaction: myReaction ?? this.myReaction,
        imageUrl: imageUrl,
        parentCommentId: parentCommentId,
        replies: replies ?? this.replies,
        isHidden: isHidden ?? this.isHidden,
        userId: userId,
        replyToAuthorName: replyToAuthorName,
      );

  factory Comment.fromJson(Map<String, dynamic> json, {int viewerId = 0}) {
    final userObj = json['user'] is Map<String, dynamic>
        ? json['user'] as Map<String, dynamic>
        : (json['author'] is Map<String, dynamic>
            ? json['author'] as Map<String, dynamic>
            : null);
    final uid = parseInt(json['user_id'] ?? json['userId'] ?? userObj?['id']);
    final author = userObj != null
        ? User.fromJson(userObj)
        : User(
            id: uid,
            name: parseNullableString(json['author_name'] ?? json['user_name']) ?? 'User',
            username: parseNullableString(json['username']) ?? '',
            profileImageUrl: parseNullableString(json['author_avatar'] ?? json['user_avatar']) ?? '',
            isVerified: parseBool(json['is_verified'] ?? json['verified']),
          );
    final isLiked = parseBool(json['is_liked'] ?? json['liked'] ?? json['liked_by_me']);
    final repliesList = <Comment>[];
    if (json['replies'] is List) {
      for (final r in json['replies'] as List) {
        if (r is Map<String, dynamic>) {
          repliesList.add(Comment.fromJson(r, viewerId: viewerId));
        }
      }
    }
    return Comment(
      id: parseInt(json['id'] ?? json['comment_id']),
      author: author,
      text: parseNullableString(json['text'] ?? json['content']) ?? '',
      timestamp: parseNullableString(json['created_at'] ?? json['timestamp']) ?? 'Just now',
      likesCount: parseInt(json['likes_count'] ?? json['likes']),
      isLiked: isLiked,
      myReaction: parseNullableString(json['my_reaction'] ?? json['reaction']) ??
          (isLiked ? 'like' : null),
      imageUrl: parseNullableString(json['image_url']),
      parentCommentId: parseIntOrNull(json['parent_comment_id'] ?? json['parent_id']),
      replies: repliesList,
      isHidden: parseBool(json['is_hidden'] ?? json['hidden']),
      userId: uid > 0 ? uid : author.id,
      replyToAuthorName: parseNullableString(
        json['reply_to_name'] ?? json['reply_to_author_name'],
      ),
    );
  }
}

class SponsoredFeedAd {
  final int id;
  final String title;
  final String headline;
  final String description;
  final String? imageUrl;
  final String? videoUrl;
  final String ctaText;
  final String ctaUrl;
  final String sponsorName;
  final String sponsorAvatar;
  final String location;
  final int? brandId;
  final bool isVideo;

  const SponsoredFeedAd({
    required this.id,
    this.title = '',
    this.headline = '',
    this.description = '',
    this.imageUrl,
    this.videoUrl,
    this.ctaText = 'Learn More',
    this.ctaUrl = '',
    this.sponsorName = 'Sponsored',
    this.sponsorAvatar = '',
    this.location = 'Global',
    this.brandId,
    this.isVideo = false,
  });

  factory SponsoredFeedAd.fromJson(Map<String, dynamic> json) {
    final videoUrl = parseNullableString(json['video_url']);
    return SponsoredFeedAd(
      id: parseInt(json['id'] ?? json['ad_id']),
      title: parseNullableString(json['title']) ?? '',
      headline: parseNullableString(json['headline'] ?? json['caption'] ?? json['title']) ?? '',
      description: parseNullableString(json['description']) ?? '',
      imageUrl: parseNullableString(json['image_url'] ?? json['media_url']),
      videoUrl: videoUrl,
      ctaText: parseNullableString(json['cta_text'] ?? json['cta']) ?? 'Learn More',
      ctaUrl: parseNullableString(json['cta_url'] ?? json['link']) ?? '',
      sponsorName: parseNullableString(json['brand_name'] ?? json['sponsor_name']) ?? 'Sponsored',
      sponsorAvatar: parseNullableString(json['brand_logo'] ?? json['sponsor_avatar']) ?? '',
      location: parseNullableString(json['location']) ?? 'Global',
      brandId: parseIntOrNull(json['brand_id']),
      isVideo: videoUrl != null || json['type'] == 'video' || json['media_type'] == 'video',
    );
  }
}

class RealityBackground {
  final String id;
  final String name;
  final String category;
  final String feedUrl;
  final String thumbUrl;
  final String colorHex;
  final bool isAnimated;
  final bool isVideo;

  const RealityBackground({
    required this.id,
    required this.name,
    this.category = 'Featured',
    this.feedUrl = '',
    this.thumbUrl = '',
    this.colorHex = '#1877F2',
    this.isAnimated = true,
    this.isVideo = false,
  });

  factory RealityBackground.fromJson(Map<String, dynamic> json) {
    final feed = parseNullableString(json['feed_url'] ?? json['url'] ?? json['media_url']) ?? '';
    return RealityBackground(
      id: (json['id'] ?? '').toString(),
      name: parseNullableString(json['name'] ?? json['title']) ?? 'Background',
      category: parseNullableString(json['category']) ?? 'Featured',
      feedUrl: feed,
      thumbUrl: parseNullableString(json['thumb_url'] ?? json['thumbnail_url']) ?? feed,
      colorHex: parseNullableString(json['color'] ?? json['hex']) ?? '#1877F2',
      isAnimated: parseBool(json['is_animated'], true),
      isVideo: feed.toLowerCase().contains('.mp4') ||
          feed.toLowerCase().contains('.webm') ||
          json['type'] == 'video',
    );
  }
}
