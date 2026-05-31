import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:datas_collection/features/user/user_detail.dart';
import 'package:datas_collection/theme/colors.dart';
import 'package:datas_collection/theme/style.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:flutter_svg/svg.dart';

class UtilisateurScreen extends StatefulWidget {
  const UtilisateurScreen({super.key});

  @override
  State<UtilisateurScreen> createState() => _UtilisateurScreenState();
}

class _UtilisateurScreenState extends State<UtilisateurScreen> {
  Stream<QuerySnapshot>? usersStream;
  Map<String, dynamic>? userData;
  String userRole = 'utilisateur';
  String userCluster = '';
  String userEmail = '';
  final searchController = TextEditingController();
  String searchQuery = '';
  // List<DocumentSnapshot> allUsers = [];
  List<DocumentSnapshot> filteredUsers = [];

  @override
  void initState() {
    // TODO: implement initState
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
    Query baseQuery = FirebaseFirestore.instance.collection('users');

    if (userRole == 'admin') {
      // Admin: pas de filtre, tous les groupes
      usersStream = baseQuery.snapshots();
      print("Filtre ADMIN: affichage de tous les groupes");
    } else if (userRole == 'editeur') {
      // Éditeur: groupes du même cluster
      if (userCluster.isNotEmpty) {
        usersStream = baseQuery
            .where('cluster', isEqualTo: userCluster)
            .snapshots();
        print("Filtre EDITEUR: groupes du cluster $userCluster");
      } else {
        print("Erreur: userCluster vide pour l'éditeur");
        usersStream = const Stream<QuerySnapshot>.empty();
      }
    } else {
      // Rôle inconnu
      print("Rôle inconnu: $userRole");
      usersStream = const Stream<QuerySnapshot>.empty();
    }
  }

  //filtre
  Future<void> filter() async {
    final query = searchController.text.toLowerCase().trim();
    setState(() {
      searchQuery = query;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.grey.shade200,
      appBar: _buildAppBar(),

      body: Container(
        margin: const EdgeInsets.only(left: 10, right: 20, top: 20),

        child: Column(
          children: [
            //  Barre de recherche
            Padding(
              padding: const EdgeInsets.only(bottom: 20, right: 15, left: 15),
              child: _recherBar(),
            ),
            Expanded(child: allUsers()),
          ],
        ),
      ),
    );
  }

  Widget allUsers() {
    return StreamBuilder<QuerySnapshot>(
      stream: usersStream,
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
                      child: Text(
                        ds['prenom'][0].toString().toUpperCase(),
                        style: accronyme,
                      ),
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
