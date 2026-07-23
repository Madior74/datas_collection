import 'dart:async';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:datas_collection/features/authentication/model/role.dart';
import 'package:datas_collection/features/dashboard/dashboard_screen.dart';
import 'package:datas_collection/features/user/provider/user_provider.dart';
import 'package:firebase_auth/firebase_auth.dart' as auth;
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

const List<String> kClusters = [
  'Kaffrine',
  'Koungheul',
  'Kédougou',
  'Saraya',
  'Tambacounda',
  'Kolda',
  'Oussouye',
];

const List<String> kProfils = [
  'Facilitateur de développement',
  'Agent villageois',
  'Volontaire Communautaire',
];

/// Écran affiché juste après une connexion Google réussie,
/// quand le profil Firestore de l'utilisateur est incomplet.
/// Demande le cluster puis le profil, puis enregistre et redirige.
class GoogleOnboardingScreen extends StatefulWidget {
  const GoogleOnboardingScreen({super.key});

  @override
  State<GoogleOnboardingScreen> createState() => _GoogleOnboardingScreenState();
}

class _GoogleOnboardingScreenState extends State<GoogleOnboardingScreen> {

  final _pageController = PageController();
  final _formKey = GlobalKey<FormState>();

  String? _cluster;
  String? _profil;
  bool _profilSubmitted = false;
  bool _isSaving = false;
  String? _errorMessage;

  int _currentPage = 0;

  @override
  void dispose() {
    _pageController.dispose();
    super.dispose();
  }

  void _goToProfilStep() {
    if (!_formKey.currentState!.validate()) return;
    setState(() => _currentPage = 1);
    _pageController.nextPage(
      duration: const Duration(milliseconds: 300),
      curve: Curves.easeInOut,
    );
  }

  void _goBackToClusterStep() {
    setState(() => _currentPage = 0);
    _pageController.previousPage(
      duration: const Duration(milliseconds: 300),
      curve: Curves.easeInOut,
    );
  }

