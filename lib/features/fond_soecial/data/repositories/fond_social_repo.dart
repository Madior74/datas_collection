import 'package:datas_collection/features/fond_soecial/data/models/fond_special_model.dart';

abstract class IFondSocialRepository {
  Future<FondSocial> createFond(String groupeId, String cycleId, FondSocial fond);
  Future<List<FondSocial>> getFondsByGroupe(String groupeId, String cycleId);
  Future<List<FondSocial>> getFondsObligatoires(String groupeId, String cycleId);
  Future<void> updateFond(String groupeId, String fondId, String cycleId, Map<String, dynamic> data);
  Future<void> deleteFond(String groupeId, String fondId, String cycleId);
  Future<List<FondSocial>> getAllFonds({String? cluster, String? email});


}
