import 'enums_and_helpers.dart';
import 'user_model.dart';

class Product {
  final int id;
  final String title;
  final double price;
  final double? discountPrice;
  final String currency;
  final String category;
  final String location;
  final String country;
  final String imageUrl;
  final List<String> images;
  final String description;
  final User seller;
  final String phoneNumber;
  final bool isSaved;
  final bool isSponsored;
  final bool isFresh;
  final int quantity;
  final String createdAt;
  final int views;
  final int likesCount;
  final int commentsCount;
  final int sharesCount;
  final bool isLiked;
  final String? myReaction;

  const Product({
    required this.id,
    required this.title,
    required this.price,
    this.discountPrice,
    this.currency = 'TZS',
    this.category = 'General',
    this.location = '',
    this.country = 'TZ',
    this.imageUrl = '',
    this.images = const [],
    this.description = '',
    required this.seller,
    this.phoneNumber = '',
    this.isSaved = false,
    this.isSponsored = false,
    this.isFresh = true,
    this.quantity = 1,
    this.createdAt = '',
    this.views = 0,
    this.likesCount = 0,
    this.commentsCount = 0,
    this.sharesCount = 0,
    this.isLiked = false,
    this.myReaction,
  });

  double get effectivePrice => discountPrice ?? price;

  Product copyWith({
    bool? isSaved,
    int? likesCount,
    bool? isLiked,
    String? myReaction,
    int? commentsCount,
    int? sharesCount,
  }) =>
      Product(
        id: id,
        title: title,
        price: price,
        discountPrice: discountPrice,
        currency: currency,
        category: category,
        location: location,
        country: country,
        imageUrl: imageUrl,
        images: images,
        description: description,
        seller: seller,
        phoneNumber: phoneNumber,
        isSaved: isSaved ?? this.isSaved,
        isSponsored: isSponsored,
        isFresh: isFresh,
        quantity: quantity,
        createdAt: createdAt,
        views: views,
        likesCount: likesCount ?? this.likesCount,
        commentsCount: commentsCount ?? this.commentsCount,
        sharesCount: sharesCount ?? this.sharesCount,
        isLiked: isLiked ?? this.isLiked,
        myReaction: myReaction ?? this.myReaction,
      );

  factory Product.fromJson(Map<String, dynamic> json) {
    final sellerObj = json['seller'] is Map<String, dynamic>
        ? json['seller'] as Map<String, dynamic>
        : (json['user'] is Map<String, dynamic>
            ? json['user'] as Map<String, dynamic>
            : null);
    final imgs = parseStringList(json['images'] ?? json['media_urls']);
    final img = parseNullableString(json['image_url'] ?? json['media_url']) ??
        (imgs.isNotEmpty ? imgs.first : '');
    return Product(
      id: parseInt(json['id'] ?? json['product_id']),
      title: parseNullableString(json['title'] ?? json['name']) ?? 'Product',
      price: parseDouble(json['price']),
      discountPrice: parseDoubleOrNull(json['discount_price'] ?? json['discountPrice']),
      currency: parseNullableString(json['currency']) ?? 'TZS',
      category: parseNullableString(json['category']) ?? 'General',
      location: parseNullableString(json['location']) ?? '',
      country: parseNullableString(json['country']) ?? 'TZ',
      imageUrl: img,
      images: imgs.isNotEmpty ? imgs : (img.isNotEmpty ? [img] : const []),
      description: parseNullableString(json['description']) ?? '',
      seller: sellerObj != null
          ? User.fromJson(sellerObj)
          : User(
              id: parseInt(json['user_id'] ?? json['seller_id']),
              name: parseNullableString(json['seller_name']) ?? 'Seller',
              username: '',
              profileImageUrl: parseNullableString(json['seller_avatar']) ?? '',
            ),
      phoneNumber: parseNullableString(json['phone_number'] ?? json['phone']) ?? '',
      isSaved: parseBool(json['is_saved'] ?? json['isSaved']),
      isSponsored: parseBool(json['is_sponsored'] ?? json['isSponsored']),
      isFresh: parseBool(json['is_fresh'], true),
      quantity: parseInt(json['quantity'], 1),
      createdAt: parseNullableString(json['created_at']) ?? '',
      views: parseInt(json['views'] ?? json['views_count']),
      likesCount: parseInt(json['likes_count'] ?? json['reactions_count']),
      commentsCount: parseInt(json['comments_count'] ?? json['reviews_count']),
      sharesCount: parseInt(json['shares_count']),
      isLiked: parseBool(json['is_liked']),
      myReaction: parseNullableString(json['my_reaction']),
    );
  }
}

