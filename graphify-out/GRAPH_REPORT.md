# Graph Report - dev-mobile  (2026-11-05)

## Corpus Check
- 47 files · ~18,442 words
- Verdict: corpus is large enough that graph structure adds value.
- Unclassified: 52 file(s) not represented in the graph (top: (none) 8, .xcconfig 8, .xml 7)

## Summary
- 297 nodes · 376 edges · 31 communities (20 shown, 11 thin omitted)
- Extraction: 96% EXTRACTED · 4% INFERRED · 0% AMBIGUOUS · INFERRED: 14 edges (avg confidence: 0.85)
- Token cost: 0 input · 0 output

## Graph Freshness
- Built from commit: `c51b0b9f`
- Run `git rev-parse HEAD` and compare to check if the graph is stale.
- Run `graphify update .` after code changes (no API cost).

## Community Hubs (Navigation)
- win32_window.cpp
- FlutterWindow
- my_application.cc
- utils.cpp
- ios/RunnerTests/RunnerTests.swift
- AppDelegate
- main.dart
- Index.md
- manifest.json
- Cahier des charges
- Agent Instructions — Flutter MIAGE — Claude Code & Codex
- MainActivity.kt
- US-XX — Titre
- Claude Code
- LaunchImage.imageset/README.md
- RTK.md
- Accueil.md
- Lancer l’application sur macOS
- User Stories
- [MVP] Le panier
- [MVP] Profil utilisateur
- [MVP] Liste des activités
- auth_repository.dart
- Mise en place des agents
- [MVP] Interface de login
- Ajouter une nouvelle activité
- TP Développement mobile MIAGE

## God Nodes (most connected - your core abstractions)
1. `Win32Window` - 21 edges
2. `FlutterWindow` - 10 edges
3. `Cahier des charges` - 8 edges
4. `_MyApplication` - 7 edges
5. `WindowClassRegistrar` - 7 edges
6. `Agent Instructions — Flutter MIAGE — Claude Code & Codex` - 7 edges
7. `AppDelegate` - 5 edges
8. `wWinMain()` - 5 edges
9. `GetCommandLineArguments()` - 5 edges
10. `Point` - 5 edges

## Surprising Connections (you probably didn't know these)
- `FakeAuthRepository` --implements--> `AuthRepository`  [EXTRACTED]
  test/widget_test.dart → lib/auth_repository.dart
- `wWinMain()` --calls--> `CreateAndAttachConsole()`  [INFERRED]
  windows/runner/main.cpp → windows/runner/utils.cpp
- `main()` --calls--> `my_application_new()`  [INFERRED]
  linux/runner/main.cc → linux/runner/my_application.cc
- `FlutterWindow` --inherits--> `Win32Window`  [EXTRACTED]
  windows/runner/flutter_window.h → windows/runner/win32_window.h
- `wWinMain()` --calls--> `GetCommandLineArguments()`  [INFERRED]
  windows/runner/main.cpp → windows/runner/utils.cpp

## Import Cycles
- None detected.

## Communities (31 total, 11 thin omitted)

### Community 0 - "win32_window.cpp"
Cohesion: 0.08
Nodes (16): EnableFullDpiSupportIfAvailable(), Point, x, y, Scale(), Size, height, width (+8 more)

### Community 1 - "FlutterWindow"
Cohesion: 0.11
Nodes (4): FlutterWindow, flutter_controller_, FlutterWindow::FlutterWindow(), project_

### Community 2 - "my_application.cc"
Cohesion: 0.10
Nodes (13): main(), first_frame_cb(), my_application_activate(), my_application_class_init(), my_application_dispose(), my_application_init(), my_application_local_command_line(), my_application_new() (+5 more)

### Community 3 - "utils.cpp"
Cohesion: 0.13
Nodes (4): wWinMain(), CreateAndAttachConsole(), GetCommandLineArguments(), Utf8FromUtf16()

### Community 4 - "ios/RunnerTests/RunnerTests.swift"
Cohesion: 0.12
Nodes (9): Cocoa, Flutter, FlutterMacOS, SceneDelegate, RunnerTests, MainFlutterWindow, RunnerTests, UIKit (+1 more)

### Community 6 - "main.dart"
Cohesion: 0.07
Nodes (19): authRepository, build, createState, dispose, _isLoading, kAppTitle, _loginController, LoginPage (+11 more)

### Community 7 - "Index.md"
Cohesion: 0.33
Nodes (3): Critères d’acceptation, [MVP] Détail d’une activité, Source

