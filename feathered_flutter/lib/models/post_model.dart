import '../core/utils/media_url_helpers.dart';
import 'enums_and_helpers.dart';
import 'feed_extras_model.dart';
import 'user_model.dart';
import 'commerce_and_community_model.dart';
import 'music_and_ads_model.dart';

class Post {
  final int id;
  final User author;
  final String content;
  final String? mediaUrl;
  final List<String> mediaUrls;
  final String timestamp;
  final int likesCount;
  final int commentsCount;
  final int sharesCount;
  final int viewsCount;
  final bool isLiked;
  final bool isSaved;
  final String? myReaction;
  final List<UserReaction> reactions;
  final String? feeling;
  final String? location;
  final String? backgroundStyle;
  final String postType;
  final String visibility;
  final bool isSponsored;
  final String sponsoredHeadline;
  final String sponsoredCtaText;
  final String sponsoredCtaUrl;
  final int? groupId;
  final String? groupName;
  final String? groupImageUrl;
  final String? jobTitle;
  final String? company;
  final String? jobType;
  final String? salary;
  final String? applicationValue;
  final String? applicationType;
  final String? expiryDate;
  final Product? product;
  final Event? event;
  final Song? song;
  final Post? sharedPost;
  final LinkPreview? linkPreview;
  final String? videoUrl;
  final String? mediaType;
  final List<String> mediaTypes;
  final List<MediaMetaItem> mediaMeta;
  final String? createdAt;
  final int userId;
  final List<int> taggedUsers;
  final SponsoredMeta? sponsoredMeta;
  final bool isPushed;

  const Post({
    required this.id,
    required this.author,
    this.content = '',
    this.mediaUrl,
    this.mediaUrls = const [],
    this.timestamp = 'Just now',
    this.likesCount = 0,
    this.commentsCount = 0,
    this.sharesCount = 0,
    this.viewsCount = 0,
    this.isLiked = false,
    this.isSaved = false,
    this.myReaction,
    this.reactions = const [],
    this.feeling,
    this.location,
    this.backgroundStyle,
    this.postType = 'post',
    this.visibility = 'public',
    this.isSponsored = false,
    this.sponsoredHeadline = '',
    this.sponsoredCtaText = 'Learn More',
    this.sponsoredCtaUrl = '',
    this.groupId,
    this.groupName,
    this.groupImageUrl,
    this.jobTitle,
    this.company,
    this.jobType,
    this.salary,
    this.applicationValue,
    this.applicationType,
    this.expiryDate,
    this.product,
    this.event,
    this.song,
    this.sharedPost,
    this.linkPreview,
    this.videoUrl,
    this.mediaType,
    this.mediaTypes = const [],
    this.mediaMeta = const [],
    this.createdAt,
    this.userId = 0,
    this.taggedUsers = const [],
    this.sponsoredMeta,
    this.isPushed = false,
  });

  bool get isVideoPost =>
      postType == 'video' ||
      mediaType == 'video' ||
      (videoUrl != null && videoUrl!.isNotEmpty) ||
      MediaUrlHelpers.isVideoUrl(mediaUrl);

  String getDefaultPlayableVideoUrl() {
    for (final meta in mediaMeta) {
      final candidate = meta.resolution720 ?? meta.feed ?? meta.full ?? meta.original ?? '';
      if (candidate.isNotEmpty) return MediaUrlHelpers.resolveUrl(candidate);
    }
    if (videoUrl != null && videoUrl!.isNotEmpty) {
      return MediaUrlHelpers.resolveUrl(videoUrl);
    }
    if (mediaUrl != null && MediaUrlHelpers.isVideoUrl(mediaUrl)) {
      return MediaUrlHelpers.resolveUrl(mediaUrl);
    }
    return '';
  }

  String getHdPlayableVideoUrl() {
    for (final meta in mediaMeta) {
      final candidate = meta.resolution1080 ?? meta.original ?? meta.full ?? meta.resolution720 ?? meta.feed ?? '';
      if (candidate.isNotEmpty) return MediaUrlHelpers.resolveUrl(candidate);
    }
    return getDefaultPlayableVideoUrl();
  }

