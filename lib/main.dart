import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/semantics.dart';

import 'package:dev_mobile_flutter_miage/activity_repository.dart';
import 'package:dev_mobile_flutter_miage/auth_repository.dart';
import 'package:dev_mobile_flutter_miage/cart_repository.dart';
import 'package:dev_mobile_flutter_miage/firebase_options.dart';
import 'package:dev_mobile_flutter_miage/image_classifier.dart';
import 'package:dev_mobile_flutter_miage/image_picker_service.dart';
import 'package:dev_mobile_flutter_miage/pages/activity_detail_page.dart';
import 'package:dev_mobile_flutter_miage/pages/add_activity_page.dart';
import 'package:dev_mobile_flutter_miage/pages/cart_page.dart';
import 'package:dev_mobile_flutter_miage/pages/profile_page.dart';
import 'package:dev_mobile_flutter_miage/theme/app_theme.dart';
import 'package:dev_mobile_flutter_miage/user_repository.dart';
import 'package:dev_mobile_flutter_miage/widgets/activity_image.dart';
import 'package:dev_mobile_flutter_miage/widgets/state_message.dart';

export 'package:dev_mobile_flutter_miage/pages/activity_detail_page.dart';
export 'package:dev_mobile_flutter_miage/pages/add_activity_page.dart';
export 'package:dev_mobile_flutter_miage/pages/cart_page.dart';
export 'package:dev_mobile_flutter_miage/pages/profile_page.dart';
export 'package:dev_mobile_flutter_miage/widgets/activity_image.dart';

const String kAppTitle = 'Miactivité';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  if (kIsWeb) {
    SemanticsBinding.instance.ensureSemantics();
  }
  try {
    if (Firebase.apps.isEmpty) {
      await Firebase.initializeApp(
        options: DefaultFirebaseOptions.currentPlatform,
      );
    }
  } catch (e) {
    debugPrint('Firebase initialization error: $e');
  }
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({
    super.key,
    this.authRepository,
    this.activityRepository,
    this.cartRepository,
    this.userRepository,
    this.imagePickerService,
    this.imageClassifier,
  });

  final AuthRepository? authRepository;
  final ActivityRepository? activityRepository;
  final CartRepository? cartRepository;
  final UserRepository? userRepository;
  final ImagePickerService? imagePickerService;
  final ActivityImageClassifier? imageClassifier;

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: kAppTitle,
      debugShowCheckedModeBanner: false,
      theme: AppTheme.light,
      darkTheme: AppTheme.dark,
      home: LoginPage(
        authRepository: authRepository ?? FirestoreAuthRepository(),
        activityRepository: activityRepository,
        cartRepository: cartRepository,
        userRepository: userRepository,
        imagePickerService: imagePickerService,
        imageClassifier: imageClassifier,
      ),
    );
  }
}

class LoginPage extends StatefulWidget {
  const LoginPage({
    super.key,
    required this.authRepository,
    this.activityRepository,
    this.cartRepository,
    this.userRepository,
    this.imagePickerService,
    this.imageClassifier,
  });

  final AuthRepository authRepository;
  final ActivityRepository? activityRepository;
  final CartRepository? cartRepository;
  final UserRepository? userRepository;
  final ImagePickerService? imagePickerService;
  final ActivityImageClassifier? imageClassifier;

  @override
  State<LoginPage> createState() => _LoginPageState();
}

class _LoginPageState extends State<LoginPage> {
  final TextEditingController _loginController = TextEditingController();
  final TextEditingController _passwordController = TextEditingController();
  bool _isLoading = false;
  bool _obscurePassword = true;
  String? _errorMessage;

