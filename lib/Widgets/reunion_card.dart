import 'package:flutter/material.dart';

class ReunionCard extends StatelessWidget {
  final String groupName;
  final void Function()? deleteButtton;
  final void Function()? detailButtton;

  final String dateReunion;
  final double presence;
  final double fondsDeCredit;
  final double valeurEpargne;

  const ReunionCard({
    super.key,
    required this.groupName,
    required this.dateReunion,
    required this.presence,
    required this.fondsDeCredit,
    required this.valeurEpargne,
    this.deleteButtton,
    this.detailButtton,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      elevation: 5,
      margin: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      child: Container(
        padding: const EdgeInsets.all(12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Données de la réunion',
              style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 18),
            ),
            const SizedBox(height: 8),
            Row(
              children: [
                const Icon(Icons.calendar_today, size: 16),
                const SizedBox(width: 8),
                Text('Date:'),
                const SizedBox(width: 10),
                Text(dateReunion.split('T')[0]),
              ],
            ),
            const SizedBox(height: 8),
            Row(
              children: [
                const Icon(Icons.group, size: 16),
                const SizedBox(width: 8),
                Text('Présence:'),
                const SizedBox(width: 10),
                Text('${presence.toStringAsFixed(1)}%'),
              ],
            ),
            const SizedBox(height: 8),
            Row(
              children: [
                const Icon(Icons.account_balance_wallet, size: 16),
                const SizedBox(width: 8),
                Text('Solde en caisse:'),
                const SizedBox(width: 10),
                Text(fondsDeCredit.toString()),
              ],
            ),
            const SizedBox(height: 8),

            Row(
              children: [
                const Icon(Icons.account_balance_wallet, size: 16),
                const SizedBox(width: 8),
                Text('Valeur  epargne:'),
                const SizedBox(width: 10),
                Text(valeurEpargne.toString()),
              ],
            ),
            const SizedBox(height: 12),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Align(
                  alignment: Alignment.centerRight,
                  child: TextButton.icon(
                    onPressed: detailButtton,
                    label: const Text('Voir les détails'),
                    icon: const Icon(Icons.visibility),
                  ),
                ),

                Align(
                  alignment: Alignment.centerRight,
                  child: TextButton.icon(
                    onPressed: deleteButtton,
                    icon: Icon(Icons.delete, color: Colors.red),
                    label: Text(
                      'Supprimer',
                      style: TextStyle(color: Colors.red),
                    ),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