  String getPosterUrl() {
    for (final meta in mediaMeta) {
      final candidate = meta.thumbnailUrl ?? meta.thumb ?? '';
      if (candidate.isNotEmpty) return MediaUrlHelpers.resolveUrl(candidate);
    }
    if (mediaUrl != null && !MediaUrlHelpers.isVideoUrl(mediaUrl)) {
      return MediaUrlHelpers.resolveUrl(mediaUrl);
    }
    return '';
  }

  List<String> getFeedImageUrls() {
    if (mediaMeta.isNotEmpty) {
      final urls = <String>[];
      for (final m in mediaMeta) {
        final u = m.feed ?? m.full ?? m.original ?? m.thumb ?? '';
        if (u.isNotEmpty && !MediaUrlHelpers.isVideoUrl(u)) {
          urls.add(MediaUrlHelpers.resolveUrl(u));
        }
      }
      if (urls.isNotEmpty) return urls;
    }
    if (mediaUrls.isNotEmpty) {
      return mediaUrls
          .where((u) => !MediaUrlHelpers.isVideoUrl(u))
          .map(MediaUrlHelpers.resolveUrl)
          .toList();
    }
    if (mediaUrl != null && mediaUrl!.isNotEmpty && !MediaUrlHelpers.isVideoUrl(mediaUrl)) {
      return [MediaUrlHelpers.resolveUrl(mediaUrl)];
    }
    return const [];
  }

  Post copyWith({
    String? content,
    int? likesCount,
    int? commentsCount,
    int? sharesCount,
    int? viewsCount,
    bool? isLiked,
    bool? isSaved,
    String? myReaction,
    bool clearMyReaction = false,
    List<UserReaction>? reactions,
    bool? isPushed,
    String? backgroundStyle,
    String? feeling,
    String? location,
    String? visibility,
    Event? event,
    Product? product,
  }) =>
      Post(
        id: id,
        author: author,
        content: content ?? this.content,
        mediaUrl: mediaUrl,
        mediaUrls: mediaUrls,
        timestamp: timestamp,
        likesCount: likesCount ?? this.likesCount,
        commentsCount: commentsCount ?? this.commentsCount,
        sharesCount: sharesCount ?? this.sharesCount,
        viewsCount: viewsCount ?? this.viewsCount,
        isLiked: isLiked ?? this.isLiked,
        isSaved: isSaved ?? this.isSaved,
        myReaction: clearMyReaction ? null : (myReaction ?? this.myReaction),
        reactions: reactions ?? this.reactions,
        feeling: feeling ?? this.feeling,
        location: location ?? this.location,
        backgroundStyle: backgroundStyle ?? this.backgroundStyle,
        postType: postType,
        visibility: visibility ?? this.visibility,
        isSponsored: isSponsored,
        sponsoredHeadline: sponsoredHeadline,
        sponsoredCtaText: sponsoredCtaText,
        sponsoredCtaUrl: sponsoredCtaUrl,
        groupId: groupId,
        groupName: groupName,
        groupImageUrl: groupImageUrl,
        jobTitle: jobTitle,
        company: company,
        jobType: jobType,
        salary: salary,
        applicationValue: applicationValue,
        applicationType: applicationType,
        expiryDate: expiryDate,
        product: product ?? this.product,
        event: event ?? this.event,
        song: song,
        sharedPost: sharedPost,
        linkPreview: linkPreview,
        videoUrl: videoUrl,
        mediaType: mediaType,
        mediaTypes: mediaTypes,
        mediaMeta: mediaMeta,
        createdAt: createdAt,
        userId: userId,
        taggedUsers: taggedUsers,
        sponsoredMeta: sponsoredMeta,
        isPushed: isPushed ?? this.isPushed,
      );

