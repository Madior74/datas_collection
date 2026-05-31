import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:datas_collection/features/groupes/detail_groupe.dart';
import 'package:datas_collection/features/groupes/nouveau_groupe.dart';
import 'package:datas_collection/Services/FirestoreHelper.dart';
import 'package:datas_collection/Widgets/bottom_navigation.dart';
import 'package:datas_collection/Widgets/groupe_card.dart';
import 'package:datas_collection/theme/colors.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:flutter_svg/svg.dart';

class GroupesScreen extends StatefulWidget {
  const GroupesScreen({super.key});

  @override
  _GroupesScreenState createState() => _GroupesScreenState();
}

class _GroupesScreenState extends State<GroupesScreen> {
  // Variables globales
  String userRole = 'utilisateur';
  String userCluster = '';
  String userEmail = '';
  Stream<QuerySnapshot>? GroupeStream;
  @override
  void initState() {
    super.initState();
    fetchUserData();
  }

  void fetchUserData() async {
    User? currentUser = FirebaseAuth.instance.currentUser;

    if (currentUser != null) {
      var userData = await FirebaseFirestore.instance
          .collection('users')
          .doc(currentUser.uid)
          .get();

      setState(() {
        userRole = userData['role'] ?? 'utilisateur';
        userCluster = userData['cluster'] ?? "";
        userEmail = userData['email'] ?? currentUser.email ?? "";
        print("Rôle: $userRole, Cluster: $userCluster, Email: $userEmail");
      });

      fetchDta();
    } else {
      print("Utilisateur non connecté.");
    }
  }

  void fetchDta() {
    Query baseQuery = FirebaseFirestore.instance.collection('groupes');

    if (userRole == 'admin') {
      // Admin: pas de filtre, tous les groupes
      GroupeStream = baseQuery.snapshots();
      print("Filtre ADMIN: affichage de tous les groupes");
    } else if (userRole == 'editeur') {
      // Éditeur: groupes du même cluster
      if (userCluster.isNotEmpty) {
        GroupeStream = baseQuery
            .where('cluster', isEqualTo: userCluster)
            .snapshots();
        print("Filtre EDITEUR: groupes du cluster $userCluster");
      } else {
        print("Erreur: userCluster vide pour l'éditeur");
        GroupeStream = const Stream<QuerySnapshot>.empty();
      }
    } else if (userRole == 'utilisateur') {
      // Utilisateur: groupes correspondant à son email
      if (userEmail.isNotEmpty) {
        GroupeStream = baseQuery
            .where('email', isEqualTo: userEmail)
            .snapshots();
        print("Filtre UTILISATEUR: groupes pour l'email $userEmail");
      } else {
        print("Erreur: userEmail vide pour l'utilisateur");
        GroupeStream = const Stream<QuerySnapshot>.empty();
      }
    } else {
      // Rôle inconnu
      print("Rôle inconnu: $userRole");
      GroupeStream = const Stream<QuerySnapshot>.empty();
    }
  }

  //Fonction de conversion de l'age du groupe
  String formatDuration(DateTime date) {
    final now = DateTime.now();
    final difference = now.difference(date);

    int years = (difference.inDays / 365).floor();
    int months = ((difference.inDays % 365) / 30).floor();
    int days = (difference.inDays % 30);

    String result = '';
    if (years > 0) result += '$years an${years > 1 ? 's' : ''} ';
    if (months > 0) result += '$months moi${months > 1 ? 's' : ''} ';
    if (days > 0) result += '$days jour${days > 1 ? 's' : ''}';

    return result.trim();
  }

