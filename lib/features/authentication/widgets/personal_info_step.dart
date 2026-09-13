import 'package:datas_collection/core/Widgets/my_text_field.dart';
import 'package:datas_collection/core/shared/theme/colors.dart';
import 'package:flutter/material.dart';

// ── Widget pour RegisterScreen (PageView + Provider) ─────────────

class PersonalInfoStep extends StatefulWidget {
  final String firstName;
  final String lastName;
  final String email;
  final String password;
  final void Function({
    required String firstName,
    required String lastName,
    required String email,
    required String password,
  })
  onSaved;
  final VoidCallback onNext;

  const PersonalInfoStep({
    super.key,
    required this.firstName,
    required this.lastName,
    required this.email,
    required this.password,
    required this.onSaved,
    required this.onNext,
  });

  @override
  State<PersonalInfoStep> createState() => _PersonalInfoStepState();
}

class _PersonalInfoStepState extends State<PersonalInfoStep> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _firstNameCtrl;
  late final TextEditingController _lastNameCtrl;
  late final TextEditingController _emailCtrl;
  late final TextEditingController _passwordCtrl;
  late final TextEditingController _confirmPasswordCtrl;

  bool _obscurePassword = true;
  bool _obscureConfirmPassword = true;

  @override
  void initState() {
    super.initState();
    _firstNameCtrl = TextEditingController(text: widget.firstName);
    _lastNameCtrl = TextEditingController(text: widget.lastName);
    _emailCtrl = TextEditingController(text: widget.email);
    _passwordCtrl = TextEditingController(text: widget.password);
    _confirmPasswordCtrl = TextEditingController(text: widget.password);
  }

  @override
  void dispose() {
    _firstNameCtrl.dispose();
    _lastNameCtrl.dispose();
    _emailCtrl.dispose();
    _passwordCtrl.dispose();
    _confirmPasswordCtrl.dispose();
    super.dispose();
  }

  String? _validateEmail(String? value) {
    if (value == null || value.isEmpty) return 'L\'email est obligatoire';
    if (!RegExp(r'^[\w-\.]+@([\w-]+\.)+[\w-]{2,4}$').hasMatch(value)) {
      return 'Entrez un email valide';
    }
    return null;
  }

  String? _validatePassword(String? value) {
    if (value == null || value.isEmpty) {
      return 'Le Mot de passe est obligatoire';
    }
    if (value.length < 8) {
      return 'Le mot de passe doit contenir au moins 8 caractères';
    }
    return null;
  }

  String? _validateConfirmPassword(String? value) {
    if (value != _passwordCtrl.text) {
      return 'Les mots de passe ne correspondent pas';
    }
    return null;
  }

  void _onNext() {
    if (!_formKey.currentState!.validate()) return;
    widget.onSaved(
      firstName: _firstNameCtrl.text.trim(),
      lastName: _lastNameCtrl.text.trim(),
      email: _emailCtrl.text.trim(),
      password: _passwordCtrl.text,
    );
    widget.onNext();
  }

  @override
  Widget build(BuildContext context) {
    return Center(
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              Text(
                'Créons votre profil',
                style: Theme.of(context).textTheme.headlineLarge?.copyWith(
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 18),
              Text(
                'Quelques informations pour démarrer.',
                style: TextStyle(color: Colors.grey.shade600, fontSize: 14),
              ),
              const SizedBox(height: 32),
              Row(
                children: [
                  Expanded(
                    child: MyTextfield(
                      controller: _firstNameCtrl,
                      icon: Icons.person_outline,
                      keyboardType: TextInputType.text,
                      labelText: 'Prénom',
                      obscureText: false,

                      validator: (value) => value == null || value.isEmpty
                          ? 'Le prénom est obligatoire'
                          : null,
                    ),
                  ),
                  const SizedBox(width: 16),
                  Expanded(
                    child: MyTextfield(
                      controller: _lastNameCtrl,
                      icon: Icons.person_outline,
                      labelText: 'Nom',

                      validator: (value) => value == null || value.isEmpty
                          ? 'Le nom est obligatoire'
                          : null,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 20),
              MyTextfield(
                labelText: "E-mail",
                controller: _emailCtrl,
                icon: Icons.email_outlined,
                keyboardType: TextInputType.emailAddress,
                validator: _validateEmail,
              ),
              const SizedBox(height: 20),
              MyTextfield(
                controller: _passwordCtrl,
                obscureText: _obscurePassword,
                icon: Icons.lock_outline,
                validator: _validatePassword,
                labelText: 'Mot de Passe',
                suffixIcon: IconButton(
                  icon: Icon(
                    _obscurePassword ? Icons.visibility_off : Icons.visibility,
                  ),
                  onPressed: () =>
                      setState(() => _obscurePassword = !_obscurePassword),
                ),
              ),
              const SizedBox(height: 20),
              MyTextfield(
                controller: _confirmPasswordCtrl,
                obscureText: _obscureConfirmPassword,
                icon: Icons.lock_outline,
                labelText: 'Confirmer le mot de passe',
                validator: _validateConfirmPassword,
                suffixIcon: IconButton(
                  icon: Icon(
                    _obscureConfirmPassword
                        ? Icons.visibility_off
                        : Icons.visibility,
                  ),
                  onPressed: () => setState(
                    () => _obscureConfirmPassword = !_obscureConfirmPassword,
                  ),
                ),
              ),
              const SizedBox(height: 32),
              ElevatedButton(
                onPressed: _onNext,
                style: ElevatedButton.styleFrom(
                  minimumSize: const Size(double.infinity, 56),
                  backgroundColor: primaryColor,
                ),
                child: const Text(
                  'Suivant →',
                  style: TextStyle(color: Colors.white, fontSize: 16),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
