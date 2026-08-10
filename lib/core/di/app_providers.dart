import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:datas_collection/features/cotisation_fonds/data/datasources/cotisation_fonds_firestore_dts.dart';
import 'package:datas_collection/features/cotisation_fonds/data/datasources/cotisation_fonds_remote_dts.dart';
import 'package:datas_collection/features/cotisation_fonds/data/repositories/cotisation_fonds_repo_impl.dart';
import 'package:datas_collection/features/cotisation_fonds/presentation/provider/cotisation_fonds_provider.dart';
import 'package:datas_collection/features/credit/data/datasources/credit_firestore_datasource.dart';
import 'package:datas_collection/features/credit/data/datasources/credit_remote_datasource.dart';
import 'package:datas_collection/features/credit/data/repositories/credit_repo_impl.dart';
import 'package:datas_collection/features/credit/presentation/provider/credit_provider.dart';
import 'package:datas_collection/features/cycle/data/datasources/cycle_firestore_dts.dart';
import 'package:datas_collection/features/cycle/data/datasources/cycle_remote_dts.dart';
import 'package:datas_collection/features/cycle/data/repo/cycle_repo_impl.dart';
import 'package:datas_collection/features/cycle/presentation/provider/cycle_provider.dart';
import 'package:datas_collection/features/epargne/data/datasources/epargne_firestore_datasource.dart';
import 'package:datas_collection/features/epargne/data/datasources/epargne_remote_datasource.dart';
import 'package:datas_collection/features/epargne/data/repositories/epargne_repo_impl.dart';
import 'package:datas_collection/features/epargne/presentation/provider/epargne_provider.dart';
import 'package:datas_collection/features/fond_soecial/data/datasources/fond_social_firestore_dts.dart';
import 'package:datas_collection/features/fond_soecial/data/datasources/fond_social_remote_dts.dart';
import 'package:datas_collection/features/fond_soecial/data/repositories/fond_social_repo_impl.dart';
import 'package:datas_collection/features/fond_soecial/presentation/provider/fond_social_provider.dart';
import 'package:datas_collection/features/groupes/data/datasources/groupe_remote_datasource.dart';
import 'package:datas_collection/features/groupes/data/repositories/groupe_repository_impl.dart';
import 'package:datas_collection/features/groupes/presentation/provider/groupe_provider.dart';
import 'package:datas_collection/features/membres/data/datasources/membre_firestore_datasource.dart';
import 'package:datas_collection/features/membres/data/datasources/membre_remote_datasource.dart';
import 'package:datas_collection/features/membres/data/repositories/membre_repository_impl.dart';
import 'package:datas_collection/features/membres/presentation/provider/membre_provider.dart';
import 'package:datas_collection/features/presence/data/datasources/presence_firestore_datasource.dart';
import 'package:datas_collection/features/presence/data/datasources/presence_remote_datasource.dart';
import 'package:datas_collection/features/presence/data/repositories/presence_repo_impl.dart';
import 'package:datas_collection/features/presence/presentation/provider/presence_provider.dart';
import 'package:datas_collection/features/remboursement/data/datasources/remboursement_firestore_datasource.dart';
import 'package:datas_collection/features/remboursement/data/datasources/remboursement_remote_datasource.dart';
import 'package:datas_collection/features/remboursement/data/repositories/remboursement_repo_impl.dart';
import 'package:datas_collection/features/remboursement/presentation/provider/remboursement_provider.dart';
import 'package:datas_collection/features/reunions/data/datasources/reunion_firestore_datasource.dart';
import 'package:datas_collection/features/reunions/data/datasources/reunion_remote_datasource.dart';
import 'package:datas_collection/features/reunions/data/repositories/reunion_repo_impl.dart';
import 'package:datas_collection/features/reunions/presentation/provider/reunion_provider.dart';
import 'package:datas_collection/features/user/provider/user_provider.dart';
import 'package:provider/provider.dart';
import 'package:provider/single_child_widget.dart';