class LocationSearchResult {
  final String displayName;
  final String city;
  final String country;
  final double lat;
  final double lon;

  const LocationSearchResult({
    required this.displayName,
    this.city = '',
    this.country = '',
    this.lat = 0,
    this.lon = 0,
  });

  factory LocationSearchResult.fromNominatim(Map<String, dynamic> json) {
    final addr = json['address'] is Map<String, dynamic>
        ? json['address'] as Map<String, dynamic>
        : <String, dynamic>{};
    return LocationSearchResult(
      displayName: parseNullableString(json['display_name']) ?? '',
      city: parseNullableString(addr['city'] ?? addr['town'] ?? addr['state']) ?? '',
      country: parseNullableString(addr['country_code'])?.toUpperCase() ?? '',
      lat: parseDouble(json['lat']),
      lon: parseDouble(json['lon']),
    );
  }
}

class Event {
  final int id;
  final String title;
  final String date;
  final String time;
  final String location;
  final String imageUrl;
  final String description;
  final int interestedCount;
  final int goingCount;
  final bool isInterested;
  final bool isGoing;
  final User organizer;
  final String visibility;
  final int? groupId;
  final String? groupName;
  final String createdAt;
  final String userRsvpStatus;
  final int likesCount;
  final bool isLiked;
  final String? myReaction;
  final int commentsCount;
  final int sharesCount;

  const Event({
    required this.id,
    required this.title,
    this.date = '',
    this.time = '',
    this.location = '',
    this.imageUrl = '',
    this.description = '',
    this.interestedCount = 0,
    this.goingCount = 0,
    this.isInterested = false,
    this.isGoing = false,
    required this.organizer,
    this.visibility = 'worldwide',
    this.groupId,
    this.groupName,
    this.createdAt = 'Just now',
    this.userRsvpStatus = '',
    this.likesCount = 0,
    this.isLiked = false,
    this.myReaction,
    this.commentsCount = 0,
    this.sharesCount = 0,
  });

  Event copyWith({
    int? interestedCount,
    int? goingCount,
    bool? isInterested,
    bool? isGoing,
    String? userRsvpStatus,
    int? likesCount,
    bool? isLiked,
    String? myReaction,
  }) =>
      Event(
        id: id,
        title: title,
        date: date,
        time: time,
        location: location,
        imageUrl: imageUrl,
        description: description,
        interestedCount: interestedCount ?? this.interestedCount,
        goingCount: goingCount ?? this.goingCount,
        isInterested: isInterested ?? this.isInterested,
        isGoing: isGoing ?? this.isGoing,
        organizer: organizer,
        visibility: visibility,
        groupId: groupId,
        groupName: groupName,
        createdAt: createdAt,
        userRsvpStatus: userRsvpStatus ?? this.userRsvpStatus,
        likesCount: likesCount ?? this.likesCount,
        isLiked: isLiked ?? this.isLiked,
        myReaction: myReaction ?? this.myReaction,
        commentsCount: commentsCount,
        sharesCount: sharesCount,
      );

