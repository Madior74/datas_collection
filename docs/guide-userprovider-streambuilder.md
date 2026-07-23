# Guide UserProvider — erreurs courantes à éviter

> **Contexte** — Ce document recense les bugs liés à `UserProvider` corrigés dans le projet, et comment ne plus les refaire.
>
> 1. Loader infini sur `ListeGroupesPage` (`StreamBuilder` + champs non assignés)
> 2. `userData: null` / cluster vide à la création d'un groupe (`loadUserData()` mal synchronisé avec Firebase Auth)
> 3. Crash au démarrage — `MembreFirestoreDatasource` absent du `MultiProvider` (`main.dart`)

---

# Bug 1 : CircularProgressIndicator infini (`ListeGroupesPage`)

## Résumé en une phrase

**Si les champs du `UserProvider` ne sont pas remplis dans `loadUserData()`, les streams Firestore renvoient un flux vide → le `StreamBuilder` tourne indéfiniment.**

---

## Ce qui s'est passé

### Symptôme

- Page `ListeGroupesPage` (onglet **Groupes**)
- `CircularProgressIndicator` qui ne s'arrête jamais
- Pas de message d'erreur visible

### Cause racine

Dans `UserProvider.loadUserData()`, on chargeait les données Firestore mais on **oubliait d'assigner** :

| Champ privé   | Utilisé par                         | Conséquence si vide / incorrect        |
|---------------|-------------------------------------|----------------------------------------|
| `_userRole`   | `isAdmin`, `isEditeur`, `isUtilisateur` | Mauvais filtre Firestore           |
| `_userEmail`  | `getGroupesStream()` (utilisateur)  | Stream **vide** → loader infini        |
| `_userCluster`| `getGroupesStream()` (éditeur)      | Stream **vide** → loader infini        |

On mettait à jour `_typeRole` (enum) mais **pas** `_userRole` (string).  
Les getters `isAdmin` / `isEditeur` lisent `_userRole`, pas `_typeRole`.

### Chaîne du bug

```
loadUserData()
    ↓
_userEmail reste ""  et  _userRole reste "utilisateur"
    ↓
getGroupesStream() → Stream.empty()  (car _userEmail.isEmpty)
    ↓
StreamBuilder : pas de données, connectionState = done
    ↓
if (!snapshot.hasData) → CircularProgressIndicator()  ← BOUCLE VISUELLE
```

---

## Règle d'or du UserProvider

### Tout champ lu par un stream DOIT être rempli dans `loadUserData()`

```dart
// ✅ Correct — assigner TOUS les champs utilisés plus tard
_userEmail = user.email ?? '';
_userCluster = _userData!['cluster'] ?? '';
_userRole = roleStr;
_typeRole = TypeRole.values.firstWhere(...);
```

```dart
// ❌ Incorrect — ne mettre à jour qu'une partie
_typeRole = TypeRole.values.firstWhere(...);
// _userRole et _userEmail oubliés → streams cassés
```

### Checklist avant d'ajouter un nouveau stream

- [ ] Quels champs privés le stream utilise-t-il ? (`_userRole`, `_userEmail`, `_userCluster`…)
- [ ] Ces champs sont-ils **tous** assignés dans `loadUserData()` ?
- [ ] Si un champ peut être vide, que doit afficher l'UI ? (état vide, pas un loader)
- [ ] Le `StreamBuilder` gère-t-il `ConnectionState.waiting` **et** le cas « stream terminé sans données » ?

---

## Règle d'or du StreamBuilder

### Ne jamais confondre « pas de données » et « en chargement »

| Condition                         | Signification              | UI recommandée              |
|-----------------------------------|----------------------------|-----------------------------|
| `connectionState == waiting`      | Premier événement en cours | `CircularProgressIndicator` |
| `connectionState == done` + vide  | Stream terminé, rien à montrer | État vide / message      |
| `hasError`                        | Erreur Firestore / réseau  | Message d'erreur            |
| `hasData` + docs non vides        | Données OK                 | Liste / contenu             |

### ❌ Pattern dangereux (cause le bug)

```dart
StreamBuilder(
  stream: userProvider.getGroupesStream(),
  builder: (context, snapshot) {
    if (!snapshot.hasData) {
      return CircularProgressIndicator(); // ← reste bloqué si stream vide !
    }
    // ...
  },
)
```

