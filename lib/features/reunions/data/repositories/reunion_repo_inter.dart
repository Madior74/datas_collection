import 'package:datas_collection/features/reunions/data/models/reunion_model.dart';

abstract class ReunionRepository {
  Future<void> createReunion(
    String groupeId,
    String cycleId,
    ReunionModel reunion,
  );
  Future<List<ReunionModel>> getReunionsByGroupe(
    String groupeId,
    String cycleId,
  );
  Future<void> updateReunion(String groupeId, ReunionModel reunion);
  Future<void> deleteReunion(String groupeId, String cycleId, String reunionId);
}
