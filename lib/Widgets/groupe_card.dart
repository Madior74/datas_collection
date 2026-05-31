import 'package:datas_collection/theme/colors.dart';
import 'package:flutter/material.dart';

class GroupeCard extends StatelessWidget {
  final String element;
  final int? totalele;
  final IconData iconele;
  final String village;
  final void Function()? deleteButton;
  final String nombretype2;
  final String type1;
  final String type2;
  final Color color;
  final String age;
  final String? villageName;
  final String? presidentName;

  const GroupeCard({
    super.key,
    required this.deleteButton,
    required this.element,
    required this.iconele,
    required this.village,
    required this.nombretype2,
    required this.color,
    required this.totalele,
    required this.type1,
    required this.type2,
    required this.age,
    this.villageName,
    this.presidentName,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(8.0),
      child: Container(
        decoration: BoxDecoration(
          gradient: primaryGradient,
          borderRadius: BorderRadius.circular(borderRadius),
          boxShadow: [
            BoxShadow(
              color: shadowColor,
              offset: shadowOffset,
              blurRadius: shadowBlurRadius,
            ),
          ],
        ),
        child: Padding(
          padding: const EdgeInsets.all(16.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // En-tête
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Row(
                    children: [
                      Container(
                        padding: const EdgeInsets.all(6),
                        decoration: BoxDecoration(
                          color: Colors.white.withOpacity(0.2),
                          shape: BoxShape.circle,
                        ),
                        child: Icon(iconele, color: Colors.white, size: 18),
                      ),
                      const SizedBox(width: 10),
                      SizedBox(
                        width: 150,
                        child: Text(
                          element,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.bold,
                            color: Colors.white,
                          ),
                        ),
                      ),
                    ],
                  ),
                  IconButton(
                    onPressed: deleteButton,
                    icon: Icon(Icons.delete, color: accentColor),
                    iconSize: 20,
                    padding: EdgeInsets.zero,
                  ),
                ],
              ),

              const SizedBox(height: 12),

              // Informations principales
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  _buildCompactInfo(
                    "Membres",
                    totalele.toString(),
                    Icons.people,
                  ),
                  _buildCompactInfo("Âge moyen", "$age ", Icons.cake),
                ],
              ),

              const SizedBox(height: 12),

              // Types
              Row(
                children: [
                  Expanded(child: _buildTypePill(village, type1, accentColor)),
                  const SizedBox(width: 8),
                  Expanded(
                    child: _buildTypePill(nombretype2, type2, warningColor),
                  ),
                ],
              ),

              // Informations supplémentaires
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildCompactInfo(String label, String value, IconData icon) {
    return Column(
      children: [
        Icon(icon, color: Colors.white.withOpacity(0.8), size: 16),
        const SizedBox(height: 4),
        Text(
          value,
          style: const TextStyle(
            fontSize: 16,
            color: Colors.white,
            fontWeight: FontWeight.bold,
          ),
        ),
        Text(
          label,
          style: TextStyle(fontSize: 12, color: Colors.white.withOpacity(0.7)),
        ),
      ],
    );
  }

  Widget _buildTypePill(String number, String label, Color color) {
    return ConstrainedBox(
      constraints: const BoxConstraints(
        maxWidth: 60,
      ), // ajuste selon tes besoins
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 6),
        decoration: BoxDecoration(
          color: color,
          borderRadius: BorderRadius.circular(20),
        ),
        child: Text(
          number,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: const TextStyle(
            fontSize: 12,
            color: Colors.white,
            fontWeight: FontWeight.bold,
          ),
        ),
      ),
    );
  }
}