Un `Stream.empty()` se termine immédiatement **sans** émettre de données :  
`hasData == false` mais `connectionState == done` → loader infini.

### ✅ Pattern correct

```dart
StreamBuilder(
  stream: userProvider.getGroupesStream(),
  builder: (context, snapshot) {
    if (snapshot.connectionState == ConnectionState.waiting) {
      return const CircularProgressIndicator();
    }
    if (snapshot.hasError) {
      return Text('Erreur: ${snapshot.error}');
    }

    final items = snapshot.data?.docs ?? [];
    if (items.isEmpty) {
      return Text('Aucun élément trouvé'); // état vide, pas un loader
    }

    return ListView.builder(/* ... */);
  },
)
```

---

## Règle sur les streams vides dans UserProvider

Quand une condition empêche la requête (email vide, cluster vide), on renvoie :

```dart
return const Stream<QuerySnapshot>.empty();
```

C'est **valide**, mais l'UI **doit** le gérer.  
Ne supposez jamais qu'un stream Firestore émettra toujours au moins un snapshot.

**Alternative** (si vous voulez un snapshot « vide » explicite) :

```dart
return FirebaseFirestore.instance
    .collection('groupes')
    .limit(0)
    .snapshots(); // émet un QuerySnapshot avec docs = []
```

---

## Double loader : `isLoading` + `StreamBuilder`

Plusieurs pages suivent ce schéma :

```dart
if (userProvider.isLoading) {
  return CircularProgressIndicator(); // loader 1
}

return StreamBuilder(
  stream: userProvider.getGroupesStream(),
  builder: (context, snapshot) {
    if (snapshot.connectionState == ConnectionState.waiting) {
      return CircularProgressIndicator(); // loader 2
    }
    // ...
  },
);
```

| Loader | Quand il s'affiche | Quand il disparaît |
|--------|--------------------|--------------------|
| `isLoading` | Au démarrage, pendant `loadUserData()` | `finally { _isLoading = false }` |
| StreamBuilder | Pendant la 1ère émission Firestore | Premier snapshot reçu **ou** stream vide terminé |

**Piège** : si `isLoading` reste `true` (ex. `loadUserData()` jamais appelé ou `return` avant le `finally`), le 1er loader ne part jamais.

Dans `main.dart`, `UserProvider` est bien initialisé avec :

```dart
ChangeNotifierProvider(create: (_) => UserProvider()..loadUserData()),
```

---

## Pages du projet concernées

Toute page qui combine `UserProvider` + stream doit respecter ces règles :

| Fichier | Stream utilisé |
|---------|----------------|
| `liste_groupes_page.dart` | `getGroupesStream()` |
| `reunions_screen.dart` | `getGroupesStream()`, `getReunionsStream()` |
| `group_by_cluster.dart` | `getGroupesByClusterStream()` |
| `groupe_by_user.dart` | `getGroupesByEmailStream()` |
| `cluster_list_screen.dart` | `getClustersStream()` |
| `utilisateur_screen.dart` | `getUsersStream()` |
| `home_screen.dart` | `isLoading` seul |
| `creer_groupe_page.dart` | `userData`, `userCluster` (création groupe) |

Avant de modifier `UserProvider`, relire cette liste.

---

## Test rapide après une modification

1. **Hot restart** (pas seulement hot reload) après changement du provider.
2. Se connecter avec un compte **utilisateur** → vérifier que ses groupes s'affichent (filtre par email).
3. Se connecter avec un compte **éditeur** → groupes filtrés par cluster.
4. Se connecter avec un compte **admin** → tous les groupes.
5. Compte sans groupes → message « Aucun groupe trouvé », **pas** de loader infini.
6. Déconnecté / profil Firestore manquant → pas de blocage silencieux.

---

## Anti-patterns à éviter

| Erreur | Pourquoi c'est grave |
|--------|----------------------|
| Mettre à jour `_typeRole` sans `_userRole` | `isAdmin` / `isEditeur` restent faux |
| Oublier `_userEmail` dans `loadUserData()` | Stream vide pour les utilisateurs |
| `if (!snapshot.hasData) → loader` | Bloque sur `Stream.empty()` |
| `return` avant le `finally` dans `loadUserData()` | `isLoading` reste `true` (déjà corrigé avec `finally`) |
| Dupliquer la logique rôle string / enum sans sync | Comportements incohérents entre écrans |
| Appeler `loadUserData()` une seule fois au démarrage dans `main.dart` | `currentUser` est encore `null` → profil jamais chargé |
| Supposer que `userData` est rempli après login sans `await loadUserData()` | Création de groupe / actions métier échouent silencieusement |

