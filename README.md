# datas_collection

Application Flutter de gestion et de suivi de groupes d’épargne et de crédit.

## Description

Cette application permet aux utilisateurs de gérer des groupes d’épargne (tontines, mutuelles, associations), de suivre les réunions, cotisations, crédits, abandons, et autres indicateurs financiers. Elle propose également l’exportation des données vers Excel et l’utilisation de notifications locales.

## Fonctionnalités principales

- **Gestion des groupes d’épargne** : création, affichage, statistiques par groupe
- **Suivi des réunions et cotisations** : présences, abandons, crédits, fonds sociaux, taux de participation, etc.
- **Exportation des données** : export complet des groupes et réunions au format Excel
- **Authentification sécurisée** : via Firebase Auth
- **Notifications locales** : pour informer l’utilisateur lors d’actions importantes (ex : export)
- **Interface moderne** : Material Design, animations, widgets personnalisés

## Technologies utilisées

- Flutter
- Firebase Auth & Cloud Firestore
- Syncfusion Flutter Xlsio (génération Excel)
- flutter_local_notifications
- open_filex, path_provider, permission_handler, flutter_svg, url_launcher

## Installation

1. Clonez ce dépôt :
   ```bash
  git clone <repo-url>](https://github.com/Madior74/datas_collection.git
   cd datas_collection
   ```
2. Installez les dépendances :
   ```bash
   flutter pub get
   ```
3. Configurez Firebase (Android/iOS/Web) selon la documentation officielle.
4. Lancez l’application :
   ```bash
   flutter run
   ```

## Utilisation

- Connectez-vous ou inscrivez-vous via Firebase Auth
- Créez ou rejoignez un groupe d’épargne
- Ajoutez des réunions/cotisations, suivez les statistiques
- Exportez les données au format Excel depuis l’interface

## Public cible

- Associations d’épargne et de crédit (tontines, mutuelles, etc.)
- Responsables ou animateurs de groupes
- ONG ou structures d’accompagnement


