import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../app/core_providers.dart';
import '../../../core/networking/api_client.dart';
import '../../../core/utils/json.dart';
import '../../community/data/community_models.dart';
import 'user_profile.dart';

class PublicProfile {
  const PublicProfile({required this.id, required this.username, required this.displayName, required this.photoUrl, required this.bio, required this.role, required this.stats, required this.memberSince, required this.vehicles, required this.posts});
  final String id;
  final String username;
  final String displayName;
  final String? photoUrl;
  final String? bio;
  final String role;
  final UserStats stats;
  final DateTime? memberSince;
  final List<PublicVehicle> vehicles;
  final List<Post> posts;
  factory PublicProfile.fromJson(Json j) => PublicProfile(
        id: '${j['id']}',
        username: '${j['username']}',
        displayName: '${j['displayName']}',
        photoUrl: asStr(j['photoUrl']),
        bio: asStr(j['bio']),
        role: '${j['role'] ?? 'user'}',
        stats: UserStats.fromJson(j['stats']),
        memberSince: asDate(j['memberSince']),
        vehicles: asJsonList(j['vehicles']).map(PublicVehicle.fromJson).toList(),
        posts: asJsonList(j['posts']).map(Post.fromJson).toList(),
      );
}

class ProfileRepository {
  ProfileRepository(this._api);
  final ApiClient _api;
  Future<UserProfile> update(Json patch) async => UserProfile.fromJson(asJson((await _api.patch('/users/me', patch)).data));
  Future<String> uploadPhoto(String path) async => '${asJson((await _api.upload('/users/me/photo', path)).data)['photoUrl']}';
  Future<bool> usernameAvailable(String username) async => asJson((await _api.get('/users/username-available', query: {'username': username}, useCache: false)).data)['available'] == true;
  Future<PublicProfile> publicProfile(String uid) async => PublicProfile.fromJson(asJson((await _api.get('/users/$uid/profile')).data));
}

final profileRepositoryProvider = Provider((ref) => ProfileRepository(ref.watch(apiClientProvider)));
final publicProfileProvider = FutureProvider.autoDispose.family<PublicProfile, String>((ref, uid) => ref.watch(profileRepositoryProvider).publicProfile(uid));
