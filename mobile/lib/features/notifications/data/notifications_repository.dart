import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../app/core_providers.dart';
import '../../../core/networking/api_client.dart';
import '../../../core/utils/json.dart';
import 'notification_models.dart';

class NotificationsRepository {
  NotificationsRepository(this._api);
  final ApiClient _api;
  Future<Paged<AppNotification>> list({String? cursor}) async {
    final r = await _api.get('/notifications', query: {'limit': 30, 'cursor': cursor});
    return Paged(asJsonList(r.data).map(AppNotification.fromJson).toList(), asStr(r.meta['nextCursor']), fromCache: r.fromCache);
  }

  Future<int> unreadCount() async => asInt(asJson((await _api.get('/notifications/unread-count', useCache: false)).data)['count']) ?? 0;
  Future<void> markRead(String id) => _api.patch('/notifications/$id/read');
  Future<void> markAllRead() => _api.post('/notifications/read-all');
  Future<void> delete(String id) => _api.delete('/notifications/$id');
  Future<NotificationPrefs> prefs() async => NotificationPrefs.fromJson(asJson((await _api.get('/notifications/preferences')).data));
  Future<NotificationPrefs> updatePrefs(Json patch) async => NotificationPrefs.fromJson(asJson((await _api.put('/notifications/preferences', patch)).data));
}

final notificationsRepositoryProvider = Provider((ref) => NotificationsRepository(ref.watch(apiClientProvider)));
final unreadCountProvider = FutureProvider.autoDispose<int>((ref) => ref.watch(notificationsRepositoryProvider).unreadCount());
final notificationPrefsProvider = FutureProvider.autoDispose<NotificationPrefs>((ref) => ref.watch(notificationsRepositoryProvider).prefs());
