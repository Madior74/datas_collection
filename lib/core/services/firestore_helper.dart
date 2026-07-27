import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:logger/logger.dart';

class FirestoreHelper {
  static final FirestoreHelper instance = FirestoreHelper._init();

  FirestoreHelper._init();
  final logger = Logger();

  // Firebase: Ajouter un groupe

  Future<void> insertGroupe(Map<String, dynamic> groupe) async {
    await FirebaseFirestore.instance.collection('groupes').add(groupe);
  }

  // Get
  // Future<List<DocumentSnapshot<Object?>>> getAllGroupes() async {
  //   QuerySnapshot<Object?> snapshot =
  //       await FirebaseFirestore.instance.collection("groupes").get();
  //   return snapshot.docs; // Return the list of documents
  // }

  // Update
  Future<void> updateGroupeDetails(
      String id, Map<String, dynamic> updateInfo) async {
    try {
      DocumentReference docRef =
          FirebaseFirestore.instance.collection('groupes').doc(id);
      DocumentSnapshot docSnapshot = await docRef.get();

      if (docSnapshot.exists) {
        await docRef.update(updateInfo);
      } else {
        print("Document does not exist");
      }
    } catch (e) {
      print("Error updating document: $e");
    }
  }

  // delete
  Future<void> deleteGroupe(String id) async {
    return await FirebaseFirestore.instance
        .collection("groupes")
        .doc(id)
        .delete();
  }

  // Supprimer toutes les réunions liées à un groupe
  Future<void> deleteReunionsByGroupeId(String groupeId) async {
    try {
      final QuerySnapshot reunionsSnapshot = await FirebaseFirestore.instance
          .collection('reunions')
          .where('groupeId', isEqualTo: groupeId)
          .get();

      if (reunionsSnapshot.docs.isEmpty) return;

      WriteBatch batch = FirebaseFirestore.instance.batch();
      for (final doc in reunionsSnapshot.docs) {
        batch.delete(doc.reference);
      }

      await batch.commit();
    } catch (e) {
      logger.e("Erreur lors de la suppression des réunions du groupe $groupeId", error: e);
    }
  }

// Gestion des cotisation
  // Firebase: Ajouter une cotisation
  // DatabaseHelper class

  Future<Map<String, Map<String, dynamic>>> getEpargneParMois(
      String groupeId) async {
    Map<String, Map<String, dynamic>> epargneParMois = {};

    try {
      QuerySnapshot snapshot = await FirebaseFirestore.instance
          .collection('reunions')
          .where('groupeId', isEqualTo: groupeId)
          .get();

      for (var doc in snapshot.docs) {
        String mois = doc['mois']; // Assurez-vous que ce champ existe
        double montantEpargne = doc['valeurEpargne'] ?? 0.0;

        epargneParMois[mois] = {
          'dernierMontantEpargne': montantEpargne,
          'totalEpargne':
              (epargneParMois[mois]?['totalEpargne'] ?? 0.0) + montantEpargne,
          'derniereDateReunion':
              doc['dateReunion'], // Assurez-vous que ce champ existe
        };
      }
    } catch (e) {
      print("Erreur lors de la récupération des épargnes par mois: $e");
    }

    return epargneParMois;
  }

  //Total epargnes pour tous les groupes d'un mme createur - OPTIMISÉ
  Future<double> getTotalEpargneByCluster(String userCluster) async {
    try {
      QuerySnapshot groupesSnapshot = await FirebaseFirestore.instance
          .collection('groupes')
          .where('cluster', isEqualTo: userCluster)
          .get();

      print("Nombre de groupes trouvés: ${groupesSnapshot.docs.length}");

      double totalEpargne = 0.0;

      // Calcul direct à partir du champ valeurEpargnes des groupes
      for (var groupeDoc in groupesSnapshot.docs) {
        double valeurEpargnes = (groupeDoc['valeurEpargnes'] ?? 0).toDouble();
        totalEpargne += valeurEpargnes;
        print("Groupe ${groupeDoc['nom']}: $valeurEpargnes");
      }

      print("Total des épargnes calculé: $totalEpargne");
      return totalEpargne;
    } catch (e) {
      print("Erreur lors du calcul de la somme des épargnes: $e");
      return 0.0;
    }
  }

  // Méthode alternative pour calculer le total depuis les réunions (si nécessaire)
  Future<double> getTotalEpargneFromReunions(String userCluster) async {
    try {
      // Récupérer tous les groupes du cluster
      QuerySnapshot groupesSnapshot = await FirebaseFirestore.instance
          .collection('groupes')
          .where('cluster', isEqualTo: userCluster)
          .get();

      List<String> groupeIds = groupesSnapshot.docs.map((doc) => doc.id).toList();

      if (groupeIds.isEmpty) return 0.0;

      // Récupérer toutes les réunions pour ces groupes en une seule requête
      QuerySnapshot reunionsSnapshot = await FirebaseFirestore.instance
          .collection('reunions')
          .where('groupeId', whereIn: groupeIds)
          .get();

      double totalEpargne = 0.0;
      for (var reunionDoc in reunionsSnapshot.docs) {
        double valeurEpargne = (reunionDoc['valeurEpargne'] ?? 0).toDouble();
        totalEpargne += valeurEpargne;
      }

      print("Total des épargnes depuis les réunions: $totalEpargne");
      return totalEpargne;
    } catch (e) {
      print("Erreur lors du calcul de la somme des épargnes depuis les réunions: $e");
      return 0.0;
    }
  }

// Nombre de groupes
  Future<int> getGroupeCount(String userCluster) async {
    try {
      QuerySnapshot snapshot = await FirebaseFirestore.instance
          .collection("groupes")
          .where('cluster', isEqualTo: userCluster)
          .get();
      print("Nombre de groupes: ${snapshot.docs.length}"); // Debugging
      return snapshot.docs.length;
    } catch (e) {
      print("Error getting group count: $e");
      return 0;
    }
  }

