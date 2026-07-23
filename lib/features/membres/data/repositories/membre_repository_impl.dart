import 'package:datas_collection/features/membres/data/datasources/membre_remote_datasource.dart';
import 'package:datas_collection/features/membres/data/models/membre_model.dart';
import 'package:datas_collection/features/membres/data/repositories/membre_repository_interface.dart';

class MembreRepositoryImpl implements IMembreRepository {
  final MembreRemoteDatasource remoteDataSource;

  MembreRepositoryImpl({required this.remoteDataSource});

  @override
  Future<void> createMembre(
    String groupeId,
    String cycleId,
    MembreModel membre,
  ) async {
    return await remoteDataSource.addMembre(groupeId, cycleId, membre);
  }

  @override
  Future<void> deleteMembre(
    String groupeId,
    String cycleId,
    String membreId,
  ) async {
    await remoteDataSource.deleteMembre(groupeId, cycleId, membreId);
  }

  @override
  Future<List<MembreModel>> getMembresByGroupe(
    String groupeId,
    String cycleId,
  ) async {
    return await remoteDataSource.getMembresByGroupe(groupeId, cycleId);
  }

  @override
  Future<void> updateMembre(MembreModel membre) {
    throw UnimplementedError();
  }

  @override
  Future<MembreModel?> getMembreById(
    String groupeId,
    String cycleId,
    String membreId,
  ) async {
    final doc = await remoteDataSource.getMembreById(
      groupeId,
      cycleId,
      membreId,
    );

    if (!doc.exists) return null;

    return MembreModel.fromMap(doc.data()!);
  }
}
