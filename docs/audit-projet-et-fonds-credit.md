# Audit technique et proposition de gestion du fonds de crédit

> Audit réalisé le 12 septembre 2026 sur le dépôt Flutter `datas_collection`.
> Cette revue porte sur le code présent localement. Elle ne remplace pas un audit des réglages Firebase déployés, des comptes Firebase ni des données de production.

## En bref

Le projet a déjà une base métier utile : groupes, cycles, réunions, membres, présences, épargnes, crédits et remboursements existent et sont reliés de manière assez naturelle dans Firestore. Ce n'est pas « le bordel » : c'est un produit qui a grandi par fonctionnalités, ce qui est très courant, surtout sur une première application métier.

Le risque principal est financier, pas visuel : le montant réellement disponible pour prêter n'est pas une donnée métier centrale et atomique. Aujourd'hui, un même crédit peut être accordé simultanément depuis deux téléphones sans contrôle transactionnel du solde du cycle. Les remboursements ne distinguent pas capital et intérêts, donc le bénéfice ne peut pas être calculé de manière fiable.

**Recommandation :** faire du cycle la source de vérité du fonds de crédit, avec un journal immuable d'écritures financières et un résumé transactionnel du solde. Ajouter les dons dans les réunions d'épargne et, dans les réunions de crédit, enregistrer les remboursements en séparant capital et intérêt. Ne pas additionner des champs modifiables à la volée pour produire un solde.

## Périmètre observé

- Application Flutter avec Firebase Auth et Cloud Firestore.
- Données organisées principalement sous `groupes/{groupeId}/cycles/{cycleId}`.
- Les réunions possèdent des sous-collections pour les épargnes, crédits, présences et remboursements.
- `storage.rules` interdit toute lecture/écriture Storage, ce qui est sûr par défaut. Aucune règle Firestore de production n'est référencée par `firebase.json` ; deux fichiers auxiliaires de test existent, l'un autorisant tout et l'autre tout utilisateur authentifié.
- Le dépôt contient des modifications locales existantes ; elles n'ont pas été modifiées dans le cadre de cet audit.

## Architecture actuelle

```text
Groupe
  └── Cycle (actif, part, ...)
        ├── Membres
        └── Réunions
              ├── Épargnes
              ├── Crédits
              │     └── Remboursements
              ├── Présences
              └── Cotisations de fonds social
```

Points positifs : le découpage par fonctionnalité est lisible, les modèles existent, les `Provider` exposent l'état aux écrans et les chemins Firestore dédiés réduisent les erreurs de navigation dans l'arborescence.

Limites : les écritures métier sont faites depuis plusieurs `Provider`, pages et data sources ; les chiffres de synthèse sont recalculés dans l'interface ; une opération financière touche parfois plusieurs documents sans transaction unique.

## Constats prioritaires

### Critique — sécurité Firestore non vérifiable et probablement non protégée dans le dépôt

`firebase.json` ne déclare que les règles Storage. Aucun `firestore.rules` de production n'est référencé. Les fichiers auxiliaires `firestore_rules_test.rules` (autorise tout) et `firestore_rules_temp.rules` (autorise tout utilisateur authentifié) ne doivent jamais être déployés. Firebase Auth identifie l'utilisateur, mais ne protège pas les documents Firestore à elle seule. Sans règles Firestore strictes déployées, toute personne authentifiée peut potentiellement lire ou modifier des groupes, crédits et données personnelles selon la configuration distante.

À faire immédiatement : ajouter et déployer un `firestore.rules`, tester ces règles avec l'émulateur Firebase, et interdire au client de modifier les totaux financiers calculés ou les rôles.

### Critique — solde prêtable non transactionnel

La création d'un crédit dans `AjoutCreditPage` vérifie uniquement une limite individuelle basée sur l'épargne du membre (`épargne × 3`). Elle ne vérifie ni le solde disponible du cycle, ni deux demandes concurrentes, ni l'autorisation métier côté serveur. `createCredit` écrit ensuite directement le document de crédit.

Conséquence : deux opérateurs peuvent voir le même solde, accorder chacun un crédit, puis dépasser le fonds réel. Un client modifié peut aussi contourner la validation de l'écran.

À faire : une seule commande métier `accorderCredit` exécutée dans une transaction Firestore (ou, idéalement, une Cloud Function callable) qui relit le résumé du fonds, refuse si le disponible est insuffisant, crée le prêt et met à jour le résumé dans la même transaction.

### Critique — remboursement et intérêt confondus

