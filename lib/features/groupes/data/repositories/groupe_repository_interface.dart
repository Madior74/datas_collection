
import 'package:datas_collection/features/groupes/data/models/groupe_model.dart';

abstract class IGroupeRepository {
  Future<String> createGroupe(Groupe groupe);
  Future<List<Groupe>> getGroupesByCreateur(String createurId);
  Future<Groupe> getGroupeById(String groupeId);
  Future<void> updateGroupe(Groupe groupe);
  Future<void> deleteGroupe(String groupeId);
}