/// Providers créés à la demande (lazy) pour ne pas bloquer le démarrage.
List<SingleChildWidget> buildAppProviders() {
  return [
    Provider<FirebaseFirestore>(
      create: (_) => FirebaseFirestore.instance,
    ),

    // ── Groupes ──────────────────────────────────────────────────────────────
    Provider(
      create: (context) =>
          GroupeRemoteDataSource(firestore: context.read<FirebaseFirestore>()),
    ),
    Provider(
      create: (context) => GroupeRepositoryImpl(
        remoteDataSource: context.read<GroupeRemoteDataSource>(),
      ),
    ),
    ChangeNotifierProvider(
      lazy: true,
      create: (_) => UserProvider(),
    ),
    ChangeNotifierProvider(
      lazy: true,
      create: (context) => GroupeProvider(
        repository: context.read<GroupeRepositoryImpl>(),
        userProvider: context.read<UserProvider>(),
      ),
    ),

    // ── Membres ──────────────────────────────────────────────────────────────
    Provider(
      create: (context) =>
          MembreFirestoreDatasource(context.read<FirebaseFirestore>()),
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
      lazy: true,
      create: (context) => MembreProvider(
        repository: context.read<MembreRepositoryImpl>(),
        datasource: context.read<MembreFirestoreDatasource>(),
      ),
    ),

    // ── Présences ────────────────────────────────────────────────────────────
    Provider(
      create: (context) => PresenceFirestoreDatasource(
        firestore: context.read<FirebaseFirestore>(),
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
      lazy: true,
      create: (context) => PresenceProvider(
        repository: context.read<PresenceRepository>(),
        userProvider: context.read<UserProvider>(),
      ),
    ),

    // ── Fonds sociaux ────────────────────────────────────────────────────────
    Provider(
      create: (context) =>
          FondSocialFirestoreDatasource(context.read<FirebaseFirestore>()),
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
      lazy: true,
      create: (context) => FondSocialProvider(
        repository: context.read<FondSocialRepositoryImpl>(),
      ),
    ),

    // ── Cycles ───────────────────────────────────────────────────────────────
    Provider(
      create: (context) => CycleFirestoreDts(
        firebaseFirestore: context.read<FirebaseFirestore>(),
      ),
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
      lazy: true,
      create: (context) =>
          CycleProvider(repository: context.read<CycleRepoImpl>()),
    ),

    // ── Épargnes ─────────────────────────────────────────────────────────────
    Provider(
      create: (context) => EpargneFirestoreDatasource(
        firebaseFirestore: context.read<FirebaseFirestore>(),
      ),
    ),
    Provider(
      create: (context) => EpargneRemoteDatasource(
        datasource: context.read<EpargneFirestoreDatasource>(),
        firestore: context.read<FirebaseFirestore>(),
      ),
    ),
    Provider(
      create: (context) => EpargneRepoImpl(
        remoteDatasource: context.read<EpargneRemoteDatasource>(),
      ),
    ),
    ChangeNotifierProvider(
      lazy: true,
      create: (context) => EpargneProvider(
        repoImpl: context.read<EpargneRepoImpl>(),
        userProvider: context.read<UserProvider>(),
      ),
    ),

    // ── Crédits ──────────────────────────────────────────────────────────────
    Provider(
      create: (context) => CreditFirestoreDatasource(
        firebaseFirestore: context.read<FirebaseFirestore>(),
      ),
    ),
    Provider(
      create: (context) => CreditRemoteDatasource(
        datasource: context.read<CreditFirestoreDatasource>(),
        firestore: context.read<FirebaseFirestore>(),
      ),
    ),
    Provider(
      create: (context) => CreditRepoImpl(
        remoteDatasource: context.read<CreditRemoteDatasource>(),
      ),
    ),
    ChangeNotifierProvider(
      lazy: true,
      create: (context) => CreditProvider(
        repoImpl: context.read<CreditRepoImpl>(),
        userProvider: context.read<UserProvider>(),
      ),
    ),

    // ── Remboursements ───────────────────────────────────────────────────────
    Provider(
      create: (context) => RemboursementFirestoreDatasource(
        firebaseFirestore: context.read<FirebaseFirestore>(),
      ),
    ),
    Provider(
      create: (context) => RemboursementRemoteDatasource(
        creditRemoteDatasource: context.read<CreditRemoteDatasource>(),
        datasource: context.read<RemboursementFirestoreDatasource>(),
        firestore: context.read<FirebaseFirestore>(),
      ),
    ),
    Provider(
      create: (context) => RemboursementRepoImpl(
        remoteDatasource: context.read<RemboursementRemoteDatasource>(),
      ),
    ),
    ChangeNotifierProvider(
      lazy: true,
      create: (context) => RemboursementProvider(
        repoImpl: context.read<RemboursementRepoImpl>(),
      ),
    ),

    // ── Réunions ─────────────────────────────────────────────────────────────
    Provider(
      create: (context) =>
          ReunionFirestoreDatasource(context.read<FirebaseFirestore>()),
    ),
    Provider(
      create: (context) => ReunionRemoteDatasource(
        datasource: context.read<ReunionFirestoreDatasource>(),
        presenceDatasource: context.read<PresenceRemoteDatasource>(),
        epargneDatasource: context.read<EpargneRemoteDatasource>(),
        creditDatasource: context.read<CreditRemoteDatasource>(),
        remboursementRemoteDatasource:
            context.read<RemboursementRemoteDatasource>(),
        firestore: context.read<FirebaseFirestore>(),
      ),
    ),
    Provider(
      create: (context) => ReunionRepoImpl(
        remoteDatasource: context.read<ReunionRemoteDatasource>(),
      ),
    ),
    ChangeNotifierProvider(
      lazy: true,
      create: (context) => ReunionProvider(
        repository: context.read<ReunionRepoImpl>(),
        userProvider: context.read<UserProvider>(),
      ),
    ),

    // ── Cotisations fonds ────────────────────────────────────────────────────
    Provider(
      create: (context) => CotisationFondsFirestoreDts(
        firestore: context.read<FirebaseFirestore>(),
      ),
    ),
    Provider(
      create: (context) => CotisationFondsRemoteDts(
        datasource: context.read<CotisationFondsFirestoreDts>(),
        fondsSocialdDtasource: context.read<FondSocialFirestoreDatasource>(),
        fondsSocialRemoteDatasource:
            context.read<FondSocialRemoteDatasource>(),
      ),
    ),
    Provider(
      create: (context) => CotisationFondsRepoImpl(
        remoteDatasource: context.read<CotisationFondsRemoteDts>(),
      ),
    ),
    ChangeNotifierProvider(
      lazy: true,
      create: (context) => CotisationFondsProvider(
        repository: context.read<CotisationFondsRepoImpl>(),
      ),
    ),
  ];
}
