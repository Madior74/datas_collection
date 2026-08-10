import 'package:datas_collection/features/cycle/data/models/cycle_model.dart';

abstract class CycleRepoInterface {
  Future<void> createCycle(String groupeId, Cycle cycle);
  Future<List<Cycle>> getcyClesByGroupe(String groupeId);
  Future<Cycle?> getcyCleById(String groupeId, String cycleId);
  Future<void> updateycle(Cycle cycle);
  Future<void> deleteCycle(String groupeId, String cycleId);
  Future<void> activateCycle(String groupeId, String nouveauCycleId);
}