Le modèle `ModelRemboursement` ne contient qu'un `montant`. La page de remboursement soustrait ce montant de `montantRestant` du crédit. Il est donc impossible de savoir quelle part rembourse le capital et quelle part est un intérêt/bénéfice. Le champ `tauxInteretPret` des règles du groupe existe, mais il n'est pas intégré au modèle de prêt ni au calcul de remboursement observé.

Conséquence : le bénéfice demandé ne peut pas être audité, le montant restant peut être faux et les tableaux de bord ne reflètent pas la caisse réelle.

À faire : figer les conditions du prêt à l'octroi (`principal`, `taux`, `interetPrevu`, `totalDu`) ; chaque remboursement doit contenir `capitalRembourse` et `interetEncaisse`.

### Élevé — historique financier effaçable

Les suppressions en cascade de réunions, crédits, épargnes et remboursements sont présentes. Dans un contexte d'argent, une suppression casse la piste d'audit et peut modifier rétroactivement un solde ou un rapport.

À faire : après validation d'une réunion, la verrouiller. Corriger une erreur par une **écriture d'annulation/ajustement** qui référence l'écriture d'origine, jamais par suppression. Restreindre la suppression aux brouillons et aux administrateurs, avec justification et journal d'audit.

### Élevé — incohérence de chemin des cotisations de fonds

`CotisationFondsFirestoreDts.cotisationsRef` attend `(groupeId, cycleId, reunionId)`, mais certaines méthodes de `CotisationFondsRemoteDts` lui transmettent `(groupeId, reunionId, cycleId)`. Les données peuvent être lues ou écrites sous un mauvais cycle/réunion.

À faire : remplacer les paramètres positionnels par un objet de contexte typé (`FinancialScope`) ou des arguments nommés, puis ajouter un test de chemin Firestore.

### Élevé — intégrité des modèles insuffisante

Les montants et dates sont parfois convertis directement depuis `dynamic`, parfois en `double`, et les dates sont souvent écrites sous forme de chaînes ISO mais parfois avec `FieldValue.serverTimestamp()`. Plusieurs `fromMap` peuvent lever une exception sur une donnée ancienne/manquante (ex. enum inconnue, date vide) ; `ModelEpargne.fromMap` ne convertit pas de façon défensive le montant.

À faire : utiliser partout `Timestamp` côté Firestore et des parseurs tolérants. En FCFA, stocker les montants en `int` (francs entiers), jamais en `double`, afin d'éviter les écarts d'arrondi.

### Moyen — performances qui vont se dégrader avec l'historique

Les agrégats sont fréquemment calculés en chargeant beaucoup de sous-collections ou via `collectionGroup`, parfois dans des boucles par réunion ou membre. Les détails de membre effectuent aussi des vérifications de présence réunion par réunion. À petite échelle c'est acceptable ; à plusieurs groupes, cycles et années, cela génère latence, coûts Firestore et écrans instables.

À faire : lire le résumé du cycle pour le tableau de bord, paginer les journaux/réunions, conserver des index documentés et utiliser des agrégats Firestore uniquement pour les analyses hors solde critique.

### Moyen — architecture et testabilité

Le projet mélange `Provider` et Riverpod, et de nombreux écrans/providers appellent `FirebaseFirestore.instance` directement. Cela rend les règles métier difficiles à tester, la duplication plus probable et les changements coûteux. Le test présent est le test Flutter par défaut ; aucun test unitaire métier ni test de règles Firestore n'a été trouvé.

À faire : conserver `Provider` pour l'instant afin d'éviter une grosse réécriture, mais introduire progressivement des services métier injectés. Ajouter d'abord des tests sur les calculs et les transactions financières, avant tout changement de state management.

### Moyen — qualité et exploitation

De nombreux `print` exposent des données et erreurs dans les logs, et des erreurs sont parfois absorbées. Les opérations batch Firestore peuvent dépasser la limite de 500 écritures pour un grand groupe. L'analyse statique n'a pas pu être exécutée : le SDK Flutter local tente d'écrire dans son cache, qui est monté en lecture seule dans cet environnement.

À faire : remplacer `print` par un logger sans données personnelles en production, présenter des erreurs utiles, découper les grosses suppressions/migrations et exécuter `flutter analyze` ainsi que les tests dans un environnement Flutter inscriptible/CI.

## Le modèle recommandé : journal + résumé transactionnel

Le meilleur compromis pour votre application est un modèle de **grand livre simple** : les entrées financières sont immuables ; le cycle conserve un résumé rapide, dérivé et mis à jour atomiquement. Les deux ont un rôle différent.