  @override
  void dispose() {
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      floatingActionButton: FloatingActionButton(
        backgroundColor: accentColor,
        child: Icon(Icons.add, color: Colors.white),
        onPressed: () {
          Navigator.push(
            context,
            MaterialPageRoute(builder: (context) => NouveauGroupe()),
          );
        },
      ),
      appBar: AppBar(
        iconTheme: const IconThemeData(color: Colors.white),
        centerTitle: true,
        backgroundColor: primaryColor,
        title: const Text(
          'Liste des groupes',
          style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
        ),
      ),
      bottomNavigationBar: BottomNav(indexSelection: 1),

      body: Container(
        margin: const EdgeInsets.only(left: 10, right: 20, top: 20),
        child: Column(children: [Expanded(child: allGroupe())]),
      ),
    );
  }

  Widget allGroupe() {
    return StreamBuilder<QuerySnapshot>(
      stream: GroupeStream,
      builder: (context, AsyncSnapshot<QuerySnapshot> snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Center(child: CircularProgressIndicator());
        } else if (snapshot.hasError) {
          return Center(child: Text('Erreur: ${snapshot.error}'));
        } else if (!snapshot.hasData || snapshot.data!.docs.isEmpty) {
          return Center(
            child: Column(
              children: [
                SvgPicture.asset("assets/images/sorry.svg"),
                Text(
                  "Aucun Groupe Trouvé",
                  style: TextStyle(fontStyle: FontStyle.italic),
                ),
              ],
            ),
          );
        } else {
          return ListView.builder(
            itemCount: snapshot.data!.docs.length,
            itemBuilder: (context, index) {
              DocumentSnapshot ds = snapshot.data!.docs[index];
              // Récupérer la date de création
              DateTime dateCreation = DateTime.parse(ds["dateCreation"]);
              print("Age du groupe");
              print(ds["dateCreation"]);
              String ageGroupe = formatDuration(dateCreation);
              print(ageGroupe);

              return Container(
                padding: const EdgeInsets.symmetric(vertical: 10),
                child: GestureDetector(
                  onTap: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (context) => DetailGroupe(groupId: ds.id),
                      ),
                    ).then((result) {
                      if (mounted && result == true) {
                        setState(() {});
                      }
                    });
                  },
                  child: GroupeCard(
                    deleteButton: () {
                      showDialog(
                        context: context,
                        builder: (context) => AlertDialog(
                          title: const Text("Confirmer la suppression"),
                          content: const Text(
                            "Êtes-vous sûr de vouloir supprimer ce groupe ?",
                          ),
                          actions: [
                            TextButton(
                              onPressed: () {
                                Navigator.of(
                                  context,
                                ).pop(); // Fermer le dialogue
                              },
                              child: const Text("Annuler"),
                            ),
                            TextButton(
                              onPressed: () async {
                                try {
                                  // Supprimer d'abord toutes les réunions liées à ce groupe
                                  await FirestoreHelper.instance
                                      .deleteReunionsByGroupeId(ds.id);

                                  // Puis supprimer le groupe lui-même
                                  await FirestoreHelper.instance.deleteGroupe(
                                    ds.id,
                                  );
                                  if (mounted) {
                                    setState(() {});
                                  }
                                  ScaffoldMessenger.of(context).showSnackBar(
                                    const SnackBar(
                                      content: Text(
                                        "Groupe supprimé avec succès",
                                      ),
                                    ),
                                  );
                                } catch (e) {
                                  ScaffoldMessenger.of(context).showSnackBar(
                                    SnackBar(
                                      content: Text(
                                        "Erreur lors de la suppression: $e",
                                      ),
                                    ),
                                  );
                                }

                                Navigator.of(context).pop();
                              },
                              child: Text(
                                "Supprimer",
                                style: TextStyle(color: myredColor),
                              ),
                            ),
                          ],
                        ),
                      );
                    },
                    village: ds["village"],
                    type1: "Village",
                    iconele: Icons.groups_2_rounded,
                    element: ds["nom"],
                    nombretype2: ds["nomPresident"],
                    color: myredColor,
                    totalele: ds["nombreMembres"],
                    type2: "Président",
                    age: ageGroupe,
                  ),
                ),
              );
            },
          );
        }
      },
    );
  }
}
