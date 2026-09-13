import 'package:datas_collection/features/activity/data/datasource/activity_firestore_datasource.dart';
import 'package:datas_collection/features/activity/data/models/activity_model.dart';
import 'package:datas_collection/features/activity/data/repo/activity_repository_interface.dart';

class ActivityRepositoryImpl implements ActivityRepositoryInterface {
  final ActivityFirestoreDatasource datasource;

  ActivityRepositoryImpl({required this.datasource});

  @override
  Future<void> logActivity(ActivityModel activity) async {
    await datasource.createActivity(activity);
  }

  @override
  Future<List<ActivityModel>> getUserActivities({
    String? userId,
    int limit = 50,
    DateTime? startDate,
    DateTime? endDate,
    String? entityType,
    List<String>? activityTypes,
  }) async {
    return await datasource.getActivities(
      userId: userId,
      limit: limit,
      startDate: startDate,
      endDate: endDate,
      entityType: entityType,
      activityTypes: activityTypes,
    );
  }

  @override
  Stream<List<ActivityModel>> watchUserActivities({
    String? userId,
    int limit = 50,
  }) {
    return datasource.watchActivities(userId: userId, limit: limit);
  }

  @override
  Future<void> clearOldActivities({required DateTime beforeDate}) async {
    await datasource.deleteActivitiesBefore(beforeDate);
  }
}
