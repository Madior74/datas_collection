import 'dart:math';

import 'package:datas_collection/core/shared/theme/colors.dart';
import 'package:datas_collection/features/epargne/presentation/pages/ajout_epargne_page.dart';
import 'package:datas_collection/features/epargne/presentation/provider/epargne_provider.dart';
import 'package:datas_collection/features/presence/data/models/presence_model.dart';
import 'package:datas_collection/features/presence/presentation/provider/presence_provider.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

class GestionEpargnePage extends StatefulWidget {
  final String groupeId;
  final String cycleId;
  final String reunionId;
  final List<PresenceModel> membresPresents;

  const GestionEpargnePage({
    super.key,
    required this.groupeId,
    required this.cycleId,
    required this.reunionId,
    required this.membresPresents,
  });

  @override
  State<GestionEpargnePage> createState() => _GestionEpargnePageState();
}

class _GestionEpargnePageState extends State<GestionEpargnePage> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => _loadData());
  }

  Future<void> _loadData() async {
    final epargneProv = context.read<EpargneProvider>();
    final presenceProv = context.read<PresenceProvider>();
    await epargneProv.loadEpargnesByOnlyReunion(widget.reunionId);

    await presenceProv.loadPresencesForReunion( widget.reunionId);
  }

  Future<void> _openAjoutEpargne() async {
    final added = await Navigator.push<bool>(
      context,
      MaterialPageRoute(
        builder: (context) => AjoutEpargnePage(
          groupeId: widget.groupeId,
          cycleId: widget.cycleId,
          reunionId: widget.reunionId,
          membresPresents: widget.membresPresents,
        ),
      ),
    );

    if (added == true && mounted) {
      await _loadData();
    }
  }

  String _membreLabel(String membreId) {
    for (final membre in widget.membresPresents) {
      if (membre.membreId == membreId) {
        return '${membre.prenomMembre} ${membre.nomMembre}';
      }
    }
    return 'Membre $membreId';
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Gestion des épargnes'),
        backgroundColor: primaryColor,
        foregroundColor: Colors.white,
      ),
      body: Consumer<EpargneProvider>(
        builder: (context, provider, _) {
          if (provider.isLoading && provider.epargnes.isEmpty) {
            return const Center(child: CircularProgressIndicator());
          }

          if (provider.epargnesByReunion.isEmpty) {
            return Center(
              child: Padding(
                padding: const EdgeInsets.all(24),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(
                      Icons.savings_outlined,
                      size: 56,
                      color: Colors.grey.shade400,
                    ),
                    const SizedBox(height: 16),
                    const Text(
                      'Aucune épargne enregistrée',
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      'Appuyez sur + pour ajouter les cotisations de cette réunion.',
                      textAlign: TextAlign.center,
                      style: TextStyle(color: textSecondaryColor),
                    ),
                  ],
                ),
              ),
            );
          }

          return ListView.separated(
            padding: const EdgeInsets.all(16),
            itemCount: provider.epargnesByReunion.length,
            separatorBuilder: (_, __) => const SizedBox(height: 8),
            itemBuilder: (context, index) {
              final epargne = provider.epargnesByReunion[index];
              return Card(
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
                child: ListTile(
                  leading: CircleAvatar(
                    backgroundColor: primaryColor.withValues(alpha: 0.1),
                    child: Icon(Icons.person, color: primaryColor),
                  ),
                  title: Text(
                    _membreLabel(epargne.membreId),
                    style: const TextStyle(fontWeight: FontWeight.w600),
                  ),
                  subtitle: Text(
                    '${epargne.montant.toStringAsFixed(0)} FCFA',
                    style: TextStyle(color: textSecondaryColor, fontSize: 13),
                  ),
                  trailing: Icon(Icons.savings, color: primaryColor),
                ),
              );
            },
          );
        },
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: _openAjoutEpargne,
        backgroundColor: primaryColor,
        child: const Icon(Icons.add, color: Colors.white),
      ),
    );
  }
}