---

## Bon réflexe : une seule source de vérité pour le rôle

Aujourd'hui le projet utilise **deux** représentations :

- `_userRole` (`String`) → streams et getters `isAdmin`…
- `_typeRole` (`TypeRole` enum) → titres UI dans `HomeScreen`

**Lors d'un chargement, toujours mettre à jour les deux** à partir de la même valeur Firestore :

```dart
final roleStr = _userData!['role'] ?? 'utilisateur';
_userRole = roleStr;
_typeRole = TypeRole.values.firstWhere(
  (r) => r.name == roleStr,
  orElse: () => TypeRole.utilisateur,
);
```

---

# Bug 2 : `userData: null` et cluster vide à la création d'un groupe

## Résumé en une phrase

**`loadUserData()` était appelé trop tôt (avant la session Firebase Auth), puis jamais relancé après la connexion → `userData` et `userCluster` restaient vides sur `CreerGroupePage`.**

---

## Symptôme

Lors du clic sur **Créer le groupe** (`CreerGroupePage`), la console affichait :

```
User data: null
User cluster: 
User data: null
User cluster: 
```

L'utilisateur voyait le message : *« Utilisateur non chargé. Veuillez réessayer. »*  
Le groupe n'était pas créé.

---

## Cause racine : mauvais timing avec Firebase Auth

### Chronologie du bug

```
main() démarre
    ↓
UserProvider()..loadUserData()   ← appel immédiat
    ↓
FirebaseAuth.currentUser == null   ← session pas encore restaurée
    ↓
loadUserData() return early → userData reste null
    ↓
Utilisateur se connecte (LoginScreen)
    ↓
Navigation vers HomeScreen SANS rappeler loadUserData()
    ↓
userData toujours null, userCluster toujours ""
    ↓
CreerGroupePage → échec à la soumission du formulaire
```

### Deuxième cause possible : profil Firestore absent

Même avec un utilisateur Auth connecté, si le document `users/{uid}` n'existe pas dans Firestore (compte créé manuellement dans la console Firebase Auth), `userData` restait `null` sans fallback.

---

## Chaîne du bug (création de groupe)

```
_submitForm() sur CreerGroupePage
    ↓
userProvider.userData == null
    ↓
await loadUserData()  ← parfois trop tard ou doc Firestore absent
    ↓
cluster: userProvider.userCluster  → "" (vide)
creatorId: userProvider.userData!['uid']  → crash ou blocage
    ↓
SnackBar "Utilisateur non chargé"
```

---

## Règle d'or : synchroniser `loadUserData()` avec Firebase Auth

### ❌ Incorrect — un seul appel au démarrage

```dart
// main.dart
ChangeNotifierProvider(create: (_) => UserProvider()..loadUserData()),
// ↑ currentUser souvent null ici
```

```dart
// login_screen.dart — connexion sans recharger le profil
await _auth.signInWithEmailAndPassword(...);
Navigator.pushAndRemoveUntil(..., HomeScreen()); // userData toujours null
```

### ✅ Correct — recharger dès qu'Auth confirme la session

**1. Dans `main.dart` — shell authentifié**

```dart
if (snapshot.hasData && snapshot.data != null) {
  return const _AuthenticatedShell(); // pas HomeScreen directement
}

class _AuthenticatedShellState extends State<_AuthenticatedShell> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<UserProvider>().loadUserData();
    });
  }

  @override
  Widget build(BuildContext context) => const HomeScreen();
}
```

**2. Dans `login_screen.dart` — après connexion réussie**

```dart
await _auth.signInWithEmailAndPassword(...);
await context.read<UserProvider>().loadUserData(); // ← indispensable
if (!mounted) return;
Navigator.pushAndRemoveUntil(...);
```

**3. Dans `creer_groupe_page.dart` — préchargement à l'ouverture**

```dart
@override
void initState() {
  super.initState();
  WidgetsBinding.instance.addPostFrameCallback((_) {
    final userProvider = context.read<UserProvider>();
    if (userProvider.userData == null) {
      userProvider.loadUserData();
    }
  });
}
```

---

## Fallback si le document Firestore n'existe pas

