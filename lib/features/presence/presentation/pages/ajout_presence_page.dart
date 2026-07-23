import 'package:datas_collection/core/shared/theme/colors.dart';
import 'package:datas_collection/features/cotisation_fonds/presentation/provider/cotisation_fonds_provider.dart';
import 'package:datas_collection/features/membres/data/models/membre_model.dart';
import 'package:datas_collection/features/membres/presentation/provider/membre_provider.dart';
import 'package:datas_collection/features/presence/presentation/pages/presence_page.dart';
import 'package:datas_collection/features/presence/presentation/provider/presence_provider.dart';
import 'package:datas_collection/features/reunions/data/models/reunion_model.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

/// Page d'enregistrement de présence, appelée juste après la création d'une réunion.
/// Charge les membres du groupe, initialise les présences puis affiche la saisie.
class AjoutPresencePage extends StatefulWidget {
  final String groupeId;
  final ReunionModel reunion;

  const AjoutPresencePage({
    super.key,
    required this.groupeId,
    required this.reunion,
  });

  @override
  State<AjoutPresencePage> createState() => _AjoutPresencePageState();
}

class _AjoutPresencePageState extends State<AjoutPresencePage> {
  List<MembreModel>? _membres;
  String? _error;
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => _initialize());
  }

  Future<void> _initialize() async {
    setState(() {
      _loading = true;
      _error = null;
    });

    final membreProvider = context.read<MembreProvider>();
    await membreProvider.loadMembresByGroupe(
      widget.groupeId,
      widget.reunion.cycleId,
    );

    if (!mounted) return;
    final ctsFondsProvider = context.read<CotisationFondsProvider>();
    await ctsFondsProvider.getCotisationsByReunion(
      widget.groupeId,
      widget.reunion.cycleId,
      widget.reunion.id,
    );
    final membres = membreProvider.membres;
    if (membres.isEmpty) {
      setState(() {
        _loading = false;
        _error =
            'Aucun membre dans ce groupe. Ajoutez des membres avant d\'enregistrer la présence.';
      });
      return;
    }

    final presenceProvider = context.read<PresenceProvider>();
    presenceProvider.clearPresences();

    final success = await presenceProvider.initPresences(
      groupeId: widget.groupeId,
      cycleId: widget.reunion.cycleId,
      reunionId: widget.reunion.id,
      membres: membres,
    );
    await ctsFondsProvider.generateCotisation(
      groupeId: widget.groupeId,
      reunionId: widget.reunion.id,
      cycleId: widget.reunion.cycleId,
      membresIds: membres.map((m) => m.id).toList(),
    );
    if (!mounted) return;

    if (success) {
      setState(() {
        _membres = membres;
        _loading = false;
      });
    } else {
      setState(() {
        _loading = false;
        _error =
            presenceProvider.errorMessage ??
            'Impossible d\'initialiser les présences.';
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    if (_loading) {
      return Scaffold(
        appBar: AppBar(
          title: const Text('Enregistrer la présence'),
          backgroundColor: primaryColor,
          foregroundColor: Colors.white,
        ),
        body: const Center(child: CircularProgressIndicator()),
      );
    }

    if (_error != null) {
      return Scaffold(
        appBar: AppBar(
          title: const Text('Enregistrer la présence'),
          backgroundColor: primaryColor,
          foregroundColor: Colors.white,
        ),
        body: Center(
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(Icons.error_outline, size: 48, color: Colors.red.shade400),
                const SizedBox(height: 12),
                Text(
                  _error!,
                  textAlign: TextAlign.center,
                  style: const TextStyle(fontSize: 16),
                ),
                const SizedBox(height: 16),
                FilledButton.icon(
                  onPressed: _initialize,
                  icon: const Icon(Icons.refresh),
                  label: const Text('Réessayer'),
                ),
                const SizedBox(height: 8),
                TextButton(
                  onPressed: () => Navigator.pop(context, true),
                  child: const Text('Continuer sans présence'),
                ),
              ],
            ),
          ),
        ),
      );
    }

    return PresencePage(
      reunion: widget.reunion,
      membres: _membres!,
      fromCreation: true,
    );
  }
}
