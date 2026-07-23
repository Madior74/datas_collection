import 'package:datas_collection/features/cotisation_fonds/data/datasources/cotisation_fonds_remote_dts.dart';
import 'package:datas_collection/features/cotisation_fonds/data/models/cotisation_fond.dart';
import 'package:datas_collection/features/cotisation_fonds/data/repositories/cotisation_fonds_repo.dart';

class CotisationFondsRepoImpl implements ICotisationFondsRepo {
  final CotisationFondsRemoteDts remoteDatasource;

  CotisationFondsRepoImpl({required this.remoteDatasource});

  @override
  Future<List<CotisationFond>> genererCotisationsReunion({
    required String groupeId,
    required String reunionId,
    required String cycleId,
    required List<String> membresIds,
  }) {
    return remoteDatasource.genererCotisationsReunion(
      groupeId: groupeId,
      cycleId: cycleId,
      reunionId: reunionId,
      membresIds: membresIds,
    );
  }

  @override
  Future<List<CotisationFond>> getCotisationsByReunion(
    String groupeId,
    String cycleId,
    String reunionId,
  ) {
    return remoteDatasource.getCotisationsByReunion(
      groupeId,
      cycleId,
      reunionId,
    );
  }

  @override
  Future<List<CotisationFond>> getCotisationsByFondEtCycle({
    required String groupeId,
    required String cycleId,

    required String fondId,
  }) {
    return remoteDatasource.getCotisationsByFondEtCycle(
      groupeId: groupeId,

      cycleId: cycleId,
      fondId: fondId,
    );
  }

  @override
  Future<void> updateCotisationStatus({
    required String groupeId,
    required String reunionId,
    required String cycleId,
    required String cotisationId,
    required String status,
    String? motif,
  }) {
    return remoteDatasource.updateCotisationStatus(
      groupeId: groupeId,
      reunionId: reunionId,
      cycleId: cycleId,
      cotisationId: cotisationId,
      status: status,
      motif: motif,
    );
  }
}
