# Cahier des charges

Une section par fonctionnalité ou changement, ajouté ou proposé.

<!-- Modèle :
## <Fonctionnalité> — <AAAA-MM-JJ> — statut: proposé | en cours | livré
- **Besoin** :
- **Règles métier** :
- **Critères d’acceptation** :
- **Hors périmètre** :
-->

## Carrousel des activités (inspiration vidéo Pinterest) ([[US-02-Liste-des-activites|US#2]]) — 2026-12-17 — statut: livré

- **Besoin** : présenter les activités comme dans la vidéo de référence (carrousel de produits avec grande carte mise en avant qui s’ouvre en détail).
- **Règles métier** : liste horizontale défilante (`activities_list`) de grandes cartes navy (dégradé `navy`→`navyDark`) : image en haut, titre, lieu, prix et bouton orange ; la carte suivante dépasse pour signaler le défilement ; glisser au doigt et à la souris (web) ; transition partagée (`Hero`) de l’image vers la page détail.
- **Critères d’acceptation** : image, titre, lieu et prix visibles par activité ; toucher une carte ouvre le détail ; 51 tests verts ; vérifié dans Chrome à 375 px (défilement jusqu’à la dernière carte, transition vers le détail).
- **Hors périmètre** : aimantation des cartes au centre, indicateur de pagination, animation d’agrandissement en place de la vidéo.

## Page « Mon panier » d’après maquette ([[US-04-Panier|US#4]]) — 2026-12-17 — statut: livré

