import 'package:datas_collection/features/groupes/data/models/groupe_model.dart';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

class GroupeCard extends StatelessWidget {
  final Groupe groupe;
  final String? cycleId;
  final void Function()? delete;
  final void Function()? detail;
  final int nbreMembre;
  final int nbreReunion;

  const GroupeCard({
    super.key,
    required this.groupe,
    this.cycleId,
    this.delete,
    this.detail,
    required this.nbreMembre,
    required this.nbreReunion,
  });

  @override
  Widget build(BuildContext context) {
    final dateFormatted = DateFormat('dd MMM yyyy').format(groupe.dateCreation);

    return GestureDetector(
      onTap: detail,
      child: Card(
        elevation: 6,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        child: Padding(
          padding: const EdgeInsets.all(20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Ligne titre + cluster
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(
                    child: Text(
                      groupe.nom,
                      style: const TextStyle(
                        fontSize: 22,
                        fontWeight: FontWeight.bold,
                        color: Color(0xFF1A237E),
                      ),
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 14,
                      vertical: 6,
                    ),
                    decoration: BoxDecoration(
                      gradient: const LinearGradient(
                        colors: [Color(0xFF42A5F5), Color(0xFF1A237E)],
                        begin: Alignment.topLeft,
                        end: Alignment.bottomRight,
                      ),
                      borderRadius: BorderRadius.circular(25),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.blue.shade200.withOpacity(0.4),
                          blurRadius: 8,
                          offset: const Offset(0, 2),
                        ),
                      ],
                    ),
                    child: Text(
                      groupe.cluster,
                      style: const TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w600,
                        color: Colors.white,
                        letterSpacing: 0.5,
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 16),

              // Statistiques : Membres et Réunions
              Row(
                children: [
                  _buildStatCard(
                    icon: Icons.people_alt,
                    label: 'Membres',
                    value: nbreMembre.toString(),
                    color: Colors.blue,
                  ),
                  const SizedBox(width: 12),
                  _buildStatCard(
                    icon: Icons.event_available,
                    label: 'Réunions',
                    value: nbreReunion.toString(),
                    color: Colors.green,
                  ),
                ],
              ),
              const SizedBox(height: 16),

              // Président et téléphone
              Container(
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(
                  color: Colors.grey.shade50,
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: Colors.grey.shade200),
                ),
                child: Column(
                  children: [
                    Row(
                      children: [
                        Icon(
                          Icons.person_outline,
                          size: 18,
                          color: Colors.grey.shade700,
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: Text(
                            'Président : ${groupe.nomPresident}',
                            style: const TextStyle(
                              fontSize: 14,
                              fontWeight: FontWeight.w500,
                              color: Color(0xFF1A237E),
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 8),
                    Row(
                      children: [
                        Icon(
                          Icons.phone_outlined,
                          size: 18,
                          color: Colors.grey.shade700,
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: Text(
                            groupe.telephonePresident,
                            style: const TextStyle(
                              fontSize: 14,
                              color: Color(0xFF37474F),
                            ),
                          ),
                        ),
                        Container(
                          decoration: BoxDecoration(
                            color: Colors.blue.shade50,
                            borderRadius: BorderRadius.circular(20),
                          ),
                          child: IconButton(
                            icon: Icon(
                              Icons.phone,
                              size: 18,
                              color: Colors.blue.shade700,
                            ),
                            onPressed: () {
                              // Action d'appel téléphonique
                            },
                            constraints: const BoxConstraints(),
                            padding: const EdgeInsets.all(6),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 16),

              // Date de création
              Row(
                children: [
                  Icon(
                    Icons.calendar_today,
                    size: 14,
                    color: Colors.grey.shade500,
                  ),
                  const SizedBox(width: 8),
                  Text(
                    'Créé le $dateFormatted',
                    style: TextStyle(
                      color: Colors.grey.shade600,
                      fontSize: 13,
                      fontWeight: FontWeight.w400,
                    ),
                  ),
                  const Spacer(),
                  // Icône d'information supplémentaire
                  Icon(
                    Icons.info_outline,
                    size: 16,
                    color: Colors.grey.shade400,
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildStatCard({
    required IconData icon,
    required String label,
    required String value,
    required MaterialColor color,
  }) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 8),
        decoration: BoxDecoration(
          gradient: LinearGradient(
            colors: [color.shade50, color.shade100.withOpacity(0.3)],
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: color.shade200),
          boxShadow: [
            BoxShadow(
              color: color.shade200.withOpacity(0.2),
              blurRadius: 4,
              offset: const Offset(0, 2),
            ),
          ],
        ),
        child: Column(
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(icon, size: 20, color: color.shade700),
                const SizedBox(width: 8),
                Text(
                  value,
                  style: TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.bold,
                    color: color.shade700,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 4),
            Text(
              label,
              style: TextStyle(
                fontSize: 12,
                color: color.shade600,
                fontWeight: FontWeight.w500,
                letterSpacing: 0.3,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// class GroupeCard extends StatelessWidget {
//   final String element;
//   final int? totalele;
//   final IconData iconele;
//   final String village;
//   final void Function()? deleteButton;
//   final String nombretype2;
//   final String type1;
//   final String type2;
//   final Color color;
//   final String age;
//   final String? villageName;
//   final String? presidentName;

//   const GroupeCard({
//     super.key,
//     required this.deleteButton,
//     required this.element,
//     required this.iconele,
//     required this.village,
//     required this.nombretype2,
//     required this.color,
//     required this.totalele,
//     required this.type1,
//     required this.type2,
//     required this.age,
//     this.villageName,
//     this.presidentName,
//   });

//   @override
//   Widget build(BuildContext context) {
//     return Padding(
//       padding: const EdgeInsets.all(8.0),
//       child: Container(
//         decoration: BoxDecoration(
//           gradient: primaryGradient,
//           borderRadius: BorderRadius.circular(borderRadius),
//           boxShadow: [
//             BoxShadow(
//               color: shadowColor,
//               offset: shadowOffset,
//               blurRadius: shadowBlurRadius,
//             ),
//           ],
//         ),
//         child: Padding(
//           padding: const EdgeInsets.all(16.0),
//           child: Column(
//             crossAxisAlignment: CrossAxisAlignment.start,
//             children: [
//               // En-tête
//               Row(
//                 mainAxisAlignment: MainAxisAlignment.spaceBetween,
//                 children: [
//                   Row(
//                     children: [
//                       Container(
//                         padding: const EdgeInsets.all(6),
//                         decoration: BoxDecoration(
//                           color: Colors.white.withOpacity(0.2),
//                           shape: BoxShape.circle,
//                         ),
//                         child: Icon(iconele, color: Colors.white, size: 18),
//                       ),
//                       const SizedBox(width: 10),
//                       SizedBox(
//                         width: 150,
//                         child: Text(
//                           element,
//                           maxLines: 1,
//                           overflow: TextOverflow.ellipsis,
//                           style: const TextStyle(
//                             fontSize: 16,
//                             fontWeight: FontWeight.bold,
//                             color: Colors.white,
//                           ),
//                         ),
//                       ),
//                     ],
//                   ),
//                   IconButton(
//                     onPressed: deleteButton,
//                     icon: Icon(Icons.delete, color: accentColor),
//                     iconSize: 20,
//                     padding: EdgeInsets.zero,
//                   ),
//                 ],
//               ),

//               const SizedBox(height: 12),

//               // Informations principales
//               Row(
//                 mainAxisAlignment: MainAxisAlignment.spaceBetween,
//                 children: [
//                   _buildCompactInfo(
//                     "Membres",
//                     totalele.toString(),
//                     Icons.people,
//                   ),
//                   _buildCompactInfo("Âge moyen", "$age ", Icons.cake),
//                 ],
//               ),

//               const SizedBox(height: 12),

//               // Types
//               Row(
//                 children: [
//                   Expanded(child: _buildTypePill(village, type1, accentColor)),
//                   const SizedBox(width: 8),
//                   Expanded(
//                     child: _buildTypePill(nombretype2, type2, warningColor),
//                   ),
//                 ],
//               ),

//               // Informations supplémentaires
//             ],
//           ),
//         ),
//       ),
//     );
//   }

//   Widget _buildCompactInfo(String label, String value, IconData icon) {
//     return Column(
//       children: [
//         Icon(icon, color: Colors.white.withOpacity(0.8), size: 16),
//         const SizedBox(height: 4),
//         Text(
//           value,
//           style: const TextStyle(
//             fontSize: 16,
//             color: Colors.white,
//             fontWeight: FontWeight.bold,
//           ),
//         ),
//         Text(
//           label,
//           style: TextStyle(fontSize: 12, color: Colors.white.withOpacity(0.7)),
//         ),
//       ],
//     );
//   }

//   Widget _buildTypePill(String number, String label, Color color) {
//     return ConstrainedBox(
//       constraints: const BoxConstraints(
//         maxWidth: 60,
//       ), // ajuste selon tes besoins
//       child: Container(
//         padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 6),
//         decoration: BoxDecoration(
//           color: color,
//           borderRadius: BorderRadius.circular(20),
//         ),
//         child: Text(
//           number,
//           maxLines: 1,
//           overflow: TextOverflow.ellipsis,
//           style: const TextStyle(
//             fontSize: 12,
//             color: Colors.white,
//             fontWeight: FontWeight.bold,
//           ),
//         ),
//       ),
//     );
//   }
// }
