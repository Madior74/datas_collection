// import 'package:cloud_firestore/cloud_firestore.dart';
// import 'package:datas_collection/features/groupes/presentation/pages/update_groupe.dart';
// import 'package:datas_collection/features/reunions/presentation/pages/new_reunion_page.dart';
// import 'package:datas_collection/features/reunions/presentation/pages/reunion_by_groupe.dart';
// import 'package:datas_collection/features/user/provider/user_provider.dart';
// import 'package:datas_collection/core/services/FirestoreHelper.dart';
// import 'package:datas_collection/core/shared/theme/colors.dart';
// import 'package:datas_collection/core/shared/theme/style.dart';
// import 'package:flutter/material.dart';
// import 'package:provider/provider.dart';

// class DetailGroupe extends StatefulWidget {
//   final String groupeId;
//   final String nomGroupe;

//   const DetailGroupe({
//     super.key,
//     required this.groupeId,
//     required this.nomGroupe,
//   });

//   @override
//   State<DetailGroupe> createState() => _DetailGroupeState();
// }

// class _DetailGroupeState extends State<DetailGroupe> {
//   int? reunionsCount;
//   late FirestoreHelper handler;

//   @override
//   void initState() {
//     super.initState();
//     handler = FirestoreHelper.instance;
//     _loadReunionsCount();
//   }

//   Future<void> _loadReunionsCount() async {
//     final QuerySnapshot cotisationsSnapshot = await FirebaseFirestore.instance
//         .collection('reunions')
//         .where('groupeId', isEqualTo: widget.groupeId)
//         .get();

//     if (mounted) {
//       setState(() {
//         reunionsCount = cotisationsSnapshot.size;
//       });
//     }
//   }

//   // Future<void> checkAccess() async {
//   //   if (userRole == 'admin') {
//   //     // Admin a toujours accès
//   //     setState(() {
//   //       hasAccess = true;
//   //     });
//   //   } else if (userRole == 'editeur') {
//   //     // Éditeur: vérifier si le groupe appartient à son cluster
//   //     try {
//   //       var groupeDoc = await FirebaseFirestore.instance
//   //           .collection('groupes')
//   //           .doc(widget.groupeId)
//   //           .get();

//   //       if (groupeDoc.exists) {
//   //         String groupeCluster = groupeDoc.data()?['cluster'] ?? '';
//   //         setState(() {
//   //           hasAccess = (groupeCluster == userCluster);
//   //         });
//   //       } else {
//   //         setState(() {
//   //           hasAccess = false;
//   //         });
//   //       }
//   //     } catch (e) {
//   //       setState(() {
//   //         hasAccess = false;
//   //       });
//   //     }
//   //   } else {
//   //     // Utilisateur: pas d'accès
//   //     setState(() {
//   //       hasAccess = false;
//   //     });
//   //   }
//   // }

//   Widget _infoRow(String label, String? value) {
//     return Padding(
//       padding: const EdgeInsets.symmetric(vertical: 8.0),
//       child: Row(
//         mainAxisAlignment: MainAxisAlignment.spaceBetween,
//         children: [
//           Text(label, style: mySecondTitle),
//           Flexible(
//             child: Text(
//               value == null || value.isEmpty ? '-' : value,
//               style: intituleStyle,
//               textAlign: TextAlign.right,
//               overflow: TextOverflow.ellipsis,
//               maxLines: 1,
//             ),
//           ),
//         ],
//       ),
//     );
//   }

//   Widget _editableInfoRow({
//     required String label,
//     required String? value,
//     required String fieldName,
//   }) {
//     return InkWell(
//       onTap: () => _showEditDialog(label, value, fieldName),
//       child: Padding(
//         padding: const EdgeInsets.symmetric(vertical: 8.0),
//         child: Row(
//           mainAxisAlignment: MainAxisAlignment.spaceBetween,
//           children: [
//             Text(label, style: mySecondTitle),
//             Flexible(
//               child: Row(
//                 mainAxisAlignment: MainAxisAlignment.end,
//                 children: [
//                   Flexible(
//                     child: Text(
//                       value == null || value.isEmpty ? '-' : value,
//                       style: intituleStyle,
//                       textAlign: TextAlign.right,
//                       overflow: TextOverflow.ellipsis,
//                       maxLines: 1,
//                     ),
//                   ),
//                   const SizedBox(width: 8),
//                   Icon(Icons.edit, size: 16, color: Colors.grey.shade600),
//                 ],
//               ),
//             ),
//           ],
//         ),
//       ),
//     );
//   }

