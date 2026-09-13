import 'package:datas_collection/features/activity/data/models/activity_model.dart';

abstract class ActivityRepositoryInterface {
  Future<void> logActivity(ActivityModel activity);
  Future<List<ActivityModel>> getUserActivities({
    String? userId,
    int limit = 50,
    DateTime? startDate,
    DateTime? endDate,
    String? entityType,
    List<String>? activityTypes,
  });


    Stream<List<ActivityModel>> watchUserActivities({
    String? userId,
    int limit = 50,
  });
  
  Future<void> clearOldActivities({
    required DateTime beforeDate,
  });


}