- **Besoin** : aligner la page Panier sur la maquette fournie (style « My cart »).
- **Règles métier** : titre « Mon panier (n) » ; cartes beige (`AppColors.sand`) très arrondies, vignette sur fond blanc, titre, lieu, prix en gris ; bouton rond ✕ « Retirer du panier » ; pied avec « Sous-total », séparateur pointillé et « Total général » en chiffres tabulaires.
- **Critères d’acceptation** : image, titre, lieu et prix visibles ; seuls des `IconButton` ✕ dans la page ; clés `cart_total`, `cart_total_section`, `cart_item_*`, `remove_cart_item_*` conservées ; 51 tests verts ; vérifié dans Chrome à 375 px.
- **Hors périmètre** (présents dans la maquette, hors US#4) : recherche, quantités +/−, suppression par balayage, code promo, bouton « Checkout », menu « … ».

## Bouton « Ajouter une activité » sur la page Activités ([[US-06-Ajouter-une-activite|US#6]]) — 2026-12-17 — statut: livré

- **Besoin** : accéder à l’ajout d’activité depuis la page Activités plutôt que depuis le Profil.
- **Règles métier** : bouton rond « + » en haut à droite de la barre d’app, visible uniquement sur l’onglet Activités, infobulle « Ajouter une activité », clé `activities_add_button` ; le bouton du Profil est retiré ; la liste se recharge après un ajout réussi.
- **Critères d’acceptation** : le bouton ouvre `AddActivityPage` ; tests US#6 (intégration + E2E) passent par ce bouton ; 51 tests verts.
- **Hors périmètre** : bouton flottant, ajout depuis les autres onglets.

## Refonte UI v2 (design system ui-ux-pro-max) — 2026-12-17 — statut: livré

- **Besoin** : refaire toute l’interface à partir du design system généré par le skill ui-ux-pro-max (« leisure activity booking »), sans changer le comportement de [[US-01-Interface-de-login|US#1]] à [[US-06-Ajouter-une-activite|US#6]].
- **Règles métier** : style minimal « Swiss » ; primaire navy `#1E3A8A` (confiance), secondaire bleu `#3B82F6`, CTA orange `#C2410C` (au lieu de `#EA580C` proposé, pour garder un contraste ≥ 4,5:1 avec du texte blanc), neutres slate ; titres d’app alignés à gauche ; en-têtes dégradés navy→bleu sur login et profil ; prix en pastille orange dans la liste ; infos du détail regroupées dans une carte ; total du panier dans une carte surélevée avec nombre d’activités ; survol des champs quasi neutre pour ne pas confondre champ éditable et lecture seule.
- **Critères d’acceptation** : clés, libellés et types de widgets utilisés par les tests inchangés ; 51 tests verts ; `flutter analyze` sans erreur ; vérification visuelle Chrome à 375 px (login, liste, détail, panier, profil, ajout d’activité).
- **Hors périmètre** : polices personnalisées (pas de nouvelle dépendance), cartes image pleine largeur (incompatibles avec les tests US#2 qui attendent 3 activités visibles), animations, mode sombre revérifié visuellement.

## README de lancement et compte de test — 2026-11-19 — statut: livré

- **Besoin** : permettre à n’importe qui de lancer l’application et de la tester sans accès à la console Firebase.
- **Règles métier** : le `README.md` décrit prérequis, lancement (Chrome, macOS, Android), tests, mode sombre, schéma Firestore et dépannage ; un compte `demo` (profil complet, 2 activités dans le panier) est créé dans la collection `users` du projet `tp2-miage`.
- **Critères d’acceptation** : un clone suivi de `flutter pub get` et `flutter run -d chrome` permet de se connecter avec `demo` et de voir un panier non vide.
- **Hors périmètre** : script de peuplement automatique, création de compte depuis l’application (interdite par les règles Firestore).

## Refonte UI/UX globale — 2026-11-19 — statut: livré

- **Besoin** : moderniser l’interface de toute l’application (login, liste, détail, panier, profil, ajout d’activité) avec une identité visuelle cohérente, sans changer le comportement des [[US-01-Interface-de-login|US#1]] à [[US-06-Ajouter-une-activite|US#6]].
- **Règles métier** : thème Material 3 centralisé (`lib/theme/app_theme.dart`) avec jetons de couleur, d’espacement et de rayon ; palette indigo (marque) + orange foncé (action de réservation, contraste ≥ 4,5:1) ; thème clair et sombre suivant le système ; contenu centré et limité à 640 px sur grand écran ; états vide et erreur via un widget partagé (`StateMessage`) ; login avec message d’erreur visible, bascule d’affichage du mot de passe et indicateur de chargement ; liste avec accueil, cartes compactes et prix en pastille ; détail avec image, catégorie, infos en cartes et barre d’actions fixe ; panier avec total mis en avant ; formulaires sur champs arrondis à libellé toujours flottant.
- **Critères d’acceptation** : clés (`Key`), libellés, icônes de navigation et types de widgets utilisés par les tests inchangés ; 51 tests verts ; aucun débordement visuel vérifié dans Chrome à 375 px (login, erreur, liste, détail, panier, profil, ajout) et 1280 px (détail).
- **Hors périmètre** : nouvelles fonctionnalités, nouvelles dépendances (polices personnalisées), animations, refonte de la navigation, vérification iOS/Android natifs.

## Ajout d’une activité ([[US-06-Ajouter-une-activite|US#6]]) — 2026-11-19 — statut: livré

- **Besoin** : permettre à l’utilisateur connecté d’ajouter une nouvelle activité depuis son profil, avec classification automatique de la catégorie à partir de l’image sélectionnée.
- **Règles métier** : depuis `ProfilePage`, le bouton « Ajouter une activité » (`onAddActivityPressed`) ouvre `AddActivityPage` (formulaire centré `maxWidth: 500`, scrollable) comportant 6 champs : sélecteur/aperçu d’image (`ImagePickerService`, `maxWidth: 640`, `maxHeight: 640`, `imageQuality: 70`, avec permission `NSPhotoLibraryUsageDescription` sur iOS), titre, catégorie strictement non éditable (`readOnly: true`, `enableInteractiveSelection: false`), lieu, nombre maximum de personnes (`TextInputType.number` + `FilteringTextInputFormatter.digitsOnly`) et prix (`TextInputType.number` + `FilteringTextInputFormatter.digitsOnly`). À la sélection d’une image, l’image est encodée en URI `data:image/...;base64,...` (limite `700 Ko` encodée, Firebase Storage n’étant pas provisionné sur le projet `tp2-miage`) et classifiée automatiquement parmi `Sport`, `Shopping`, `Culture`, `Détente`, `Gastronomie` et `Loisirs` via TensorFlow.js MobileNet v2 chargé paresseusement depuis Google Storage (`https://storage.googleapis.com/tfjs-models/savedmodel/mobilenet_v2_1.0_224/model.json`, timeout de 20 s, détection MIME par magic bytes via `detectImageMimeType`) puis mappage `mapImageLabelsToCategory`, avec repli déterministe local (`HeuristicActivityImageClassifier`) hors Web, hors ligne ou en cas d’erreur/timeout. Au clic sur « Valider », valider les champs requis et persister l’activité dans la collection Firestore `activities` via `ActivityRepository.addActivity`, afficher un `SnackBar` et recharger la liste des activités dans `NextPage`. Les règles Firestore ciblées (`firestore.rules` sur `users`, `users/{userId}/cart` et `activities`) sont valides jusqu’au 30/06/2027.
- **Critères d’acceptation** : tous les critères de [[US-06-Ajouter-une-activite|US#6]] sont cochés et couverts par des tests unitaires, d’intégration et E2E ; `flutter analyze` et `flutter test` passent sans erreur ; `flutter build web --no-pub` compile avec l’interactivité Web MobileNet v2 ; la vérification visuelle et l’acceptation E2E complète dans Chrome (`flutter run -d chrome`) avec Firestore sont validées en `430x932` et `1280x800` (téléversement réel de `photo_test.jpg`, chargement HTTP 200 des 4 shards MobileNet v2, auto-classification en `Détente`, `Catégorie` `readonly` sans erreur console, `Prix` filtré numériquement, enregistrement Firestore puis affichage en liste et détail).
- **Hors périmètre** : téléversement binaire vers Firebase Storage (non provisionné sur `tp2-miage`), édition ou suppression d’activités existantes.

## Profil utilisateur ([[US-05-Profil-utilisateur|US#5]]) — 2026-11-19 — statut: livré

- **Besoin** : permettre à l’utilisateur connecté de consulter les informations de son profil en base de données, de les modifier (hors login) et de se déconnecter.
- **Règles métier** : à la sélection de l’onglet « Profil » (`ProfilePage`), récupérer le document `users/{userId}` via `UserRepository.fetchUser` (repli sur l’utilisateur courant si absent ou en cas d’erreur journalisée via `debugPrint`). Afficher un formulaire centré (`maxWidth: 500`, scrollable) contenant 6 champs : login en lecture seule (`readOnly: true`, jamais modifié lors de la sauvegarde), mot de passe masqué (`obscureText: true`), date d’anniversaire au format `JJ/MM/AAAA` (saisie directe + sélecteur `showDatePicker`), adresse, code postal (clavier numérique `TextInputType.number` + `FilteringTextInputFormatter.digitsOnly`) et ville. Au clic sur « Valider », valider la date d’anniversaire non vide via `parseBirthday` (rejet des dates calendaires invalides), enregistrer via `UserRepository.updateUser` (avec `FieldValue.delete()` si la date est effacée), notifier `NextPage` via `onUserUpdated` et afficher un `SnackBar`. Au clic sur « Se déconnecter », réinitialiser la pile de navigation vers `LoginPage` (`pushAndRemoveUntil`). Ne pas afficher de bouton « Ajouter une activité » tant que `onAddActivityPressed` est nul.
- **Critères d’acceptation** : tous les critères de [[US-05-Profil-utilisateur|US#5]] sont cochés et couverts par des tests unitaires, d’intégration et E2E ; `flutter analyze` et `flutter test` passent sans erreur ; la vérification visuelle et l’acceptation live avec Chrome (`flutter run -d chrome`) et Firestore (`users/u1` lu, mis à jour puis restauré) sont effectuées en `430x932` et `1280x800`.
- **Hors périmètre** : ajout d’une activité depuis le profil ([[US-06-Ajouter-une-activite|US#6]]), modification du login.

## Le panier ([[US-04-Panier|US#4]]) — 2026-11-19 — statut: livré

- **Besoin** : permettre à l’utilisateur connecté de consulter les activités ajoutées à son panier, de voir le total général et de retirer des articles avant achat.
- **Règles métier** : à la sélection de l’onglet « Panier » (`CartPage`) ou au retour depuis [[US-03-Detail-d-une-activite|ActivityDetailPage]], recharger le panier depuis la sous-collection Firestore `users/{userId}/cart` via `CartRepository.fetchCart` (guidé par `_cartReloadToken`). Afficher une liste scrollable (`ListView.separated`) où chaque carte présente l’image (`ActivityImage`), le titre, le lieu, le prix formaté et un unique bouton croix (`Icons.close`) à droite pour retirer l’article (`removeFromCart`) avec blocage des doubles-appuis et mise à jour immédiate de la liste et du total. Afficher en permanence la section « Total général » (`CartRepository.calculateTotal` + `CartRepository.formatPrice`, y compris `0 €` lorsque le panier est vide) et un message d’état vide ou d’erreur sans bouton de relance. Aucun autre bouton d’action (paiement, validation, vidage, réessai) n’est présent sur `CartPage`.
- **Critères d’acceptation** : tous les critères de [[US-04-Panier|US#4]] sont cochés et couverts par des tests unitaires, d’intégration et E2E ; `flutter analyze` et `flutter test` passent sans erreur ; la vérification visuelle et l’acceptation live avec Chrome (`flutter run -d chrome`) et Firestore (`users/u1/cart`) sont effectuées en `430x932` et `1280x800`.
- **Hors périmètre** : paiement et validation de commande, édition du profil ([[US-05-Profil-utilisateur|US#5]]), ajout d’une activité ([[US-06-Ajouter-une-activite|US#6]]).

## Détail d’une activité ([[US-03-Detail-d-une-activite|US#3]]) — 2026-11-19 — statut: livré

- **Besoin** : permettre à l’utilisateur connecté de consulter toutes les informations d’une activité sélectionnée depuis la liste afin de vérifier si elle lui convient et de l’ajouter à son panier.
- **Règles métier** : afficher sur la page de détail (`ActivityDetailPage`) les 6 informations requises — image (support HTTP/HTTPS et URI `data:image/...` avec repli icône en cas d’erreur), titre, catégorie (`Chip`), lieu, nombre maximum de personnes et prix formaté — ainsi qu’un bouton « Retour » (`Navigator.pop`) et un bouton « Ajouter au panier ». L’ajout en base écrit dans la sous-collection Firestore `users/{userId}/cart` en utilisant `activity.id` comme identifiant de document (`doc(activity.id).set(...)` avec `addedAt: FieldValue.serverTimestamp()`), garantissant l’idempotence en cas de double-clic ou d’appuis répétés. En cas d’erreur lors de l’ajout, journaliser via `debugPrint`, afficher un message d’erreur via `SnackBar` et garder l’application fonctionnelle. Activer la sémantique Web (`SemanticsBinding.instance.ensureSemantics()`) au démarrage sur Flutter Web.
- **Critères d’acceptation** : tous les critères de [[US-03-Detail-d-une-activite|US#3]] sont cochés et couverts par des tests unitaires, d’intégration et E2E ; `flutter analyze` et `flutter test` passent sans erreur ; la vérification visuelle et l’acceptation live avec Chrome (`flutter run -d chrome`) et Firestore (`users/u1/cart/a1`) sont effectuées en `430x932` et `1280x800`.
- **Hors périmètre** : consultation, calcul du total et suppression d’articles dans l’onglet « Panier » ([[US-04-Panier|US#4]]), édition du profil ([[US-05-Profil-utilisateur|US#5]]), ajout d’une activité ([[US-06-Ajouter-une-activite|US#6]]).

## Liste des activités ([[US-02-Liste-des-activites|US#2]]) — 2026-11-05 — statut: livré

- **Besoin** : permettre à l’utilisateur connecté de consulter la liste des activités disponibles afin de choisir celles auxquelles il souhaite s’inscrire.
- **Règles métier** : afficher après connexion un écran avec une barre d’en-tête (« Miactivité »), un contenu principal et une barre de navigation inférieure (`BottomNavigationBar`) comportant trois entrées avec icônes (« Activités », « Panier », « Profil ») où « Activités » est sélectionnée par défaut avec une couleur distincte pour son icône et son libellé ; récupérer les activités depuis la collection Firestore `activities` (`title`, `location`, `price`, `imageUrl`, `category`, `maxPeople`) ; afficher une liste déroulante (`ListView`) où chaque activité présente son image, son titre, son lieu et son prix ; au clic sur une activité, ouvrir une vue de détail minimale (titre, lieu, prix, image) en attendant l’implémentation complète de [[US-03-Detail-d-une-activite|US#3]]. Question ouverte : le contenu complet de la page de détail (catégorie, nombre maximum de personnes, bouton « Retour », bouton « Ajouter au panier » avec persistance) ainsi que le contenu des onglets « Panier » et « Profil » relèvent respectivement de [[US-03-Detail-d-une-activite|US#3]], [[US-04-Panier|US#4]] et [[US-05-Profil-utilisateur|US#5]].
- **Critères d’acceptation** : tous les critères de [[US-02-Liste-des-activites|US#2]] sont cochés et couverts par des tests widgets ; la vérification visuelle avec Chrome (`flutter run -d chrome`) est effectuée.
- **Hors périmètre** : ajout au panier en base et détails complets de [[US-03-Detail-d-une-activite|US#3]], gestion du panier ([[US-04-Panier|US#4]]), édition du profil ([[US-05-Profil-utilisateur|US#5]]), ajout d’une activité ([[US-06-Ajouter-une-activite|US#6]]).

## Interface de login ([[US-01-Interface-de-login|US#1]]) — 2026-11-05 — statut: livré

- **Besoin** : permettre à l’utilisateur de s’authentifier au lancement de l’application afin d’accéder à la page suivante.
- **Règles métier** : afficher une barre d’en-tête avec le nom de l’application (« Miactivité »), deux champs de saisie (« Login » et « Password » avec saisie masquée) et un bouton « Se connecter » ; rechercher l’utilisateur dans la collection Firestore `users` (projet `tp2-miage`) par `login` et `password` ; rediriger vers la page suivante si l’utilisateur existe, sinon journaliser l’échec dans la console tout en gardant l’application fonctionnelle (y compris lorsque les deux champs sont vides). Question ouverte : le comportement visuel exact de la « page suivante » ([[US-02-Liste-des-activites|US#2]]) sera complété lors de l’US#2 ; une page d’accueil post-connexion minimale permet de valider la redirection de l’US#1.
- **Critères d’acceptation** : tous les critères de [[US-01-Interface-de-login|US#1]] sont cochés et couverts par des tests widgets ; l’application reste fonctionnelle en cas de champs vides ou d’identifiants invalides.
- **Hors périmètre** : liste complète des activités ([[US-02-Liste-des-activites|US#2]]), détail d’activité ([[US-03-Detail-d-une-activite|US#3]]), panier ([[US-04-Panier|US#4]]), édition du profil ([[US-05-Profil-utilisateur|US#5]]).

## Vérification visuelle des interfaces — 2026-11-05 — statut: livré

- **Besoin** : imposer une vérification visuelle réelle après chaque changement de fonctionnalité ou d’interface utilisateur.
- **Règles métier** : lancer ou utiliser l’application dans Chrome (`flutter run -d chrome`), capturer et analyser réellement l’écran rendu, et itérer après correction des défauts constatés.
- **Critères d’acceptation** : la règle est définie dans `AGENTS.md`, appliquée explicitement par `CLAUDE.md`, couvre les critères visuels attendus et impose de signaler toute vérification impossible ou échouée.
- **Hors périmètre** : installer ou configurer un émulateur Android ou un simulateur iOS.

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
