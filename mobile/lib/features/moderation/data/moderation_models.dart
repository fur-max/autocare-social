import '../../../core/utils/json.dart';
import '../../community/data/community_models.dart';

class ModerationReport {
  const ModerationReport({required this.id, required this.targetType, required this.targetId, required this.postId, required this.reason, required this.details, required this.status, required this.createdAt, required this.post, required this.replyBody});
  final String id;
  final String targetType;
  final String targetId;
  final String postId;
  final String reason;
  final String? details;
  final String status;
  final DateTime createdAt;
  final Post? post;
  final String? replyBody;
  factory ModerationReport.fromJson(Json j) => ModerationReport(
        id: '${j['id']}',
        targetType: '${j['targetType']}',
        targetId: '${j['targetId']}',
        postId: '${j['postId']}',
        reason: '${j['reason']}',
        details: asStr(j['details']),
        status: '${j['status']}',
        createdAt: asDate(j['createdAt']) ?? DateTime.now(),
        post: j['post'] == null ? null : Post.fromJson(asJson(j['post'])),
        replyBody: j['reply'] == null ? null : '${asJson(j['reply'])['body']}',
      );
}

class AdminStats {
  const AdminStats(this.values);
  final Map<String, int> values;
  factory AdminStats.fromJson(Json j) => AdminStats(j.map((k, v) => MapEntry(k, asInt(v) ?? 0)));
}

class ModerationLogEntry {
  const ModerationLogEntry(this.id, this.action, this.targetType, this.reason, this.createdAt);
  final String id;
  final String action;
  final String targetType;
  final String reason;
  final DateTime createdAt;
  factory ModerationLogEntry.fromJson(Json j) => ModerationLogEntry('${j['id']}', '${j['action']}', '${j['targetType']}', '${j['reason']}', asDate(j['createdAt']) ?? DateTime.now());
}
