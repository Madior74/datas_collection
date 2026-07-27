import 'package:datas_collection/core/Widgets/my_button.dart';
import 'package:datas_collection/core/Widgets/my_text_field.dart';
import 'package:datas_collection/core/Widgets/section_card.dart';
import 'package:datas_collection/core/shared/theme/colors.dart';
import 'package:datas_collection/features/credit/data/models/model_credit.dart';
import 'package:datas_collection/features/credit/data/models/statut_credit.dart';
import 'package:datas_collection/features/credit/presentation/provider/credit_provider.dart';
import 'package:datas_collection/features/remboursement/presentation/provider/remboursement_provider.dart';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';

const _remboursementColor = Color(0xFF10B981);

class AjoutRemboursementPage extends StatefulWidget {
  final ModelCredit credit;
  final String groupeId;
  final String cycleId;
  final String reunionId;
  final String membreLabel;

  const AjoutRemboursementPage({
    super.key,
    required this.credit,
    required this.groupeId,
    required this.cycleId,
    required this.reunionId,
    required this.membreLabel,
  });

  @override
  State<AjoutRemboursementPage> createState() => _AjoutRemboursementPageState();
}

class _AjoutRemboursementPageState extends State<AjoutRemboursementPage> {
  final _montantControllers = TextEditingController();

  final _formKey = GlobalKey<FormState>();
  DateTime _selectedDate = DateTime.now();
  bool _isSubmitting = false;

  @override
  void initState() {
    super.initState();
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;

    final montant = double.parse(_montantControllers.text.trim());

    setState(() => _isSubmitting = true);
    final provider = context.read<RemboursementProvider>();
    final creditProvider = context.read<CreditProvider>();
    final credit = widget.credit;

    final success = await provider.createRemboursement(
      groupeId: widget.groupeId,
      cycleId: widget.cycleId,
      reunionId: widget.reunionId,
      creditId: widget.credit.id,
      membreId: credit.membreId,
      montant: montant,
      dateRemboursement: _selectedDate,
    );
    //le montant
    final nouveauMontantRestant = credit.montantRestant - montant;
    //le statut
    final nouveauStatut = nouveauMontantRestant <= 0
        ? StatutCredit.solde
        : StatutCredit.enCours;

    await creditProvider.updateCredit(
      widget.groupeId,
      widget.cycleId,
      widget.reunionId,
      widget.credit.id,
      nouveauMontantRestant,
      nouveauStatut,
    );
    if (!mounted) return;

    if (success) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Remboursement enregistré avec succès.'),
          backgroundColor: Color(0xFF10B981),
        ),
      );
      Navigator.pop(context, true);
    } else {
      setState(() => _isSubmitting = false);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            provider.errorMessage ?? 'Erreur lors de l\'enregistrement.',
          ),
          backgroundColor: const Color(0xFFEF4444),
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final currencyFormat = NumberFormat('#,##0', 'fr_FR');
    if (widget.credit.membreId.isEmpty) {
      return Scaffold(
        appBar: AppBar(
          title: const Text('Nouveau remboursement'),
          backgroundColor: primaryColor,
          foregroundColor: Colors.white,
        ),
        body: Center(child: Text("Aucun membre trouvé")),
      );
    }

    return Scaffold(
      appBar: AppBar(
        title: const Text('Nouveau remboursement'),
        backgroundColor: primaryColor,
        foregroundColor: Colors.white,
      ),
      body: _newRemboursement(),
    );
  }

  Widget _newRemboursement() {
    return Padding(
      padding: const EdgeInsets.all(16),
      child: Form(
        key: _formKey,
        child: ListView(
          children: [
            SectionCard(
              icon: Icons.credit_score_sharp,
              title: "Remboursement du crédit",
              color: _remboursementColor,
              children: [
                Text(
                  'Saisissez le montant de remboursement .',
                  style: TextStyle(color: textSecondaryColor, fontSize: 13),
                ),

                SizedBox(height: 16),

                Padding(
                  padding: EdgeInsetsGeometry.only(bottom: 16),
                  child: Column(
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.start,
                        children: [
                          Text(
                            widget.membreLabel,
                            style: const TextStyle(
                              fontWeight: FontWeight.w600,
                              fontSize: 15,
                            ),
                          ),
                        ],
                      ),
                      SizedBox(height: 8),
                      MyTextfield(
                        controller: _montantControllers,
                        icon: Icons.attach_money,
                        labelText: "Montant",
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
                ),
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
    );
  }

  @override
  void dispose() {
    _montantControllers.dispose();
    super.dispose();
  }
}
