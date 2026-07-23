import 'package:datas_collection/features/epargne/data/models/model_epargne.dart';

abstract class EpargneRepoInterface {
  Future<void> createPargne(String groupeId, String cycleId, String reunionId, ModelEpargne epargne);
  Future<List<ModelEpargne>> getEpargnesByReunion(String groupeId, String cycleId, String reunionId);
  Future<List<ModelEpargne>> getEpargneByMembre(
    String reunionId,
    String membreId,
  );
  Future<void> updateEpargne(ModelEpargne epargne);
  Future<void> deleteEpargne(String epargneId);
  Future<void> deleteAllEpargnes(String groupeId, String cycleId, String reunionId);
}