1. Le journal dit **pourquoi** l'argent a bougé et sert à l'audit.
2. Le résumé dit **combien** est disponible maintenant et sert à l'interface.
3. Une transaction (ou Cloud Function) crée l'écriture et met à jour le résumé ensemble.

Ne stockez pas un unique champ `fondsCredit = epargne + dons + bénéfices` que l'application modifie directement. Il devient vite incohérent après une correction, une suppression, un remboursement ou deux appareils connectés.

### Formules métier proposées

Pour un cycle donné, avec tous les montants en FCFA entiers :

```text
Fonds constitué = Σ épargnes encaissées + Σ dons encaissés + Σ intérêts encaissés

Encours capital = Σ principal des prêts actifs − Σ capital remboursé

Trésorerie disponible = Fonds constitué − Encours capital − réserves/blocages

Montant prêtable = max(0, trésorerie disponible − seuil de sécurité)
```

Important : un remboursement de capital augmente la trésorerie disponible mais n'augmente pas `Fonds constitué` ; seul l'intérêt encaissé est un bénéfice. Cette distinction évite de compter deux fois l'argent.

Si une part du bénéfice doit aller au fonds social ou aux frais, ajoutez des écritures de transfert explicites : le fonds crédit ne doit recevoir que la part que vos règles lui attribuent.

## Schéma Firestore cible

```text
groupes/{groupeId}
  cycles/{cycleId}
    resumeFinancier (un document)
      devise: "XOF"
      versionSchema: 1
      totalEpargnesEncaissees: int
      totalDonsEncaisses: int
      totalInteretsEncaisses: int
      capitalEncours: int
      reserves: int
      tresorerieDisponible: int
      montantPretable: int
      updatedAt: serverTimestamp

    reunions/{reunionId}
      statut: brouillon | validee | verrouillee
      donsEncaisses: int                 # réunion d'épargne
      noteDon: string?                   # origine / reçu / commentaire
      totalInteretsEncaisses: int        # réunion de crédit, dérivé pour affichage

      epargnes/{epargneId}
      credits/{creditId}
        principal: int
        tauxInteretBps: int              # 500 = 5,00 %
        interetPrevu: int
        totalDu: int
        capitalRestant: int
        interetRestant: int
        statut: actif | solde | annule
        conditionsFigeesLe: Timestamp
        remboursements/{remboursementId}
          montant: int
          capitalRembourse: int
          interetEncaisse: int

    ecrituresFinancieres/{ecritureId}
      type: epargne | don | pret_decaisse | remboursement_capital |
            interet_encaisse | ajustement | transfert_reserve
      montant: int
      reunionId: string
      creditId: string?
      membreId: string?
      sourceId: string                  # idempotence
      createdAt: serverTimestamp
      createdByUid: string
      annuleEcritureId: string?
```

`resumeFinancier` est un cache dérivé. `ecrituresFinancieres` est l'historique définitif. Chaque identifiant source doit être unique pour rendre une reprise réseau idempotente : relancer la même action ne doit jamais créditer deux fois le fonds.

## Où ajouter les dons et le bénéfice

### Réunion d'épargne

Ajouter `donsEncaisses` (obligatoire, valeur par défaut `0`) sur le document réunion. Pour une première version, un montant global par réunion est très bien. Ajoutez `noteDon` et éventuellement `referenceRecu`.

Lors de la validation de réunion : créer une écriture `don` et incrémenter `totalDonsEncaisses`, la trésorerie disponible et le montant prêtable dans la même transaction.

Si plus tard vous devez identifier les donateurs, remplacez ce champ global par une sous-collection `dons` ; le résumé ne change pas.

### Réunion de crédit

Ne saisissez pas un bénéfice manuel indépendant du remboursement : calculez-le à partir de `interetEncaisse`. Dans l'écran de remboursement, proposer : montant reçu, puis ventilation automatique « intérêt restant d'abord, puis capital » (ou votre règle choisie), avec possibilité de confirmation.

Lors de l'encaissement : créer deux écritures si nécessaire (`interet_encaisse` et `remboursement_capital`), réduire l'encours seulement du capital et augmenter la trésorerie de la totalité encaissée. Le `totalInteretsEncaisses` de la réunion est alors une donnée d'affichage dérivée, fiable et traçable.

## Règles d'exécution d'une opération

Pour chaque validation de réunion, don, prêt ou remboursement :

1. Vérifier que l'utilisateur a le rôle sur ce groupe/cycle.
2. Vérifier que la réunion est `brouillon` ou est autorisée à recevoir l'action.
3. Relire `resumeFinancier` dans une transaction.
4. Vérifier les invariants : montant positif, crédit actif, plafond individuel, montant prêtable suffisant, pas de double `sourceId`.
5. Créer l'écriture et mettre à jour le prêt/réunion/résumé dans cette même transaction.
6. Verrouiller la réunion quand elle est validée ; les corrections créent une contre-écriture.