  @override
  void dispose() {
    _loginController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  void _clearError() {
    if (_errorMessage != null) {
      setState(() {
        _errorMessage = null;
      });
    }
  }

  Future<void> _onConnectPressed() async {
    final login = _loginController.text.trim();
    final password = _passwordController.text;

    if (login.isEmpty && password.isEmpty) {
      debugPrint('Login failed: Login and Password fields are empty.');
      return;
    }

    if (login.isEmpty || password.isEmpty) {
      debugPrint('Login failed: Login or Password field is empty.');
      return;
    }

    setState(() {
      _isLoading = true;
      _errorMessage = null;
    });

    try {
      final user = await widget.authRepository.authenticate(login, password);
      if (!mounted) {
        return;
      }

      if (user != null) {
        await Navigator.of(context).pushReplacement(
          MaterialPageRoute<void>(
            builder: (_) => NextPage(
              user: user,
              authRepository: widget.authRepository,
              activityRepository:
                  widget.activityRepository ?? FirestoreActivityRepository(),
              cartRepository:
                  widget.cartRepository ?? FirestoreCartRepository(),
              userRepository: widget.userRepository,
              imagePickerService: widget.imagePickerService,
              imageClassifier: widget.imageClassifier,
            ),
          ),
        );
      } else {
        debugPrint('Login failed: user "$login" not found in database.');
        setState(() {
          _errorMessage = 'Identifiants incorrects.';
        });
      }
    } on Exception catch (error) {
      debugPrint('Login error while querying database: $error');
      if (mounted) {
        setState(() {
          _errorMessage = 'Connexion impossible. Réessayez plus tard.';
        });
      }
    } finally {
      if (mounted) {
        setState(() {
          _isLoading = false;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    return Scaffold(
      appBar: AppBar(title: const Text(kAppTitle)),
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.symmetric(
              horizontal: AppSpacing.lg,
              vertical: AppSpacing.xl,
            ),
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 400),
              child: AutofillGroup(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Container(
                      padding: const EdgeInsets.all(AppSpacing.lg),
                      decoration: BoxDecoration(
                        gradient: LinearGradient(
                          begin: Alignment.topLeft,
                          end: Alignment.bottomRight,
                          colors: [colorScheme.primary, AppColors.blue],
                        ),
                        borderRadius: BorderRadius.circular(AppRadius.lg),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Container(
                            width: 56,
                            height: 56,
                            decoration: BoxDecoration(
                              color: Colors.white.withValues(alpha: 0.16),
                              borderRadius: BorderRadius.circular(AppRadius.md),
                            ),
                            child: Icon(
                              Icons.local_activity,
                              size: 30,
                              color: Colors.white,
                              semanticLabel: 'Logo $kAppTitle',
                            ),
                          ),
                          const SizedBox(height: AppSpacing.lg),
                          Text(
                            'Bon retour parmi nous',
                            style: theme.textTheme.headlineSmall?.copyWith(
                              color: Colors.white,
                            ),
                          ),
                          const SizedBox(height: AppSpacing.xs),
                          Text(
                            'Connectez-vous pour découvrir et réserver vos '
                            'activités.',
                            style: theme.textTheme.bodyMedium?.copyWith(
                              color: Colors.white.withValues(alpha: 0.9),
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: AppSpacing.xl),
                    TextField(
                      key: const Key('login_field'),
                      controller: _loginController,
                      textInputAction: TextInputAction.next,
                      autofillHints: const [AutofillHints.username],
                      onChanged: (_) => _clearError(),
                      decoration: const InputDecoration(
                        labelText: 'Login',
                        prefixIcon: Icon(Icons.person_outline),
                      ),
                    ),
                    const SizedBox(height: AppSpacing.md),
                    TextField(
                      key: const Key('password_field'),
                      controller: _passwordController,
                      obscureText: _obscurePassword,
                      textInputAction: TextInputAction.done,
                      autofillHints: const [AutofillHints.password],
                      onChanged: (_) => _clearError(),
                      onSubmitted: (_) => _onConnectPressed(),
                      decoration: InputDecoration(
                        labelText: 'Password',
                        prefixIcon: const Icon(Icons.lock_outline),
                        suffixIcon: IconButton(
                          tooltip: _obscurePassword
                              ? 'Afficher le mot de passe'
                              : 'Masquer le mot de passe',
                          icon: Icon(
                            _obscurePassword
                                ? Icons.visibility_outlined
                                : Icons.visibility_off_outlined,
                          ),
                          onPressed: () => setState(() {
                            _obscurePassword = !_obscurePassword;
                          }),
                        ),
                      ),
                    ),
                    if (_errorMessage != null) ...[
                      const SizedBox(height: AppSpacing.md),
                      Semantics(
                        liveRegion: true,
                        child: Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Icon(
                              Icons.error_outline,
                              size: 18,
                              color: colorScheme.error,
                            ),
                            const SizedBox(width: AppSpacing.sm),
                            Expanded(
                              child: Text(
                                _errorMessage!,
                                key: const Key('login_error'),
                                style: theme.textTheme.bodyMedium?.copyWith(
                                  color: colorScheme.error,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                    const SizedBox(height: AppSpacing.lg),
                    ElevatedButton(
                      key: const Key('login_button'),
                      onPressed: _isLoading ? null : _onConnectPressed,
                      child: _isLoading
                          ? const SizedBox(
                              width: 22,
                              height: 22,
                              child: CircularProgressIndicator(
                                strokeWidth: 2.5,
                              ),
                            )
                          : const Text('Se connecter'),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class NextPage extends StatefulWidget {
  const NextPage({
    super.key,
    required this.user,
    this.authRepository,
    this.activityRepository,
    this.cartRepository,
    this.userRepository,
    this.imagePickerService,
    this.imageClassifier,
  });

  final AppUser user;
  final AuthRepository? authRepository;
  final ActivityRepository? activityRepository;
  final CartRepository? cartRepository;
  final UserRepository? userRepository;
  final ImagePickerService? imagePickerService;
  final ActivityImageClassifier? imageClassifier;

  @override
  State<NextPage> createState() => _NextPageState();
}

class _NextPageState extends State<NextPage> {
  int _selectedIndex = 0;
  int _cartReloadToken = 0;
  late AppUser _currentUser;
  late Future<List<Activity>> _activitiesFuture;

  @override
  void initState() {
    super.initState();
    _currentUser = widget.user;
    _loadActivities();
  }

  void _loadActivities() {
    final repository =
        widget.activityRepository ?? FirestoreActivityRepository();
    _activitiesFuture = repository.fetchActivities();
  }

  void _onLogout() {
    Navigator.of(context).pushAndRemoveUntil(
      MaterialPageRoute<void>(
        builder: (_) => LoginPage(
          authRepository: widget.authRepository ?? FirestoreAuthRepository(),
          activityRepository: widget.activityRepository,
          cartRepository: widget.cartRepository,
          userRepository: widget.userRepository,
          imagePickerService: widget.imagePickerService,
          imageClassifier: widget.imageClassifier,
        ),
      ),
      (_) => false,
    );
  }

  Future<void> _onAddActivityPressed() async {
    final added = await Navigator.of(context).push<bool>(
      MaterialPageRoute<bool>(
        builder: (_) => AddActivityPage(
          activityRepository:
              widget.activityRepository ?? FirestoreActivityRepository(),
          imagePickerService: widget.imagePickerService,
          imageClassifier: widget.imageClassifier,
        ),
      ),
    );
    if (!mounted) {
      return;
    }
    if (added == true) {
      setState(() {
        _loadActivities();
      });
    }
  }

  Future<void> _onActivityTapped(Activity activity) async {
    await Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => ActivityDetailPage(
          activity: activity,
          userId: _currentUser.id,
          cartRepository: widget.cartRepository ?? FirestoreCartRepository(),
        ),
      ),
    );
    if (!mounted) {
      return;
    }
    setState(() {
      _cartReloadToken++;
    });
  }

  Widget _buildActivitiesTab() {
    final theme = Theme.of(context);
    return FutureBuilder<List<Activity>>(
      future: _activitiesFuture,
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Center(child: CircularProgressIndicator());
        }
        if (snapshot.hasError) {
          return const StateMessage(
            icon: Icons.cloud_off_outlined,
            message: 'Impossible de charger les activités.',
            isError: true,
          );
        }
        final activities = snapshot.data ?? const <Activity>[];
        if (activities.isEmpty) {
          return const StateMessage(
            icon: Icons.event_busy_outlined,
            message: 'Aucune activité disponible.',
          );
        }

        return Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: kContentMaxWidth),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Padding(
                  padding: const EdgeInsets.fromLTRB(
                    AppSpacing.md,
                    AppSpacing.sm,
                    AppSpacing.md,
                    AppSpacing.xs,
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Bonjour ${_currentUser.login}',
                        style: theme.textTheme.headlineSmall,
                      ),
                      const SizedBox(height: AppSpacing.xs),
                      Text(
                        '${activities.length} activités à découvrir',
                        style: theme.textTheme.bodyMedium?.copyWith(
                          color: theme.colorScheme.onSurfaceVariant,
                        ),
                      ),
                    ],
                  ),
                ),
                Expanded(
                  child: ListView.separated(
                    key: const Key('activities_list'),
                    padding: const EdgeInsets.all(AppSpacing.md),
                    itemCount: activities.length,
                    separatorBuilder: (_, _) =>
                        const SizedBox(height: AppSpacing.md),
                    itemBuilder: (context, index) {
                      final activity = activities[index];
                      return ActivityListItem(
                        key: Key('activity_item_${activity.id}'),
                        activity: activity,
                        onTap: () => _onActivityTapped(activity),
                      );
                    },
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _buildBody() {
    switch (_selectedIndex) {
      case 0:
        return _buildActivitiesTab();
      case 1:
        return CartPage(
          key: ValueKey('cart_tab_$_cartReloadToken'),
          userId: _currentUser.id,
          cartRepository: widget.cartRepository ?? FirestoreCartRepository(),
        );
      case 2:
        return ProfilePage(
          user: _currentUser,
          userRepository: widget.userRepository ?? FirestoreUserRepository(),
          onLogout: _onLogout,
          onUserUpdated: (updatedUser) {
            setState(() {
              _currentUser = updatedUser;
            });
          },
        );
      default:
        return _buildActivitiesTab();
    }
  }

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;

    return Scaffold(
      appBar: AppBar(
        title: const Text(kAppTitle),
        actions: [
          if (_selectedIndex == 0)
            Padding(
              padding: const EdgeInsets.only(right: AppSpacing.sm),
              child: IconButton.filled(
                key: const Key('activities_add_button'),
                tooltip: 'Ajouter une activité',
                onPressed: _onAddActivityPressed,
                style: IconButton.styleFrom(
                  backgroundColor: Theme.of(context).colorScheme.primary,
                  foregroundColor: Theme.of(context).colorScheme.onPrimary,
                ),
                icon: const Icon(Icons.add),
              ),
            ),
        ],
      ),
      body: SafeArea(child: _buildBody()),
      bottomNavigationBar: DecoratedBox(
        decoration: BoxDecoration(
          border: Border(top: BorderSide(color: colorScheme.outlineVariant)),
        ),
        child: BottomNavigationBar(
          key: const Key('bottom_navigation_bar'),
          currentIndex: _selectedIndex,
          type: BottomNavigationBarType.fixed,
          selectedItemColor: colorScheme.primary,
          unselectedItemColor: colorScheme.onSurfaceVariant,
          showUnselectedLabels: true,
          onTap: (index) {
            setState(() {
              _selectedIndex = index;
              if (index == 1) {
                _cartReloadToken++;
              }
            });
          },
          items: const [
            BottomNavigationBarItem(
              icon: Icon(Icons.local_activity),
              label: 'Activités',
            ),
            BottomNavigationBarItem(
              icon: Icon(Icons.shopping_cart),
              label: 'Panier',
            ),
            BottomNavigationBarItem(icon: Icon(Icons.person), label: 'Profil'),
          ],
        ),
      ),
    );
  }
}

class ActivityListItem extends StatelessWidget {
  const ActivityListItem({
    super.key,
    required this.activity,
    required this.onTap,
  });

  final Activity activity;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    return Card(
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(AppSpacing.sm + 2),
          child: Row(
            children: [
              ClipRRect(
                borderRadius: BorderRadius.circular(AppRadius.sm),
                child: SizedBox(
                  width: 96,
                  height: 96,
                  child: ActivityImage(imageUrl: activity.imageUrl),
                ),
              ),
              const SizedBox(width: AppSpacing.md),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      activity.title,
                      style: theme.textTheme.titleMedium,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                    ),
                    const SizedBox(height: AppSpacing.xs),
                    Row(
                      children: [
                        Icon(
                          Icons.place_outlined,
                          size: 16,
                          color: colorScheme.onSurfaceVariant,
                        ),
                        const SizedBox(width: AppSpacing.xs),
                        Expanded(
                          child: Text(
                            activity.location,
                            style: theme.textTheme.bodyMedium?.copyWith(
                              color: colorScheme.onSurfaceVariant,
                            ),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: AppSpacing.sm),
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: AppSpacing.sm + 4,
                        vertical: AppSpacing.xs,
                      ),
                      decoration: BoxDecoration(
                        color: colorScheme.tertiary,
                        borderRadius: BorderRadius.circular(AppRadius.lg),
                      ),
                      child: Text(
                        activity.formattedPrice,
                        style: theme.textTheme.titleSmall?.copyWith(
                          color: colorScheme.onTertiary,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: AppSpacing.sm),
              Container(
                width: 36,
                height: 36,
                decoration: BoxDecoration(
                  color: colorScheme.primaryContainer,
                  shape: BoxShape.circle,
                ),
                child: Icon(
                  Icons.chevron_right,
                  color: colorScheme.onPrimaryContainer,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
