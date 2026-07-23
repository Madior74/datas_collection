import 'package:datas_collection/features/fond_soecial/data/datasources/fond_social_remote_dts.dart';
import 'package:datas_collection/features/fond_soecial/data/models/fond_special_model.dart';
import 'package:datas_collection/features/fond_soecial/data/repositories/fond_social_repo.dart';

class FondSocialRepositoryImpl implements IFondSocialRepository {
  final FondSocialRemoteDatasource remoteDatasource;

  FondSocialRepositoryImpl({required this.remoteDatasource});

  @override
  Future<FondSocial> createFond(
    String groupeId,
    String cycleId,
    FondSocial fond,
  ) {
    return remoteDatasource.createFond(groupeId, cycleId, fond);
  }

  @override
  Future<void> deleteFond(String groupeId, String fondId, String cycleId) {
    return remoteDatasource.deleteFond(groupeId, fondId, cycleId);
  }

  @override
  Future<List<FondSocial>> getFondsByGroupe(String groupeId, String cycleId) {
    return remoteDatasource.getFondsByGroupe(groupeId, cycleId);
  }

  @override
  Future<List<FondSocial>> getFondsObligatoires(
    String groupeId,
    String cycleId,
  ) {
    return remoteDatasource.getFondsObligatoires(groupeId, cycleId);
  }

  @override
  Future<void> updateFond(
    String groupeId,
    String fondId,
    String cycleId,
    Map<String, dynamic> data,
  ) {
    return remoteDatasource.updateFond(groupeId, fondId, cycleId, data);
  }

  @override
  Future<List<FondSocial>> getAllFonds({
    String? cluster,
    String? email,
  }) {
    return remoteDatasource.getAllFonds(cluster: cluster, email: email);
  }


}