//   Future<void> _showEditDialog(
//     String label,
//     String? value,
//     String fieldName,
//   ) async {
//     final TextEditingController controller = TextEditingController(
//       text: value ?? '',
//     );

//     final result = await showDialog(
//       context: context,
//       builder: (BuildContext context) {
//         return AlertDialog(
//           title: Text('Modifier $label'),
//           content: TextField(
//             controller: controller,
//             autofocus: true,
//             decoration: InputDecoration(
//               labelText: label,
//               border: const OutlineInputBorder(),
//             ),
//           ),
//           actions: [
//             TextButton(
//               onPressed: () => Navigator.of(context).pop(),
//               child: const Text('Annuler'),
//             ),
//             TextButton(
//               onPressed: () async {
//                 if (controller.text.trim().isNotEmpty) {
//                   Navigator.of(context).pop(controller.text.trim());
//                 }
//               },
//               child: Text('Enregistrer', style: TextStyle(color: primaryColor)),
//             ),
//           ],
//         );
//       },
//     );

//     if (result != null) {
//       try {
//         await FirebaseFirestore.instance
//             .collection('groupes')
//             .doc(widget.groupeId)
//             .update({fieldName: result});

//         if (mounted) {
//           ScaffoldMessenger.of(context).showSnackBar(
//             const SnackBar(
//               content: Text('Informations mises à jour avec succès'),
//               backgroundColor: Colors.green,
//             ),
//           );
//         }
//       } catch (e) {
//         if (mounted) {
//           ScaffoldMessenger.of(context).showSnackBar(
//             SnackBar(
//               content: Text('Erreur lors de la mise à jour: $e'),
//               backgroundColor: Colors.red,
//             ),
//           );
//         }
//       }
//     }
//   }

//   //Textyle pour les elements
//   var mySecondTitle = TextStyle(
//     color: Colors.black,
//     fontSize: 18,
//     overflow: TextOverflow.ellipsis,
//   );

//   String _formatMonth(int month) {
//     List<String> months = [
//       'Janvier',
//       'Février',
//       'Mars',
//       'Avril',
//       'Mai',
//       'Juin',
//       'Juillet',
//       'Août',
//       'Septembre',
//       'Octobre',
//       'Novembre',
//       'Décembre',
//     ];
//     return months[month - 1];
//   }

//   @override
//   Widget build(BuildContext context) {
//     final userProvider = Provider.of<UserProvider>(context);

//     if (userProvider.isLoading) {
//       return const Scaffold(body: Center(child: CircularProgressIndicator()));
//     }

//     return Scaffold(
//       appBar: AppBar(
//         actions: [
//           TextButton(
//             onPressed: () {
//               Navigator.pop(context);
//               Navigator.push(
//                 context,
//                 MaterialPageRoute(
//                   builder: (context) =>
//                       UpdateGroupPage(groupeId: widget.groupeId),
//                 ),
//               );
//             },
//             child: const Row(
//               children: [
//                 Text(
//                   "Modifier",
//                   style: TextStyle(color: Colors.white, fontSize: 18),
//                 ),
//                 SizedBox(width: 5),
//                 Icon(Icons.edit, color: Colors.white),
//               ],
//             ),
//           ),
//         ],
//         title: const Text(
//           'Détails du Groupe',
//           style: TextStyle(
//             color: Colors.white,
//             fontSize: 18,
//             fontWeight: FontWeight.bold,
//           ),
//         ),
//         iconTheme: const IconThemeData(color: Colors.white),
//         backgroundColor: primaryColor,
//       ),
//       body:
//           //  !hasAccess
//           //     ? Center(
//           //         child: Column(
//           //           mainAxisAlignment: MainAxisAlignment.center,
//           //           children: [
//           //             Icon(Icons.lock, size: 64, color: Colors.grey[400]),
//           //             const SizedBox(height: 16),
//           //             Text(
//           //               'Accès refusé',
//           //               style: TextStyle(fontSize: 18, color: Colors.grey[600]),
//           //             ),
//           //             const SizedBox(height: 8),
//           //             Text(
//           //               'Vous n\'avez pas les permissions nécessaires pour voir ce groupe.',
//           //               style: TextStyle(fontSize: 14, color: Colors.grey[500]),
//           //               textAlign: TextAlign.center,
//           //             ),
//           //           ],
//           //         ),
//           //       )
//           //     :
//           FutureBuilder<DocumentSnapshot>(
//             future: FirebaseFirestore.instance
//                 .collection('groupes')
//                 .doc(widget.groupeId)
//                 .get(),
//             builder: (context, snapshot) {
//               if (snapshot.connectionState == ConnectionState.waiting) {
//                 return const Center(child: CircularProgressIndicator());
//               }
//               if (snapshot.hasError) {
//                 return Center(child: Text('Erreur: ${snapshot.error}'));
//               }
//               if (!snapshot.hasData || !snapshot.data!.exists) {
//                 return const Center(child: Text('Groupe non trouvé'));
//               }