  factory Post.fromJson(Map<String, dynamic> json, {int depth = 0}) {
    final authorObj = json['author'] is Map<String, dynamic>
        ? json['author'] as Map<String, dynamic>
        : (json['user'] is Map<String, dynamic>
            ? json['user'] as Map<String, dynamic>
            : null);
    final userId = parseInt(json['user_id'] ?? json['userId'] ?? authorObj?['id']);
    final author = authorObj != null
        ? User.fromJson(authorObj)
        : User(
            id: userId,
            name: parseNullableString(json['author_name'] ?? json['user_name']) ??
                parseNullableString(json['username']) ??
                'User $userId',
            username: parseNullableString(json['author_username'] ?? json['username']) ?? '',
            profileImageUrl: parseNullableString(
                  json['author_avatar'] ?? json['profile_image_url'] ?? json['avatar_url'],
                ) ??
                '',
            isVerified: parseBool(json['is_verified'] ?? json['author_verified']),
          );

    final mediaUrls = parseStringList(json['media_urls'] ?? json['mediaUrls']);
    final mediaTypes = parseStringList(json['media_types'] ?? json['mediaTypes']);
    final mediaMeta = <MediaMetaItem>[];
    final rawMeta = json['media_meta'] ?? json['mediaMeta'];
    if (rawMeta is List) {
      for (final m in rawMeta) {
        if (m is Map<String, dynamic>) {
          mediaMeta.add(MediaMetaItem.fromJson(m));
        }
      }
    }

    final rawMediaUrl = parseNullableString(json['media_url'] ?? json['mediaUrl']) ??
        (mediaUrls.isNotEmpty ? mediaUrls.first : null);
    final rawVideoUrl = parseNullableString(json['video_url'] ?? json['videoUrl']) ??
        (rawMediaUrl != null && MediaUrlHelpers.isVideoUrl(rawMediaUrl) ? rawMediaUrl : null);
    final rawMediaType = parseNullableString(json['media_type'] ?? json['mediaType']) ??
        (mediaTypes.isNotEmpty ? mediaTypes.first : null) ??
        (rawVideoUrl != null ? 'video' : null);

    final linkObj = json['link_preview'] is Map<String, dynamic>
        ? json['link_preview'] as Map<String, dynamic>
        : (json['linkPreview'] is Map<String, dynamic>
            ? json['linkPreview'] as Map<String, dynamic>
            : null);
    LinkPreview? linkPreview;
    if (linkObj != null) {
      linkPreview = LinkPreview.fromJson(linkObj);
    } else if (parseNullableString(json['link_url']) != null) {
      linkPreview = LinkPreview(
        url: json['link_url'].toString(),
        title: parseNullableString(json['link_title']) ?? '',
        description: parseNullableString(json['link_description']) ?? '',
        image: parseNullableString(json['link_image']),
        domain: MediaUrlHelpers.extractDomain(json['link_url'].toString()),
      );
    }

    final myReaction = parseNullableString(json['my_reaction'] ?? json['myReaction']);
    final isLiked = parseBool(json['is_liked'] ?? json['isLiked'] ?? json['liked_by_me']) ||
        myReaction != null;

    final rawReactions = json['reactions'];
    final reactions = <UserReaction>[];
    if (rawReactions is List) {
      for (final r in rawReactions) {
        if (r is Map<String, dynamic>) {
          reactions.add(UserReaction.fromJson(r));
        }
      }
    }

    final bgStyle = parseNullableString(
      json['background_style'] ?? json['backgroundStyle'] ?? json['background'] ?? json['colours'],
    );

    final product = json['product'] is Map<String, dynamic>
        ? Product.fromJson(json['product'] as Map<String, dynamic>)
        : null;
    final event = json['event'] is Map<String, dynamic>
        ? Event.fromJson(json['event'] as Map<String, dynamic>)
        : null;
    final song = json['song'] is Map<String, dynamic>
        ? Song.fromJson(json['song'] as Map<String, dynamic>)
        : null;
    final sharedPost = (depth == 0 && json['shared_post'] is Map<String, dynamic>)
        ? Post.fromJson(json['shared_post'] as Map<String, dynamic>, depth: 1)
        : (depth == 0 && json['sharedPost'] is Map<String, dynamic>
            ? Post.fromJson(json['sharedPost'] as Map<String, dynamic>, depth: 1)
            : null);

    return Post(
      id: parseInt(json['id'] ?? json['post_id']),
      author: author,
      content: parseNullableString(json['content'] ?? json['caption'] ?? json['text']) ?? '',
      mediaUrl: rawMediaUrl,
      mediaUrls: mediaUrls.isNotEmpty
          ? mediaUrls
          : (rawMediaUrl != null ? [rawMediaUrl] : const []),
      timestamp: parseNullableString(json['timestamp'] ?? json['created_at']) ?? 'Just now',
      likesCount: parseInt(
        json['reactions_count'] ?? json['likes_count'] ?? json['likesCount'] ?? json['likes'],
      ),
      commentsCount: parseInt(json['comments_count'] ?? json['commentsCount'] ?? json['comments']),
      sharesCount: parseInt(json['shares_count'] ?? json['sharesCount'] ?? json['shares']),
      viewsCount: parseInt(json['views_count'] ?? json['views']),
      isLiked: isLiked,
      isSaved: parseBool(json['is_saved'] ?? json['isSaved']),
      myReaction: myReaction ?? (isLiked ? 'like' : null),
      reactions: reactions,
      feeling: parseNullableString(json['feeling']),
      location: parseNullableString(json['location']),
      backgroundStyle: bgStyle,
      postType: parseNullableString(json['post_type'] ?? json['postType'] ?? json['type']) ??
          (rawVideoUrl != null ? 'video' : 'post'),
      visibility: parseNullableString(json['visibility']) ?? 'public',
      isSponsored: parseBool(json['is_sponsored'] ?? json['isSponsored']),
      sponsoredHeadline: parseNullableString(json['sponsored_headline'] ?? json['sponsoredHeadline']) ?? '',
      sponsoredCtaText: parseNullableString(json['sponsored_cta_text'] ?? json['sponsoredCtaText']) ?? 'Learn More',
      sponsoredCtaUrl: parseNullableString(json['sponsored_cta_url'] ?? json['sponsoredCtaUrl']) ?? '',
      groupId: parseIntOrNull(json['group_id'] ?? json['groupId']),
      groupName: parseNullableString(json['group_name'] ?? json['groupName']),
      groupImageUrl: parseNullableString(json['group_image_url'] ?? json['groupImageUrl']),
      jobTitle: parseNullableString(json['job_title'] ?? json['jobTitle']),
      company: parseNullableString(json['company']),
      jobType: parseNullableString(json['job_type'] ?? json['jobType']),
      salary: parseNullableString(json['salary']),
      applicationValue: parseNullableString(json['application_value'] ?? json['applicationValue']),
      applicationType: parseNullableString(json['application_type'] ?? json['applicationType']),
      expiryDate: parseNullableString(json['expiry_date'] ?? json['expiryDate']),
      product: product,
      event: event,
      song: song,
      sharedPost: sharedPost,
      linkPreview: linkPreview,
      videoUrl: rawVideoUrl,
      mediaType: rawMediaType,
      mediaTypes: mediaTypes,
      mediaMeta: mediaMeta,
      createdAt: parseNullableString(json['created_at'] ?? json['createdAt']),
      userId: userId > 0 ? userId : author.id,
      taggedUsers: (json['tagged_users'] ?? json['taggedUsers']) is List
          ? ((json['tagged_users'] ?? json['taggedUsers']) as List)
              .map((e) => parseInt(e))
              .where((id) => id > 0)
              .toList()
          : const [],
      sponsoredMeta: json['sponsored_meta'] is Map<String, dynamic>
          ? SponsoredMeta.fromJson(json['sponsored_meta'] as Map<String, dynamic>)
          : null,
      isPushed: parseBool(json['is_pushed'] ?? json['isPushed']),
    );
  }

