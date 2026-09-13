# Proposition — Module `activity` (Historique des activités)

## 1. Objectif

Mettre en place un **journal d'activité (activity log / audit trail)** centralisé qui trace automatiquement les actions importantes réalisées dans l'application (création, modification, suppression, validation...) sur les entités métier existantes : `membres`, `groupes`, `cotisation_fonds`, `credit`, `epargne`, `remboursement`, `reunions`, `presence`, `fond_social`, `cycle`.

Ce module doit :
- Afficher un fil d'activité (feed) global, par groupe, par cluster ou par membre.
- Être alimenté automatiquement par les autres features, sans dupliquer la logique métier.
- Rester performant sur Firestore (pagination, index, coûts de lecture maîtrisés).
- Respecter l'architecture déjà en place dans le projet (Clean Architecture légère : `data/datasources`, `data/models`, `data/repositories`, `presentation/pages`, `presentation/provider`).

---

## 2. Arborescence proposée

```
lib/features/activity/
├── data/
│   ├── datasources/
│   │   ├── activity_firestore_datasource.dart
│   │   └── activity_remote_datasource.dart      // interface abstraite
│   ├── models/
│   │   ├── activity_model.dart
│   │   ├── activity_type.dart                   // enum: création, modif, suppression, validation...
│   │   └── activity_target.dart                 // enum: Membre, Groupe, Credit, Epargne, Reunion...
│   └── repositories/
│       ├── activity_repo_interface.dart
│       └── activity_repo_impl.dart
├── presentation/
│   ├── pages/
│   │   ├── activity_feed_page.dart              // fil global
│   │   ├── activity_by_groupe_page.dart
│   │   └── activity_by_membre_page.dart
│   ├── provider/
│   │   └── activity_provider.dart
│   └── widgets/
│       ├── activity_tile.dart                   // item de la liste (icône + texte + date)
│       ├── activity_filter_bar.dart             // filtre par type / date / auteur
│       └── activity_empty_state.dart
└── service/
    └── activity_logger_service.dart             // point d'entrée unique utilisé par les AUTRES features
```

> Convention respectée : suffixes `_datasource`, `_repo_interface` / `_repo_impl`, `_provider`, cohérents avec `credit`, `epargne`, `remboursement`, etc.

---

## 3. Modèle de données

### 3.1. `ActivityModel`

| Champ         | Type        | Description                                              |
|---------------|-------------|-----------------------------------------------------------|
| `id`          | `String`    | ID du document Firestore                                  |
| `type`        | `ActivityType` | Nature de l'action (create, update, delete, validate…) |
| `targetType`  | `ActivityTarget` | Entité concernée (membre, groupe, credit, reunion…)  |
| `targetId`    | `String`    | ID de l'entité concernée                                   |
| `titre`       | `String`    | Résumé court, ex: « Nouveau crédit ajouté »                |
| `description` | `String?`   | Détail optionnel, ex: « Crédit de 50 000 FCFA pour Jean D.»|
| `auteurId`    | `String`    | UID de l'utilisateur ayant déclenché l'action              |
| `auteurNom`   | `String`    | Nom affiché (dénormalisé pour éviter un join à la lecture)  |
| `groupeId`    | `String?`   | Pour filtrer le fil par groupe                              |
| `clusterId`   | `String?`   | Pour filtrer le fil par cluster                             |
| `metadata`    | `Map<String,dynamic>?` | Données additionnelles (ancien/nouveau montant…) |
| `createdAt`   | `Timestamp` | Horodatage serveur (`FieldValue.serverTimestamp()`)         |

### 3.2. Exemple `activity_type.dart`

```dart
enum ActivityType { creation, modification, suppression, validation, paiement, connexion }
```

### 3.3. Exemple `activity_target.dart`

```dart
enum ActivityTarget {
  membre, groupe, credit, epargne, remboursement,
  reunion, presence, cotisationFond, fondSocial, cycle, utilisateur,
}
```

---

## 4. Modélisation Firestore

