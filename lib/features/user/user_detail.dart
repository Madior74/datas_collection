import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:datas_collection/features/groupes/presentation/pages/groupe_by_user.dart';
import 'package:datas_collection/features/user/update_user.dart';
import 'package:datas_collection/core/shared/theme/colors.dart';
import 'package:datas_collection/core/shared/theme/style.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

class UserDetail extends StatefulWidget {
  final String userId;
  final String email;
  const UserDetail({super.key, required this.userId, required this.email});

  @override
  State<UserDetail> createState() => _UserDetailState();
}

class _UserDetailState extends State<UserDetail> {
  //users groupes
  int userGroupeCount = 0;
  String userRole = 'utilisateur';
  String userCluster = '';
  int _refreshKey = 0;

  @override
  void initState() {
    // TODO: implement initState
    super.initState();
    fetchCurrentUserData();
  }

  void fetchCurrentUserData() async {
    User? currentUser = FirebaseAuth.instance.currentUser;
    if (currentUser != null) {
      var userDoc = await FirebaseFirestore.instance
          .collection('users')
          .doc(currentUser.uid)
          .get();

      if (mounted) {
        setState(() {
          userRole = userDoc.data()?['role'] ?? 'utilisateur';
          userCluster = userDoc.data()?['cluster'] ?? '';
        });
        fetchUserGroupes();
      }
    }
  }

