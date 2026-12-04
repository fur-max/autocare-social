import '../../../core/utils/json.dart';
import '../../community/data/community_models.dart';
import '../../garage/data/vehicle.dart';
import '../../maintenance/data/maintenance_models.dart';

class Dashboard {
  const Dashboard({required this.firstName, required this.vehicleCount, required this.activeVehicle, required this.reminders, required this.recentRecords, required this.relevantPosts, required this.unreadNotifications, this.fromCache = false});
  final String firstName;
  final int vehicleCount;
  final Vehicle? activeVehicle;
  final ReminderSummary? reminders;
  final List<MaintenanceRecord> recentRecords;
  final List<Post> relevantPosts;
  final int unreadNotifications;
  final bool fromCache;
  factory Dashboard.fromJson(Json j, {bool fromCache = false}) => Dashboard(
        firstName: '${asJson(j['user'])['firstName'] ?? ''}',
        vehicleCount: asInt(j['vehicleCount']) ?? 0,
        activeVehicle: j['activeVehicle'] == null ? null : Vehicle.fromJson(asJson(j['activeVehicle'])),
        reminders: j['reminders'] == null ? null : ReminderSummary.fromJson(asJson(j['reminders'])),
        recentRecords: asJsonList(j['recentRecords']).map(MaintenanceRecord.fromJson).toList(),
        relevantPosts: asJsonList(j['relevantPosts']).map(Post.fromJson).toList(),
        unreadNotifications: asInt(j['unreadNotifications']) ?? 0,
        fromCache: fromCache,
      );
}
