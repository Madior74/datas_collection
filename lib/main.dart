import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:datas_collection/features/cotisation_fonds/data/datasources/cotisation_fonds_firestore_dts.dart';
import 'package:datas_collection/features/cotisation_fonds/data/datasources/cotisation_fonds_remote_dts.dart';
import 'package:datas_collection/features/cotisation_fonds/data/repositories/cotisation_fonds_repo_impl.dart';
import 'package:datas_collection/features/cotisation_fonds/presentation/provider/cotisation_fonds_provider.dart';
import 'package:datas_collection/features/credit/data/datasources/credit_firestore_datasource.dart';
import 'package:datas_collection/features/credit/data/datasources/credit_remote_datasource.dart';
import 'package:datas_collection/features/credit/data/repositories/credit_repo_impl.dart';
import 'package:datas_collection/features/credit/presentation/provider/credit_provider.dart';
import 'package:datas_collection/features/dashboard/dashboard_screen.dart';
import 'package:datas_collection/features/epargne/presentation/provider/epargne_provider.dart';
import 'package:datas_collection/features/groupes/data/datasources/groupe_remote_datasource.dart';
import 'package:datas_collection/features/groupes/data/repositories/groupe_repository_impl.dart';
import 'package:datas_collection/features/groupes/presentation/provider/groupe_provider.dart';
import 'package:datas_collection/features/cycle/data/datasources/cycle_firestore_dts.dart';
import 'package:datas_collection/features/cycle/data/datasources/cycle_remote_dts.dart';
import 'package:datas_collection/features/cycle/data/repo/cycle_repo_impl.dart';
import 'package:datas_collection/features/cycle/presentation/provider/cycle_provider.dart';
import 'package:datas_collection/features/epargne/data/datasources/epargne_firestore_datasource.dart';
import 'package:datas_collection/features/epargne/data/datasources/epargne_remote_datasource.dart';
import 'package:datas_collection/features/epargne/data/repositories/epargne_repo_impl.dart';
import 'package:datas_collection/features/fond_soecial/data/datasources/fond_social_firestore_dts.dart';
import 'package:datas_collection/features/fond_soecial/data/datasources/fond_social_remote_dts.dart';
import 'package:datas_collection/features/fond_soecial/data/repositories/fond_social_repo_impl.dart';
import 'package:datas_collection/features/fond_soecial/presentation/provider/fond_social_provider.dart';
import 'package:datas_collection/features/authentication/pages/login_screen.dart';
import 'package:datas_collection/features/membres/data/datasources/membre_firestore_datasource.dart';
import 'package:datas_collection/features/membres/data/datasources/membre_remote_datasource.dart';
import 'package:datas_collection/features/membres/data/repositories/membre_repository_impl.dart';
import 'package:datas_collection/features/membres/presentation/provider/membre_provider.dart';
import 'package:datas_collection/features/presence/data/datasources/presence_firestore_datasource.dart';
import 'package:datas_collection/features/presence/data/datasources/presence_remote_datasource.dart';
import 'package:datas_collection/features/presence/data/repositories/presence_repo_impl.dart';
import 'package:datas_collection/features/presence/presentation/provider/presence_provider.dart';
import 'package:datas_collection/features/reunions/data/datasources/reunion_firestore_datasource.dart';
import 'package:datas_collection/features/reunions/data/datasources/reunion_remote_datasource.dart';
import 'package:datas_collection/features/reunions/data/repositories/reunion_repo_impl.dart';
import 'package:datas_collection/features/remboursement/data/datasources/remboursement_firestore_datasource.dart';
import 'package:datas_collection/features/remboursement/data/datasources/remboursement_remote_datasource.dart';
import 'package:datas_collection/features/remboursement/data/repositories/remboursement_repo_impl.dart';
import 'package:datas_collection/features/remboursement/presentation/provider/remboursement_provider.dart';
import 'package:datas_collection/features/reunions/presentation/provider/reunion_provider.dart';
import 'package:datas_collection/features/user/provider/user_provider.dart';
import 'package:datas_collection/firebase_options.dart';
import 'package:datas_collection/core/shared/theme/app_theme.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  var firebaseReady = false;
  try {
    await Firebase.initializeApp(
      options: DefaultFirebaseOptions.currentPlatform,
    );

    firebaseReady = true;
  } catch (e) {
    firebaseReady = false;
    await FirebaseAuth.instance.authStateChanges().first.timeout(
      const Duration(seconds: 5),
      onTimeout: () => null,
    );
    debugPrint('Erreur initialisation Firebase: $e');
  }

  runApp(
    MultiProvider(
      providers: [
        Provider(
          create: (context) =>
              GroupeRemoteDataSource(firestore: FirebaseFirestore.instance),
        ),
        Provider(
          create: (context) => GroupeRepositoryImpl(
            remoteDataSource: context.read<GroupeRemoteDataSource>(),
          ),
        ),
        ChangeNotifierProvider(create: (_) => UserProvider()..loadUserData()),

        ChangeNotifierProvider(
          create: (context) => GroupeProvider(
            repository: context.read<GroupeRepositoryImpl>(),
            userProvider: context.read<UserProvider>(),
          ),
        ),

        Provider(
          create: (_) => MembreFirestoreDatasource(FirebaseFirestore.instance),
        ),
        Provider(
          create: (context) => MembreRemoteDatasource(
            datasource: context.read<MembreFirestoreDatasource>(),
          ),
        ),
        Provider(
          create: (context) => MembreRepositoryImpl(
            remoteDataSource: context.read<MembreRemoteDatasource>(),
          ),
        ),
        ChangeNotifierProvider(
          create: (context) => MembreProvider(
            repository: context.read<MembreRepositoryImpl>(),
            datasource: context.read<MembreFirestoreDatasource>(),
          ),
        ),

        Provider(
          create: (_) => PresenceFirestoreDatasource(
            firestore: FirebaseFirestore.instance,
          ),
        ),
        Provider(
          create: (context) => PresenceRemoteDatasource(
            datasource: context.read<PresenceFirestoreDatasource>(),
          ),
        ),
        Provider(
          create: (context) => PresenceRepository(
            remoteDatasource: context.read<PresenceRemoteDatasource>(),
          ),
        ),
        ChangeNotifierProvider(
          create: (context) => PresenceProvider(
            repository: context.read<PresenceRepository>(),
            userProvider: context.read<UserProvider>(),
          ),
        ),

        Provider(
          create: (_) =>
              FondSocialFirestoreDatasource(FirebaseFirestore.instance),
        ),
        Provider(
          create: (context) => FondSocialRemoteDatasource(
            datasource: context.read<FondSocialFirestoreDatasource>(),
          ),
        ),
        Provider(
          create: (context) => FondSocialRepositoryImpl(
            remoteDatasource: context.read<FondSocialRemoteDatasource>(),
          ),
        ),
        ChangeNotifierProvider(
          create: (context) => FondSocialProvider(
            repository: context.read<FondSocialRepositoryImpl>(),
          ),
        ),

        Provider(
          create: (_) =>
              CycleFirestoreDts(firebaseFirestore: FirebaseFirestore.instance),
        ),
        Provider(
          create: (context) =>
              CycleRemoteDts(datasource: context.read<CycleFirestoreDts>()),
        ),
        Provider(
          create: (context) =>
              CycleRepoImpl(remoteDatasource: context.read<CycleRemoteDts>()),
        ),
        ChangeNotifierProvider(
          create: (context) =>
              CycleProvider(repository: context.read<CycleRepoImpl>()),
        ),

        Provider(
          create: (_) => EpargneFirestoreDatasource(
            firebaseFirestore: FirebaseFirestore.instance,
          ),
        ),
        Provider(
          create: (context) => EpargneRemoteDatasource(
            datasource: context.read<EpargneFirestoreDatasource>(),
            firestore: FirebaseFirestore.instance,
          ),
        ),
        Provider(
          create: (context) => EpargneRepoImpl(
            remoteDatasource: context.read<EpargneRemoteDatasource>(),
          ),
        ),
        ChangeNotifierProvider(
          create: (context) => EpargneProvider(
            repoImpl: context.read<EpargneRepoImpl>(),
            userProvider: context.read<UserProvider>(),
          ),
        ),
        Provider(
          create: (_) => CreditFirestoreDatasource(
            firebaseFirestore: FirebaseFirestore.instance,
          ),
        ),
        Provider(
          create: (context) => CreditRemoteDatasource(
            datasource: context.read<CreditFirestoreDatasource>(),
            firestore: FirebaseFirestore.instance,
          ),
        ),
        Provider(
          create: (context) => CreditRepoImpl(
            remoteDatasource: context.read<CreditRemoteDatasource>(),
          ),
        ),
        ChangeNotifierProvider(
          create: (context) => CreditProvider(
            repoImpl: context.read<CreditRepoImpl>(),
            userProvider: context.read<UserProvider>(),
          ),
        ),

        //Remboursement
        Provider(
          create: (_) => RemboursementFirestoreDatasource(
            firebaseFirestore: FirebaseFirestore.instance,
          ),
        ),
        Provider(
          create: (context) => RemboursementRemoteDatasource(
            creditRemoteDatasource: context.read<CreditRemoteDatasource>(),
            datasource: context.read<RemboursementFirestoreDatasource>(),
            firestore: FirebaseFirestore.instance,
          ),
        ),
        Provider(
          create: (context) => RemboursementRepoImpl(
            remoteDatasource: context.read<RemboursementRemoteDatasource>(),
          ),
        ),
        ChangeNotifierProvider(
          create: (context) => RemboursementProvider(
            repoImpl: context.read<RemboursementRepoImpl>(),
          ),
        ),

        //Reunion
        Provider(
          create: (_) => ReunionFirestoreDatasource(FirebaseFirestore.instance),
        ),

        Provider(
          create: (context) => ReunionRemoteDatasource(
            datasource: context.read<ReunionFirestoreDatasource>(),
            presenceDatasource: context.read<PresenceRemoteDatasource>(),
            epargneDatasource: context.read<EpargneRemoteDatasource>(),
            creditDatasource: context.read<CreditRemoteDatasource>(),
            remboursementRemoteDatasource: context
                .read<RemboursementRemoteDatasource>(),
            firestore: FirebaseFirestore.instance,
          ),
        ),
        Provider(
          create: (context) => ReunionRepoImpl(
            remoteDatasource: context.read<ReunionRemoteDatasource>(),
          ),
        ),
        ChangeNotifierProvider(
          create: (context) => ReunionProvider(
            repository: context.read<ReunionRepoImpl>(),
            userProvider: context.read<UserProvider>(),
          ),
        ),

        //Cotisation Fonds
        Provider(
          create: (_) => CotisationFondsFirestoreDts(
            firestore: FirebaseFirestore.instance,
          ),
        ),

        Provider(
          create: (context) => CotisationFondsRemoteDts(
            datasource: context.read<CotisationFondsFirestoreDts>(),
            fondsSocialdDtasource: context
                .read<FondSocialFirestoreDatasource>(),
            fondsSocialRemoteDatasource: context
                .read<FondSocialRemoteDatasource>(),
          ),
        ),
        Provider(
          create: (context) => CotisationFondsRepoImpl(
            remoteDatasource: context.read<CotisationFondsRemoteDts>(),
          ),
        ),
        ChangeNotifierProvider(
          create: (context) => CotisationFondsProvider(
            repository: context.read<CotisationFondsRepoImpl>(),
          ),
        ),
      ],
      child: MyApp(firebaseReady: firebaseReady),
    ),
  );
}

class MyApp extends StatelessWidget {
  const MyApp({super.key, required this.firebaseReady});

  final bool firebaseReady;

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      theme: appTheme(),
      home: firebaseReady ? _buildAuthGate() : const LoginScreen(),
    );
  }

  Widget _buildAuthGate() {
    return StreamBuilder<User?>(
      stream: FirebaseAuth.instance.authStateChanges(),
      builder: (context, snapshot) {
        print(
          "--------------------------Before data----------------------------snapshot:${snapshot}",
        );
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Scaffold(
            body: Center(child: CircularProgressIndicator()),
          );
        }

        if (snapshot.hasData && snapshot.data != null) {
          return const _AuthenticatedShell();
        }

        return const LoginScreen();
      },
    );
  }
}

class _AuthenticatedShell extends StatefulWidget {
  const _AuthenticatedShell();

  @override
  State<_AuthenticatedShell> createState() => _AuthenticatedShellState();
}

class _AuthenticatedShellState extends State<_AuthenticatedShell> {
  @override
  void initState() {
    super.initState();
  }

  @override
  Widget build(BuildContext context) => const DashboardScreen();
}
