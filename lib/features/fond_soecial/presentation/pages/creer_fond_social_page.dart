import 'package:datas_collection/features/fond_soecial/presentation/provider/fond_social_provider.dart';
import 'package:datas_collection/core/shared/theme/colors.dart';
import 'package:datas_collection/features/user/provider/user_provider.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

class CreerFondSocialPage extends StatefulWidget {
  final String groupeId;
  final String cycleId;

  const CreerFondSocialPage({Key? key, required this.groupeId, required this.cycleId})
    : super(key: key);

  @override
  State<CreerFondSocialPage> createState() => _CreerFondSocialPageState();
}

class _CreerFondSocialPageState extends State<CreerFondSocialPage> {
  final _formKey = GlobalKey<FormState>();
  final _nomController = TextEditingController();
  final _montantController = TextEditingController();
  final _descriptionController = TextEditingController();
  bool _estObligatoire = true;
  bool _actif = true;

  @override
  void dispose() {
    _nomController.dispose();
    _montantController.dispose();
    _descriptionController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Nouveau Fond Social'),
        backgroundColor: primaryColor,
      ),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Form(
          key: _formKey,
          child: ListView(
            children: [
              _buildNomField(),
              const SizedBox(height: 16),
              _buildMontantField(),
              const SizedBox(height: 16),
              _buildDescriptionField(),
              const SizedBox(height: 16),
              _buildEstObligatoireSwitch(),
              const SizedBox(height: 16),
              _buildActifSwitch(),
              const SizedBox(height: 32),
              _buildSubmitButton(),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildNomField() {
    return TextFormField(
      controller: _nomController,
      textCapitalization: TextCapitalization.words,
      decoration: const InputDecoration(
        labelText: 'Nom du fond',
        prefixIcon: Icon(Icons.account_balance_wallet),
        border: OutlineInputBorder(),
      ),
      validator: (value) {
        if (value == null || value.trim().isEmpty) {
          return 'Veuillez entrer le nom du fond';
        }
        return null;
      },
    );
  }

  Widget _buildMontantField() {
    return TextFormField(
      controller: _montantController,
      keyboardType: const TextInputType.numberWithOptions(decimal: true),
      decoration: const InputDecoration(
        labelText: 'Montant obligatoire (FCFA)',
        prefixIcon: Icon(Icons.money),
        border: OutlineInputBorder(),
      ),
      validator: (value) {
        if (value == null || value.trim().isEmpty) {
          return 'Veuillez entrer le montant';
        }
        final parsed = double.tryParse(value.replaceAll(',', '.'));
        if (parsed == null || parsed <= 0) {
          return 'Montant invalide';
        }
        return null;
      },
    );
  }

  Widget _buildDescriptionField() {
    return TextFormField(
      controller: _descriptionController,
      maxLines: 3,
      decoration: const InputDecoration(
        labelText: 'Description (optionnel)',
        prefixIcon: Icon(Icons.description_outlined),
        border: OutlineInputBorder(),
      ),
    );
  }

  Widget _buildEstObligatoireSwitch() {
    return SwitchListTile(
      contentPadding: EdgeInsets.zero,
      title: const Text('Est obligatoire'),
      subtitle: const Text('Les membres doivent cotiser à chaque réunion'),
      value: _estObligatoire,
      onChanged: (value) => setState(() => _estObligatoire = value),
    );
  }

  Widget _buildActifSwitch() {
    return SwitchListTile(
      contentPadding: EdgeInsets.zero,
      title: const Text('Actif'),
      subtitle: const Text('Ce fond est actuellement actif'),
      value: _actif,
      onChanged: (value) => setState(() => _actif = value),
    );
  }

  Widget _buildSubmitButton() {
    return Consumer<FondSocialProvider>(
      builder: (context, provider, child) {
        return ElevatedButton(
          onPressed: provider.isLoading ? null : _submitForm,
          style: ElevatedButton.styleFrom(
            backgroundColor: primaryColor,
            padding: const EdgeInsets.symmetric(vertical: 20),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(12),
            ),
          ),
          child: provider.isLoading
              ? const SizedBox(
                  height: 20,
                  width: 20,
                  child: CircularProgressIndicator(
                    strokeWidth: 2,
                    color: Colors.white,
                  ),
                )
              : const Text(
                  'Créer le fond',
                  style: TextStyle(fontSize: 16, color: Colors.white),
                ),
        );
      },
    );
  }

  void _submitForm() async {
    if (!(_formKey.currentState?.validate() ?? false)) return;

    final provider = context.read<FondSocialProvider>();
    final montant = double.parse(_montantController.text.replaceAll(',', '.'));
    final userProvider = context.read<UserProvider>();

    final success = await provider.createFond(
      groupeId: widget.groupeId,
      cycleId: widget.cycleId,
      nom: _nomController.text.trim(),
      montantObligatoire: montant,
      creePar: userProvider.userEmail,
      description: _descriptionController.text.trim(),
      estObligatoire: _estObligatoire,
      actif: _actif,
    );
    print("donnees envoyes :${success}");

    if (!mounted) return;

    if (success != null) {
      Navigator.pop(context);
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Fond social créé avec succès!')),
      );
    } else if (provider.errorMessage != null) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text(provider.errorMessage!)));
    }
  }
}
