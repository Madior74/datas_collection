import 'package:datas_collection/features/reunions/data/datasources/reunion_remote_datasource.dart';
import 'package:datas_collection/features/reunions/data/models/reunion_model.dart';
import 'package:datas_collection/features/reunions/data/repositories/reunion_repo_inter.dart';

class ReunionRepoImpl implements ReunionRepository {
  final ReunionRemoteDatasource remoteDatasource;

  ReunionRepoImpl({required this.remoteDatasource});

  @override
  Future<void> createReunion(
    String groupeId,
    String cycleId,
    ReunionModel reunion,
  ) async {
    return await remoteDatasource.createReunion(groupeId, cycleId, reunion);
  }

  @override
  Future<List<ReunionModel>> getReunionsByGroupe(
    String groupeId,
    String cycleId,
  ) async {
    return await remoteDatasource.getReunionsByGroupe(groupeId, cycleId);
  }

  @override
  Future<void> updateReunion(String groupeId, ReunionModel reunion) async {
    // Implementation for updating a reunion
  }

  @override
  Future<void> deleteReunion(
    String groupeId,
    String cycleId,
    String reunionId,
  ) async {
    await remoteDatasource.deleteReunion(groupeId, cycleId, reunionId);
  }

  Future<ReunionModel?> getReunionById(
    String groupeId,
    String reunionId,
    String cycleId,
  ) async {
    final doc = await remoteDatasource.getReunionById(
      groupeId,
      reunionId,
      cycleId,
    );

    if (!doc.exists) return null;
    return ReunionModel.fromMap(doc.data()!);
  }

  getPresenceCountsByGroupe(String groupeId, String cycleId) {}

  getEpargneTotalsByGroupe(String groupeId, String cycleId) {}
}
