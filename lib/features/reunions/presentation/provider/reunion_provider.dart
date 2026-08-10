import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:datas_collection/features/reunions/data/models/reunion_model.dart';
import 'package:datas_collection/features/reunions/data/models/type_reunion.dart';
import 'package:datas_collection/features/reunions/data/repositories/reunion_repo_impl.dart';
import 'package:datas_collection/features/user/provider/user_provider.dart';
import 'package:flutter/material.dart';

class ReunionProvider extends ChangeNotifier {
  final ReunionRepoImpl repository;
  final UserProvider userProvider;

  List<ReunionModel> _reunions = [];
  List<ReunionModel> _reunionsByGroupes = [];

  ReunionModel? _reunionModel;
  bool _isLoading = false;
  String? _errorMessage;

  ReunionProvider({required this.repository, required this.userProvider});

  List<ReunionModel> get reunions => _reunions;
  List<ReunionModel> get reunionsByGroupes => _reunionsByGroupes;
  ReunionModel? get reunionModel => _reunionModel;
  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;

  Future<ReunionModel?> createReunion({
    required String groupeId,
    required String cycleId,
    required String nomGroupe,
    required DateTime date,
    required DateTime dateCreationGroupe,
    required bool reponseS4T,
    required bool reponsePRM,
    required bool reponseEduFin,
    required bool reponseAGR,
    required String description,
    required TypeReunion type,
  }) async {
    _setLoading(true);
    _clearError();

    try {
      if (userProvider.userEmail.isEmpty) {
        throw Exception("Utilisateur introvable");
      }
      final newReunion = ReunionModel(
        id: DateTime.now().millisecondsSinceEpoch.toString(),
        groupeId: groupeId,

        cycleId: cycleId,
        nomGroupe: nomGroupe,
        dateCreationGroupe: dateCreationGroupe,
        userEmail: userProvider.userEmail,
        userCluster: userProvider.userCluster,
        type: type,
        date: date,
        description: description,
        createdAt: DateTime.now(),
        reponseS4T: reponseS4T,
        reponsePRM: reponsePRM,
        reponseEduFin: reponseEduFin,
        reponseAGR: reponseAGR,
      );
      await repository.createReunion(groupeId, cycleId, newReunion);
      await loadReunionByGroupe(groupeId, cycleId);
      return newReunion;
    } catch (e) {
      print('Error in createReunion: $e');
      _setError(e.toString());
      return null;
    } finally {
      _setLoading(false);
    }
  }

  // Stream<QuerySnapshot> getReunionsStream() {
  //   if (userProvider.isLoading) {
  //     return const Stream<QuerySnapshot>.empty();
  //   }

  //   final isAdmin = userProvider.isAdmin;
  //   final isEditeur = userProvider.isEditeur;
  //   final _userCluster = userProvider.userCluster;
  //   final _userEmail = userProvider.userEmail;

  //   final Query baseQuery = FirebaseFirestore.instance.collectionGroup(
  //     'reunions',
  //   );

  //   try {
  //     if (isAdmin) {
  //       return baseQuery.snapshots();
  //     } else if (isEditeur) {
  //       if (_userCluster.isEmpty) return const Stream<QuerySnapshot>.empty();
  //       return baseQuery.where('cluster', isEqualTo: _userCluster).snapshots();
  //     } else {
  //       if (_userEmail.isEmpty) return const Stream<QuerySnapshot>.empty();
  //       print('Fetching reunions for user email: $_userEmail');
  //       return baseQuery.where('userEmail', isEqualTo: _userEmail).snapshots();
  //     }
  //   } catch (e) {
  //     print(e.toString());
  //     return const Stream<QuerySnapshot>.empty();
  //   }
  // }

  //Reunion by cycle
  Future<List<ReunionModel>> getAllReunions() async {
    final Query<Map<String, dynamic>> baseQuery = FirebaseFirestore.instance
        .collectionGroup('reunions');
    final isAdmin = userProvider.isAdmin;
    final isEditeur = userProvider.isEditeur;
    final _userCluster = userProvider.userCluster;
    final _userEmail = userProvider.userEmail;
    try {
      Query<Map<String, dynamic>> query = baseQuery;

      if (isAdmin) {
      } else if (isEditeur && _userCluster.isNotEmpty) {
        query = query.where('cluster', isEqualTo: _userCluster);
      } else if (_userEmail.isNotEmpty) {
        query = query.where('userEmail', isEqualTo: _userEmail);
      }

      final snapshot = await query.get();

      _reunions = snapshot.docs.map((doc) {
        final data = doc.data();
        return ReunionModel.fromMap(data, id: doc.id);
      }).toList();
      print("Réunions:$_reunions");
      return _reunions;
    } catch (e) {
      print(e.toString());
      _setError('Erreur lors de la  recupération des reunions: $e');
      return [];
    } finally {
      _setLoading(false);
    }
  }

  //get reunion by groupe
  Future<List<ReunionModel>> getReunionByGroupe(String groupeId) async {
    _setLoading(true);
    _clearError();

    try {
      final reunion = await FirebaseFirestore.instance
          .collectionGroup('reunions')
          .where('groupeId', isEqualTo: groupeId)
          .get();

      return reunion.docs
          .map((doc) => ReunionModel.fromMap(doc.data()))
          .toList();
    } catch (e) {
      _setError(e.toString());
      return [];
    } finally {
      _setLoading(false);
    }
  }

  // Reunions by groupe
  Future<void> loadReunionByGroupe(String groupeId, String cycleId) async {
    _setLoading(true);
    _clearError();

    try {
      _reunionsByGroupes = await repository.getReunionsByGroupe(
        groupeId,
        cycleId,
      );
      notifyListeners();
    } catch (e) {
      _setError(e.toString());
    } finally {
      _setLoading(false);
    }
  }

  //load reunion  By id
  Future<void> loadReunionById(
    String groupeId,
    String cycleId,

    String reunionId,
  ) async {
    _setLoading(true);
    _clearError();

    try {
      _reunionModel = await repository.getReunionById(
        groupeId,
        cycleId,
        reunionId,
      );
      notifyListeners();
    } catch (e) {
      _setError(e.toString());
    } finally {
      _setLoading(false);
    }
  }

  //Count nombre de reunions by groupe
  Future<int> countReunionByGroupe(String groupeId) async {
    try {
      final listReunions = await FirebaseFirestore.instance
          .collectionGroup('reunions')
          .where('groupeId', isEqualTo: groupeId)
          .get();
      return listReunions.docs.length;
    } catch (e) {
      _setError(e.toString());
      print("Erreur lors du décompte des réunions $e");
      return 0;
    }
  }

  //delete reunion
  Future<bool> deleteReunion(
    String groupeId,
    String cycleId,
    String reunionId,
  ) async {
    _setLoading(true);
    _clearError();

    try {
      await repository.deleteReunion(groupeId, cycleId, reunionId);
      return true;
    } catch (e) {
      print("Erreur lors de la suppression de la réunion $e");
      _setError(e.toString());
      return false;
    } finally {
      _setLoading(false);
    }
  }

  void _setLoading(bool loading) {
    _isLoading = loading;
    notifyListeners();
  }

  void _setError(String message) {
    _errorMessage = message;
    notifyListeners();
  }

  void _clearError() {
    _errorMessage = null;
  }
}
