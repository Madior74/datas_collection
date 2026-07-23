import 'package:datas_collection/features/remboursement/data/datasources/remboursement_remote_datasource.dart';
import 'package:datas_collection/features/remboursement/data/models/model_remboursement.dart';
import 'package:datas_collection/features/remboursement/data/repositories/remboursement_repo_interface.dart';

class RemboursementRepoImpl implements RemboursementRepoInterface {
  final RemboursementRemoteDatasource remoteDatasource;

  RemboursementRepoImpl({required this.remoteDatasource});

  @override
  Future<void> createRemboursement(
    String groupeId,
    String cycleId,
    String reunionId,
    String creditId,
    ModelRemboursement remboursement,
  ) async {
    await remoteDatasource.createRemboursement(
      groupeId,
      cycleId,
      reunionId,
      creditId,
      remboursement,
    );
  }

  @override
  Future<List<ModelRemboursement>> getRemboursementsByCredit(
    String groupeId,
    String cycleId,
    String reunionId,
    String creditId,
  ) async {
    return await remoteDatasource.getRemboursementsByCredit(
      groupeId,
      cycleId,
      reunionId,
      creditId,
    );
  }

  @override
  Future<List<ModelRemboursement>> getRemboursementsByReunion(
    String groupeId,
    String cycleId,
    String reunionId,
  ) async {
    return await remoteDatasource.getRemboursementsByReunion(
      groupeId,
      cycleId,
      reunionId,
    );
  }

  @override
  Future<List<ModelRemboursement>> getRemboursementsByMembre(
    String groupeId,
    String cycleId,
    String membreId,
  ) async {
    return await remoteDatasource.getRemboursementsByMembre(
      groupeId,
      cycleId,
      membreId,
    );
  }

  @override
  Future<void> deleteRemboursement(
    String groupeId,
    String cycleId,
    String reunionId,
    String creditId,
    String remboursementId,
  ) async {
    await remoteDatasource.deleteRemboursement(
      groupeId,
      cycleId,
      reunionId,
      creditId,
      remboursementId,
    );
  }

  @override
  Future<void> effectuerRemboursement(
    String groupeId,
    String cycleId,
    String reunionId,
    String creditId,
    ModelRemboursement remboursement,
  ) async {
    await remoteDatasource.createRemboursement(
      groupeId,
      cycleId,
      reunionId,
      creditId,
      remboursement,
    );
  }
}
