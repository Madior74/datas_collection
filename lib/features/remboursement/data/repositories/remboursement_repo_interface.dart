import 'package:datas_collection/features/remboursement/data/models/model_remboursement.dart';

abstract class RemboursementRepoInterface {
  Future<void> createRemboursement(
    String groupeId,
    String cycleId,
    String reunionId,
    String creditId,
    ModelRemboursement remboursement,
  );

  Future<List<ModelRemboursement>> getRemboursementsByCredit(
    String groupeId,
    String cycleId,
    String reunionId,
    String creditId,
  );

  Future<List<ModelRemboursement>> getRemboursementsByReunion(
    String groupeId,
    String cycleId,
    String reunionId,
  );

  Future<List<ModelRemboursement>> getRemboursementsByMembre(
    String groupeId,
    String cycleId,
    String membreId,
  );

  Future<void> deleteRemboursement(
    String groupeId,
    String cycleId,
    String reunionId,
    String creditId,
    String remboursementId,
  );

  Future<void> effectuerRemboursement(
    String groupeId,
    String cycleId,
    String reunionId,
    String creditId,
    ModelRemboursement remboursement,
  );
}
