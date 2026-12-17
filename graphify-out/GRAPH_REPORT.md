# Graph Report - dev-mobile  (2026-12-17)

## Corpus Check
- 73 files · ~33,768 words
- Verdict: corpus is large enough that graph structure adds value.
- Unclassified: 53 file(s) not represented in the graph (top: (none) 8, .xcconfig 8, .xml 7)

## Summary
- 768 nodes · 1033 edges · 60 communities (45 shown, 15 thin omitted)
- Extraction: 99% EXTRACTED · 1% INFERRED · 0% AMBIGUOUS · INFERRED: 14 edges (avg confidence: 0.85)
- Token cost: 0 input · 0 output

## Graph Freshness
- Built from commit: `f21e6c25`
- Run `git rev-parse HEAD` and compare to check if the graph is stale.
- Run `graphify update .` after code changes (no API cost).

## Community Hubs (Navigation)
- win32_window.cpp
- cart_repository.dart
- my_application.cc
- utils.cpp
- AppDelegate
- widget_test.dart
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
- us5_profile_integration_test.dart
- StatelessWidget
- app_theme.dart
- profile_page.dart
- add_activity_page.dart
- image_classifier.dart
- activity_repository.dart
- us4_cart_integration_test.dart
- cart_page.dart
- us6_add_activity_integration_test.dart
- us6_e2e_test.dart
- image_picker_service.dart
- us4_e2e_test.dart
- auth_repository.dart
- us5_e2e_test.dart
- us3_activity_detail_integration_test.dart
- us3_e2e_test.dart
- activity_detail_page.dart
- package:flutter_test/flutter_test.dart
- image_classifier_web.dart
- package:dev_mobile_flutter_miage/auth_repository.dart
- package:dev_mobile_flutter_miage/activity_repository.dart
- package:flutter/material.dart
- image_classifier_stub.dart
- State
- ActivityRepository
- state_message.dart
- user_repository.dart
- CartRepository
- UserRepository
- _onActivityTapped
- Mise en place des agents
- Ajouter une nouvelle activité
- Miactivité — TP Développement mobile MIAGE

## God Nodes (most connected - your core abstractions)
1. `Win32Window` - 21 edges
2. `Cahier des charges` - 19 edges
3. `ActivityRepository` - 11 edges
4. `CartRepository` - 11 edges
5. `Miactivité — TP Développement mobile MIAGE` - 11 edges
6. `FlutterWindow` - 10 edges
7. `AuthRepository` - 8 edges
8. `UserRepository` - 8 edges
9. `_MyApplication` - 7 edges
10. `WindowClassRegistrar` - 7 edges

## Surprising Connections (you probably didn't know these)
- `_FakeActivityRepository` --implements--> `ActivityRepository`  [EXTRACTED]
  test/e2e/us3_e2e_test.dart → lib/activity_repository.dart
- `_FakeActivityRepository` --implements--> `ActivityRepository`  [EXTRACTED]
  test/e2e/us4_e2e_test.dart → lib/activity_repository.dart
- `_FakeActivityRepository` --implements--> `ActivityRepository`  [EXTRACTED]
  test/e2e/us5_e2e_test.dart → lib/activity_repository.dart
- `_FakeActivityRepository` --implements--> `ActivityRepository`  [EXTRACTED]
  test/e2e/us6_e2e_test.dart → lib/activity_repository.dart
- `_FakeActivityRepository` --implements--> `ActivityRepository`  [EXTRACTED]
  test/integration/us3_activity_detail_integration_test.dart → lib/activity_repository.dart

## Import Cycles
- None detected.

## Communities (60 total, 15 thin omitted)

### Community 0 - "win32_window.cpp"
Cohesion: 0.05
Nodes (20): FlutterWindow, flutter_controller_, FlutterWindow::FlutterWindow(), project_, EnableFullDpiSupportIfAvailable(), Point, x, y (+12 more)