  Map<String, dynamic> toJson({int depth = 0}) => {
        'id': id,
        'user_id': userId > 0 ? userId : author.id,
        'author': author.toJson(),
        'content': content,
        if (mediaUrl != null) 'media_url': mediaUrl,
        'media_urls': mediaUrls,
        'timestamp': timestamp,
        'likes_count': likesCount,
        'comments_count': commentsCount,
        'shares_count': sharesCount,
        'views_count': viewsCount,
        'is_liked': isLiked,
        'is_saved': isSaved,
        if (myReaction != null) 'my_reaction': myReaction,
        if (feeling != null) 'feeling': feeling,
        if (location != null) 'location': location,
        if (backgroundStyle != null) 'background_style': backgroundStyle,
        'post_type': postType,
        'visibility': visibility,
        'is_sponsored': isSponsored,
        if (groupId != null) 'group_id': groupId,
        if (groupName != null) 'group_name': groupName,
        if (videoUrl != null) 'video_url': videoUrl,
        if (mediaType != null) 'media_type': mediaType,
        'media_types': mediaTypes,
        'media_meta': mediaMeta.map((e) => e.toJson()).toList(),
        if (createdAt != null) 'created_at': createdAt,
        'tagged_users': taggedUsers,
        if (linkPreview != null) 'link_preview': linkPreview!.toJson(),
        if (depth == 0 && sharedPost != null) 'shared_post': sharedPost!.toJson(depth: 1),
      };
}