Pour une V1 Flutter uniquement, `runTransaction` suffit si les règles Firestore empêchent les clients de manipuler le résumé. Pour une protection plus forte, la meilleure cible est une Cloud Function callable : elle porte toute la logique financière côté serveur, et les règles bloquent les écritures clientes sur `resumeFinancier` et `ecrituresFinancieres`.

## Autorisations minimales à mettre en place

- Les rôles (`admin`, `editeur`, lecteur) doivent venir de claims Firebase Auth ou de documents contrôlés serveur, pas d'un champ que l'utilisateur peut modifier.
- Un lecteur peut lire seulement ses groupes autorisés ; il n'écrit rien.
- Un éditeur peut créer des brouillons et les entrées autorisées de son groupe, sans modifier les totaux ni les écritures verrouillées.
- Les documents financiers résumés, les écritures et les transitions de statut doivent être écrits exclusivement par Cloud Functions (cible recommandée) ou par des règles transactionnelles très limitées.
- Valider le schéma dans les règles : clés autorisées, `int` positif, devise fixe, chemins cohérents, `createdByUid == request.auth.uid`.
- Ne jamais autoriser `allow read, write: if request.auth != null` sur tout Firestore.

## Plan de mise en œuvre pragmatique

### Semaine 1 — sécuriser sans réécrire l'application

1. Sauvegarder/exporter les données de test et définir un environnement Firebase de développement.
2. Ajouter `firestore.rules`, le référencer dans `firebase.json` et écrire des tests de règles.
3. Ajouter des parseurs sûrs et normaliser les montants en `int` FCFA dans les nouveaux documents.
4. Corriger le chemin inversé des cotisations de fonds ; ajouter un test de régression.
5. Désactiver la suppression des réunions validées.

### Semaine 2 — introduire le fonds de cycle

1. Créer `resumeFinancier` pour chaque nouveau cycle avec des zéros.
2. Ajouter `donsEncaisses` à la réunion d'épargne et les champs de conditions figées au crédit.
3. Ajouter la ventilation capital/intérêt au remboursement.
4. Écrire un `FinancialLedgerService` unique avec `crediterDon`, `accorderCredit`, `encaisserRemboursement` et `annulerEcriture`.
5. Afficher le montant prêtable et l'encours dans le détail du cycle.

### Semaine 3 — migrer et fiabiliser

1. Écrire un script d'audit qui compare le résumé reconstruit depuis le journal avec le résumé stocké.
2. Migrer cycle par cycle, avec journal de migration et possibilité de reprise.
3. Ajouter pagination, index Firestore nécessaires et tests unitaires des formules.
4. Extraire progressivement les appels directs à Firestore des pages/providers vers les repositories/services.

## Tests indispensables avant mise en production

- Deux prêts concurrents qui, séparément, semblent possibles mais dépassent ensemble le montant prêtable : un seul doit réussir.
- Remboursement de 12 000 FCFA dont 2 000 d'intérêts : le capital encours baisse de 10 000 et les intérêts encaissés montent de 2 000.
- Reprise après coupure réseau : la même `sourceId` ne produit qu'une écriture.
- Annulation d'un don ou remboursement : une contre-écriture ramène les totaux exacts.
- Un lecteur et un éditeur d'un autre groupe ne peuvent ni lire ni modifier le cycle.
- Réunion validée : suppression refusée, correction documentée.
- Égalité de contrôle : somme du journal = `resumeFinancier` après chaque scénario.

## Indicateurs utiles à afficher dans le cycle

- Fonds constitué (épargnes + dons + intérêts encaissés)
- Trésorerie disponible
- Montant prêtable après réserve
- Capital actuellement en circulation
- Intérêts encaissés du cycle
- Crédits en retard / échéances à venir
- Écart de contrôle (doit toujours être 0 FCFA)

## Conclusion

Votre intuition est juste : le fonds doit dépendre du cycle et être alimenté par les épargnes, les dons des réunions et les bénéfices réels des crédits. La clé est de traiter cela comme une comptabilité simplifiée : **écritures immuables + résumé transactionnel**, avec capital et intérêt séparés.

Commencez petit : dons globaux par réunion, intérêt ventilé au remboursement, un résumé par cycle, et une transaction unique pour tout mouvement d'argent. C'est déjà une base solide, compréhensible et évolutive ; inutile de partir tout de suite vers une architecture compliquée.
