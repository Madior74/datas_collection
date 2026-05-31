import 'package:datas_collection/Widgets/my_button.dart';
import 'package:datas_collection/Widgets/my_textField.dart';
import 'package:flutter/material.dart';

class PersonalInfoStep extends StatefulWidget {
  final String firstName;
  final String lastName;
  final String email;
  final String password;
  final Function({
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
  late TextEditingController _firstNameController;
  late TextEditingController _lastNameController;
  late TextEditingController _emailController;
  late TextEditingController _passwordController;
  late TextEditingController _confirmPasswordController;
  bool _obscurePassword = true;
  bool _obscureConfirmPassword = true;

  @override
  void initState() {
    super.initState();
    _firstNameController = TextEditingController(text: widget.firstName);
    _lastNameController = TextEditingController(text: widget.lastName);
    _emailController = TextEditingController(text: widget.email);
    _passwordController = TextEditingController(text: widget.password);
    _confirmPasswordController = TextEditingController();
  }

  @override
  void dispose() {
    _firstNameController.dispose();
    _lastNameController.dispose();
    _emailController.dispose();
    _passwordController.dispose();
    _confirmPasswordController.dispose();
    super.dispose();
  }

  String? _validateEmail(String? value) {
    if (value == null || value.isEmpty) return 'Email is required';
    if (!RegExp(r'^[\w-\.]+@([\w-]+\.)+[\w-]{2,4}$').hasMatch(value)) {
      return 'Enter a valid email';
    }
    return null;
  }

  String? _validatePassword(String? value) {
    if (value == null || value.isEmpty) return 'Password is required';
    if (value.length < 8) return 'Password must be at least 8 characters';
    return null;
  }

  String? _validateConfirmPassword(String? value) {
    if (value != _passwordController.text) return 'Passwords do not match';
    return null;
  }

  void _submit() {
    if (_formKey.currentState!.validate()) {
      widget.onSaved(
        firstName: _firstNameController.text.trim(),
        lastName: _lastNameController.text.trim(),
        email: _emailController.text.trim(),
        password: _passwordController.text,
      );
      widget.onNext();
    }
  }

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      padding: const EdgeInsets.symmetric(horizontal: 24),
      child: Form(
        key: _formKey,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const SizedBox(height: 20),
            Hero(
              tag: 'illustration',
              child: Container(
                height: 120,
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    colors: [
                      const Color(0xFF6366F1).withOpacity(0.1),
                      const Color(0xFF10B981).withOpacity(0.05),
                    ],
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                  ),
                  borderRadius: BorderRadius.circular(30),
                ),
                child: Center(
                  child: Icon(
                    Icons.rocket_launch_rounded,
                    size: 60,
                    color: const Color(0xFF6366F1).withOpacity(0.7),
                  ),
                ),
              ),
            ),
            const SizedBox(height: 32),
            Text(
              'Créons votre profil',
              style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                fontWeight: FontWeight.bold,
                color: const Color(0xFF1E293B),
              ),
            ),
            const SizedBox(height: 8),
            Text(
              'Quelques informations pour démarrer.',
              style: TextStyle(color: Colors.grey.shade600, fontSize: 14),
            ),
            const SizedBox(height: 32),
            Row(
              children: [
                Expanded(
                  child: MyTextfield(
                    controller: _firstNameController,
                    icon: Icons.person_outline,
                    keyboardType: TextInputType.text,
                    labelText: 'Prénom',
                    obscureText: false,

                    validator: (value) => value == null || value.isEmpty
                        ? 'Veuiller renseigner votre prénom'
                        : null,
                  ),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: MyTextfield(
                    controller: _lastNameController,
                    icon: Icons.person_outline,
                    labelText: 'Nom',

                    validator: (value) => value == null || value.isEmpty
                        ? 'Veuiller renseigner votre nom'
                        : null,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 20),
            MyTextfield(
              labelText: "E-mail",
              controller: _emailController,
              icon: Icons.email_outlined,
              keyboardType: TextInputType.emailAddress,
              validator: _validateEmail,
            ),
            const SizedBox(height: 20),
            MyTextfield(
              controller: _passwordController,
              obscureText: _obscurePassword,
              icon: Icons.lock_outline,
              validator: _validatePassword,
              labelText: 'Password',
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
              controller: _confirmPasswordController,
              obscureText: _obscureConfirmPassword,
              icon: Icons.lock_outline,
              labelText: 'Confirm Password',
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
            const SizedBox(height: 40),
            MyButton(text: 'Continue', onPressed: _submit),
            const SizedBox(height: 32),
          ],
        ),
      ),
    );
  }
}