  void fetchUserGroupes() async {
    Query baseQuery = FirebaseFirestore.instance
        .collection('groupes')
        .where('email', isEqualTo: widget.email);

    int count = 0;

    if (userRole == 'admin') {
      // Admin: peut voir tous les groupes de l'utilisateur
      QuerySnapshot userGroupesSnapshot = await baseQuery.get();
      count = userGroupesSnapshot.docs.length;
    } else if (userRole == 'editeur') {
      // Éditeur: peut voir seulement les groupes de son cluster
      if (userCluster.isNotEmpty) {
        // Récupérer tous les groupes de l'utilisateur puis filtrer en mémoire
        // car on ne peut pas faire deux where() sur Firestore
        QuerySnapshot allGroupes = await baseQuery.get();
        count = allGroupes.docs
            .where((doc) => doc['cluster'] == userCluster)
            .length;
      } else {
        count = 0;
      }
    } else {
      // Utilisateur: pas d'accès
      count = 0;
    }

    if (mounted) {
      setState(() {
        userGroupeCount = count;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text(
          'Détails  Utilisateur',
          style: TextStyle(
            color: Colors.white,
            fontSize: 18,
            fontWeight: FontWeight.bold,
          ),
        ),
        iconTheme: const IconThemeData(color: Colors.white),
        backgroundColor: primaryColor,
      ),

      body: FutureBuilder<DocumentSnapshot>(
        key: ValueKey(_refreshKey),
        future: FirebaseFirestore.instance
            .collection('users')
            .doc(widget.userId)
            .get(),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }
          if (snapshot.hasError) {
            return Center(child: Text('Erreur: ${snapshot.error}'));
          }
          if (!snapshot.hasData || !snapshot.data!.exists) {
            return const Center(child: Text('Utilisateur non trouvé'));
          }

          var userData = snapshot.data!.data() as Map<String, dynamic>;

          final role = userData['role'] ?? 'utilisateur';

          return Padding(
            padding: const EdgeInsets.all(16.0),
            child: SingleChildScrollView(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Padding(
                    padding: const EdgeInsets.all(5.0),
                    child: Text("Informations", style: titleStyle),
                  ),
                  Material(
                    color: Colors.white,
                    elevation: 3,
                    borderRadius: BorderRadius.circular(15),
                    child: Container(
                      padding: EdgeInsets.all(15),

                      child: Column(
                        children: [
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Text("Nom:", style: intituleStyle),
                              Text(userData['nom'], style: valueStyle),
                            ],
                          ),
                          const SizedBox(height: 16),
                          Divider(),
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Text("Prénom:", style: intituleStyle),
                              Text(userData['prenom'], style: valueStyle),
                            ],
                          ),
                          const SizedBox(height: 16),
                          Divider(),
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Text("Email:", style: intituleStyle),
                              Text(
                                userData['email'].toString(),
                                style: valueStyle,
                              ),
                            ],
                          ),
                          const SizedBox(height: 16),
                          Divider(),
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Text("Role:", style: intituleStyle),
                              Row(
                                children: [
                                  Text(
                                    _getRoleDisplayName(
                                      userData['role'] ?? 'utilisateur',
                                    ),
                                    style: valueStyle,
                                  ),
                                  if (userRole == 'admin')
                                    IconButton(
                                      icon: Icon(
                                        Icons.edit,
                                        color: primaryColor,
                                        size: 20,
                                      ),
                                      onPressed: () {
                                        _showRoleUpdateDialog(
                                          context,
                                          role,
                                          widget.userId,
                                        );
                                      },
                                      tooltip: 'Modifier le rôle',
                                    ),
                                ],
                              ),
                            ],
                          ),
                          const SizedBox(height: 16),
                          Divider(),
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Text("Cluster:", style: intituleStyle),
                              Text(userData['cluster'], style: valueStyle),
                            ],
                          ),

                          const SizedBox(height: 16),
                          Divider(),
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Text("Adresse:", style: intituleStyle),
                              Text(
                                userData['adresse'] ?? 'inconnue',
                                style: valueStyle,
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                  ),

                  SizedBox(height: 15),
                  Padding(
                    padding: const EdgeInsets.all(5.0),
                    child: Text("Groupes", style: titleStyle),
                  ),

                  Card(
                    color: Colors.white,
                    margin: const EdgeInsets.symmetric(vertical: 6),
                    elevation: 2,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(10),
                      side: BorderSide(color: Colors.grey.shade200, width: 1),
                    ),
                    child: ListTile(
                      onTap: () {
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (context) =>
                                GroupeByUser(email: userData['email']),
                          ),
                        );
                      },
                      leading: Container(
                        padding: const EdgeInsets.all(10),
                        decoration: BoxDecoration(
                          color: primaryColor.withOpacity(0.1),
                          shape: BoxShape.circle,
                        ),
                        child: Icon(Icons.group, color: primaryColor, size: 22),
                      ),
                      title: Text(
                        "Groupes créés",
                        style: TextStyle(
                          fontWeight: FontWeight.w600,
                          color: Colors.grey.shade800,
                        ),
                      ),
                      subtitle: Text(
                        userGroupeCount == 0
                            ? "Aucune groupe crée"
                            : "$userGroupeCount groupe${userGroupeCount > 1 ? 's' : ''} créé${userGroupeCount > 1 ? 's' : ''}",
                        style: TextStyle(
                          fontSize: 12,
                          color: Colors.grey.shade600,
                        ),
                      ),
                      trailing: userGroupeCount != 0
                          ? IconButton(
                              onPressed: () {
                                Navigator.push(
                                  context,
                                  MaterialPageRoute(
                                    builder: (context) =>
                                        GroupeByUser(email: userData['email']),
                                  ),
                                );
                              },
                              icon: Icon(
                                Icons.chevron_right,
                                color: Colors.grey.shade400,
                              ),
                            )
                          : null,
                      contentPadding: const EdgeInsets.symmetric(
                        horizontal: 16,
                        vertical: 8,
                      ),
                    ),
                  ),

                  //Compte
                  SizedBox(height: 15),
                  Padding(
                    padding: const EdgeInsets.all(5.0),
                    child: Text("Activités", style: titleStyle),
                  ),
                  Card(
                    color: Colors.white,
                    margin: const EdgeInsets.symmetric(vertical: 6),
                    elevation: 2,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(10),
                      side: BorderSide(color: Colors.grey.shade200, width: 1),
                    ),
                    child: ListTile(
                      leading: Container(
                        padding: const EdgeInsets.all(10),
                        decoration: BoxDecoration(
                          color: primaryColor.withOpacity(0.1),
                          shape: BoxShape.circle,
                        ),
                        child: Icon(
                          Icons.person_add_alt,
                          color: primaryColor,
                          size: 22,
                        ),
                      ),

                      title: Text(
                        "Création compte",
                        style: TextStyle(
                          fontWeight: FontWeight.w600,
                          color: Colors.grey.shade800,
                        ),
                      ),

                      subtitle: Text(
                        DateFormat(
                          'dd/MM/yyyy',
                        ).format(DateTime.parse(userData['dateInscription'])),
                      ),

                      //Modifier
                    ),
                  ),
                  // SizedBox(height: 15),
                  // Center(
                  //   child: ElevatedButton(
                  //     onPressed: () {
                  //       Navigator.push(
                  //         context,
                  //         MaterialPageRoute(
                  //           builder: (context) =>
                  //               UpdateUser(userId: widget.userId),
                  //         ),
                  //       );
                  //     },
                  //     style: ElevatedButton.styleFrom(
                  //       shape: RoundedRectangleBorder(
                  //         borderRadius: BorderRadius.circular(10),
                  //       ),
                  //       backgroundColor: primaryColor,
                  //       padding: const EdgeInsets.symmetric(
                  //         horizontal: 45,
                  //         vertical: 10,
                  //       ),
                  //       textStyle: const TextStyle(
                  //         fontSize: 14,
                  //         fontWeight: FontWeight.bold,
                  //       ),
                  //     ),
                  //     child: const Text(
                  //       "Modifier l'utilisateur ",
                  //       style: TextStyle(fontSize: 20, color: Colors.white),
                  //     ),
                  //   ),
                  // ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }

  String _getRoleDisplayName(String role) {
    switch (role) {
      case 'admin':
        return 'Administrateur';
      case 'editeur':
        return 'Éditeur';
      case 'utilisateur':
        return 'Utilisateur';
      default:
        return role;
    }
  }

  void _showRoleUpdateDialog(
    BuildContext context,
    String currentRole,
    String userId,
  ) {
    String selectedRole = currentRole;

    showDialog(
      context: context,
      builder: (BuildContext dialogContext) {
        return StatefulBuilder(
          builder: (context, setDialogState) {
            return AlertDialog(
              title: const Text('Modifier le rôle'),
              content: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Text(
                    'Sélectionnez le nouveau rôle pour cet utilisateur:',
                    style: TextStyle(fontSize: 14),
                  ),
                  const SizedBox(height: 20),
                  RadioListTile<String>(
                    title: const Text('Administrateur'),
                    value: 'admin',
                    groupValue: selectedRole,
                    onChanged: (value) {
                      setDialogState(() {
                        selectedRole = value!;
                      });
                    },
                    activeColor: primaryColor,
                  ),
                  RadioListTile<String>(
                    title: const Text('Éditeur'),
                    value: 'editeur',
                    groupValue: selectedRole,
                    onChanged: (value) {
                      setDialogState(() {
                        selectedRole = value!;
                      });
                    },
                    activeColor: primaryColor,
                  ),
                  RadioListTile<String>(
                    title: const Text('Utilisateur'),
                    value: 'utilisateur',
                    groupValue: selectedRole,
                    onChanged: (value) {
                      setDialogState(() {
                        selectedRole = value!;
                      });
                    },
                    activeColor: primaryColor,
                  ),
                ],
              ),
              actions: [
                TextButton(
                  onPressed: () {
                    Navigator.of(dialogContext).pop();
                  },
                  child: const Text('Annuler'),
                ),
                ElevatedButton(
                  onPressed: () async {
                    if (selectedRole != currentRole) {
                      await _updateUserRole(userId, selectedRole);
                    }
                    if (context.mounted) {
                      Navigator.of(dialogContext).pop();
                    }
                  },
                  style: ElevatedButton.styleFrom(
                    backgroundColor: primaryColor,
                    foregroundColor: Colors.white,
                  ),
                  child: const Text('Enregistrer'),
                ),
              ],
            );
          },
        );
      },
    );
  }

  Future<void> _updateUserRole(String userId, String newRole) async {
    try {
      await FirebaseFirestore.instance.collection('users').doc(userId).update({
        'role': newRole,
      });

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              'Rôle modifié avec succès: ${_getRoleDisplayName(newRole)}',
            ),
            backgroundColor: Colors.green,
            duration: const Duration(seconds: 2),
          ),
        );
        // Rafraîchir la page en incrémentant la clé
        setState(() {
          _refreshKey++;
        });
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Erreur lors de la modification du rôle: $e'),
            backgroundColor: Colors.red,
            duration: const Duration(seconds: 3),
          ),
        );
      }
      print('Erreur lors de la modification du rôle: $e');
    }
  }
}
