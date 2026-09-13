import 'package:datas_collection/core/shared/theme/colors.dart';
import 'package:datas_collection/features/authentication/controller/registration_controller.dart';
import 'package:datas_collection/features/dashboard/dashboard_screen.dart';
import 'package:datas_collection/features/user/provider/user_provider.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:provider/provider.dart';

const List<String> kProfils = [
  'Facilitateur de développement',
  'Agent villageois',
  'Volontaire Communautaire',
    'Gestionnaire de projet (LH,BSL)',
];

class Step3ProfileScreen extends ConsumerStatefulWidget {
  const Step3ProfileScreen({super.key});

  @override
  ConsumerState<Step3ProfileScreen> createState() => _Step3ProfileScreenState();
}

class _Step3ProfileScreenState extends ConsumerState<Step3ProfileScreen> {
  String? _selectedProfil;
  bool _submitted = false;

  Future<void> _onCreateAccount() async {
    setState(() => _submitted = true);
    if (_selectedProfil == null) return;

    ref
        .read(registrationControllerProvider.notifier)
        .updateProfil(_selectedProfil!);

    await ref.read(registrationControllerProvider.notifier).createAccount();
  }

  @override
  Widget build(BuildContext context) {
    final state = ref.watch(registrationControllerProvider);
    // Écouter les changements d'état
    ref.listen(registrationControllerProvider, (prev, next)async {
      if (next is AsyncError) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Erreur : ${next.error}'),
            backgroundColor: Colors.red,
          ),
        );
      }
     if (next is AsyncData && next.value == true) {
            await context.read<UserProvider>().loadUserData();

    if (!context.mounted) return;
    Navigator.of(context).pushAndRemoveUntil(
      MaterialPageRoute(builder: (_) => const DashboardScreen()),
      (route) => false,
    );
  }
    });

    return Scaffold(
      appBar: AppBar(title: const Text('Étape 3/3 — Profil')),
      body: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const Text(
              'Sélectionnez votre profil *',
              style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
            ),

            // ── RADIO BUTTONS ─────────────────────
            ...kProfils.map(
              (profil) => RadioListTile<String>(
                title: Text(profil),
                value: profil,
                groupValue: _selectedProfil,
                activeColor: Colors.deepPurple,
                onChanged: (value) => setState(() {
                  _selectedProfil = value;
                }),
              ),
            ),

            // Afficher erreur si soumis sans sélection
            if (_submitted && _selectedProfil == null)
              const Padding(
                padding: EdgeInsets.only(left: 16),
                child: Text(
                  'Veuillez choisir un profil',
                  style: TextStyle(color: Colors.red),
                ),
              ),

            const Spacer(),

            // ── BOUTONS NAVIGATION ────────────────
            Row(
              children: [
                Expanded(
                  child: OutlinedButton(
                    onPressed: state is AsyncLoading
                        ? null
                        : () => Navigator.pop(context),
                    child: const Text('← Retour'),
                  ),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: ElevatedButton(
                    onPressed: state is AsyncLoading ? null : _onCreateAccount,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.deepPurple,
                      minimumSize: const Size(double.infinity, 56),
                    ),
                    child: state is AsyncLoading
                        ? const CircularProgressIndicator(color: Colors.white)
                        : const Text(
                            'Créer le compte ✓',
                            style: TextStyle(color: Colors.white),
                          ),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

// ── Widget pour RegisterScreen (PageView + Provider) ─────────────

class ProfileStep extends StatefulWidget {
  final String selectedProfile;
  final ValueChanged<String> onProfileSelected;
  final VoidCallback onNext;
  final VoidCallback onBack;

  const ProfileStep({
    super.key,
    required this.selectedProfile,
    required this.onProfileSelected,
    required this.onNext,
    required this.onBack,
  });

  @override
  State<ProfileStep> createState() => _ProfileStepState();
}

class _ProfileStepState extends State<ProfileStep> {
  String? _profile;
  bool _submitted = false;

  @override
  void initState() {
    super.initState();
    _profile = widget.selectedProfile.isEmpty ? null : widget.selectedProfile;
  }

  void _onNext() {
    setState(() => _submitted = true);
    if (_profile == null) return;
    widget.onProfileSelected(_profile!);
    widget.onNext();
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            'Votre profil',
            style: Theme.of(
              context,
            ).textTheme.headlineSmall?.copyWith(fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 16),
          ...kProfils.map(
            (profil) => RadioListTile<String>(
              title: Text(profil),
              value: profil,
              groupValue: _profile,
              activeColor: primaryColor,
              onChanged: (v) => setState(() => _profile = v),
            ),
          ),
          if (_submitted && _profile == null)
            const Text(
              'Veuillez choisir un profil',
              style: TextStyle(color: Colors.red),
            ),
          const Spacer(),
          Row(
            children: [
              Expanded(
                child: OutlinedButton(
                  onPressed: widget.onBack,
                  child: const Text('← Retour'),
                ),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: ElevatedButton(
                  onPressed: _onNext,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: primaryColor,
                  ),
                  child: const Text(
                    'Suivant →',
                    style: TextStyle(color: Colors.white),
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