### Community 1 - "cart_repository.dart"
Cohesion: 0.09
Nodes (21): activityId, addToCart, calculateTotal, _cartCollection, CartItem, category, _db, fetchCart (+13 more)

### Community 2 - "my_application.cc"
Cohesion: 0.10
Nodes (13): main(), first_frame_cb(), my_application_activate(), my_application_class_init(), my_application_dispose(), my_application_init(), my_application_local_command_line(), my_application_new() (+5 more)

### Community 3 - "utils.cpp"
Cohesion: 0.12
Nodes (4): wWinMain(), CreateAndAttachConsole(), GetCommandLineArguments(), Utf8FromUtf16()

### Community 4 - "AppDelegate"
Cohesion: 0.07
Nodes (11): Cocoa, Flutter, FlutterMacOS, AppDelegate, SceneDelegate, RunnerTests, AppDelegate, MainFlutterWindow (+3 more)

### Community 5 - "widget_test.dart"
Cohesion: 0.17
Nodes (6): _activities, addActivity, authenticate, fetchActivities, main, _users

### Community 6 - "main.dart"
Cohesion: 0.05
Nodes (32): _activitiesFuture, activity, activityRepository, authRepository, build, _buildActivitiesTab, _buildBody, _cartReloadToken (+24 more)

### Community 7 - "Index.md"
Cohesion: 0.17
Nodes (9): Critères d’acceptation, [MVP] Interface de login, Source, Critères d’acceptation, [MVP] Liste des activités, Source, Critères d’acceptation, [MVP] Détail d’une activité (+1 more)

### Community 8 - "manifest.json"
Cohesion: 0.18
Nodes (10): background_color, description, display, icons, name, orientation, prefer_related_applications, short_name (+2 more)