### Option A — Collection racine unique (recommandée pour démarrer)

```
activities/
  {activityId}
    type: "creation"
    targetType: "credit"
    targetId: "cred_123"
    titre: "Nouveau crédit ajouté"
    auteurId: "uid_456"
    auteurNom: "Jean Dupont"
    groupeId: "grp_789"
    clusterId: "clu_001"
    createdAt: Timestamp
```

**Avantages** : requêtes globales simples (`orderBy(createdAt, desc)`), filtrage par `groupeId`/`clusterId`/`auteurId` via `where`.
**Index composites nécessaires** (Firestore) :
- `groupeId ASC, createdAt DESC`
- `clusterId ASC, createdAt DESC`
- `auteurId ASC, createdAt DESC`

### Option B — Sous-collection par groupe (à envisager si le volume explose)

```
groupes/{groupeId}/activities/{activityId}
```
Plus scalable par groupe mais rend le fil **global** (multi-groupes) plus coûteux (nécessite une collection group query `collectionGroup('activities')`).

> Recommandation : démarrer avec l'**Option A**, migrer vers B seulement si un groupe dépasse plusieurs dizaines de milliers d'entrées.

---

## 5. Couche `data`

### 5.1. `ActivityRemoteDatasource` (interface)

```dart
abstract class ActivityRemoteDatasource {
  Future<void> logActivity(ActivityModel activity);
  Stream<List<ActivityModel>> watchActivities({
    String? groupeId,
    String? clusterId,
    String? auteurId,
    int limit,
  });
  Future<List<ActivityModel>> fetchNextPage({
    required DocumentSnapshot lastDoc,
    String? groupeId,
    int limit,
  });
}
```

### 5.2. `ActivityFirestoreDatasource` (implémentation)

- Utilise `FirebaseFirestore.instance.collection('activities')`.
- `logActivity` : `add()` avec `createdAt: FieldValue.serverTimestamp()`.
- `watchActivities` : `snapshots()` avec `where` dynamiques + `orderBy('createdAt', descending: true)` + `limit()`.
- Pagination : `startAfterDocument(lastDoc)`.

### 5.3. Repository

`ActivityRepoInterface` / `ActivityRepoImpl` : couche fine qui appelle le datasource et convertit les erreurs Firestore en exceptions métier (`ActivityException`), comme déjà fait dans `credit_repo_impl.dart` ou `epargne_repo_impl.dart`.

---

## 6. Service transverse : `ActivityLoggerService`

Plutôt que d'importer `activity_provider.dart` dans chaque feature (couplage fort avec l'UI), on expose un **service métier autonome**, injectable partout :

```dart
class ActivityLoggerService {
  final ActivityRepoInterface _repo;
  ActivityLoggerService(this._repo);

  Future<void> log({
    required ActivityType type,
    required ActivityTarget targetType,
    required String targetId,
    required String titre,
    String? description,
    required String auteurId,
    required String auteurNom,
    String? groupeId,
    String? clusterId,
    Map<String, dynamic>? metadata,
  }) {
    return _repo.logActivity(ActivityModel(
      type: type, targetType: targetType, targetId: targetId,
      titre: titre, description: description,
      auteurId: auteurId, auteurNom: auteurNom,
      groupeId: groupeId, clusterId: clusterId,
      metadata: metadata, createdAt: Timestamp.now(),
    ));
  }
}
```

### Intégration dans les features existantes

Exemple dans `credit_repo_impl.dart`, après ajout d'un crédit :

```dart
await creditDatasource.ajouterCredit(credit);
await activityLogger.log(
  type: ActivityType.creation,
  targetType: ActivityTarget.credit,
  targetId: credit.id,
  titre: "Nouveau crédit ajouté",
  description: "${credit.montant} FCFA pour ${membre.nom}",
  auteurId: currentUser.uid,
  auteurNom: currentUser.nom,
  groupeId: credit.groupeId,
);
```

