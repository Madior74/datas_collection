import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:datas_collection/features/groupes/presentation/pages/detail_groupe.dart';
import 'package:datas_collection/features/groupes/presentation/pages/detail_groupe_page.dart';
import 'package:datas_collection/features/user/provider/user_provider.dart';
import 'package:datas_collection/core/Widgets/groupe_card.dart';
import 'package:datas_collection/core/shared/theme/colors.dart';
import 'package:flutter/material.dart';
import 'package:flutter_svg/svg.dart';
import 'package:provider/provider.dart';

class GroupeByUser extends StatefulWidget {
  final String email;

  const GroupeByUser({super.key, required this.email});

  @override
  _GroupeByUserState createState() => _GroupeByUserState();
}

class _GroupeByUserState extends State<GroupeByUser> {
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
    final userProvider = Provider.of<UserProvider>(context);

    if (userProvider.isLoading) {
      return const Scaffold(body: Center(child: CircularProgressIndicator()));
    }

    return Scaffold(
      appBar: AppBar(
        iconTheme: const IconThemeData(color: Colors.white),
        centerTitle: true,
        backgroundColor: primaryColor,
        title: const Text(
          'Liste des groupes',
          style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
        ),
      ),

      body: Container(
        margin: const EdgeInsets.only(left: 10, right: 20, top: 20),
        child: Column(children: [Expanded(child: allGroupe(userProvider))]),
      ),
    );
  }

  Widget allGroupe(UserProvider userProvider) {
    return StreamBuilder<QuerySnapshot>(
      stream: userProvider.getGroupesByEmailStream(widget.email),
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
          // Filtrer selon le rôle si nécessaire
          List<DocumentSnapshot> filteredDocs = snapshot.data!.docs;
          if (userProvider.isEditeur && userProvider.userCluster.isNotEmpty) {
            filteredDocs = snapshot.data!.docs
                .where((doc) => doc['cluster'] == userProvider.userCluster)
                .toList();
          }

          if (filteredDocs.isEmpty) {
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
          }

          return ListView.builder(
            itemCount: filteredDocs.length,
            itemBuilder: (context, index) {
              DocumentSnapshot ds = filteredDocs[index];
              // Récupérer la date de création
              DateTime dateCreation = DateTime.parse(ds['dateCreation']);
              String ageGroupe = formatDuration(dateCreation);

              return Container(
                padding: const EdgeInsets.symmetric(vertical: 10),
                child: GestureDetector(
                  onTap: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (context) => DetailGroupePage(
                          groupeId: ds.id,
                          dateCreationGroupe: ds['dateCreation'],
                          nomGroupe: ds['nom'],
                          creatorId: ds['creatorId'],
                          userCluster: ds['cluster'],
                        ),
                      ),
                    ).then((result) {
                      if (mounted && result == true) {
                        setState(() {});
                      }
                    });
                  },
                  child: Text(
                    ds['nom'],
                    style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                  ),
                  // GroupeCard(
                  //   deleteButton: () => _deleteGroup(ds.id),
                  //   village: ds["village"],
                  //   type1: "Village",
                  //   iconele: Icons.groups_2_rounded,
                  //   element: ds["nom"],
                  //   nombretype2: ds["nomPresident"],
                  //   color: myredColor,
                  //   totalele: ds["nombreMembres"],
                  //   type2: "Président",
                  //   age: ageGroupe,
                  // ),
                ),
              );
            },
          );
        }
      },
    );
  }

  //delete group
  void _deleteGroup(String groupId) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text("Confirmer la suppression"),
        content: const Text("Êtes-vous sûr de vouloir supprimer ce groupe ?"),
        actions: [
          TextButton(
            onPressed: () {
              Navigator.of(context).pop(); // Fermer le dialogue
            },
            child: const Text("Annuler"),
          ),
          TextButton(
            onPressed: () async {
              try {
                await FirebaseFirestore.instance
                    .collection("groupes")
                    .doc(groupId)
                    .delete();
                if (mounted) {
                  setState(() {});
                }
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(content: Text("Groupe supprimé avec succès")),
                );
              } catch (e) {
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(content: Text("Erreur lors de la suppression: $e")),
                );
              }

              Navigator.of(context).pop();
            },
            child: Text("Supprimer", style: TextStyle(color: myredColor)),
          ),
        ],
      ),
    );
  }
}
