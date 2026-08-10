import 'package:datas_collection/features/cycle/presentation/pages/liste_cycles_page.dart';
import 'package:datas_collection/features/cycle/presentation/provider/cycle_provider.dart';
import 'package:flutter/material.dart';

class CycleGuard {
  static Future<void> verifierEtRediriger(
    BuildContext context,
    CycleProvider provider,
  ) async {
    final cycleActuel = provider.cycleActuel;

    if (cycleActuel == null || !cycleActuel.actif) {
      if (!context.mounted) return;

      final goToActivation = await showDialog<bool>(
        context: context,
        barrierDismissible: false,
        builder: (context) => AlertDialog(
          icon: const Icon(Icons.warning_amber_rounded, color: Colors.orange, size: 48),
          title: const Text('Aucun cycle actif'),
          content: const Text(
            'Vous devez activer un cycle pour effectuer cette action. '
            'Voulez-vous accéder à la gestion des cycles ?',
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context, false),
              child: const Text('Annuler'),
            ),
            ElevatedButton(
              onPressed: () => Navigator.pop(context, true),
              style: ElevatedButton.styleFrom(backgroundColor: Colors.orange),
              child: const Text('Activer un cycle'),
            ),
          ],
        ),
      );

      if (goToActivation == true && context.mounted) {
        Navigator.pushReplacement(
          context,
          MaterialPageRoute(
            builder: (context) => ListeCyclesPage(
              groupeId: '',
              nomGroupe: '',
              dateCreationGroupe: DateTime.now(),
            ),
          ),
        );
      }
      return;
    }
  }
}