  // Firebase: Supprimer les cotisations d'un groupe

  // Méthode auxiliaire pour formater le mois
  String formatMonth(int month) {
    const months = [
      "Janvier",
      "Février",
      "Mars",
      "Avril",
      "Mai",
      "Juin",
      "Juillet",
      "Août",
      "Septembre",
      "Octobre",
      "Novembre",
      "Décembre"
    ];
    return month > 0 && month <= 12 ? months[month - 1] : "Inconnu";
  }

  //

  ///Utilisateurs
  //Create
  Future addUtilisateusDetails(
      Map<String, dynamic> UtilisateusIfoMap, String id) async {
    return await FirebaseFirestore.instance
        .collection("Utilisateus")
        .doc(id)
        .set(UtilisateusIfoMap);
  }

//Get
  Future<Stream<QuerySnapshot>> getWmployeeDetails() async {
    return FirebaseFirestore.instance.collection("Utilisateus").snapshots();
  }

//Update
  Future updateUtilisateusDetails(
      String id, Map<String, dynamic> updateInfo) async {
    return await FirebaseFirestore.instance
        .collection("Utilisateus")
        .doc(id)
        .update(updateInfo);
  }

  //delete
  Future<void> deleteUtilisateusDetails(String id) async {
    return await FirebaseFirestore.instance
        .collection("Utilisateus")
        .doc(id)
        .delete();
  }

  //_________________________
  //Nombre de membre du groupe actuel
  Future<int> getNombreDeMembres(String groupeId) async {
    try {
      // Récupérer le document du groupe spécifique par son ID
      DocumentSnapshot groupeSnapshot = await FirebaseFirestore.instance
          .collection('groupes')
          .doc(groupeId)
          .get();

      // Vérifier si le document existe
      if (groupeSnapshot.exists) {
        // Récupérer la valeur de 'nombreDeMembres'
        int nombreDeMembres = groupeSnapshot['nombreDeMembres'];
        return nombreDeMembres;
      } else {
        print("Le groupe avec l'ID $groupeId n'existe pas.");
        return 0; // Retourner 0 si le groupe n'existe pas
      }
    } catch (e) {
      print("Erreur lors de la récupération du nombre de membres: $e");
      return 0; // Retourner 0 en cas d'erreur
    }
  }

  //   // Firebase: Supprimer les cotisations d'un groupe
  Future<void> deleteCotisationsByGroupeId(String groupeId) async {
    try {
      final QuerySnapshot cotisationsSnapshot = await FirebaseFirestore.instance
          .collection('cotisations')
          .where('groupe_id', isEqualTo: groupeId)
          .get();

      for (DocumentSnapshot doc in cotisationsSnapshot.docs) {
        await FirebaseFirestore.instance
            .collection('cotisations')
            .doc(doc.id)
            .delete();
      }
    } catch (e) {
       throw Exception("Erreur lors de la suppression des cotisations: $e");
    }
  }

  // Méthode pour initialiser le champ valeurEpargnes pour les groupes existants
  Future<void> initializeValeurEpargnesForExistingGroups() async {
    try {
      // Récupérer tous les groupes qui n'ont pas le champ valeurEpargnes
      QuerySnapshot groupesSnapshot = await FirebaseFirestore.instance
          .collection('groupes')
          .where('valeurEpargnes', isNull: true)
          .get();

      print("Groupes à initialiser: ${groupesSnapshot.docs.length}");

      for (var groupeDoc in groupesSnapshot.docs) {
        String groupeId = groupeDoc.id;
        
        // Calculer le total des épargnes depuis les réunions
        QuerySnapshot reunionsSnapshot = await FirebaseFirestore.instance
            .collection('reunions')
            .where('groupeId', isEqualTo: groupeId)
            .get();

        double totalEpargnes = 0.0;
        for (var reunionDoc in reunionsSnapshot.docs) {
          double valeurEpargne = (reunionDoc['valeurEpargne'] ?? 0).toDouble();
          totalEpargnes += valeurEpargne;
        }

        // Mettre à jour le groupe avec le total calculé
        await FirebaseFirestore.instance
            .collection('groupes')
            .doc(groupeId)
            .update({
          'valeurEpargnes': totalEpargnes,
        });

        print("Groupe $groupeId initialisé avec valeurEpargnes: $totalEpargnes");
      }
    } catch (e) {
    throw Exception("Erreur lors de l'initialisation des valeurEpargnes: $e");
    }
  }
}

