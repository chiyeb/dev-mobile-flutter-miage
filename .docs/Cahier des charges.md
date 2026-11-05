# Cahier des charges

Une section par fonctionnalité ou changement, ajouté ou proposé.

<!-- Modèle :
## <Fonctionnalité> — <AAAA-MM-JJ> — statut: proposé | en cours | livré
- **Besoin** :
- **Règles métier** :
- **Critères d’acceptation** :
- **Hors périmètre** :
-->

## Interface de login ([[US-01-Interface-de-login|US#1]]) — 2026-11-05 — statut: livré

- **Besoin** : permettre à l’utilisateur de s’authentifier au lancement de l’application afin d’accéder à la page suivante.
- **Règles métier** : afficher une barre d’en-tête avec le nom de l’application (« Miactivité »), deux champs de saisie (« Login » et « Password » avec saisie masquée) et un bouton « Se connecter » ; rechercher l’utilisateur dans la collection Firestore `users` (projet `tp2-miage`) par `login` et `password` ; rediriger vers la page suivante si l’utilisateur existe, sinon journaliser l’échec dans la console tout en gardant l’application fonctionnelle (y compris lorsque les deux champs sont vides). Question ouverte : le comportement visuel exact de la « page suivante » ([[US-02-Liste-des-activites|US#2]]) sera complété lors de l’US#2 ; une page d’accueil post-connexion minimale permet de valider la redirection de l’US#1.
- **Critères d’acceptation** : tous les critères de [[US-01-Interface-de-login|US#1]] sont cochés et couverts par des tests widgets ; l’application reste fonctionnelle en cas de champs vides ou d’identifiants invalides.
- **Hors périmètre** : liste complète des activités ([[US-02-Liste-des-activites|US#2]]), détail d’activité ([[US-03-Detail-d-une-activite|US#3]]), panier ([[US-04-Panier|US#4]]), édition du profil ([[US-05-Profil-utilisateur|US#5]]).

## Vérification visuelle des interfaces — 2026-11-05 — statut: livré

- **Besoin** : imposer une vérification visuelle réelle après chaque changement de fonctionnalité ou d’interface utilisateur.
- **Règles métier** : utiliser l’émulateur ou simulateur concerné, analyser une capture récupérée en mémoire sans fichier temporaire, privilégier `adb exec-out screencap -p` pour Android, et itérer après correction des défauts constatés.
- **Critères d’acceptation** : la règle est définie dans `AGENTS.md`, appliquée explicitement par `CLAUDE.md`, couvre les critères visuels attendus et impose de signaler toute vérification impossible ou échouée.
- **Hors périmètre** : installer, configurer ou démarrer un émulateur pour cette modification documentaire.

## Guide de lancement macOS — 2026-11-05 — statut: livré

- **Besoin** : expliquer comment lancer l’application Flutter sur macOS avec un émulateur Android ou un simulateur iOS.
- **Règles métier** : documenter uniquement les commandes Flutter et les prérequis de développement locaux, sans ajouter de configuration machine au dépôt.
- **Critères d’acceptation** : la note [[Lancer l application macOS]] explique la vérification des prérequis, le lancement Android et iOS, le ciblage d’un appareil et les erreurs courantes ; elle est accessible depuis [[Accueil]].
- **Hors périmètre** : installer Android Studio, Xcode ou les SDK sur la machine de l’utilisateur.

## Intégration du setup d’agents IA — 2026-11-05 — statut: livré

- **Besoin** : fournir un workflow commun à Codex et Claude Code pour développer le TP Flutter avec l’aide d’agents IA.
- **Règles métier** : utiliser `AGENTS.md` comme source commune, conserver les User Stories du sujet dans `.docs/US/`, documenter les changements dans ce cahier des charges, et attendre une validation explicite avant tout commit ou push.
- **Critères d’acceptation** : les consignes communes et les configurations natives des agents sont présentes à la racine ; le hook RTK est configuré ; les notes Obsidian existantes restent accessibles.
- **Hors périmètre** : installation des plugins dans les profils utilisateur, authentification, commit et push.

## Graphe de connaissances Graphify — 2026-11-05 — statut: livré

- **Besoin** : initialiser un graphe navigable du code et de la documentation du dépôt.
- **Règles métier** : générer les artefacts Graphify dans `graphify-out/` sans ajouter de dépendance à l’application.
- **Critères d’acceptation** : disposer du graphe JSON, du rapport et de la visualisation HTML ; vérifier que le graphe est lisible.
- **Hors périmètre** : hooks automatiques, serveur MCP et export Obsidian.

## Accès au sujet du TP — 2026-11-05 — statut: livré

- **Besoin** : garder le PDF du sujet dans le dépôt sans qu’il soit consulté par défaut par les agents IA.
- **Règles métier** : placer le PDF dans `sujet-tp/` et ne l’ouvrir, lire ou analyser que si l’utilisateur le demande explicitement.
- **Critères d’acceptation** : le PDF est rangé dans `sujet-tp/`, les consignes partagées des agents interdisent sa consultation par défaut, et Graphify ignore ce dossier.
- **Hors périmètre** : supprimer le PDF ou modifier les User Stories existantes.
