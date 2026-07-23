import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:datas_collection/core/exceptions/app_exceptions.dart';
import 'package:datas_collection/features/groupes/data/models/regles_model.dart';
import 'package:datas_collection/features/groupes/data/repositories/groupe_repository_impl.dart';
import 'package:datas_collection/features/user/provider/user_provider.dart';
import 'package:flutter/material.dart';
import '../../data/models/groupe_model.dart';

class GroupeProvider extends ChangeNotifier {
  final GroupeRepositoryImpl repository;
  final UserProvider? userProvider;

  List<Groupe> _groupes = [];
  Groupe? _groupeActuel;
  bool _isLoading = false;
  String? _errorMessage;

  GroupeProvider({required this.repository, this.userProvider});

  List<Groupe> get groupes => _groupes;
  Groupe? get groupeActuel => _groupeActuel;
  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;

  Future<bool> createGroupe({
    required String nom,
    required String village,
    required String commune,
    required String departement,
    required String cluster,
    required String creatorId,
    required String createurNom,
    required String userEmail,
    required String nomPresident,
    required String telephonePresident,
    required String nomSecretaire,
    required String telephoneSecretaire,
    required Regles regles,
  }) async {
    _setLoading(true);
    _clearError();

    try {
      print('Création du groupe...');

      final groupe = Groupe(
        id: DateTime.now().millisecondsSinceEpoch.toString(),
        nom: nom,
        village: village,
        commune: commune,
        email: userEmail,
        departement: departement,
        cluster: cluster,
        creatorId: creatorId,
        regles: regles,
        createurNom: createurNom,
        nomPresident: nomPresident,
        telephonePresident: telephonePresident,
        nomSecretaire: nomSecretaire,
        telephoneSecretaire: telephoneSecretaire,
        dateCreation: DateTime.now(),
      );
      print('Groupe créé, appel repository...');

      await repository.createGroupe(groupe);
      await getAllGroupes();
      print('Repository OK, chargement des groupes...');

      return true;
    } on DuplicateException catch (e) {
      _setError(e.message);
      return false;
    } catch (e) {
      _setError('Erreur lors de la création du groupe: $e');
      return false;
    } finally {
      _setLoading(false);
    }
  }

  //get All groupe
  Future<List<Groupe>> getAllGroupes() async {
    final currentUserProvider = userProvider;

    if (currentUserProvider == null) {
      _setError('Utilisateur introuvable');
      return [];
    }

    if (currentUserProvider.isLoading ||
        currentUserProvider.userEmail.isEmpty) {
      await currentUserProvider.loadUserData();
    }

    if (currentUserProvider.userEmail.isEmpty) {
      _setError('Profil utilisateur non encore chargé');
      return [];
    }

    _setLoading(true);
    _clearError();
    try {
      Query<Map<String, dynamic>> baseQuery = FirebaseFirestore.instance
          .collection('groupes');
      if (currentUserProvider.isAdmin) {
      } else if (currentUserProvider.isEditeur) {
        if (currentUserProvider.userCluster.isEmpty) {
          _setError('Aucun cluster assigné à cet utilisateur');
          return [];
        }
        baseQuery = baseQuery.where(
          'cluster',
          isEqualTo: currentUserProvider.userCluster,
        );
      } else {
        baseQuery = baseQuery.where(
          'email',
          isEqualTo: currentUserProvider.userEmail,
        );
      }

      final snapshot = await baseQuery.get();

      _groupes = snapshot.docs.map((doc) {
        final data = doc.data();
        return Groupe.fromMap(data, id: doc.id);
      }).toList();
      notifyListeners();
      return _groupes;  
    } catch (e) {
      _setError('Erreur lors de la récupération des groupes: $e');
      return [];
    } finally {
      _setLoading(false);
    }
  }

  // Future<void> loadGroupesByCreateur(String creatorId) async {
  //   _setLoading(true);
  //   _clearError();

  //   try {
  //     _groupes = await repository.getGroupesByCreateur(creatorId);
  //     notifyListeners();
  //   } catch (e) {
  //     _setError(e.toString());
  //   } finally {
  //     _setLoading(false);
  //   }
  // }
  //

  Future<void> loadGroupeById(String groupeId) async {
    _setLoading(true);
    _clearError();

    try {
      _groupeActuel = await repository.getGroupeById(groupeId);
      notifyListeners();
    } catch (e) {
      _setError(e.toString());
    } finally {
      _setLoading(false);
    }
  }

  Future<bool> updateGroupe(Groupe groupe) async {
    _setLoading(true);
    _clearError();

    try {
      await repository.updateGroupe(groupe);
      await getAllGroupes();
      return true;
    } catch (e) {
      _setError(e.toString());
      return false;
    } finally {
      _setLoading(false);
    }
  }

  Future<bool> deleteGroupe(String groupeId, String creatorId) async {
    _setLoading(true);
    _clearError();

    try {
      await repository.deleteGroupe(groupeId);
      await getAllGroupes();
      return true;
    } catch (e) {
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