Dans `loadUserData()`, si `users/{uid}` est introuvable, construire un profil minimal depuis Firebase Auth :

```dart
} else {
  debugPrint('Profil Firestore introuvable pour uid=${user.uid}');
  _userData = {
    'uid': user.uid,
    'email': _userEmail,
    'nom': user.displayName ?? '',
    'cluster': '',
    'role': 'utilisateur',
  };
  _userCluster = '';
  _userRole = 'utilisateur';
  _typeRole = TypeRole.utilisateur;
}
```

> **Attention** : ce fallback évite le crash, mais un **cluster vide** empêche quand même un éditeur/utilisateur de créer un groupe. Il faut un vrai document Firestore avec le champ `cluster`.

---

## Validation côté UI avant création

Ne pas se contenter de vérifier `userData == null`. Vérifier aussi le cluster pour les non-admins :

```dart
if (userProvider.userData == null) {
  await userProvider.loadUserData();
}

if (userProvider.userData == null) {
  // SnackBar : profil introuvable, se reconnecter
  return;
}

if (userProvider.userCluster.isEmpty && !userProvider.isAdmin) {
  // SnackBar : cluster non assigné, contacter un admin
  return;
}
```

Pour le nom du créateur, préférer `prenom + nom` (structure Firestore du projet) :

```dart
final prenom = userData['prenom']?.toString() ?? '';
final nom = userData['nom']?.toString() ?? '';
final createurNom = '$prenom $nom'.trim();
```

---

## Checklist : création de groupe (ou toute action métier)

- [ ] `loadUserData()` est-il appelé **après** que Firebase Auth a un `currentUser` ?
- [ ] Le login appelle-t-il `await loadUserData()` avant la navigation ?
- [ ] La page métier précharge-t-elle le profil dans `initState` si besoin ?
- [ ] Le document Firestore `users/{uid}` existe-t-il avec `cluster`, `role`, `email` ?
- [ ] L'UI affiche-t-elle un message clair si le cluster est vide (non-admin) ?
- [ ] Pas de `print()` de debug en prod — utiliser `debugPrint` ou des SnackBars explicites

---

## Vérification Firebase Console

Pour chaque utilisateur qui crée des groupes, le document `users/{uid}` doit contenir :

| Champ | Exemple | Obligatoire pour |
|-------|---------|------------------|
| `uid` | `"abc123"` | Identifiant créateur |
| `email` | `"user@mail.com"` | Filtre groupes (utilisateur) |
| `cluster` | `"Cluster Nord"` | Filtre groupes (éditeur) + création |
| `role` | `"editeur"` | Permissions |
| `prenom` / `nom` | `"Amadou"` / `"Diallo"` | Nom affiché du créateur |

