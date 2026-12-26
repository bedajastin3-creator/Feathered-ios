import 'enums_and_helpers.dart';

class User {
  final int id;
  final String name;
  final String username;
  final String profileImageUrl;
  final String coverImageUrl;
  final String bio;
  final String location;
  final String work;
  final String education;
  final String website;
  final int followersCount;
  final int followingCount;
  final bool isVerified;
  final bool isOnline;
  final String? birthDate;
  final bool isFollowing;
  final String role;
  final String email;
  final String gender;
  final String nationality;
  final String? lastSeen;

  const User({
    required this.id,
    required this.name,
    required this.username,
    this.profileImageUrl = '',
    this.coverImageUrl = '',
    this.bio = '',
    this.location = '',
    this.work = '',
    this.education = '',
    this.website = '',
    this.followersCount = 0,
    this.followingCount = 0,
    this.isVerified = false,
    this.isOnline = false,
    this.birthDate,
    this.isFollowing = false,
    this.role = 'user',
    this.email = '',
    this.gender = 'Male',
    this.nationality = '',
    this.lastSeen,
  });

  static const User guest = User(
    id: 0,
    name: 'Guest',
    username: '@guest',
    role: 'guest',
  );

  bool get isGuest => id <= 0 || role == 'guest';
  bool get isAdmin => role.toLowerCase() == 'admin';
  bool get isModerator =>
      role.toLowerCase() == 'moderator' || role.toLowerCase() == 'admin';

  User copyWith({
    int? id,
    String? name,
    String? username,
    String? profileImageUrl,
    String? coverImageUrl,
    String? bio,
    String? location,
    String? work,
    String? education,
    String? website,
    int? followersCount,
    int? followingCount,
    bool? isVerified,
    bool? isOnline,
    String? birthDate,
    bool? isFollowing,
    String? role,
    String? email,
    String? gender,
    String? nationality,
    String? lastSeen,
  }) {
    return User(
      id: id ?? this.id,
      name: name ?? this.name,
      username: username ?? this.username,
      profileImageUrl: profileImageUrl ?? this.profileImageUrl,
      coverImageUrl: coverImageUrl ?? this.coverImageUrl,
      bio: bio ?? this.bio,
      location: location ?? this.location,
      work: work ?? this.work,
      education: education ?? this.education,
      website: website ?? this.website,
      followersCount: followersCount ?? this.followersCount,
      followingCount: followingCount ?? this.followingCount,
      isVerified: isVerified ?? this.isVerified,
      isOnline: isOnline ?? this.isOnline,
      birthDate: birthDate ?? this.birthDate,
      isFollowing: isFollowing ?? this.isFollowing,
      role: role ?? this.role,
      email: email ?? this.email,
      gender: gender ?? this.gender,
      nationality: nationality ?? this.nationality,
      lastSeen: lastSeen ?? this.lastSeen,
    );
  }

  factory User.fromJson(Map<String, dynamic> json) {
    final id = parseInt(json['id'] ?? json['user_id']);
    final username = parseNullableString(json['username']) ?? 'user$id';
    final name = parseNullableString(json['name']) ??
        parseNullableString(json['full_name']) ??
        parseNullableString(json['display_name']) ??
        username;
    final avatar = parseNullableString(json['profile_image_url']) ??
        parseNullableString(json['profileImageUrl']) ??
        parseNullableString(json['avatar_url']) ??
        parseNullableString(json['avatar']) ??
        '';
    final cover = parseNullableString(json['cover_image_url']) ??
        parseNullableString(json['coverImageUrl']) ??
        parseNullableString(json['cover_photo']) ??
        parseNullableString(json['cover_url']) ??
        '';
    return User(
      id: id,
      name: name,
      username: username,
      profileImageUrl: avatar,
      coverImageUrl: cover,
      bio: parseNullableString(json['bio']) ?? '',
      location: parseNullableString(json['location']) ?? '',
      work: parseNullableString(json['work']) ?? '',
      education: parseNullableString(json['education']) ?? '',
      website: parseNullableString(json['website']) ?? '',
      followersCount: parseInt(json['followers_count'] ?? json['followersCount']),
      followingCount: parseInt(json['following_count'] ?? json['followingCount']),
      isVerified: parseBool(json['is_verified'] ?? json['isVerified'] ?? json['verified']),
      isOnline: parseBool(json['is_online'] ?? json['isOnline']),
      birthDate: parseNullableString(json['birth_date'] ?? json['birthDate']),
      isFollowing: parseBool(json['is_following'] ?? json['isFollowing']),
      role: parseNullableString(json['role']) ?? 'user',
      email: parseNullableString(json['email']) ?? '',
      gender: parseNullableString(json['gender']) ?? 'Male',
      nationality: parseNullableString(json['nationality']) ?? '',
      lastSeen: parseNullableString(json['last_seen'] ?? json['lastSeen']),
    );
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'name': name,
        'username': username,
        'profile_image_url': profileImageUrl,
        'cover_image_url': coverImageUrl,
        'bio': bio,
        'location': location,
        'work': work,
        'education': education,
        'website': website,
        'followers_count': followersCount,
        'following_count': followingCount,
        'is_verified': isVerified,
        'is_online': isOnline,
        if (birthDate != null) 'birth_date': birthDate,
        'is_following': isFollowing,
        'role': role,
        'email': email,
        'gender': gender,
        'nationality': nationality,
        if (lastSeen != null) 'last_seen': lastSeen,
      };
}

class UserReaction {
  final int userId;
  final String userName;
  final String userAvatar;
  final String type;
  final String username;
  final bool isVerified;

  const UserReaction({
    required this.userId,
    required this.userName,
    this.userAvatar = '',
    this.type = 'like',
    this.username = '',
    this.isVerified = false,
  });

  factory UserReaction.fromJson(Map<String, dynamic> json) {
    final userObj = json['user'] is Map<String, dynamic>
        ? json['user'] as Map<String, dynamic>
        : (json['author'] is Map<String, dynamic>
            ? json['author'] as Map<String, dynamic>
            : null);
    final uid = parseInt(json['user_id'] ?? userObj?['id'] ?? json['id']);
    final rawName = parseNullableString(userObj?['name']) ??
        parseNullableString(userObj?['display_name']) ??
        parseNullableString(json['user_name']) ??
        parseNullableString(json['name']) ??
        parseNullableString(userObj?['username']) ??
        parseNullableString(json['username']) ??
        'Member';
    final rawUsername = parseNullableString(userObj?['username']) ??
        parseNullableString(json['username']) ??
        '';
    final rawAvatar = parseNullableString(userObj?['profile_image_url']) ??
        parseNullableString(userObj?['avatar_url']) ??
        parseNullableString(json['user_avatar']) ??
        parseNullableString(json['profile_image_url']) ??
        '';
    return UserReaction(
      userId: uid,
      userName: rawName,
      userAvatar: rawAvatar,
      type: parseNullableString(json['type'] ?? json['reaction']) ?? 'like',
      username: rawUsername,
      isVerified: parseBool(
        userObj?['is_verified'] ?? json['is_verified'] ?? userObj?['verified'],
      ),
    );
  }
}