À dupliquer (de façon ciblée) dans :
`membre_repository_impl.dart`, `groupe_repository_impl.dart`, `epargne_repo_impl.dart`, `remboursement_repo_impl.dart`, `reunion_repo_impl.dart`, `presence_repo_impl.dart`, `cotisation_fonds_repo_impl.dart`, `fond_social_repo_impl.dart`.

> **Alternative plus « propre » (découplée)** : déclencher le log via une **Cloud Function Firestore Trigger** (`onCreate`/`onUpdate`/`onDelete`) sur chaque collection métier, qui écrit automatiquement dans `activities`. Avantage : zéro risque d'oubli côté Flutter, logique centralisée côté backend. Inconvénient : moins de contrôle sur le texte lisible (`titre`/`description`), et nécessite Cloud Functions (Blaze plan). À arbitrer selon le budget/l'infra du projet.

---

## 7. Couche `presentation`

### 7.1. `ActivityProvider`

État exposé :
- `List<ActivityModel> activities`
- `bool isLoading`, `bool hasMore`
- Filtres actifs (`groupeId`, `clusterId`, `type`)
- Méthodes : `loadInitial()`, `loadMore()`, `applyFilter(...)`, `refresh()`

### 7.2. Pages

- **`activity_feed_page.dart`** : fil global (accessible depuis le `dashboard` ou un onglet « Activités »).
- **`activity_by_groupe_page.dart`** : historique filtré, accessible depuis `detail_groupe_page.dart`.
- **`activity_by_membre_page.dart`** : accessible depuis `detail_membre.dart`.

### 7.3. Widget `activity_tile.dart`

Affiche une icône selon `targetType`/`type` (ex: 💰 pour crédit, 👤 pour membre, 📅 pour réunion), le `titre`, la `description`, l'auteur et la date relative (« il y a 2h »), via un package type `timeago`.

---

## 8. Sécurité — Règles Firestore

```js
match /activities/{activityId} {
  allow read: if request.auth != null; // ajuster selon rôle/cluster
  allow create: if request.auth != null; // écriture uniquement via l'app authentifiée
  allow update, delete: if false; // journal immuable — aucune modification a posteriori
}
```

L'historique doit rester **immuable** : ne jamais autoriser `update`/`delete` côté client pour garantir la fiabilité de l'audit trail.

---

## 9. Étapes de mise en œuvre (suggestion de découpage en tickets)

1. Créer les modèles (`ActivityModel`, enums) + datasource + repository.
2. Créer `ActivityLoggerService` et l'injecter dans le conteneur de dépendances (Provider/GetIt existant).
3. Brancher le logging dans **2-3 features pilotes** (ex: `credit`, `epargne`, `membres`) pour valider l'approche.
4. Créer `ActivityProvider` + `activity_feed_page.dart` avec pagination simple.
5. Ajouter les filtres (par groupe, par type, par date).
6. Généraliser le logging aux features restantes (`reunions`, `presence`, `remboursement`, `cotisation_fonds`, `fond_social`, `cycle`).
7. (Optionnel) Étudier la migration vers des Cloud Functions triggers si la maintenance manuelle devient lourde.
8. Ajouter les index composites Firestore et tester les coûts de lecture sur volume réel.

---

## 10. Points d'attention

- **Dénormalisation** (`auteurNom`, `groupeId`, `clusterId` stockés directement) : essentielle pour éviter des lectures supplémentaires à chaque affichage, au prix d'une légère incohérence si un nom change plus tard (acceptable pour un log historique).
- **Volume** : prévoir une politique de rétention (ex: purge ou archivage des entrées de plus de 12 mois via Cloud Function planifiée) pour maîtriser les coûts Firestore.
- **Pagination** : toujours utiliser `limit()` + `startAfterDocument()`, jamais charger tout le fil d'un coup.
- **Cohérence architecturale** : ce module suit exactement le même découpage que `credit`, `epargne`, `remboursement` déjà présents dans le projet, ce qui facilite l'onboarding de l'équipe.