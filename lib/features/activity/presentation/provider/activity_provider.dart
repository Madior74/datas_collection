import 'package:datas_collection/features/activity/data/models/activity_model.dart';
import 'package:datas_collection/features/activity/data/models/activity_type.dart';
import 'package:datas_collection/features/activity/data/repo/activity_repository_interface.dart';
import 'package:flutter/foundation.dart';

class ActivityProvider extends ChangeNotifier {
  final ActivityRepositoryInterface repository;

  List<ActivityModel> _activities = [];
  bool _isLoading = false;
  String? _error;

  ActivityProvider({required this.repository});

  List<ActivityModel> get activities => _activities;
  bool get isLoading => _isLoading;
  String? get error => _error;

  Future<void> logActivity({
    required ActivityType type,
    required String entity,
    String? entityId,
    String? entityLabel,
    Map<String, dynamic>? metadata,
  }) async {
    try {
      _isLoading = true;
      notifyListeners();

      // TODO: Récupérer l'utilisateur connecté depuis un UserProvider
      final activity = ActivityModel(
        id: '',
        userId: 'current_user_id', // À remplacer par le vrai userId
        userEmail: 'user@example.com', // À remplacer
        userName: 'Nom Utilisateur', // À remplacer
        type: type,
        entity: entity,
        entityId: entityId,
        entityLabel: entityLabel,
        metadata: metadata,
        timestamp: DateTime.now(),
      );

      await repository.logActivity(activity);
      _error = null;
    } catch (e) {
      _error = e.toString();
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<void> loadActivities({String? userId, int limit = 50}) async {
    try {
      _isLoading = true;
      _error = null;
      notifyListeners();

      _activities = await repository.getUserActivities(
        userId: userId,
        limit: limit,
      );
    } catch (e) {
      _error = e.toString();
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  void startWatchingActivities({String? userId, int limit = 50}) {
    repository
        .watchUserActivities(userId: userId, limit: limit)
        .listen(
          (activities) {
            _activities = activities;
            _error = null;
            notifyListeners();
          },
          onError: (error) {
            _error = error.toString();
            notifyListeners();
          },
        );
  }

  Future<void> filterActivities({
    DateTime? startDate,
    DateTime? endDate,
    String? entityType,
    List<String>? activityTypes,
  }) async {
    try {
      _isLoading = true;
      notifyListeners();

      _activities = await repository.getUserActivities(
        startDate: startDate,
        endDate: endDate,
        entityType: entityType,
        activityTypes: activityTypes,
      );
      _error = null;
    } catch (e) {
      _error = e.toString();
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  void clearError() {
    _error = null;
    notifyListeners();
  }
}
