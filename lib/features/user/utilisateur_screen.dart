import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:datas_collection/features/user/provider/user_provider.dart';
import 'package:datas_collection/features/user/user_detail.dart';
import 'package:datas_collection/core/shared/theme/colors.dart';
import 'package:datas_collection/core/shared/theme/style.dart';
import 'package:flutter/material.dart';
import 'package:flutter_svg/svg.dart';
import 'package:provider/provider.dart';

class UtilisateurScreen extends StatefulWidget {
  const UtilisateurScreen({super.key});

  @override
  State<UtilisateurScreen> createState() => _UtilisateurScreenState();
}

class _UtilisateurScreenState extends State<UtilisateurScreen> {
  final searchController = TextEditingController();
  String searchQuery = '';

  //filtre
  Future<void> filter() async {
    final query = searchController.text.toLowerCase().trim();
    setState(() {
      searchQuery = query;
    });
  }

  @override
  Widget build(BuildContext context) {
    final userProvider = Provider.of<UserProvider>(context);

    if (userProvider.isLoading) {
      return const Scaffold(body: Center(child: CircularProgressIndicator()));
    }

    return Scaffold(
      appBar: _buildAppBar(),

      body: Container(
        margin: const EdgeInsets.only(left: 10, right: 20, top: 20),

        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.only(bottom: 20, right: 15, left: 15),
              child: _recherBar(),
            ),
            Expanded(child: allUsers(userProvider)),
          ],
        ),
      ),
    );
  }

  Widget allUsers(UserProvider userProvider) {
    return StreamBuilder<QuerySnapshot>(
      stream: userProvider.getUsersStream(),
      builder: (context, AsyncSnapshot<QuerySnapshot> snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Center(child: CircularProgressIndicator());
        } else if (snapshot.hasError) {
          return Center(child: Text('Erreur: ${snapshot.error}'));
        } else if (snapshot.hasData && snapshot.data!.docs.isNotEmpty) {
          List<DocumentSnapshot> usersList = snapshot.data!.docs;

          if (searchQuery.isNotEmpty) {
            usersList = usersList.where((user) {
              final prenom = user['prenom']?.toString().toLowerCase() ?? '';
              final nom = user['nom']?.toString().toLowerCase() ?? '';
              final email = user['email']?.toString().toLowerCase() ?? '';
              final profil = user['profil']?.toString().toLowerCase() ?? '';
              final role = user['role']?.toString().toLowerCase() ?? '';

              return prenom.contains(searchQuery) ||
                  nom.contains(searchQuery) ||
                  email.contains(searchQuery) ||
                  profil.contains(searchQuery) ||
                  role.contains(searchQuery);
            }).toList();
          }

          // Si aucun résultat après filtrage
          if (usersList.isEmpty) {
            return Center(
              child: SingleChildScrollView(
                child: Column(
                  children: [
                    SvgPicture.asset("assets/images/sorry.svg"),
                    Text(
                      "Aucun Utilisateur Trouvé",
                      style: TextStyle(fontStyle: FontStyle.italic),
                    ),
                  ],
                ),
              ),
            );
          }

          return ListView.builder(
            itemCount: usersList.length,

            itemBuilder: (context, index) {
              DocumentSnapshot ds = usersList[index];
              String prenom = ds['prenom'] ?? 'Inconnu';
              String nom = ds['nom'] ?? 'Inconnu';
              return Padding(
                padding: const EdgeInsets.all(8.0),
                child: GestureDetector(
                  onTap: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (context) =>
                            UserDetail(userId: ds.id, email: ds['email']),
                      ),
                    );
                  },
                  child: ListTile(
                    contentPadding: EdgeInsets.only(left: 16, right: 8),

                    leading: CircleAvatar(
                      radius: 20,
                      backgroundColor: primaryColor,
                      child: prenom.isNotEmpty && nom.isNotEmpty
                          ? Text("${prenom[0]}${nom[0]}", style: accronyme)
                          : const Text("Prenomet Nom inconnue"),
                    ),

                    trailing: PopupMenuButton(
                      itemBuilder: (context) => [
                        PopupMenuItem(
                          child: Row(
                            children: [
                              Icon(Icons.info, color: primaryColor),
                              SizedBox(width: 6),
                              Text("Détail"),
                            ],
                          ),
                          onTap: () {
                            Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (context) => UserDetail(
                                  userId: ds.id,
                                  email: ds['email'],
                                ),
                              ),
                            );
                          },
                        ),

                        PopupMenuItem(
                          child: Row(
                            children: [
                              Icon(Icons.delete, color: myredColor),
                              SizedBox(width: 4),
                              Text("Supprimer"),
                            ],
                          ),
                          onTap: () {
                            showDialog(
                              context: context,
                              builder: (context) => AlertDialog(
                                title: const Text("Confirmer la suppression"),
                                content: const Text(
                                  "Êtes-vous sûr de vouloir supprimer cet utilisateur ?",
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
                                        await FirebaseFirestore.instance
                                            .collection("users")
                                            .doc(ds.id)
                                            .delete();
                                        if (mounted) {
                                          setState(() {});
                                        }
                                        ScaffoldMessenger.of(
                                          context,
                                        ).showSnackBar(
                                          const SnackBar(
                                            content: Text(
                                              "Utilisateur supprimé avec succès",
                                            ),
                                          ),
                                        );
                                      } catch (e) {
                                        ScaffoldMessenger.of(
                                          context,
                                        ).showSnackBar(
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
                        ),
                      ],
                    ),

                    subtitle: Text(ds['profil']),
                    titleTextStyle: valueStyle,
                    subtitleTextStyle: intituleStyle,
                    title: Text('${ds['prenom']} ${ds['nom']}'),
                  ),
                ),
              );
            },
          );
        } else {
          return Center(
            child: Column(
              children: [
                SvgPicture.asset("assets/images/sorry.svg"),
                Text(
                  "Aucun Utilisateur Trouvé",
                  style: TextStyle(fontStyle: FontStyle.italic),
                ),
              ],
            ),
          );
        }
      },
    );
  }

  PreferredSizeWidget _buildAppBar() {
    return AppBar(
      centerTitle: true,
      elevation: 0,
      backgroundColor: primaryColor,
      iconTheme: const IconThemeData(color: Colors.white),
      title: const Text(
        " Utilisateurs",
        style: TextStyle(
          color: Colors.white,
          fontWeight: FontWeight.w600,
          fontSize: 20,
        ),
      ),
    );
  }

  //recherche
  Widget _recherBar() {
    return TextFormField(
      onChanged: (value) {
        filter();
      },
      controller: searchController,
      decoration: InputDecoration(
        hintText: "Rechercher un Utilisateur",
        suffixIcon: IconButton(
          onPressed: () {
            if (mounted) {
              setState(() {
                searchController.clear();
                filter();
              });
            }
          },
          icon: Icon(Icons.clear),
        ),
        prefixIcon: Icon(Icons.search, color: primaryColor),
        border: OutlineInputBorder(borderRadius: BorderRadius.circular(5)),
      ),
    );
  }
}
