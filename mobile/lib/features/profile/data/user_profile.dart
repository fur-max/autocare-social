import '../../../core/utils/json.dart';

class UserStats {
  const UserStats({required this.posts, required this.solved, required this.replies, required this.helpfulReceived});
  final int posts;
  final int solved;
  final int replies;
  final int helpfulReceived;
  factory UserStats.fromJson(Object? v) {
    final j = asJson(v);
    return UserStats(posts: asInt(j['posts']) ?? 0, solved: asInt(j['solved']) ?? 0, replies: asInt(j['replies']) ?? 0, helpfulReceived: asInt(j['helpfulReceived']) ?? 0);
  }
}

class UserProfile {
  const UserProfile({
    required this.id,
    required this.email,
    required this.emailVerified,
    required this.firstName,
    required this.lastName,
    required this.username,
    required this.bio,
    required this.photoUrl,
    required this.role,
    required this.status,
    required this.activeVehicleId,
    required this.locale,
    required this.timezone,
    required this.showVehiclesOnProfile,
    required this.showMileageInPosts,
    required this.stats,
    required this.createdAt,
  });

  final String id;
  final String? email;
  final bool emailVerified;
  final String firstName;
  final String lastName;
  final String username;
  final String? bio;
  final String? photoUrl;
  final String role;
  final String status;
  final String? activeVehicleId;
  final String locale;
  final String timezone;
  final bool showVehiclesOnProfile;
  final bool showMileageInPosts;
  final UserStats stats;
  final DateTime? createdAt;

  String get fullName => '$firstName $lastName';
  bool get isStaff => role == 'moderator' || role == 'admin';
  bool get isRestricted => status == 'restricted';

  factory UserProfile.fromJson(Json j) {
    final privacy = asJson(j['privacy']);
    return UserProfile(
      id: '${j['id']}',
      email: asStr(j['email']),
      emailVerified: j['emailVerified'] == true,
      firstName: '${j['firstName'] ?? ''}',
      lastName: '${j['lastName'] ?? ''}',
      username: '${j['username'] ?? ''}',
      bio: asStr(j['bio']),
      photoUrl: asStr(j['photoUrl']),
      role: '${j['role'] ?? 'user'}',
      status: '${j['status'] ?? 'active'}',
      activeVehicleId: asStr(j['activeVehicleId']),
      locale: '${j['locale'] ?? 'tr'}',
      timezone: '${j['timezone'] ?? 'Europe/Istanbul'}',
      showVehiclesOnProfile: privacy['showVehiclesOnProfile'] != false,
      showMileageInPosts: privacy['showMileageInPosts'] != false,
      stats: UserStats.fromJson(j['stats']),
      createdAt: asDate(j['createdAt']),
    );
  }
}