class Story {
  final int id;
  final User author;
  final String mediaUrl;
  final String mediaType;
  final String caption;
  final String backgroundStyle;
  final String createdAt;
  final bool isViewed;
  final int viewersCount;
  final int likesCount;
  final int commentsCount;
  final String? myReaction;

  const Story({
    required this.id,
    required this.author,
    this.mediaUrl = '',
    this.mediaType = 'image',
    this.caption = '',
    this.backgroundStyle = '',
    this.createdAt = '',
    this.isViewed = false,
    this.viewersCount = 0,
    this.likesCount = 0,
    this.commentsCount = 0,
    this.myReaction,
  });

  bool get isVideo =>
      mediaType.toLowerCase() == 'video' || MediaUrlHelpers.isVideoUrl(mediaUrl);

  Story copyWith({
    bool? isViewed,
    int? viewersCount,
    int? likesCount,
    int? commentsCount,
    String? myReaction,
  }) =>
      Story(
        id: id,
        author: author,
        mediaUrl: mediaUrl,
        mediaType: mediaType,
        caption: caption,
        backgroundStyle: backgroundStyle,
        createdAt: createdAt,
        isViewed: isViewed ?? this.isViewed,
        viewersCount: viewersCount ?? this.viewersCount,
        likesCount: likesCount ?? this.likesCount,
        commentsCount: commentsCount ?? this.commentsCount,
        myReaction: myReaction ?? this.myReaction,
      );

  factory Story.fromJson(Map<String, dynamic> json) {
    final authorObj = json['author'] is Map<String, dynamic>
        ? json['author'] as Map<String, dynamic>
        : (json['user'] is Map<String, dynamic>
            ? json['user'] as Map<String, dynamic>
            : null);
    final uid = parseInt(json['user_id'] ?? authorObj?['id']);
    final author = authorObj != null
        ? User.fromJson(authorObj)
        : User(
            id: uid,
            name: parseNullableString(json['author_name'] ?? json['user_name']) ?? 'User',
            username: parseNullableString(json['username']) ?? '',
            profileImageUrl: parseNullableString(json['author_avatar'] ?? json['user_avatar']) ?? '',
            isVerified: parseBool(json['is_verified']),
          );
    final media = parseNullableString(json['media_url'] ?? json['image_url'] ?? json['video_url']) ?? '';
    return Story(
      id: parseInt(json['id'] ?? json['story_id']),
      author: author,
      mediaUrl: media,
      mediaType: parseNullableString(json['media_type'] ?? json['type']) ??
          (MediaUrlHelpers.isVideoUrl(media) ? 'video' : 'image'),
      caption: parseNullableString(json['caption'] ?? json['text']) ?? '',
      backgroundStyle: parseNullableString(json['background_style'] ?? json['background']) ?? '',
      createdAt: parseNullableString(json['created_at']) ?? 'Just now',
      isViewed: parseBool(json['is_viewed'] ?? json['viewed']),
      viewersCount: parseInt(json['viewers_count'] ?? json['views_count']),
      likesCount: parseInt(json['likes_count'] ?? json['reactions_count']),
      commentsCount: parseInt(json['comments_count']),
      myReaction: parseNullableString(json['my_reaction']),
    );
  }
}

class StoryViewer {
  final int userId;
  final String name;
  final String avatarUrl;
  final String viewedAt;
  final bool isVerified;

  const StoryViewer({
    required this.userId,
    required this.name,
    this.avatarUrl = '',
    this.viewedAt = '',
    this.isVerified = false,
  });

  factory StoryViewer.fromJson(Map<String, dynamic> json) => StoryViewer(
        userId: parseInt(json['user_id'] ?? json['id']),
        name: parseNullableString(json['name'] ?? json['username']) ?? 'Member',
        avatarUrl: parseNullableString(json['profile_image_url'] ?? json['avatar_url']) ?? '',
        viewedAt: parseNullableString(json['viewed_at'] ?? json['created_at']) ?? '',
        isVerified: parseBool(json['is_verified']),
      );
}