### Community 9 - "Cahier des charges"
Cohesion: 0.11
Nodes (19): Accès au sujet du TP — 2026-11-05 — statut: livré, Ajout d’une activité ([[US-06-Ajouter-une-activite|US#6]]) — 2026-11-19 — statut: livré, Bouton « Ajouter une activité » sur la page Activités ([[US-06-Ajouter-une-activite|US#6]]) — 2026-12-17 — statut: livré, Cahier des charges, Carrousel des activités (inspiration vidéo Pinterest) ([[US-02-Liste-des-activites|US#2]]) — 2026-12-17 — statut: en cours, Détail d’une activité ([[US-03-Detail-d-une-activite|US#3]]) — 2026-11-19 — statut: livré, <Fonctionnalité> — <AAAA-MM-JJ> — statut: proposé | en cours | livré, Graphe de connaissances Graphify — 2026-11-05 — statut: livré (+11 more)

### Community 10 - "Agent Instructions — Flutter MIAGE — Claude Code & Codex"
Cohesion: 0.25
Nodes (7): Agent Instructions — Flutter MIAGE — Claude Code & Codex, Commit workflow — ponytail · ecc · graphify, Développement et vérification visuelle, Project context, Specs — Obsidian, Tooling, Working style — Ponytail

### Community 21 - "Lancer l’application sur macOS"
Cohesion: 0.33
Nodes (6): En cas de problème, Lancer l’application sur macOS, Navigateur Chrome (par défaut), Simulateur iOS, Vérifier l installation, Émulateur Android

### Community 22 - "User Stories"
Cohesion: 0.50
Nodes (4): Hors MVP, MVP, Source, User Stories

### Community 23 - "[MVP] Le panier"
Cohesion: 0.50
Nodes (3): Critères d’acceptation, [MVP] Le panier, Source

### Community 24 - "[MVP] Profil utilisateur"
Cohesion: 0.50
Nodes (3): Critères d’acceptation, [MVP] Profil utilisateur, Source

### Community 25 - "us5_profile_integration_test.dart"
Cohesion: 0.14
Nodes (11): AppUser, fetchCallCount, fetchUser, initialUser, lastUpdatedUser, main, storedUser, throwOnFetch (+3 more)

### Community 26 - "StatelessWidget"
Cohesion: 0.29
Nodes (6): ActivityListItem, MyApp, _InfoTile, _CartItemCard, _DashedDivider, ActivityImage

### Community 27 - "app_theme.dart"
Cohesion: 0.07
Nodes (23): AppColors, AppRadius, appShadow, AppSpacing, AppTheme, blue, _build, dark (+15 more)

### Community 28 - "profile_page.dart"
Cohesion: 0.08
Nodes (24): _addressController, _birthdayController, build, _cityController, createState, dispose, initState, _isLoading (+16 more)

### Community 29 - "add_activity_page.dart"
Cohesion: 0.08
Nodes (22): activityRepository, AddActivityPage, _AddActivityPageState, build, _buildImagePreview, _categoryController, _classifyGeneration, createState (+14 more)

### Community 30 - "image_classifier.dart"
Cohesion: 0.09
Nodes (19): accents, ActivityImageClassifier, buffer, _categoryKeywords, classify, DefaultActivityImageClassifier, detectImageMimeType, fallback (+11 more)

### Community 31 - "activity_repository.dart"
Cohesion: 0.13
Nodes (14): Activity, addActivity, category, _db, fetchActivities, firestore, fromFirestore, id (+6 more)

### Community 32 - "us4_cart_integration_test.dart"
Cohesion: 0.11
Nodes (16): addToCart, cartPageFinder, _expectOnlyCloseIconButtonsInsideCartPage, fetchCallCount, fetchCart, iconButtonFinder, item1, item2 (+8 more)

### Community 33 - "cart_page.dart"
Cohesion: 0.11
Nodes (15): build, _buildContent, cartRepository, createState, _hasError, initState, _isLoading, isRemoving (+7 more)

### Community 34 - "us6_add_activity_integration_test.dart"
Cohesion: 0.12
Nodes (16): activities, addActivity, addCallCount, _category, classify, classifyCallCount, fetchActivities, fetchUser (+8 more)

### Community 35 - "us6_e2e_test.dart"
Cohesion: 0.12
Nodes (16): _activities, addActivity, addToCart, authenticate, _cartsByUser, fetchActivities, fetchCart, fetchUser (+8 more)

### Community 36 - "image_picker_service.dart"
Cohesion: 0.10
Nodes (16): bytes, dataUri, DefaultImagePickerService, encoded, encodeImageToDataUri, fileName, ImagePickerService, inferImageMimeType (+8 more)

### Community 37 - "us4_e2e_test.dart"
Cohesion: 0.12
Nodes (14): _activities, addActivity, addToCart, authenticate, cartPageFinder, _cartsByUser, _expectNoExtraActionButtonsOnCartPage, fetchActivities (+6 more)

### Community 38 - "auth_repository.dart"
Cohesion: 0.06
Nodes (30): address, authenticate, AuthRepository, birthday, city, copyWith, date, day (+22 more)

### Community 39 - "us5_e2e_test.dart"
Cohesion: 0.13
Nodes (14): addActivity, addToCart, authenticate, fetchActivities, fetchCart, fetchUser, getById, main (+6 more)

### Community 40 - "us3_activity_detail_integration_test.dart"
Cohesion: 0.14
Nodes (13): _activities, addActivity, addCallCount, addToCart, _cartsByUser, fetchActivities, fetchCart, main (+5 more)

### Community 41 - "us3_e2e_test.dart"
Cohesion: 0.15
Nodes (11): _activities, addActivity, addToCart, authenticate, _cartsByUser, fetchActivities, fetchCart, main (+3 more)

### Community 42 - "activity_detail_page.dart"
Cohesion: 0.13
Nodes (12): activity, activityHeroTag, build, cartRepository, createState, icon, _isAdding, label (+4 more)

### Community 43 - "package:flutter_test/flutter_test.dart"
Cohesion: 0.17
Nodes (6): _data, _FakeDocumentSnapshot, _id, main, noSuchMethod, main

### Community 44 - "image_classifier_web.dart"
Cohesion: 0.25
Nodes (4): classifyDataUrlWithPlatformModel, _jsClassifyActivityImage, jsLabels, promise

### Community 47 - "package:flutter/material.dart"
Cohesion: 0.29
Nodes (4): build, _buildPlaceholder, imageUrl, _tryDecodeDataUri

### Community 52 - "State"
Cohesion: 0.27
Nodes (8): LoginPage, _LoginPageState, NextPage, _NextPageState, ActivityDetailPage, _ActivityDetailPageState, CartPage, _CartPageState

### Community 53 - "ActivityRepository"
Cohesion: 0.22
Nodes (9): ActivityRepository, FirestoreActivityRepository, _FakeActivityRepository, _FakeActivityRepository, _FakeActivityRepository, _FakeActivityRepository, _FakeActivityRepository, _FakeActivityRepository (+1 more)

### Community 54 - "state_message.dart"
Cohesion: 0.25
Nodes (5): build, icon, isError, message, StateMessage

### Community 55 - "user_repository.dart"
Cohesion: 0.25
Nodes (4): _db, fetchUser, firestore, updateUser

### Community 56 - "CartRepository"
Cohesion: 0.25
Nodes (8): CartRepository, FirestoreCartRepository, _FakeCartRepository, _FakeCartRepository, _FakeCartRepository, _FakeCartRepository, _FakeCartRepository, _FakeCartRepository

### Community 57 - "UserRepository"
Cohesion: 0.33
Nodes (6): FirestoreUserRepository, UserRepository, _FakeUserRepository, _FakeUserRepository, FakeUserRepository, _FakeUserRepository

### Community 93 - "Mise en place des agents"
Cohesion: 0.50
Nodes (4): Initialiser les outils sur une machine, Instructions et configuration, Mise en place des agents, Workflow de développement

### Community 98 - "Ajouter une nouvelle activité"
Cohesion: 0.50
Nodes (3): Ajouter une nouvelle activité, Critères d’acceptation, Source

### Community 100 - "Miactivité — TP Développement mobile MIAGE"
Cohesion: 0.17
Nodes (12): Agents IA, Compte de test, Documentation, Données Firestore, Dépannage, Lancer l'application, Miactivité — TP Développement mobile MIAGE, Mode sombre (+4 more)

## Knowledge Gaps
- **430 isolated node(s):** `id`, `title`, `location`, `price`, `imageUrl` (+425 more)
  These have ≤1 connection - possible missing edges or undocumented components. (Counts symbols only; 516 node(s) total have ≤1 connection when file, concept and rationale nodes are included.)
- **15 thin communities (<3 nodes) omitted from report** — run `graphify query` to explore isolated nodes.

## Suggested Questions
_Questions this graph is uniquely positioned to answer:_

- **Why does `Win32Window` connect `win32_window.cpp` to `utils.cpp`?**
  _High betweenness centrality (0.054) - this node is a cross-community bridge._
- **What connects `id`, `title`, `location` to the rest of the system?**
  _430 weakly-connected nodes found - possible documentation gaps or missing edges._
- **Should `win32_window.cpp` be split into smaller, more focused modules?**
  _Cohesion score 0.05268065268065268 - nodes in this community are weakly interconnected._
- **Why does `AppUser` connect `us5_profile_integration_test.dart` to `us6_add_activity_integration_test.dart`, `us6_e2e_test.dart`, `auth_repository.dart`, `main.dart`, `profile_page.dart`?**
  _High betweenness centrality (0.032) - this node is a cross-community bridge._
- **Should `cart_repository.dart` be split into smaller, more focused modules?**
  _Cohesion score 0.09090909090909091 - nodes in this community are weakly interconnected._
- **Why does `ActivityRepository` connect `ActivityRepository` to `add_activity_page.dart`, `main.dart`, `activity_repository.dart`?**
  _High betweenness centrality (0.023) - this node is a cross-community bridge._
- **Should `my_application.cc` be split into smaller, more focused modules?**
  _Cohesion score 0.09846153846153846 - nodes in this community are weakly interconnected._