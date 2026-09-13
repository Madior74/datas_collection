import 'package:datas_collection/core/Widgets/my_button.dart';
import 'package:datas_collection/core/Widgets/my_text_field.dart';
import 'package:datas_collection/core/Widgets/section_card.dart';
import 'package:datas_collection/core/shared/theme/colors.dart';
import 'package:datas_collection/features/credit/data/models/statut_credit.dart';
import 'package:datas_collection/features/credit/presentation/provider/credit_provider.dart';
import 'package:datas_collection/features/epargne/presentation/provider/epargne_provider.dart';
import 'package:datas_collection/features/presence/data/models/presence_model.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

const _creditColor = Color(0xFF6366F1);

class AjoutCreditPage extends StatefulWidget {
  final String groupeId;
  final String cycleId;
  final String reunionId;
  final List<PresenceModel> membresPresents;

  const AjoutCreditPage({
    super.key,
    required this.groupeId,
    required this.cycleId,
    required this.reunionId,
    required this.membresPresents,
  });

  @override
  State<AjoutCreditPage> createState() => _AjoutCreditPageState();
}

class _AjoutCreditPageState extends State<AjoutCreditPage> {
  final _formKey = GlobalKey<FormState>();
  final Map<String, TextEditingController> _montantControllers = {};
  final Map<String, TextEditingController> _beneficeControllers = {};
  final Map<String, TextEditingController> _motifControllers = {};
  bool _isSubmitting = false;

  @override
  void initState() {
    super.initState();
    for (final membre in widget.membresPresents) {
      _montantControllers[membre.membreId] = TextEditingController();
      _motifControllers[membre.membreId] = TextEditingController();
      _beneficeControllers[membre.membreId] = TextEditingController();
    }
  }

  @override
  void dispose() {
    for (final controller in _montantControllers.values) {
      controller.dispose();
    }
    for (final controller in _motifControllers.values) {
      controller.dispose();
    }
    for (final controller in _beneficeControllers.values) {
      controller.dispose();
    }
    super.dispose();
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;

    final creditProvider = context.read<CreditProvider>();
    final epargneProvider = context.read<EpargneProvider>();

    final entries =
        <({String membreId, double montant, int benefice, String motif})>[];

    for (final membre in widget.membresPresents) {
      final totalEpargne = epargneProvider.getEpargneTotalByMembre(
        membre.membreId,
      );
      final totalCredit = creditProvider.getCreditTotalByMembre(
        membre.membreId,
      );
      final limitEpargne = totalEpargne * 3;

      final montant = double.tryParse(
        _montantControllers[membre.membreId]!.text.trim(),
      );

      final benefice = int.tryParse(
        _beneficeControllers[membre.membreId]!.text.trim(),
      );

      if (montant != null && montant > 0 && benefice!=null && benefice >0) {
        if (montant >= limitEpargne) {}

        if (totalCredit >= limitEpargne) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(
                "Désolé la limite de crédit est atteinte pour le membre ${membre.prenomMembre}  ${membre.nomMembre}",
              ),
            ),
          );

          return;
        }

        if ((totalCredit + montant) > limitEpargne) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(
                "Veuillez réduire le montant la limite de crédit est atteinte pour le membre ${membre.prenomMembre}  ${membre.nomMembre}",
              ),
            ),
          );

          return;
        }

        entries.add((
          benefice: benefice,
          membreId: membre.membreId,
          montant: montant,
          motif: _motifControllers[membre.membreId]!.text.trim(),
        ));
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
      final success = await creditProvider.createCredit(
        montantRestant: entry.montant,
        statutCredit: StatutCredit.enCours,
        cycleId: widget.cycleId,
        groupeId: widget.groupeId,
        membreId: entry.membreId,
        benefice: entry.benefice,
        montant: entry.montant,
        motif: entry.motif,
        reunionId: widget.reunionId,
      );
      if (!mounted) return;
      if (success) {
        savedCount++;
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              creditProvider.errorMessage ??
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
              ? 'Crédit enregistré avec succès.'
              : '$savedCount crédits enregistrés avec succès.',
        ),
        backgroundColor: const Color(0xFF10B981),
      ),
    );
    Navigator.pop(context, true);

    await creditProvider.loadCreditByGroupeCycleReunion(
      widget.groupeId,
      widget.cycleId,
      widget.reunionId,
    );
  }

  @override
  Widget build(BuildContext context) {
    if (widget.membresPresents.isEmpty) {
      return Scaffold(
        appBar: AppBar(
          title: const Text('Nouveau crédit'),
          backgroundColor: primaryColor,
          foregroundColor: Colors.white,
        ),
        body: const Center(
          child: Padding(
            padding: EdgeInsets.all(24),
            child: Text(
              'Aucun membre présent pour enregistrer un crédit.',
              textAlign: TextAlign.center,
              style: TextStyle(fontSize: 16),
            ),
          ),
        ),
      );
    }

    return Scaffold(
      appBar: AppBar(
        title: const Text('Nouveau crédit'),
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
                icon: Icons.credit_card_outlined,
                title: 'Crédits des membres présents',
                color: _creditColor,
                children: [
                  Text(
                    'Saisissez le montant et le motif du prêt pour chaque membre.',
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
                            controller: _montantControllers[membre.membreId],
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

                          SizedBox(height: 8,),
                          MyTextfield(
                            controller: _montantControllers[membre.membreId],
                            labelText: 'Bénéfice (FCFA)',
                            icon: Icons.trending_up,
                            keyboardType: const TextInputType.numberWithOptions(
                              decimal: false,
                            ),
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
                          const SizedBox(height: 8),
                          MyTextfield(
                            controller: _motifControllers[membre.membreId],
                            labelText: 'Motif du prêt',
                            icon: Icons.description,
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
