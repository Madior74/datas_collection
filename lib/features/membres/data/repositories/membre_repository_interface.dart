import 'package:datas_collection/features/membres/data/models/membre_model.dart';

abstract class IMembreRepository {
  Future<void> createMembre(
    String groupeId,
    String cycleId,
    MembreModel membre,
  );
  Future<List<MembreModel>> getMembresByGroupe(
    String groupeId,
    String cycleId,
  );
  Future<MembreModel?> getMembreById(
    String groupeId,
    String cycleId,
    String membreId,
  );
  Future<void> updateMembre(MembreModel membre);
  Future<void> deleteMembre(
    String groupeId,
    String cycleId,
    String membreId,
  );
}
