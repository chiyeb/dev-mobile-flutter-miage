# Miactivité — TP Développement mobile MIAGE

Application Flutter de réservation d'activités : connexion, liste des activités, détail, panier, profil et ajout d'activité. Les données sont stockées dans Cloud Firestore (projet Firebase `tp2-miage`).

## Prérequis

| Outil | Version | Vérification |
| --- | --- | --- |
| Flutter (canal stable) | 3.47 ou plus récent (Dart ^3.13.5) | `flutter --version` |
| Google Chrome | récent | pour lancer la version Web |
| Git | — | `git --version` |

Pour les autres cibles, il faut en plus :
- **Android** : Android Studio et un émulateur ou un téléphone.
- **iOS / macOS** : Xcode et CocoaPods (voir [`.docs/Lancer l application macOS.md`](<.docs/Lancer l application macOS.md>)).

Lancez `flutter doctor` : il indique ce qui manque pour chaque plateforme.

## Lancer l'application

```bash
git clone https://github.com/chiyeb/dev-mobile-flutter-miage.git
cd dev-mobile-flutter-miage
flutter pub get
flutter run -d chrome
```

Autres cibles : `flutter run -d macos`, `flutter run -d <id-appareil>` (liste avec `flutter devices`).

Sans Chrome, `flutter run -d web-server --web-port 8099` sert l'application sur http://localhost:8099.

Aucune clé ni fichier secret à ajouter : la configuration Firebase publique du projet est déjà dans [`lib/firebase_options.dart`](lib/firebase_options.dart). Il faut seulement un accès Internet.

## Compte de test

| Champ | Valeur |
| --- | --- |
| Login | `demo` |
| Mot de passe | `Demo2026!` |

Ce compte a déjà :
- un profil complet (adresse, code postal, ville, date de naissance) ;
- **2 activités dans le panier** : « Initiation à l'escalade » (25 €) et « Visite du Louvre » (17,50 €), soit un total de 42,50 €.

La base contient aussi 6 activités (Sport, Shopping, Culture, Détente, Gastronomie) à parcourir et à ajouter au panier.

### Parcours conseillé

1. Se connecter avec `demo` / `Demo2026!`.
2. Onglet **Activités** : parcourir la liste, ouvrir une activité.
3. **Ajouter au panier**, puis **Retour**.
4. Onglet **Panier** : voir le total, retirer un élément avec la croix.
5. Onglet **Profil** : modifier les informations puis **Valider** ; **Ajouter une activité** ; **Se déconnecter**.

> Le mot de passe est stocké en clair dans Firestore, comme le demande le TP. Ce compte est un compte de test : n'y mettez aucune donnée personnelle.

## Tests

```bash
flutter analyze
flutter test
```

Les tests utilisent des dépôts factices (aucun accès à Firebase) et couvrent les US#1 à US#6 en unitaire, intégration et bout en bout.

## Mode sombre

Le thème (clair et sombre) suit l'apparence du système. Pour le tester dans Chrome, changez l'apparence de votre système, ou ouvrez les outils de développement, onglet Rendu, « Emulate CSS prefers-color-scheme ».

## Données Firestore

| Collection | Champs |
| --- | --- |
| `users/{id}` | `login`, `password`, `address`, `postalCode`, `city`, `birthday` |
| `users/{id}/cart/{activityId}` | `activityId`, `title`, `location`, `price`, `imageUrl`, `category`, `maxPeople`, `addedAt` |
| `activities/{id}` | `title`, `location`, `price`, `imageUrl`, `category`, `maxPeople` |

Les règles ([`firestore.rules`](firestore.rules)) interdisent de créer un utilisateur depuis l'application. Pour ajouter un compte, créez un document dans la collection `users` depuis la [console Firebase](https://console.firebase.google.com/project/tp2-miage/firestore) avec les champs ci-dessus.

## Structure

```
lib/
  main.dart            Connexion, navigation, liste des activités
  pages/               Détail, panier, profil, ajout d'activité
  theme/app_theme.dart Thème Material 3 (clair / sombre)
  widgets/             Composants partagés
  *_repository.dart    Accès Firestore (auth, activités, panier, utilisateurs)
test/                  unit/, integration/, e2e/
```

## Dépannage

- **« Impossible de charger les activités »** : pas d'accès Internet ou règles Firestore expirées (elles sont valables jusqu'au 30 juin 2027).
- **« Identifiants incorrects »** : vérifiez la casse du login et du mot de passe.
- **`flutter: command not found`** : installez Flutter (https://docs.flutter.dev/get-started/install) et ajoutez-le au `PATH`.
- **Le port 8099 est occupé** : changez `--web-port`.

## Documentation

Le dossier [`.docs/`](.docs/Accueil.md) est un coffre Obsidian. Les User Stories se trouvent dans [`.docs/US/`](.docs/US/Index.md).

Le sujet fourni par l'enseignant est conservé localement dans `sujet-tp/`, un dossier exclu de Git.

## Agents IA

Les consignes communes à Codex et Claude Code sont dans [`AGENTS.md`](AGENTS.md). Le workflow et la configuration sont documentés dans [`.docs/Mise en place des agents.md`](<.docs/Mise en place des agents.md>). Les plugins Ponytail et ECC doivent être installés séparément dans chaque agent.
