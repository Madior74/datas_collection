import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:datas_collection/core/di/app_providers.dart';
import 'package:datas_collection/core/services/google_auth_service.dart';
import 'package:datas_collection/core/shared/theme/app_theme.dart';
import 'package:datas_collection/features/authentication/pages/login_screen.dart';
import 'package:datas_collection/features/authentication/pages/register_screen.dart';
import 'package:datas_collection/features/dashboard/dashboard_screen.dart';
import 'package:datas_collection/features/user/provider/user_provider.dart';
import 'package:datas_collection/firebase_options.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  final firebaseReady = await _initializeFirebase();
  await GoogleAuthService.initialize();

  runApp(
    MultiProvider(
      providers: buildAppProviders(),
      child: MyApp(firebaseReady: firebaseReady),
    ),
  );
}

Future<bool> _initializeFirebase() async {
  try {
    await Firebase.initializeApp(
      options: DefaultFirebaseOptions.currentPlatform,
    );
    return true;
  } catch (e, stackTrace) {
    debugPrint('Erreur initialisation Firebase: $e\n$stackTrace');
    return false;
  }
}

class MyApp extends StatefulWidget {
  const MyApp({super.key, required this.firebaseReady});

  final bool firebaseReady;

  @override
  State<MyApp> createState() => _MyAppState();
}

class _MyAppState extends State<MyApp> {
  Stream<User?>? _authStateChanges;

  @override
  void initState() {
    super.initState();
    if (widget.firebaseReady) {
      _authStateChanges = FirebaseAuth.instance.authStateChanges();
    }


  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      theme: appTheme(),
      home: widget.firebaseReady ? _buildAuthGate() : const LoginScreen(),
    );
  }

  Widget _buildAuthGate() {
    return StreamBuilder<User?>(
      stream: _authStateChanges,
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const _SplashScreen();
        }

        if (snapshot.hasData && snapshot.data != null) {
          return const _AuthenticatedShell();
        }

        return const LoginScreen();
      },
    );
  }
}

/// Écran de chargement léger affiché pendant la vérification de session.
class _SplashScreen extends StatelessWidget {
  const _SplashScreen();

  @override
  Widget build(BuildContext context) {
    return const Scaffold(body: Center(child: CircularProgressIndicator()));
  }
}

/// Charge les données utilisateur après le premier frame pour un démarrage plus rapide.
class _AuthenticatedShell extends StatefulWidget {
  const _AuthenticatedShell();

  @override
  State<_AuthenticatedShell> createState() => _AuthenticatedShellState();
}

class _AuthenticatedShellState extends State<_AuthenticatedShell> {
  bool _checking=true;
  bool _needsRegistration=false;
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) {
        context.read<UserProvider>().loadUserData();
        checkUserProfile();
      }
    });
  }

  Future<void> checkUserProfile()async{
    final user=FirebaseAuth.instance.currentUser;
    if(user == null){
      setState(() {
        _checking=false;
      });

      return;
    }

    final doc=await FirebaseFirestore.instance.collection('users').doc(user.uid).get();
    if(!doc.exists){
     setState(() {
        _needsRegistration = true;
        _checking = false;
     });
     return;
     
    }

    final data=doc.data()!;
    final hasCluster=data['cluster']!=null && data['cluster'].toString().isNotEmpty;
    final hasProfil=data['profil']!=null && data['profil'].toString().isNotEmpty;

    setState(() {
      _needsRegistration =!hasCluster || !hasProfil;
      _checking=false;
    });
  }

  @override
  Widget build(BuildContext context) {
    if(_checking){
      return const Center(child: CircularProgressIndicator());
    }

    if(_needsRegistration){
      final user =FirebaseAuth.instance.currentUser;
      String prenom='';
      String nom='';
      String email=user?.email?? '';

      if(user?.displayName != null && user!.displayName!.isNotEmpty){
        final parts = user.displayName!.split(' ');
        prenom = parts.first;
        nom = parts.length > 1 ? parts.sublist(1).join(' ') : '';

      }
      return RegisterScreen(
        initialEmail: email,
        initialNom: nom,
        initialPrenom: prenom,
        startAtStep: 1,
        existingUid: user?.uid,
      );
    }

    return const DashboardScreen();
  }
}
