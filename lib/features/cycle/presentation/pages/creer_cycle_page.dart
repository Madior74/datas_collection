import 'package:datas_collection/features/cycle/presentation/provider/cycle_provider.dart';
import 'package:datas_collection/core/shared/theme/colors.dart';
import 'package:datas_collection/features/user/provider/user_provider.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

class CreerCyclePage extends StatefulWidget {
  final String groupeId;

  const CreerCyclePage({Key? key, required this.groupeId}) : super(key: key);

  @override
  State<CreerCyclePage> createState() => _CreerCyclePageState();
}

class _CreerCyclePageState extends State<CreerCyclePage> {
  final _formKey = GlobalKey<FormState>();
  final _numeroCycleController = TextEditingController();
  final _partController = TextEditingController();
  bool _actif = false;

  @override
  void dispose() {
    _numeroCycleController.dispose();
    _partController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Nouveau Cycle'),
        backgroundColor: primaryColor,
      ),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Form(
          key: _formKey,
          child: ListView(
            children: [
              _buildNumeroCycleField(),
              const SizedBox(height: 16),
              _buildPartField(),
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

  Widget _buildNumeroCycleField() {
    return TextFormField(
      controller: _numeroCycleController,
      keyboardType: TextInputType.number,
      decoration: const InputDecoration(
        labelText: 'Numéro du cycle',
        prefixIcon: Icon(Icons.numbers),
        border: OutlineInputBorder(),
      ),
      validator: (value) {
        if (value == null || value.trim().isEmpty) {
          return 'Veuillez entrer le numéro du cycle';
        }
        final parsed = int.tryParse(value);
        if (parsed == null || parsed <= 0) {
          return 'Numéro invalide';
        }
        return null;
      },
    );
  }

  Widget _buildPartField() {
    return TextFormField(
      controller: _partController,
      keyboardType: TextInputType.number,
      decoration: const InputDecoration(
        labelText: 'Valeur de chaque part',
        prefixIcon: Icon(Icons.pie_chart),
        border: OutlineInputBorder(),
      ),
      validator: (value) {
        if (value == null || value.trim().isEmpty) {
          return 'Veuillez entrer le nombre de parts';
        }
        final parsed = int.tryParse(value);
        if (parsed == null || parsed <= 0) {
          return 'Nombre de parts invalide';
        }
        return null;
      },
    );
  }

  Widget _buildActifSwitch() {
    return SwitchListTile(
      contentPadding: EdgeInsets.zero,
      title: const Text('Actif'),
      subtitle: const Text(
        'ATTENTION : si un cycle est déjà actif, '
        'cette action sera refusée. Utilisez le bouton "Activer" sur la liste.',
      ),
      value: _actif,
      onChanged: (value) => setState(() => _actif = value),
    );
  }

  Widget _buildSubmitButton() {
    return Consumer<CycleProvider>(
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
                  'Créer le cycle',
                  style: TextStyle(fontSize: 16, color: Colors.white),
                ),
        );
      },
    );
  }

  void _submitForm() async {
    if (!(_formKey.currentState?.validate() ?? false)) return;

    final provider = context.read<CycleProvider>();
    final userProvider = context.read<UserProvider>();

    final userData = userProvider.userData;
    final prenom = userData?['prenom']?.toString() ?? '';
    final createurEmail = userData?['email']?.toString() ?? '';
    final nom = userData?['nom']?.toString() ?? '';
    final createurNom = '$prenom $nom'.trim();
    final creatorId = userData?['uid']?.toString() ?? '';

    final numeroCycle = int.parse(_numeroCycleController.text);
    final part = int.parse(_partController.text);

    //cycle actif n'existe
    if (provider.hasActiveCycle) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text(
            'Un cycle est déjà actif. Activez-le ou désactivez-le d\'abord.',
          ),
          backgroundColor: Color(0xFFEF4444),
        ),
      );
      return;
    }

    //  unicité du numéro de cycle
    final existeDeja = provider.cycles.any((c) => c.numeroCycle == numeroCycle );
    if (existeDeja) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Le cycle numéro $numeroCycle existe déjà.'),
          backgroundColor: Color(0xFFEF4444),
        ),
      );
      return;
    }
    final success = await provider.createCycle(
      groupeId: widget.groupeId,
      numeroCycle: numeroCycle,
      part: part,
      createurEmail: createurEmail.isEmpty ? 'Inconnu' : createurEmail,
      createurNom: createurNom.isEmpty ? 'Inconnu' : createurNom,
      creatorId: creatorId,
    );

    if (!mounted) return;

    if (success) {
      Navigator.pop(context);
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text('Cycle créé avec succès!')));
    } else if (provider.errorMessage != null) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text(provider.errorMessage!)));
    }
  }
}
