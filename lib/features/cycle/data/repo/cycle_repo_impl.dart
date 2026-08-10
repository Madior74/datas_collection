import 'package:datas_collection/features/cycle/data/datasources/cycle_remote_dts.dart';
import 'package:datas_collection/features/cycle/data/models/cycle_model.dart';
import 'package:datas_collection/features/cycle/data/repo/cycle_repo_interface.dart';

class CycleRepoImpl implements CycleRepoInterface {
  final CycleRemoteDts remoteDatasource;

  CycleRepoImpl({required this.remoteDatasource});

  @override
  Future<void> createCycle(String groupeId, Cycle cycle) async {
    await remoteDatasource.createCycle(groupeId, cycle);
  }

  @override
  Future<void> deleteCycle(String groupeId, String cycleId) async {
    await remoteDatasource.cycleRef(groupeId).doc(cycleId).delete();
  }

  @override
  Future<Cycle?> getcyCleById(String groupeId, String cycleId) async {
    final doc = await remoteDatasource.cycleRef(groupeId).doc(cycleId).get();
    if (!doc.exists) return null;
    final data = doc.data() as Map<String, dynamic>?;
    if (data == null) return null;
    return Cycle.fromMap(data);
  }

  @override
  Future<List<Cycle>> getcyClesByGroupe(String groupeId) async {
    return await remoteDatasource.getCyclesByGroupe(groupeId);
  }

  @override
  Future<void> updateycle(Cycle cycle) async {
    await remoteDatasource
        .cycleRef(cycle.groupeId)
        .doc(cycle.id)
        .update(cycle.toMap());
  }

  Future<Cycle?> getCycleActif(String groupeId) async {
    final cycles = await getcyClesByGroupe(groupeId);
    for (final cycle in cycles) {
      if (cycle.actif) {
        return cycle;
      }
    }
    return null;
  }

  @override
  Future<void> activateCycle(String groupeId, String nouveauCycleId) async {
    await remoteDatasource.activateCycle(groupeId, nouveauCycleId);
  }


}
