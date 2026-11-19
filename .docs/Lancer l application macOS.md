# Lancer l’application sur macOS

Cette note explique comment exécuter l’application Flutter dans Chrome (par défaut en l’absence d’émulateur) ou sur un émulateur Android / simulateur iOS depuis macOS.

## Navigateur Chrome (par défaut)

Pour lancer et vérifier visuellement l’application sans émulateur mobile :

```bash
flutter pub get
flutter run -d chrome
```

## Vérifier l installation

Depuis la racine du projet, vérifier les prérequis Flutter :

```bash
flutter doctor
```

Suivre les indications de cette commande avant de continuer. Pour Android, installer Android Studio et les composants Android SDK demandés. Pour iOS, installer Xcode et au moins un simulateur iOS.

## Émulateur Android

1. Ouvrir Android Studio, puis **More Actions > Virtual Device Manager**.
2. Créer un appareil virtuel si nécessaire, puis le démarrer.
3. Depuis la racine du projet, exécuter :

```bash
flutter pub get
flutter devices
flutter run
```

Si plusieurs appareils sont affichés, lancer l’application sur celui choisi :

```bash
flutter run -d <id_appareil>
```

La commande suivante permet aussi de lister puis de démarrer un émulateur depuis le terminal :

```bash
flutter emulators
flutter emulators --launch <id_emulateur>
```

## Simulateur iOS

Ouvrir le simulateur, puis lancer l’application :

```bash
open -a Simulator
flutter devices
flutter run
```

Comme pour Android, utiliser `flutter run -d <id_appareil>` lorsqu’il y a plusieurs cibles.

## En cas de problème

- Aucun appareil n’apparaît : relancer `flutter doctor` et corriger les éléments signalés.
- Les licences Android sont manquantes : exécuter `flutter doctor --android-licenses`.
- Pour arrêter l application lancée par `flutter run`, taper `q` dans le terminal.
