import 'package:datas_collection/features/credit/data/datasources/credit_remote_datasource.dart';
import 'package:datas_collection/features/credit/data/models/model_credit.dart';
import 'package:datas_collection/features/credit/data/models/statut_credit.dart';
import 'package:datas_collection/features/credit/data/repositories/credit_repo_interface.dart';

class CreditRepoImpl implements CreditRepoInterface {
  final CreditRemoteDatasource remoteDatasource;

  CreditRepoImpl({required this.remoteDatasource});

  @override
  Future<void> deleteCredit(String creditId) {
    throw UnimplementedError();
  }

  @override
  Future<void> deleteAllCredits(
    String groupeId,
    String cycleId,
    String reunionId,
  ) async {
    await remoteDatasource.deleteAllCredits(groupeId, cycleId, reunionId);
  }

  @override
  Future<List<ModelCredit>> getCreditByMembre(
    String reunionId,
    String membreId,
  ) {
    throw UnimplementedError();
  }

  @override
  Future<List<ModelCredit>> getCreditsByGroupeCycleReunion(
    String groupeId,
    String cycleId,
    String reunionId,
  ) async {
    return await remoteDatasource.getCreditsByGroupeCycleReunion(
      groupeId,
      cycleId,
      reunionId,
    );
  }

  @override
  Future<void> createCredit(
    String groupeId,
    String cycleId,
    String reunionId,
    ModelCredit credit,
  ) async {
    await remoteDatasource.createCredit(groupeId, cycleId, reunionId, credit);
  }

  Future<List<ModelCredit>> getCreditsByGroupe(
    String groupeId,
    String cycleId,
    String reunionId,
  ) async {
    return await remoteDatasource.getCreditsByGroupeCycleReunion(
      groupeId,
      cycleId,
      reunionId,
    );
  }

  Future<List<ModelCredit>> getCreditsByMembre(
    String groupeId,
    String cycleId,
    String membreId,
  ) async {
    return await remoteDatasource.getCreditsByMembre(
      groupeId,
      cycleId,
      membreId,
    );
  }

  Future<ModelCredit?> getCreditById(
    String groupeId,
    String cycleId,
    String reunionId,
    String creditId,
  ) async {
    final doc = await remoteDatasource.getCreditById(
      groupeId,
      cycleId,
      reunionId,
      creditId,
    );

    if (!doc.exists) return null;
    return ModelCredit.fromMap(doc.data()!);
  }

  @override
  Future<void> updateMontantRestantEtStatut(
    String groupeId,
    String cycleId,
    String reunionId,
    String creditId,
    double montantRestant,
    StatutCredit statut,
  ) async {
    await remoteDatasource.updateMontantRestantEtStatut(
      groupeId,
      cycleId,
      reunionId,
      creditId,
      montantRestant,
      statut,
    );
  }

  @override
  Future<List<ModelCredit>> getCreditsByOnlyReunion(String reunionId) async {
    return await remoteDatasource.getCreditsByOnlyReunion(reunionId);
  }

  // @override
  // Future<List<ModelCredit>> getAllCredits({
  //   String? cluster,
  //   String? email,
  // }) async {
  //   return await remoteDatasource.getAllCredits(cluster: cluster, email: email);
  // }
}
