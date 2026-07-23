import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:datas_collection/features/epargne/data/datasources/epargne_remote_datasource.dart';
import 'package:datas_collection/features/epargne/data/models/model_epargne.dart';
import 'package:datas_collection/features/epargne/data/repositories/epargne_repo_interface.dart';

class EpargneRepoImpl implements EpargneRepoInterface {
  final EpargneRemoteDatasource remoteDatasource;

  EpargneRepoImpl({required this.remoteDatasource});
  @override
  Future<void> deleteEpargne(String epargneId) {
    // TODO: implement deleteEpargne
    throw UnimplementedError();
  }

  @override
  Future<void> deleteAllEpargnes(
    String groupeId,
    String cycleId,
    String reunionId,
  ) async {
    await remoteDatasource.deleteAllEpargnes(groupeId, cycleId, reunionId);
  }

  @override
  Future<List<ModelEpargne>> getEpargneByMembre(
    String reunionId,
    String membreId,
  ) {
    throw UnimplementedError();
  }

  @override
  Future<List<ModelEpargne>> getEpargnesByReunion(
    String groupeId,
    String cycleId,
    String reunionId,
  ) async {
    return await remoteDatasource.getEpargnesByReunion(
      groupeId,
      cycleId,
      reunionId,
    );
  }

  @override
  Future<void> createPargne(
    String groupeId,
    String cycleId,
    String reunionId,
    ModelEpargne epargne,
  ) async {
    await remoteDatasource.createPargne(groupeId, cycleId, reunionId, epargne);
  }

  @override
  Future<void> updateEpargne(ModelEpargne epargne) {
    // TODO: implement updateEpargne
    throw UnimplementedError();
  }

  Future<List<ModelEpargne>> getEpargnesByGroupe(
    String groupeId,
    String cycleId,
    String reunionId,
  ) async {
    return await remoteDatasource.getEpargnesByGroupe(
      groupeId,
      cycleId,
      reunionId,
    );
  }

  Future<List<ModelEpargne>> getEpargnesByMembre(
    String groupeId,
    String cycleId,
    String membreId,
  ) async {
    return await remoteDatasource.getEpargnesByMembre(
      groupeId,
      cycleId,
      membreId,
    );
  }

  Future<List<ModelEpargne>> getEpargnesByOnlyReunion(String reunionId) async {
    final snapshot = await FirebaseFirestore.instance
        .collectionGroup('epargnes')
        .where('reunionId', isEqualTo: reunionId)
        .get();

    return Future.value(
      snapshot.docs.map((doc) => ModelEpargne.fromMap(doc.data())).toList(),
    );
  }
}