  factory Event.fromJson(Map<String, dynamic> json) {
    final orgObj = json['organizer'] is Map<String, dynamic>
        ? json['organizer'] as Map<String, dynamic>
        : (json['user'] is Map<String, dynamic>
            ? json['user'] as Map<String, dynamic>
            : null);
    final rsvp = (parseNullableString(json['user_rsvp_status'] ?? json['rsvp_status']) ?? '').toLowerCase();
    return Event(
      id: parseInt(json['id'] ?? json['event_id']),
      title: parseNullableString(json['title'] ?? json['name']) ?? 'Event',
      date: parseNullableString(json['date'] ?? json['event_date']) ?? '',
      time: parseNullableString(json['time'] ?? json['event_time']) ?? '',
      location: parseNullableString(json['location']) ?? '',
      imageUrl: parseNullableString(json['image_url'] ?? json['cover_image']) ?? '',
      description: parseNullableString(json['description']) ?? '',
      interestedCount: parseInt(json['interested_count'] ?? json['interested']),
      goingCount: parseInt(json['going_count'] ?? json['attending_count'] ?? json['going']),
      isInterested: parseBool(json['is_interested']) || rsvp == 'interested',
      isGoing: parseBool(json['is_going'] ?? json['is_attending']) || rsvp == 'going',
      organizer: orgObj != null
          ? User.fromJson(orgObj)
          : User(
              id: parseInt(json['user_id'] ?? json['creator_id']),
              name: parseNullableString(json['organizer_name']) ?? 'Organizer',
              username: '',
            ),
      visibility: parseNullableString(json['visibility']) ?? 'worldwide',
      groupId: parseIntOrNull(json['group_id']),
      groupName: parseNullableString(json['group_name']),
      createdAt: parseNullableString(json['created_at']) ?? 'Just now',
      userRsvpStatus: rsvp,
      likesCount: parseInt(json['likes_count'] ?? json['reactions_count']),
      isLiked: parseBool(json['is_liked']),
      myReaction: parseNullableString(json['my_reaction']),
      commentsCount: parseInt(json['comments_count']),
      sharesCount: parseInt(json['shares_count']),
    );
  }
}

class Group {
  final int id;
  final String name;
  final String description;
  final String category;
  final String privacy;
  final String coverImageUrl;
  final String avatarUrl;
  final int membersCount;
  final int postsCount;
  final int creatorId;
  final bool isMember;
  final String role;

  const Group({
    required this.id,
    required this.name,
    this.description = '',
    this.category = 'Community',
    this.privacy = 'public',
    this.coverImageUrl = '',
    this.avatarUrl = '',
    this.membersCount = 0,
    this.postsCount = 0,
    this.creatorId = 0,
    this.isMember = false,
    this.role = 'member',
  });

  Group copyWith({bool? isMember, int? membersCount, String? role}) => Group(
        id: id,
        name: name,
        description: description,
        category: category,
        privacy: privacy,
        coverImageUrl: coverImageUrl,
        avatarUrl: avatarUrl,
        membersCount: membersCount ?? this.membersCount,
        postsCount: postsCount,
        creatorId: creatorId,
        isMember: isMember ?? this.isMember,
        role: role ?? this.role,
      );

  factory Group.fromJson(Map<String, dynamic> json) => Group(
        id: parseInt(json['id'] ?? json['group_id']),
        name: parseNullableString(json['name'] ?? json['title']) ?? 'Group',
        description: parseNullableString(json['description']) ?? '',
        category: parseNullableString(json['category']) ?? 'Community',
        privacy: parseNullableString(json['privacy'] ?? json['visibility']) ?? 'public',
        coverImageUrl: parseNullableString(json['cover_image_url'] ?? json['cover_url']) ?? '',
        avatarUrl: parseNullableString(json['avatar_url'] ?? json['image_url'] ?? json['cover_image_url']) ?? '',
        membersCount: parseInt(json['members_count'] ?? json['member_count']),
        postsCount: parseInt(json['posts_count']),
        creatorId: parseInt(json['creator_id'] ?? json['user_id'] ?? json['owner_id']),
        isMember: parseBool(json['is_member'] ?? json['joined']),
        role: parseNullableString(json['my_role'] ?? json['role']) ?? 'member',
      );
}

class GroupInvite {
  final int id;
  final int groupId;
  final String groupName;
  final String groupImage;
  final String inviterName;
  final String status;

  const GroupInvite({
    required this.id,
    required this.groupId,
    required this.groupName,
    this.groupImage = '',
    this.inviterName = '',
    this.status = 'pending',
  });

  factory GroupInvite.fromJson(Map<String, dynamic> json) => GroupInvite(
        id: parseInt(json['id'] ?? json['invite_id']),
        groupId: parseInt(json['group_id']),
        groupName: parseNullableString(json['group_name'] ?? json['name']) ?? 'Group',
        groupImage: parseNullableString(json['group_image'] ?? json['cover_image_url']) ?? '',
        inviterName: parseNullableString(json['inviter_name'] ?? json['sender_name']) ?? '',
        status: parseNullableString(json['status']) ?? 'pending',
      );
}
