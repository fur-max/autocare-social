import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../app/core_providers.dart';
import '../../../core/networking/api_client.dart';
import '../../../core/utils/json.dart';
import 'moderation_models.dart';

class ModerationRepository {
  ModerationRepository(this._api);
  final ApiClient _api;
  Future<List<ModerationReport>> reports(String status) async => asJsonList((await _api.get('/admin/reports', query: {'status': status, 'limit': 50}, useCache: false)).data).map(ModerationReport.fromJson).toList();
  Future<AdminStats> stats() async => AdminStats.fromJson(asJson((await _api.get('/admin/stats', useCache: false)).data));
  Future<List<ModerationLogEntry>> log() async => asJsonList((await _api.get('/admin/moderation-actions', query: {'limit': 50}, useCache: false)).data).map(ModerationLogEntry.fromJson).toList();
  Future<void> act(String action, String targetId, String reason, {String? reportId, int? durationDays}) =>
      _api.post('/admin/moderation-actions', {'action': action, 'targetId': targetId, 'reason': reason, if (reportId != null) 'reportId': reportId, if (durationDays != null) 'durationDays': durationDays});
}

final moderationRepositoryProvider = Provider((ref) => ModerationRepository(ref.watch(apiClientProvider)));
final reportsProvider = FutureProvider.autoDispose.family<List<ModerationReport>, String>((ref, status) => ref.watch(moderationRepositoryProvider).reports(status));
final adminStatsProvider = FutureProvider.autoDispose<AdminStats>((ref) => ref.watch(moderationRepositoryProvider).stats());
final moderationLogProvider = FutureProvider.autoDispose<List<ModerationLogEntry>>((ref) => ref.watch(moderationRepositoryProvider).log());
