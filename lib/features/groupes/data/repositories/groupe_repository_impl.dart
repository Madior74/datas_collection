import 'package:datas_collection/features/groupes/data/datasources/groupe_remote_datasource.dart';
import 'package:datas_collection/features/groupes/data/models/groupe_model.dart';
import 'package:datas_collection/features/groupes/data/repositories/groupe_repository_interface.dart';



class GroupeRepositoryImpl implements IGroupeRepository {
  final GroupeRemoteDataSource remoteDataSource;

  GroupeRepositoryImpl({required this.remoteDataSource});

  @override
  Future<String> createGroupe(Groupe groupe) async {
    return await remoteDataSource.createGroupe(groupe);
  }

  @override
  Future<List<Groupe>> getGroupesByCreateur(String createurId) async {
    return await remoteDataSource.getGroupesByCreateur(createurId);
  }

  @override
  Future<Groupe> getGroupeById(String groupeId) async {
    return await remoteDataSource.getGroupeById(groupeId);
  }

  @override
  Future<void> updateGroupe(Groupe groupe) async {
    await remoteDataSource.updateGroupe(groupe);
  }

  @override
  Future<void> deleteGroupe(String groupeId) async {
    await remoteDataSource.deleteGroupe(groupeId);
  }
}