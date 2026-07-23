import 'package:datas_collection/features/cotisation_fonds/data/models/cotisation_fond.dart';

abstract class ICotisationFondsRepo {
  Future<List<CotisationFond>> genererCotisationsReunion({
    required String groupeId,
    required String reunionId,
    required String cycleId,
    required List<String> membresIds,
  });

  Future<List<CotisationFond>> getCotisationsByReunion(
    String groupeId,
    String reunionId,
    String cycleId,
  );

  Future<List<CotisationFond>> getCotisationsByFondEtCycle({
    required String groupeId,
    required String fondId,
    required String cycleId,
  });

  Future<void> updateCotisationStatus({
    required String groupeId,
    required String reunionId,
    required String cycleId,
    required String cotisationId,
    required String status,
    String? motif,
  });
}