Si le compte a été créé **uniquement** dans Firebase Auth (sans inscription via l'app), créer le document Firestore manuellement ou passer par le flux d'inscription.

---

## Test rapide — création de groupe

1. **Hot restart** puis **déconnexion / reconnexion**.
2. Ouvrir `CreerGroupePage` → le formulaire s'affiche (pas de loader bloqué).
3. Soumettre le formulaire → pas de `userData: null` dans la console.
4. Vérifier dans Firestore → collection `groupes` → nouveau document avec `cluster` et `creatorId`.
5. Compte sans cluster (non-admin) → message explicite, pas d'échec silencieux.
6. Compte admin sans cluster → création possible (cluster peut être vide selon les règles métier).

---

## Référence : corrections appliquées

### Bug 1 — Loader infini (`ListeGroupesPage`)

**Fichier** : `lib/features/user/provider/user_provider.dart`

- Ajout de `_userEmail = user.email ?? ''` puis enrichissement depuis Firestore
- Ajout de `_userRole = roleStr`

**Fichier** : `lib/features/groupes/presentation/pages/liste_groupes_page.dart`

- Remplacement de `!snapshot.hasData` par `ConnectionState.waiting`
- État vide quand `docs` est vide

### Bug 2 — Profil null à la création de groupe

**Fichier** : `lib/main.dart`

- Ajout de `_AuthenticatedShell` qui appelle `loadUserData()` quand Auth confirme la session

**Fichier** : `lib/features/authentication/screens/login_screen.dart`

- `await context.read<UserProvider>().loadUserData()` après connexion réussie

**Fichier** : `lib/features/user/provider/user_provider.dart`

- Fallback profil minimal si document Firestore `users/{uid}` absent

**Fichier** : `lib/features/groupes/presentation/pages/creer_groupe_page.dart`

- Préchargement du profil dans `initState`
- Validation cluster pour non-admin
- Messages d'erreur explicites (plus de `print` de debug)

---

# Bug 3 : Crash Provider au démarrage (`MembreProvider` / `main.dart`)

## Résumé en une phrase

**`MembreRemoteDatasource` appelait `context.read<MembreFirestoreDatasource>()` dans `main.dart`, mais `MembreFirestoreDatasource` n'était jamais enregistré dans le `MultiProvider` → crash dès le lancement de l'app.**

---

## Symptôme

Stack trace au démarrage (souvent sur le web) :

```
package:provider/src/inherited_provider.dart 603:33  get value
package:provider/src/provider.dart 337:37            of
package:provider/src/provider.dart 683:21            ReadContext.read
package:datas_collection/main.dart 77:50             <fn>
```

L'app ne démarre pas ; `MembreProvider` et toute page qui en dépend (`MembreByGroupe`, etc.) sont inaccessibles.

---

## Cause racine

Dans `main.dart`, la chaîne d'injection des membres était incomplète :

```dart
// ❌ Incorrect — MembreFirestoreDatasource jamais fourni
Provider(
  create: (context) => MembreRemoteDatasource(
    firestore: FirebaseFirestore.instance,
    datasource: context.read<MembreFirestoreDatasource>(), // ← ProviderNotFoundException
  ),
),
```

Provider ne peut lire que des dépendances **déjà déclarées plus haut** dans la liste `providers`.  
`GroupeRemoteDataSource` → `GroupeRepositoryImpl` → `GroupeProvider` suivait cette règle ; la branche **Membre** non.

---

## Règle d'or : ordre et complétude du `MultiProvider`

### Chaîne correcte (comme pour les groupes)

```
MembreFirestoreDatasource
    ↓ context.read
MembreRemoteDatasource
    ↓ context.read
MembreRepositoryImpl
    ↓ context.read
MembreProvider
```

### ✅ Correct — enregistrer chaque couche avant la suivante

```dart
Provider(
  create: (_) => MembreFirestoreDatasource(FirebaseFirestore.instance),
),
Provider(
  create: (context) => MembreRemoteDatasource(
    firestore: FirebaseFirestore.instance,
    datasource: context.read<MembreFirestoreDatasource>(),
  ),
),
Provider(
  create: (context) => MembreRepositoryImpl(
    remoteDataSource: context.read<MembreRemoteDatasource>(),
  ),
),
ChangeNotifierProvider(
  create: (context) =>
      MembreProvider(repository: context.read<MembreRepositoryImpl>()),
),
```

---

## Checklist avant d'ajouter une feature avec Provider

- [ ] Chaque type passé à `context.read<T>()` a-t-il un `Provider` **au-dessus** dans la liste ?
- [ ] L'ordre respecte-t-il la dépendance : datasource → remote → repository → ChangeNotifierProvider ?
- [ ] L'import du datasource est-il présent dans `main.dart` ?
- [ ] Hot **restart** après modification du `MultiProvider` (hot reload ne suffit pas toujours)

---

## Anti-patterns à éviter

| Erreur | Pourquoi c'est grave |
|--------|----------------------|
| `context.read<X>()` sans `Provider` pour `X` | Crash immédiat au `runApp` |
| Inverser l'ordre des providers | La couche supérieure ne trouve pas sa dépendance |
| Copier la chaîne Groupe sans la couche datasource Membre | Même bug, feature Membre morte au démarrage |

---

## Test rapide — MembreProvider

1. **Hot restart** après correction de `main.dart`.
2. L'app démarre sans erreur Provider dans la console.
3. Ouvrir une page membre (`MembreByGroupe`) → loader puis liste (ou « Aucun membre trouvé »).
4. Créer / supprimer un membre → pas de `ProviderNotFoundException`.

---

## Référence : correction appliquée

**Fichier** : `lib/main.dart`

- Ajout de `Provider(create: (_) => MembreFirestoreDatasource(...))` **avant** `MembreRemoteDatasource`
- Import de `membre_firestore_datasource.dart`

---

*Dernière mise à jour : juin 2025 — bugs ListeGroupesPage + CreerGroupePage / UserProvider + MembreProvider MultiProvider*
