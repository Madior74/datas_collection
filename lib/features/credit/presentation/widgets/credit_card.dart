import 'package:datas_collection/core/shared/theme/colors.dart';
import 'package:datas_collection/features/credit/data/models/model_credit.dart';
import 'package:datas_collection/features/credit/data/models/statut_credit.dart';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart'; // Pour formater la date et les montants
import 'package:flutter/material.dart';

class CreditCard extends StatelessWidget {
  final ModelCredit credit;
  final VoidCallback? onTap;
  final String? membre;

  const CreditCard({super.key, required this.credit, this.onTap, this.membre});

  Color _statusColor(StatutCredit statut) {
    switch (statut) {
      case StatutCredit.enCours:
        return const Color(0xFF10B981); // green

      case StatutCredit.solde:
        return const Color(0xFF6B7280); // gray
      case StatutCredit.annule:
      default:
        return const Color(0xFFF59E0B); // amber
    }
  }

  String _statusLabel(StatutCredit statut) {
    switch (statut) {
      case StatutCredit.enCours:
        return "En Cours";

      case StatutCredit.solde:
        return "Remboursé";
      case StatutCredit.annule:
      default:
        return "En cours";
    }
  }

  @override
  Widget build(BuildContext context) {
    final statusColor = _statusColor(credit.statut);
    final dateFormatted = DateFormat('dd MMM yyyy').format(credit.createdAt);

    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(16),
      child: Container(
        margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        child: Card(
          elevation: 0,
          color: Colors.white,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
            side: const BorderSide(color: Color(0xFFE5E7EB)),
          ),
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Header: ID + Statut
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      " $membre",
                      style: const TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w700,
                        color: Color(0xFF111827),
                      ),
                    ),
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 10,
                        vertical: 6,
                      ),
                      decoration: BoxDecoration(
                        color: statusColor.withOpacity(0.12),
                        borderRadius: BorderRadius.circular(999),
                      ),
                      child: Text(
                        _statusLabel(credit.statut),
                        style: TextStyle(
                          fontWeight: FontWeight.w700,
                          color: statusColor,
                          fontSize: 12,
                        ),
                      ),
                    ),
                  ],
                ),

                const SizedBox(height: 12),

                // Montant / Restant
                Row(
                  children: [
                    Expanded(
                      child: _InfoStat(
                        title: "Montant",
                        value: "${credit.montant.toStringAsFixed(2)}",
                        gradient: LinearGradient(
                          colors: const [Color(0xFF6366F1), Color(0xFF4F46E5)],
                          begin: Alignment.topLeft,
                          end: Alignment.bottomRight,
                        ),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: _InfoStat(
                        title: "Restant",
                        value: "${credit.montantRestant.toStringAsFixed(2)}",
                        gradient: LinearGradient(
                          colors: const [Color(0xFF10B981), Color(0xFF059669)],
                          begin: Alignment.topLeft,
                          end: Alignment.bottomRight,
                        ),
                      ),
                    ),
                  ],
                ),

                const SizedBox(height: 12),
                Text(
                  "Crédit du $dateFormatted",
                  style: const TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w700,
                    color: Color(0xFF111827),
                  ),
                ),

                // Motif
                if (credit.motif.trim().isNotEmpty) ...[
                  const SizedBox(height: 2),
                  Text(
                    "Motif",
                    style: const TextStyle(
                      fontSize: 12,
                      color: Color(0xFF6B7280),
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    credit.motif,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      fontSize: 14,
                      color: Color(0xFF1F2937),
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ],

                const SizedBox(height: 12),

                // // Footer: Date
                // Row(
                //   children: [
                //     const Icon(
                //       Icons.calendar_today_outlined,
                //       size: 16,
                //       color: Color(0xFF6B7280),
                //     ),
                //     const SizedBox(width: 8),
                //     Text(
                //       "Ajouté: ${credit.createdAt.toLocal().toString().split(' ').first}",
                //       style: const TextStyle(
                //         fontSize: 12,
                //         color: Color(0xFF6B7280),
                //         fontWeight: FontWeight.w600,
                //       ),
                //     ),
                //   ],
                // ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _InfoStat extends StatelessWidget {
  final String title;
  final String value;
  final Gradient gradient;

  const _InfoStat({
    required this.title,
    required this.value,
    required this.gradient,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        gradient: gradient,
        borderRadius: BorderRadius.circular(14),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title,
            style: const TextStyle(
              fontSize: 12,
              color: Colors.white70,
              fontWeight: FontWeight.w700,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            value,
            style: const TextStyle(
              fontSize: 18,
              color: Colors.white,
              fontWeight: FontWeight.w800,
            ),
          ),
        ],
      ),
    );
  }
}