//               var groupData = snapshot.data!.data() as Map<String, dynamic>;
//               String dateCreationGroupe = (groupData['dateCreation'] ?? '')
//                   .toString()
//                   .split('T')[0];

//               return SingleChildScrollView(
//                 child: Padding(
//                   padding: const EdgeInsets.all(16.0),
//                   child: Column(
//                     crossAxisAlignment: CrossAxisAlignment.start,
//                     children: [
//                       Card(
//                         elevation: 0.5,
//                         shape: RoundedRectangleBorder(
//                           borderRadius: BorderRadius.circular(12),
//                           side: BorderSide(color: Colors.grey.shade300),
//                         ),
//                         child: Padding(
//                           padding: const EdgeInsets.all(16.0),
//                           child: Column(
//                             crossAxisAlignment: CrossAxisAlignment.start,
//                             children: [
//                               Text('Informations générales', style: titleStyle),
//                               const SizedBox(height: 12),
//                               _editableInfoRow(
//                                 label: 'Nom',
//                                 value: (groupData['nom'] ?? '').toString(),
//                                 fieldName: 'nom',
//                               ),
//                               _editableInfoRow(
//                                 label: 'Nombre de membres',
//                                 value:
//                                     (groupData['nombreMembres'] ??
//                                             groupData['nombreMembres'] ??
//                                             '')
//                                         .toString(),
//                                 fieldName: 'nombreDeMembres',
//                               ),
//                               _editableInfoRow(
//                                 label: 'Village',
//                                 value: (groupData['village'] ?? '').toString(),
//                                 fieldName: 'village',
//                               ),
//                               _editableInfoRow(
//                                 label: 'Commune',
//                                 value: (groupData['commune'] ?? '').toString(),
//                                 fieldName: 'commune',
//                               ),
//                               _editableInfoRow(
//                                 label: 'Cluster',
//                                 value: (groupData['cluster'] ?? '').toString(),
//                                 fieldName: 'cluster',
//                               ),
//                               _infoRow(
//                                 'Date de création',
//                                 (dateCreationGroupe),
//                               ),
//                               _infoRow(
//                                 'Créateur du groupe',
//                                 (groupData['createurGroupe'] ?? '').toString(),
//                               ),
//                             ],
//                           ),
//                         ),
//                       ),
//                       const SizedBox(height: 16),
//                       Card(
//                         elevation: 0.5,
//                         shape: RoundedRectangleBorder(
//                           borderRadius: BorderRadius.circular(12),
//                           side: BorderSide(color: Colors.grey.shade300),
//                         ),
//                         child: Padding(
//                           padding: const EdgeInsets.all(16.0),
//                           child: Column(
//                             crossAxisAlignment: CrossAxisAlignment.start,
//                             children: [
//                               Text('Direction', style: titleStyle),
//                               const SizedBox(height: 12),
//                               _editableInfoRow(
//                                 label: 'Président',
//                                 value: (groupData['nomPresident'] ?? '')
//                                     .toString(),
//                                 fieldName: 'nomDuPresident',
//                               ),
//                               _editableInfoRow(
//                                 label: 'Tél. président',
//                                 value: (groupData['telephonePresident'] ?? '')
//                                     .toString(),
//                                 fieldName: 'numeroTelDuPresident',
//                               ),
//                               _editableInfoRow(
//                                 label: 'Secrétaire',
//                                 value: (groupData['nomSecretaire'] ?? '')
//                                     .toString(),
//                                 fieldName: 'nomSecretaire',
//                               ),
//                               _editableInfoRow(
//                                 label: 'Tél. secrétaire',
//                                 value: (groupData['telephoneSecretaire'] ?? '')
//                                     .toString(),
//                                 fieldName: 'numeroSecretaire',
//                               ),
//                             ],
//                           ),
//                         ),
//                       ),
//                       const SizedBox(height: 16),
//                       Card(
//                         elevation: 0.5,
//                         shape: RoundedRectangleBorder(
//                           borderRadius: BorderRadius.circular(12),
//                           side: BorderSide(color: Colors.grey.shade300),
//                         ),
//                         child: Padding(
//                           padding: const EdgeInsets.all(16.0),
//                           child: Column(
//                             crossAxisAlignment: CrossAxisAlignment.start,
//                             children: [
//                               Text('Effectifs et âges', style: titleStyle),
//                               const SizedBox(height: 12),
//                               _infoRow(
//                                 'Femmes',
//                                 (groupData['nombreMembresFemmes'] ?? '')
//                                     .toString(),
//                               ),
//                               _infoRow(
//                                 '< 12 ans',
//                                 (groupData['membresDeMoinsDe12Ans'] ?? '')
//                                     .toString(),
//                               ),
//                               _infoRow(
//                                 '12 - < 18 ans',
//                                 (groupData['membresDe12AMoinsDe18Ans'] ?? '')
//                                     .toString(),
//                               ),
//                               _infoRow(
//                                 '18 - < 35 ans',
//                                 (groupData['membresDe18AMoinsDe35Ans'] ?? '')
//                                     .toString(),
//                               ),
//                             ],
//                           ),
//                         ),
//                       ),
//                       const SizedBox(height: 16),
//                       //Liste des Reunions du groupes
//                       Card(
//                         child: Column(
//                           children: [
//                             Row(
//                               mainAxisAlignment: MainAxisAlignment.spaceBetween,
//                               children: [
//                                 Padding(
//                                   padding: const EdgeInsets.all(16.0),
//                                   child: Text(
//                                     'Nombre de réunions',
//                                     style: mySecondTitle,
//                                   ),
//                                 ),
//                                 if (reunionsCount != null)
//                                   Padding(
//                                     padding: const EdgeInsets.only(right: 16.0),
//                                     child: Text(
//                                       '$reunionsCount réunion${reunionsCount! > 1 ? 's' : ''}',
//                                       style: intituleStyle,
//                                     ),
//                                   ),
//                               ],
//                             ),
//                             if (reunionsCount != null && reunionsCount! > 0)
//                               _reunionListButton()
//                             else
//                               __addreunionButton(),

