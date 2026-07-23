import 'package:datas_collection/features/credit/data/models/model_credit.dart';
import 'package:datas_collection/features/credit/data/models/statut_credit.dart';

abstract class CreditRepoInterface {
  Future<void> createCredit(
    String groupeId,
    String cycleId,
    String reunionId,
    ModelCredit credit,
  );
  Future<List<ModelCredit>> getCreditsByGroupeCycleReunion(
    String groupeId,
    String cycleId,
    String reunionId,
  );
  Future<List<ModelCredit>> getCreditByMembre(
    String reunionId,
    String membreId,
  );
  Future<void> updateMontantRestantEtStatut(
    String groupeId,
    String cycleId,
    String reunionId,
    String creditId,
    double montantRestant,
    StatutCredit statut,
  );
  Future<void> deleteCredit(String creditId);
  Future<void> deleteAllCredits(
    String groupeId,
    String cycleId,
    String reunionId,
  );

  Future<List<ModelCredit>> getCreditsByOnlyReunion(String reunionId);
  // Future<List<ModelCredit>> getAllCredits({String? cluster, String? email});
}
