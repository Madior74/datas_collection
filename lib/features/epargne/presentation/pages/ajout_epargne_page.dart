import 'package:datas_collection/core/Widgets/my_button.dart';
import 'package:datas_collection/core/Widgets/my_text_field.dart';
import 'package:datas_collection/core/Widgets/section_card.dart';
import 'package:datas_collection/core/shared/theme/colors.dart';
import 'package:datas_collection/features/cycle/presentation/provider/cycle_provider.dart';
import 'package:datas_collection/features/epargne/presentation/provider/epargne_provider.dart';
import 'package:datas_collection/features/presence/data/models/presence_model.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

class AjoutEpargnePage extends StatefulWidget {
  final String groupeId;
  final String cycleId;
  final String reunionId;
  final List<PresenceModel> membresPresents;

  const AjoutEpargnePage({
    super.key,
    required this.groupeId,
    required this.cycleId,
    required this.reunionId,
    required this.membresPresents,
  });

  @override
  State<AjoutEpargnePage> createState() => _AjoutEpargnePageState();
}

class _AjoutEpargnePageState extends State<AjoutEpargnePage> {
  final _formKey = GlobalKey<FormState>();
  final Map<String, TextEditingController> _controllers = {};
  bool _isSubmitting = false;

  @override
  void initState() {
    super.initState();
    for (final membre in widget.membresPresents) {
      _controllers[membre.membreId] = TextEditingController();
    }
  }

  @override
  void dispose() {
    for (final controller in _controllers.values) {
      controller.dispose();
    }
    super.dispose();
  }

  Future<void> _submit() async {
    //cycle actif
    final cycleProvider = context.read<CycleProvider>();
    final cycleActuel = cycleProvider.cycleActuel;
    if (cycleActuel == null || !cycleActuel.actif) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Le cycle actuel n\'est pas actif.'),
          backgroundColor: Color(0xFFEF4444),
        ),
      );
      return;
    }

    final acceptedValue = cycleActuel.part * 5;
    if (!_formKey.currentState!.validate()) return;

    final epargneProvider = context.read<EpargneProvider>();
    final entries = <({String membreId, double montant})>[];

    for (final membre in widget.membresPresents) {
      final montant = double.tryParse(
        _controllers[membre.membreId]!.text.trim(),
      );
      if (montant != null && montant > 0) {
        if (montant > acceptedValue) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(
                'Le montant pour ${membre.prenomMembre} ${membre.nomMembre} est supérieur à la valeur acceptée ($acceptedValue FCFA).',
              ),
              backgroundColor: const Color(0xFFEF4444),
            ),
          );
          return;
        }
        entries.add((membreId: membre.membreId, montant: montant));
      }
    }

    if (entries.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Veuillez saisir au moins un montant.'),
          backgroundColor: Color(0xFFEF4444),
        ),
      );
      return;
    }

    setState(() => _isSubmitting = true);

    var savedCount = 0;
    for (final entry in entries) {
      final success = await epargneProvider.createEpargne(
        cycleId: widget.cycleId,
        groupeId: widget.groupeId,
        membreId: entry.membreId,
        montant: entry.montant,
        reunionId: widget.reunionId,
      );
      if (!mounted) return;
      if (success) {
        savedCount++;
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              epargneProvider.errorMessage ??
                  'Erreur lors de l\'enregistrement.',
            ),
            backgroundColor: const Color(0xFFEF4444),
          ),
        );
        setState(() => _isSubmitting = false);
        return;
      }
    }

    if (!mounted) return;

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          savedCount == 1
              ? 'Épargne enregistrée avec succès.'
              : '$savedCount épargnes enregistrées avec succès.',
        ),
        backgroundColor: const Color(0xFF10B981),
      ),
    );
    Navigator.pop(context, true);
  }

  @override
  Widget build(BuildContext context) {
    if (widget.membresPresents.isEmpty) {
      return Scaffold(
        appBar: AppBar(
          title: const Text('Nouvelle épargne'),
          backgroundColor: primaryColor,
          foregroundColor: Colors.white,
        ),
        body: const Center(
          child: Padding(
            padding: EdgeInsets.all(24),
            child: Text(
              'Aucun membre présent pour enregistrer une épargne.',
              textAlign: TextAlign.center,
              style: TextStyle(fontSize: 16),
            ),
          ),
        ),
      );
    }

    return Scaffold(
      appBar: AppBar(
        title: const Text('Nouvelle épargne'),
        backgroundColor: primaryColor,
        foregroundColor: Colors.white,
      ),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Form(
          key: _formKey,
          child: ListView(
            children: [
              SectionCard(
                icon: Icons.savings_outlined,
                title: 'Cotisations des membres présents',
                color: secondaryColor,
                children: [
                  Text(
                    'Saisissez le montant épargné par chaque membre présent.',
                    style: TextStyle(color: textSecondaryColor, fontSize: 13),
                  ),
                  const SizedBox(height: 16),
                  ...widget.membresPresents.map((membre) {
                    return Padding(
                      padding: const EdgeInsets.only(bottom: 16),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            '${membre.prenomMembre} ${membre.nomMembre}',
                            style: const TextStyle(
                              fontWeight: FontWeight.w600,
                              fontSize: 15,
                            ),
                          ),
                          const SizedBox(height: 8),
                          MyTextfield(
                            controller: _controllers[membre.membreId],
                            labelText: 'Montant (FCFA)',
                            icon: Icons.attach_money,
                            keyboardType: TextInputType.number,
                            validator: (value) {
                              if (value == null || value.trim().isEmpty) {
                                return null;
                              }
                              final montant = double.tryParse(value.trim());
                              if (montant == null || montant <= 0) {
                                return 'Montant invalide';
                              }
                              return null;
                            },
                          ),
                        ],
                      ),
                    );
                  }),
                ],
              ),
              const SizedBox(height: 24),
              MyButton(
                text: _isSubmitting ? 'Enregistrement...' : 'Enregistrer',
                onPressed: _isSubmitting ? null : _submit,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
