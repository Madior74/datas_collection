import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:datas_collection/features/authentication/model/role.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';

class UserProvider extends ChangeNotifier {
  String _userRole = 'utilisateur';
  String _userCluster = '';
  String _userEmail = '';
  bool _isLoading = true;
  Map<String, dynamic>? _userData;
  TypeRole _typeRole = TypeRole.utilisateur;

  // Getters
  String get userRole => _userRole;
  String get userCluster => _userCluster;
  String get userEmail => _userEmail;
  bool get isLoading => _isLoading;
  Map<String, dynamic>? get userData => _userData;
  TypeRole get typeRole => _typeRole;

  bool get isAdmin => _userRole == 'admin';
  bool get isEditeur => _userRole == 'editeur';
  bool get isUtilisateur => _userRole == 'utilisateur';

  Future<void> loadUserData() async {
    _isLoading = true;
    notifyListeners();

    try {
      final user = await FirebaseAuth.instance.authStateChanges().first;

      if (user == null) return;

      final doc = await FirebaseFirestore.instance
          .collection('users')
          .doc(user.uid)
          .get()
          .timeout(
            const Duration(seconds: 10),
            onTimeout: () => throw Exception('Timeout Firestore get()'),
          );

      _userEmail = user.email ?? '';

      if (doc.exists && doc.data() != null) {
        _userData = doc.data()!;
        _userData!['uid'] = user.uid;
        _userCluster = _userData!['cluster'] ?? '';
        _userEmail = _userData!['email'] ?? _userEmail;

        final roleStr = _userData!['role'] ?? 'utilisateur';
        _userRole = roleStr;
        _typeRole = TypeRole.values.firstWhere(
          (r) => r.name == roleStr,
          orElse: () => TypeRole.utilisateur,
        );
      } else {
        debugPrint(
          'Profil Firestore introuvable pour uid=${user.uid}, '
          'fallback sur Firebase Auth',
        );
        _userData = {
          'uid': user.uid,
          'email': _userEmail,
          'nom': user.displayName ?? '',
          'cluster': '',
          'role': 'utilisateur',
        };
        _userCluster = '';
        _userRole = 'utilisateur';
        _typeRole = TypeRole.utilisateur;
      }
    } catch (e) {
      debugPrint('Erreur loadUserData: $e');
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  void updateUserData({String? role, String? cluster, String? email}) {
    if (role != null) _userRole = role;
    if (cluster != null) _userCluster = cluster;
    if (email != null) _userEmail = email;
    notifyListeners();
  }

  Stream<QuerySnapshot> getGroupesStream() {
    final Query baseQuery = FirebaseFirestore.instance.collection('groupes');

    if (isAdmin) {
      return baseQuery.snapshots();
    } else if (isEditeur) {
      if (_userCluster.isEmpty) return const Stream<QuerySnapshot>.empty();
      return baseQuery.where('cluster', isEqualTo: _userCluster).snapshots();
    } else {
      if (_userEmail.isEmpty) return const Stream<QuerySnapshot>.empty();
      return baseQuery.where('email', isEqualTo: _userEmail).snapshots();
    }
  }

  Stream<QuerySnapshot> getUsersStream() {
    final Query baseQuery = FirebaseFirestore.instance.collection('users');

    if (isAdmin) {
      return baseQuery.snapshots();
    } else if (isEditeur) {
      if (_userCluster.isEmpty) return const Stream<QuerySnapshot>.empty();
      return baseQuery.where('cluster', isEqualTo: _userCluster).snapshots();
    }
    return const Stream<QuerySnapshot>.empty();
  }

  Stream<List<Map<String, dynamic>>> getClustersStream() {
    if (isUtilisateur) return Stream.value([]);

    final Query baseQuery = FirebaseFirestore.instance.collection('groupes');
    final Stream<QuerySnapshot> source;

    if (isAdmin) {
      source = baseQuery.snapshots();
    } else if (isEditeur && _userCluster.isNotEmpty) {
      source = baseQuery.where('cluster', isEqualTo: _userCluster).snapshots();
    } else {
      return Stream.value([]);
    }

    return source.map(_processClusters);
  }

  Stream<QuerySnapshot> getGroupesByClusterStream(String cluster) {
    if (isAdmin) {
      return FirebaseFirestore.instance
          .collection('groupes')
          .where('cluster', isEqualTo: cluster)
          .snapshots();
    } else if (isEditeur && _userCluster == cluster) {
      return FirebaseFirestore.instance
          .collection('groupes')
          .where('cluster', isEqualTo: cluster)
          .snapshots();
    }
    return const Stream<QuerySnapshot>.empty();
  }

  Stream<QuerySnapshot> getGroupesByEmailStream(String email) {
    if (email.isEmpty) return const Stream<QuerySnapshot>.empty();

    final Query baseQuery = FirebaseFirestore.instance
        .collection('groupes')
        .where('email', isEqualTo: email);

    if (isAdmin) {
      return baseQuery.snapshots();
    } else if (isEditeur) {
      if (_userCluster.isEmpty) {
        return FirebaseFirestore.instance
            .collection('groupes')
            .limit(0)
            .snapshots();
      }
      return baseQuery.snapshots();
    }
    return FirebaseFirestore.instance
        .collection('groupes')
        .limit(0)
        .snapshots();
  }

  Future<void> logout() async {
    try {
      await FirebaseAuth.instance.signOut();
      _userRole = 'utilisateur';
      _userCluster = '';
      _userEmail = '';
      _isLoading = true;
      _userData = null;
      _typeRole = TypeRole.utilisateur;
      notifyListeners();
    } catch (e) {
      debugPrint('Erreur logout: $e');
    }
  }

  List<Map<String, dynamic>> _processClusters(QuerySnapshot snapshot) {
    final Map<String, int> clusterCounts = {};

    for (final doc in snapshot.docs) {
      final String cluster = doc['cluster'] ?? 'Non défini';
      clusterCounts[cluster] = (clusterCounts[cluster] ?? 0) + 1;
    }

    final List<Map<String, dynamic>> clusters = clusterCounts.entries
        .map((entry) => {'cluster': entry.key, 'nombreGroupes': entry.value})
        .toList();

    clusters.sort((a, b) => b['nombreGroupes'].compareTo(a['nombreGroupes']));

    return clusters;
  }
}
