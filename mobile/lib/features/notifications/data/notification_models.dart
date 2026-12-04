import '../../../core/utils/json.dart';

class AppNotification {
  const AppNotification({required this.id, required this.type, required this.params, required this.link, required this.read, required this.createdAt});
  final String id;
  final String type;
  final Json params;
  final String? link;
  final bool read;
  final DateTime createdAt;
  AppNotification markRead() => AppNotification(id: id, type: type, params: params, link: link, read: true, createdAt: createdAt);
  factory AppNotification.fromJson(Json j) => AppNotification(id: '${j['id']}', type: '${j['type']}', params: asJson(j['params']), link: asStr(j['link']), read: j['read'] == true, createdAt: asDate(j['createdAt']) ?? DateTime.now());
}

class NotificationPrefs {
  const NotificationPrefs({required this.maintenance, required this.mileageReminder, required this.replies, required this.savedPosts, required this.security, required this.pushEnabled, required this.quietHoursStart, required this.quietHoursEnd});
  final bool maintenance;
  final bool mileageReminder;
  final bool replies;
  final bool savedPosts;
  final bool security;
  final bool pushEnabled;
  final int? quietHoursStart;
  final int? quietHoursEnd;
  factory NotificationPrefs.fromJson(Json j) => NotificationPrefs(
        maintenance: j['maintenance'] != false,
        mileageReminder: j['mileageReminder'] != false,
        replies: j['replies'] != false,
        savedPosts: j['savedPosts'] != false,
        security: j['security'] != false,
        pushEnabled: j['pushEnabled'] != false,
        quietHoursStart: asInt(j['quietHoursStart']),
        quietHoursEnd: asInt(j['quietHoursEnd']),
      );
}
