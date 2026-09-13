import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:datas_collection/features/activity/data/models/activity_model.dart';

class ActivityFirestoreDatasource {
  final FirebaseFirestore _firestore;

  ActivityFirestoreDatasource({FirebaseFirestore? firestore})
    : _firestore = firestore ?? FirebaseFirestore.instance;

  CollectionReference get _collection => _firestore.collection('activities');

  Future<void> createActivity(ActivityModel activity) async {
    await _collection.add(activity.toFirestore());
  }

  Future<List<ActivityModel>> getActivities({
    String? userId,
    int limit = 50,
    DateTime? startDate,
    DateTime? endDate,
    String? entityType,
    List<String>? activityTypes,
  }) async {
    Query query = _collection
        .orderBy('timestamp', descending: true)
        .limit(limit);

    if (userId != null) {
      query = query.where('userId', isEqualTo: userId);
    }

    if (startDate != null) {
      query = query.where(
        'timestamp',
        isGreaterThanOrEqualTo: Timestamp.fromDate(startDate),
      );
    }

    if (endDate != null) {
      query = query.where(
        'timestamp',
        isLessThanOrEqualTo: Timestamp.fromDate(endDate),
      );
    }

    if (entityType != null) {
      query = query.where('entity', isEqualTo: entityType);
    }

    if (activityTypes != null && activityTypes.isNotEmpty) {
      query = query.where('type', whereIn: activityTypes);
    }

    final snapshot = await query.get();
    return snapshot.docs
        .map((doc) => ActivityModel.fromFirestore(doc))
        .toList();
  }

  Stream<List<ActivityModel>> watchActivities({
    String? userId,
    int limit = 50,
  }) {
    Query query = _collection
        .orderBy('timestamp', descending: true)
        .limit(limit);

    if (userId != null) {
      query = query.where('userId', isEqualTo: userId);
    }

    return query.snapshots().map((snapshot) {
      return snapshot.docs
          .map((doc) => ActivityModel.fromFirestore(doc))
          .toList();
    });
  }

  Future<void> deleteActivitiesBefore(DateTime beforeDate) async {
    final snapshot = await _collection
        .where('timestamp', isLessThan: Timestamp.fromDate(beforeDate))
        .limit(500)
        .get();

    final batch = _firestore.batch();
    for (var doc in snapshot.docs) {
      batch.delete(doc.reference);
    }
    await batch.commit();
  }
}
