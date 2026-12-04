import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../app/core_providers.dart';
import '../../../core/networking/api_client.dart';
import '../../../core/utils/json.dart';
import 'community_models.dart';

class FeedQuery {
  const FeedQuery({this.scope = 'all', this.status, this.type, this.make, this.category, this.tag, this.q, this.sort = 'recent'});
  final String scope;
  final String? status;
  final String? type;
  final String? make;
  final String? category;
  final String? tag;
  final String? q;
  final String sort;

  FeedQuery copyWith({String? scope, String? status, String? type, String? make, String? category, String? tag, String? q, String? sort, bool clearFilters = false, bool clearStatus = false}) => FeedQuery(
        scope: scope ?? this.scope,
        status: clearStatus || clearFilters ? null : (status ?? this.status),
        type: clearFilters ? null : (type ?? this.type),
        make: clearFilters ? null : (make ?? this.make),
        category: clearFilters ? null : (category ?? this.category),
        tag: clearFilters ? null : (tag ?? this.tag),
        q: q ?? this.q,
        sort: sort ?? this.sort,
      );

  int get activeFilterCount => [type, make, category, tag].where((e) => e != null).length;
  Map<String, Object?> toQuery() => {'scope': scope, 'status': status, 'type': type, 'make': make, 'category': category, 'tag': tag, 'q': q, 'sort': sort};

  @override
  bool operator ==(Object other) => other is FeedQuery && other.toQuery().toString() == toQuery().toString();
  @override
  int get hashCode => toQuery().toString().hashCode;
}

class CommunityRepository {
  CommunityRepository(this._api);
  final ApiClient _api;

  Future<Paged<Post>> feed(FeedQuery q, {String? cursor}) async {
    final r = await _api.get('/posts', query: {...q.toQuery(), 'limit': 15, 'cursor': cursor});
    return Paged(asJsonList(r.data).map(Post.fromJson).toList(), asStr(r.meta['nextCursor']), fromCache: r.fromCache);
  }

  Future<Post> post(String id) async => Post.fromJson(asJson((await _api.get('/posts/$id')).data));
  Future<Post> create(Json body) async => Post.fromJson(asJson((await _api.post('/posts', body)).data));
  Future<Post> update(String id, Json body) async => Post.fromJson(asJson((await _api.patch('/posts/$id', body)).data));
  Future<void> delete(String id) => _api.delete('/posts/$id');
  Future<String> uploadPhoto(String path) async => '${asJson((await _api.upload('/posts/photos', path)).data)['url']}';

  Future<Paged<Reply>> replies(String postId, {String? cursor}) async {
    final r = await _api.get('/posts/$postId/replies', query: {'limit': 50, 'cursor': cursor});
    return Paged(asJsonList(r.data).map(Reply.fromJson).toList(), asStr(r.meta['nextCursor']));
  }

  Future<Reply> reply(String postId, String body) async => Reply.fromJson(asJson((await _api.post('/posts/$postId/replies', {'body': body})).data));
  Future<void> deleteReply(String postId, String replyId) => _api.delete('/posts/$postId/replies/$replyId');
  Future<void> setHelpful(String postId, bool active, {String? replyId}) => _api.post('/posts/$postId/reactions', {'active': active, if (replyId != null) 'replyId': replyId});
  Future<void> setSaved(String postId, bool saved) => saved ? _api.post('/posts/$postId/save') : _api.delete('/posts/$postId/save');
  Future<void> report(String postId, String reason, {String? details, String? replyId}) =>
      _api.post('/posts/$postId/report', {'reason': reason, 'details': details, if (replyId != null) 'replyId': replyId});
  Future<Post> solve(String postId, String solution, {String? acceptedReplyId}) async =>
      Post.fromJson(asJson((await _api.post('/posts/$postId/solve', {'solution': solution, 'acceptedReplyId': acceptedReplyId})).data));
  Future<Post> reopen(String postId) async => Post.fromJson(asJson((await _api.post('/posts/$postId/reopen')).data));

  Future<SimilarResponse> similar(String postId) async => SimilarResponse.fromJson(asJson((await _api.get('/posts/$postId/similar', query: {'k': 5})).data));
  Future<SimilarResponse> similarPreview(Json draft) async => SimilarResponse.fromJson(asJson((await _api.post('/posts/similar/preview', draft)).data));

  Future<Vocabulary> vocabulary() async => Vocabulary.fromJson(asJson((await _api.get('/tags')).data));
}

final communityRepositoryProvider = Provider((ref) => CommunityRepository(ref.watch(apiClientProvider)));
final vocabularyProvider = FutureProvider<Vocabulary>((ref) => ref.watch(communityRepositoryProvider).vocabulary());
final postProvider = FutureProvider.autoDispose.family<Post, String>((ref, id) => ref.watch(communityRepositoryProvider).post(id));
final similarProvider = FutureProvider.autoDispose.family<SimilarResponse, String>((ref, id) => ref.watch(communityRepositoryProvider).similar(id));