//                             //Ajout de reunions du groupe
//                           ],
//                         ),
//                       ),
//                     ],
//                   ),
//                 ),
//               );
//             },
//           ),
//     );
//   }

//   Widget _reunionListButton() {
//     return SizedBox(
//       width: double.infinity,
//       child: ElevatedButton(
//         onPressed: () {
//           Navigator.push(
//             context,
//             MaterialPageRoute(
//               builder: (context) => ReunionByGroupe(

//                 groupeId: widget.groupeId,
//                 nomGroupe: widget.nomGroupe,
//               ),
//             ),
//           );
//         },
//         child: const Text(
//           "Voir les réunions",
//           style: TextStyle(color: Colors.white, fontSize: 16),
//         ),
//         style: ElevatedButton.styleFrom(
//           backgroundColor: primaryColor,
//           padding: const EdgeInsets.symmetric(vertical: 16, horizontal: 24),
//           shape: RoundedRectangleBorder(
//             borderRadius: BorderRadius.circular(borderRadius),
//           ),
//           elevation: 0,
//         ),
//       ),
//     );
//   }

//   //create Button
//   Widget __addreunionButton() {
//     return SizedBox(
//       width: double.infinity,
//       child: ElevatedButton(
//         onPressed: () {
//           showDialog(
//             context: context,
//             builder: (context) => NewReunionPage(groupeId: widget.groupeId),
//           ).then((_) {
//             // Rafraîchir les données après l'ajout
//             if (mounted) {
//               setState(() {});
//             }
//           });
//         },

//         child: const Text(
//           "Ajouter une réunion",
//           style: TextStyle(color: Colors.white, fontSize: 16),
//         ),

//         style: ElevatedButton.styleFrom(
//           backgroundColor: primaryColor,
//           foregroundColor: Colors.white,
//           shape: RoundedRectangleBorder(
//             borderRadius: BorderRadius.circular(12),
//           ),
//           padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 14),
//           elevation: 2,
//         ),
//       ),
//     );
//   }
// }