  Future<void> _onFinish() async {
    debugPrint('ONBOARDING: _onFinish start');
    setState(() => _profilSubmitted = true);
    if (_profil == null) {
      debugPrint('ONBOARDING: profil is null, aborting');
      return;
    }

    final user = auth.FirebaseAuth.instance.currentUser;
    if (user == null) {
      debugPrint('ONBOARDING: no current user');
      setState(() => _errorMessage = "Aucun utilisateur connecté.");
      return;
    }

    debugPrint('ONBOARDING: saving to Firestore uid=${user.uid}');
    setState(() {
      _isSaving = true;
      _errorMessage = null;
    });

    try {
      await FirebaseFirestore.instance
          .collection('users')
          .doc(user.uid)
          .set({
            'uid': user.uid,
            'prenom': user.displayName?.split(' ').first ?? '',
            'nom': user.displayName != null
                ? user.displayName!.split(' ').skip(1).join(' ')
                : '',
            'email': user.email,
            'photoUrl': user.photoURL,
            'cluster': _cluster,
            'profil': _profil,
            'role': TypeRole.utilisateur.name,
            'dateInscription': DateTime.now().toIso8601String(),
          }, SetOptions(merge: true))
          .timeout(
            const Duration(seconds: 15),
            onTimeout: () {
              debugPrint('ONBOARDING: Firestore set TIMEOUT');
              throw TimeoutException(
                'Le délai d\'enregistrement est dépassé. Vérifiez votre connexion.',
              );
            },
          );

      debugPrint('ONBOARDING: Firestore set OK');
      if (!mounted) {
        debugPrint('ONBOARDING: not mounted after set, aborting navigation');
        return;
      }

      debugPrint('ONBOARDING: refreshing UserProvider');
      await context.read<UserProvider>().loadUserData();
      debugPrint('ONBOARDING: UserProvider refreshed');

      debugPrint('ONBOARDING: navigating to DashboardScreen');
      Navigator.of(context).pushAndRemoveUntil(
        MaterialPageRoute(builder: (_) => const DashboardScreen()),
        (route) => false,
      );
      debugPrint('ONBOARDING: navigation done');
    } on TimeoutException catch (e) {
      debugPrint('ONBOARDING: TimeoutException: $e');
      setState(() => _errorMessage = e.message ?? 'Délai dépassé');
    } catch (e) {
      debugPrint('ONBOARDING: Exception: $e');
      setState(() => _errorMessage = "Erreur lors de l'enregistrement : $e");
    } finally {
      debugPrint('ONBOARDING: finally block, mounted=$mounted');
      if (mounted) setState(() => _isSaving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final user = auth.FirebaseAuth.instance.currentUser;

    return Scaffold(
      appBar: AppBar(
        title: Text(
          _currentPage == 0 ? 'Étape 1/2 — Cluster' : 'Étape 2/2 — Profil',
        ),
        automaticallyImplyLeading: false,
      ),
      body: PageView(
        controller: _pageController,
        physics:
            const NeverScrollableScrollPhysics(), // navigation via boutons uniquement
        children: [
          // ── ÉTAPE 1 : CLUSTER ─────────────────────
          Padding(
            padding: const EdgeInsets.all(24),
            child: Form(
              key: _formKey,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Text(
                    'Bienvenue${user?.displayName != null ? ', ${user!.displayName}' : ''} !',
                    style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    'Sélectionnez votre cluster *',
                    style: TextStyle(color: Colors.grey.shade600),
                  ),
                  const SizedBox(height: 24),
                  DropdownButtonFormField<String>(
                    initialValue: _cluster,
                    decoration: const InputDecoration(
                      labelText: 'Cluster *',
                      prefixIcon: Icon(Icons.location_on),
                      border: OutlineInputBorder(),
                    ),
                    hint: const Text('Choisissez un cluster'),
                    items: kClusters
                        .map((c) => DropdownMenuItem(value: c, child: Text(c)))
                        .toList(),
                    onChanged: (v) => setState(() => _cluster = v),
                    validator: (v) =>
                        v == null ? 'Veuillez choisir un cluster' : null,
                  ),
                  const Spacer(),
                  ElevatedButton(
                    onPressed: _goToProfilStep,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.deepPurple,
                      minimumSize: const Size(double.infinity, 56),
                    ),
                    child: const Text(
                      'Suivant →',
                      style: TextStyle(color: Colors.white),
                    ),
                  ),
                ],
              ),
            ),
          ),

          // ── ÉTAPE 2 : PROFIL ──────────────────────
          Padding(
            padding: const EdgeInsets.all(24),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text(
                  'Sélectionnez votre profil *',
                  style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 16),
                ...kProfils.map(
                  (profil) => RadioListTile<String>(
                    title: Text(profil),
                    value: profil,
                    groupValue: _profil,
                    activeColor: Colors.deepPurple,
                    onChanged: (v) => setState(() => _profil = v),
                  ),
                ),
                if (_profilSubmitted && _profil == null)
                  const Padding(
                    padding: EdgeInsets.only(left: 16),
                    child: Text(
                      'Veuillez choisir un profil',
                      style: TextStyle(color: Colors.red),
                    ),
                  ),
                if (_errorMessage != null)
                  Padding(
                    padding: const EdgeInsets.only(top: 8),
                    child: Text(
                      _errorMessage!,
                      style: const TextStyle(color: Colors.red),
                    ),
                  ),
                const Spacer(),
                Row(
                  children: [
                    Expanded(
                      child: OutlinedButton(
                        onPressed: _isSaving ? null : _goBackToClusterStep,
                        child: const Text('← Retour'),
                      ),
                    ),
                    const SizedBox(width: 16),
                    Expanded(
                      child: ElevatedButton(
                        onPressed: _isSaving ? null : _onFinish,
                        style: ElevatedButton.styleFrom(
                          backgroundColor: Colors.deepPurple,
                          minimumSize: const Size(double.infinity, 56),
                        ),
                        child: _isSaving
                            ? const SizedBox(
                                height: 20,
                                width: 20,
                                child: CircularProgressIndicator(
                                  color: Colors.white,
                                  strokeWidth: 2,
                                ),
                              )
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
        ],
      ),
    );
  }
}
