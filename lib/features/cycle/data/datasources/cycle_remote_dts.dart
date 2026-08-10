import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:datas_collection/features/cycle/data/datasources/cycle_firestore_dts.dart';
import 'package:datas_collection/features/cycle/data/models/cycle_model.dart';

class CycleRemoteDts {
  final CycleFirestoreDts datasource;

  CycleRemoteDts({required this.datasource});

  CollectionReference cycleRef(String groupeId) {
    return datasource.cycleRef(groupeId);
  }

  Future<void> createCycle(String groupeId, Cycle cycle) async {
    await datasource.cycleRef(groupeId).doc(cycle.id).set(cycle.toMap());
  }

  Future<List<Cycle>> getCyclesByGroupe(String groupeId) async {
    final snapshot = await datasource.cycleRef(groupeId).get();
    return snapshot.docs.map((doc) => Cycle.fromMap(doc.data())).toList();
  }

  Future<void> activateCycle(String groupeId, String nouveauCycleId) async {
    final firestore = FirebaseFirestore.instance;
    final cyclesRef = datasource.cycleRef(groupeId);
    final snapshot = await cyclesRef.get();
    final cycles = snapshot.docs;

    await firestore.runTransaction((transaction) async {
      for (final doc in cycles) {
        final isNouveau = doc.id == nouveauCycleId;
        transaction.update(doc.reference, {'actif': isNouveau});
      }
    });
  }
}