### Community 8 - "manifest.json"
Cohesion: 0.18
Nodes (10): background_color, description, display, icons, name, orientation, prefer_related_applications, short_name (+2 more)

### Community 9 - "Cahier des charges"
Cohesion: 0.25
Nodes (8): Accès au sujet du TP — 2026-11-05 — statut: livré, Cahier des charges, <Fonctionnalité> — <AAAA-MM-JJ> — statut: proposé | en cours | livré, Graphe de connaissances Graphify — 2026-11-05 — statut: livré, Guide de lancement macOS — 2026-11-05 — statut: livré, Interface de login ([[US-01-Interface-de-login|US#1]]) — 2026-11-05 — statut: livré, Intégration du setup d’agents IA — 2026-11-05 — statut: livré, Vérification visuelle des interfaces — 2026-11-05 — statut: livré

### Community 10 - "Agent Instructions — Flutter MIAGE — Claude Code & Codex"
Cohesion: 0.29
Nodes (7): Agent Instructions — Flutter MIAGE — Claude Code & Codex, Commit workflow — ponytail · ecc · graphify, Développement et vérification visuelle, Project context, Specs — Obsidian, Tooling, Working style — Ponytail

### Community 21 - "Lancer l’application sur macOS"
Cohesion: 0.40
Nodes (5): En cas de problème, Lancer l’application sur macOS, Simulateur iOS, Vérifier l installation, Émulateur Android

### Community 22 - "User Stories"
Cohesion: 0.50
Nodes (4): Hors MVP, MVP, Source, User Stories

### Community 23 - "[MVP] Le panier"
Cohesion: 0.50
Nodes (3): Critères d’acceptation, [MVP] Le panier, Source

### Community 24 - "[MVP] Profil utilisateur"
Cohesion: 0.50
Nodes (3): Critères d’acceptation, [MVP] Profil utilisateur, Source

### Community 25 - "[MVP] Liste des activités"
Cohesion: 0.67
Nodes (3): Critères d’acceptation, [MVP] Liste des activités, Source

### Community 38 - "auth_repository.dart"
Cohesion: 0.11
Nodes (15): address, AppUser, authenticate, AuthRepository, birthday, city, _db, firestore (+7 more)

### Community 93 - "Mise en place des agents"
Cohesion: 0.50
Nodes (4): Initialiser les outils sur une machine, Instructions et configuration, Mise en place des agents, Workflow de développement

### Community 95 - "[MVP] Interface de login"
Cohesion: 0.50
Nodes (3): Critères d’acceptation, [MVP] Interface de login, Source

### Community 98 - "Ajouter une nouvelle activité"
Cohesion: 0.50
Nodes (3): Ajouter une nouvelle activité, Critères d’acceptation, Source

### Community 100 - "TP Développement mobile MIAGE"
Cohesion: 0.50
Nodes (4): Agents IA, Documentation, Démarrer, TP Développement mobile MIAGE

## Knowledge Gaps
- **92 isolated node(s):** `id`, `login`, `password`, `address`, `postalCode` (+87 more)
  These have ≤1 connection - possible missing edges or undocumented components. (Counts symbols only; 159 node(s) total have ≤1 connection when file, concept and rationale nodes are included.)
- **11 thin communities (<3 nodes) omitted from report** — run `graphify query` to explore isolated nodes.

## Suggested Questions
_Questions this graph is uniquely positioned to answer:_

- **Why does `Win32Window` connect `win32_window.cpp` to `FlutterWindow`, `utils.cpp`?**
  _High betweenness centrality (0.039) - this node is a cross-community bridge._
- **What connects `id`, `login`, `password` to the rest of the system?**
  _92 weakly-connected nodes found - possible documentation gaps or missing edges._
- **Should `win32_window.cpp` be split into smaller, more focused modules?**
  _Cohesion score 0.08140610545790934 - nodes in this community are weakly interconnected._
- **Why does `FlutterWindow` connect `FlutterWindow` to `win32_window.cpp`, `utils.cpp`?**
  _High betweenness centrality (0.022) - this node is a cross-community bridge._
- **Should `FlutterWindow` be split into smaller, more focused modules?**
  _Cohesion score 0.1111111111111111 - nodes in this community are weakly interconnected._
- **Why does `Cahier des charges` connect `Cahier des charges` to `Accueil.md`?**
  _High betweenness centrality (0.010) - this node is a cross-community bridge._
- **Should `my_application.cc` be split into smaller, more focused modules?**
  _Cohesion score 0.09846153846153846 - nodes in this community are weakly interconnected._