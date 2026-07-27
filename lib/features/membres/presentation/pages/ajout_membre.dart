import 'package:datas_collection/features/membres/presentation/provider/membre_provider.dart';
import 'package:datas_collection/features/user/provider/user_provider.dart';
import 'package:datas_collection/core/Widgets/my_button.dart';
import 'package:datas_collection/core/Widgets/my_text_field.dart';
import 'package:datas_collection/core/Widgets/section_card.dart';
import 'package:datas_collection/core/shared/theme/colors.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

class NewMembre extends StatefulWidget {
  final String groupeId;
  final String cycleId;
  const NewMembre({super.key, required this.groupeId, required this.cycleId});

  @override
  State<NewMembre> createState() => _NewMembreState();
}

class _NewMembreState extends State<NewMembre> {
  final _formKey = GlobalKey<FormState>();
  final _nomController = TextEditingController();
  final _prenomController = TextEditingController();
  final _telephoneCtrl = TextEditingController();
  DateTime? _selectedDate;

  String _selectedSexe = 'Masculin';

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      final userProvider = context.read<UserProvider>();
      if (userProvider.userData == null) {
        userProvider.loadUserData();
      }
    });
  }

  //date

  @override
  Widget build(BuildContext context) {
    final userProvider = Provider.of<UserProvider>(context);
    if (userProvider.isLoading) {
      return Scaffold(
        appBar: AppBar(title: Text('Nouveau Membre')),
        body: Center(child: CircularProgressIndicator()),
      );
    }
    return Scaffold(
      appBar: AppBar(
        title: const Text('Nouveau Membre'),
        backgroundColor: primaryColor,
      ),

      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Form(
          key: _formKey,

          child: ListView(
            children: [
              //Section Card
              SectionCard(
                icon: Icons.person_2_sharp,
                title: 'Informations personnelle',
                color: secondaryColor,
                children: [
                  MyTextfield(
                    controller: _prenomController,
                    labelText: 'Prénom',

                    icon: Icons.person,
                    validator: (value) {
                      if (value == null || value.isEmpty) {
                        return 'Veuillez entrer votre prénom';
                      }
                      return null;
                    },
                  ),
                  SizedBox(height: 20),
                  MyTextfield(
                    controller: _nomController,
                    labelText: 'Nom',

                    icon: Icons.person,
                    validator: (value) {
                      if (value == null || value.isEmpty) {
                        return 'Veuillez entrer  votre nom';
                      }
                      return null;
                    },
                  ),
                  const SizedBox(height: 20),
                  InkWell(
                    onTap: () async {
                      final DateTime? picked = await showDatePicker(
                        context: context,
                        initialDate: _selectedDate ?? DateTime.now(),
                        firstDate: DateTime(1900),
                        lastDate: DateTime.now(),
                      );
                      if (picked != null && picked != _selectedDate) {
                        setState(() {
                          _selectedDate = picked;
                        });
                      }
                    },
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                        vertical: 15,
                        horizontal: 10,
                      ),
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(12),
                        color: primaryColor,
                      ),
                      child: Row(
                        children: [
                          Icon(Icons.calendar_today, color: Colors.white),
                          const SizedBox(width: 10),
                          Text(
                            _selectedDate == null
                                ? 'Date de Naissance'
                                : '${_selectedDate!.day}/${_selectedDate!.month}/${_selectedDate!.year}',
                            style: const TextStyle(
                              color: Colors.white,
                              fontSize: 18,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                  SizedBox(height: 20),
                  MyTextfield(
                    keyboardType: TextInputType.phone,
                    controller: _telephoneCtrl,
                    labelText: 'Téléphone',
                    icon: Icons.phone,
                    validator: (value) {
                      if (value == null || value.isEmpty) {
                        return 'Veuillez entrer le téléphone ';
                      }
                      return null;
                    },
                  ),

                  const SizedBox(height: 20),

                  //Sexe
                  Padding(
                    padding: const EdgeInsets.all(8.0),
                    child: Row(
                      children: [
                        Expanded(
                          child: Row(
                            children: [
                              Radio<String>(
                                value: 'Masculin',
                                groupValue: _selectedSexe,
                                onChanged: (value) {
                                  setState(() {
                                    _selectedSexe = value!;
                                  });
                                },
                              ),
                              const Text('Masculin'),
                            ],
                          ),
                        ),
                        Expanded(
                          child: Row(
                            children: [
                              Radio<String>(
                                value: 'Féminin',
                                groupValue: _selectedSexe,
                                onChanged: (value) {
                                  setState(() {
                                    _selectedSexe = value!;
                                  });
                                },
                              ),
                              const Text('Féminin'),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 32),
                  MyButton(onPressed: _submitForm, text: "Ajouter membre"),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  void _submitForm() async {
    if (_formKey.currentState!.validate()) {
      final userProvider = Provider.of<UserProvider>(context, listen: false);

      if (userProvider.userData == null) {
        await userProvider.loadUserData();
      }

      if (userProvider.userData == null) {
        if (!mounted) return;
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text(
              'Profil utilisateur introuvable. Déconnectez-vous puis reconnectez-vous.',
            ),
          ),
        );
        return;
      }

      final memmbreProvider = context.read<MembreProvider>();
      final userData = userProvider.userData!;
      final prenom = userData['prenom']?.toString() ?? '';
      final nom = userData['nom']?.toString() ?? '';
      final createurNom = '$prenom $nom'.trim();

      final success = await memmbreProvider.createMembre(
        nom: _nomController.text.trim(),
        groupeId: widget.groupeId,
        cycleId: widget.cycleId,
        prenom: _prenomController.text.trim(),
        dataNaissance: _selectedDate ?? DateTime.now(),
        telephone: _telephoneCtrl.text.trim(),
        sexe: _selectedSexe,
        createur: createurNom,
      );

      if (!mounted) return;

      if (success) {
        Navigator.pop(context, true);
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Membre ajouté avec succès!')),
        );
      } else if (memmbreProvider.errorMessage != null) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text(memmbreProvider.errorMessage!)));
      }
    }
  }

  @override
  void dispose() {
    _nomController.dispose();
    _prenomController.dispose();
    _telephoneCtrl.dispose();

    super.dispose();
  }
}
