import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:datas_collection/core/Widgets/section_card.dart';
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
          String prenom = userData['prenom'] ?? 'Inconnu';
          String nom = userData['nom'] ?? 'Inconnu';
          String email = userData['email'] ?? 'Inconnu';
          String profil = userData['profil'] ?? 'Inconnu';
          final date = DateFormat(
            'dd/MM/yyyy',
          ).format(DateTime.parse(userData['dateInscription']));

          return Padding(
            padding: const EdgeInsets.all(16.0),
            child: SingleChildScrollView(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  //photp
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      CircleAvatar(
                        radius: 70,
                        child: prenom.isNotEmpty && nom.isNotEmpty
                            ? Text("${prenom[0]}${nom[0]}", style: accronyme)
                            : const Text("Prenom et Nom inconnue"),
                      ),
                    ],
                  ),

                  SizedBox(height: 15),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Text(prenom, style: titleStyle),
                      SizedBox(width: 5),
                      Text(nom, style: titleStyle),
                    ],
                  ),
                  // Profil
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(Icons.work, color: Colors.grey.shade400),
                      SizedBox(width: 5),
                      Text(profil, style: intituleStyle),
                    ],
                  ),

                  SizedBox(height: 15),

                  SectionCard(
                    icon: Icons.info,
                    title: "Informations Générales",
                    color: primaryColor,
                    children: [
                      _buildInfoRow(
                        icon: Icons.email,
                        label: "Email",
                        value: email,
                        color: primaryColor,
                      ),
                      _buildInfoRow(
                        icon: Icons.calendar_month,
                        label: "Date d'inscription",
                        value: date,
                        color: warningColor,
                      ),
                      if(userRole=='admin')
                      InkWell(
                        
                        onTap: () {
                          _showRoleUpdateDialog(context, role, widget.userId);
                        },
                        child: _buildInfoRow(
                          icon: Icons.admin_panel_settings,
                          label: "Role",
                          value: _getRoleDisplayName(
                            userData['role'] ?? 'utilisateur',
                          ),
                          color: Colors.blue,
                        ),
                      ),
                      _buildInfoRow(
                        icon: Icons.location_on,
                        label: "Cluster",
                        value: userData['cluster'] ?? 'inconnu',
                        color: Colors.green,
                      ),
                    ],
                  ),
                  const SizedBox(height: 15),

                  SectionCard(
                    icon: Icons.group,
                    title: "Groupes",
                    color: errorColor,
                    children: [
                  
                      Container(
                      decoration: BoxDecoration(borderRadius: BorderRadius.circular(8),
                          color: primaryColor.withOpacity(0.15),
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
                            child: Icon(
                              Icons.group,
                              color: primaryColor,
                              size: 22,
                            ),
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
                                        builder: (context) => GroupeByUser(
                                          email: userData['email'],
                                        ),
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
                    ],
                  ),

                  //Compte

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

  Widget _buildInfoRow({
    required IconData icon,
    required String label,
    required String value,
    required Color color,
  }) {
    return Padding(
      padding: const EdgeInsets.all(8.0),
      child: Container(
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(8),
          color: primaryColor.withOpacity(0.15),
        ),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            Padding(
              padding: const EdgeInsets.all(8.0),
              child: CircleAvatar(
                backgroundColor: Colors.white,
                child: Icon(icon, color: color),
              ),
            ),

            const SizedBox(width: 15),

            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(label, style: intituleStyle),
                const SizedBox(height: 2),
                Text(value, style: valueStyle),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
