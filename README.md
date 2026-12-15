# BusWatch Campus

Application mobile collaborative développée avec **Flutter & Dart** (architecture **UI / Services / Data**) permettant aux étudiants de suivre en temps réel l'état des bus universitaires, consulter les heures d'arrivée estimées (**ETA**) aux arrêts suivants et publier rapidement des signalements.

## Fonctionnalités (Périmètre Groupe de 3 — Socle de base)

- **Persistance locale SQLite** (`sqflite` + `path`) avec jeu de données initial (`demo_seeder`) incluant au moins **4 lignes** de bus et **5 à 7 arrêts ordonnés** par ligne.
- **Écran d'accueil (`home_screen.dart`)** : liste des lignes, barre de recherche (par ligne ou arrêt) et affichage des derniers signalements.
- **Écran détail d'une ligne (`line_detail_screen.dart`)** : liste ordonnée des arrêts, position du dernier bus signalé, état, niveau d'affluence et calcul automatique de l'**ETA** par addition des durées inter-arrêts (`mins_from_prev`).
- **Formulaire de signalement rapide (`add_report_screen.dart`)** : choix de la ligne, de l'arrêt, de l'état (`PASSAGE`, `COMPLET`, `RETARD`, `PANNE`) et du niveau d'affluence (`1` à `3`), avec **garde-fou anti-spam** bloquant un nouveau signalement sur la même ligne pendant **2 minutes**.

## Structure du projet

```text
buswatch-campus/
├── android/
├── ios/
├── lib/
│   ├── models/        # bus_line.dart, bus_stop.dart, report.dart (toMap / fromMap)
│   ├── data/          # db_helper.dart, demo_seeder.dart, bus_repository.dart
│   ├── services/      # eta_calculator.dart (calcul ETA et contrôle anti-spam)
│   ├── screens/       # home_screen.dart, line_detail_screen.dart, add_report_screen.dart
│   ├── widgets/       # composants UI réutilisables
│   └── main.dart
├── pubspec.yaml
└── README.md