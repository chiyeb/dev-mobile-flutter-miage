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
import 'package:dev_mobile_flutter_miage/user_repository.dart';
import 'package:dev_mobile_flutter_miage/widgets/activity_image.dart';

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
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: Colors.indigo),
        useMaterial3: true,
      ),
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

  @override
  void dispose() {
    _loginController.dispose();
    _passwordController.dispose();
    super.dispose();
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
      }
    } on Exception catch (error) {
      debugPrint('Login error while querying database: $error');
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
    final colorScheme = Theme.of(context).colorScheme;

    return Scaffold(
      appBar: AppBar(
        backgroundColor: colorScheme.inversePrimary,
        title: const Text(kAppTitle),
        centerTitle: true,
      ),
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 32),
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 400),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  TextField(
                    key: const Key('login_field'),
                    controller: _loginController,
                    textInputAction: TextInputAction.next,
                    decoration: const InputDecoration(
                      labelText: 'Login',
                      border: OutlineInputBorder(),
                    ),
                  ),
                  const SizedBox(height: 16),
                  TextField(
                    key: const Key('password_field'),
                    controller: _passwordController,
                    obscureText: true,
                    textInputAction: TextInputAction.done,
                    onSubmitted: (_) => _onConnectPressed(),
                    decoration: const InputDecoration(
                      labelText: 'Password',
                      border: OutlineInputBorder(),
                    ),
                  ),
                  const SizedBox(height: 24),
                  SizedBox(
                    height: 48,
                    child: ElevatedButton(
                      key: const Key('login_button'),
                      onPressed: _isLoading ? null : _onConnectPressed,
                      child: const Text('Se connecter'),
                    ),
                  ),
                ],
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
    return FutureBuilder<List<Activity>>(
      future: _activitiesFuture,
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Center(child: CircularProgressIndicator());
        }
        if (snapshot.hasError) {
          return Center(
            child: Padding(
              padding: const EdgeInsets.all(24),
              child: Text(
                'Impossible de charger les activités.',
                textAlign: TextAlign.center,
                style: Theme.of(context).textTheme.bodyLarge,
              ),
            ),
          );
        }
        final activities = snapshot.data ?? const <Activity>[];
        if (activities.isEmpty) {
          return Center(
            child: Text(
              'Aucune activité disponible.',
              style: Theme.of(context).textTheme.bodyLarge,
            ),
          );
        }

        return ListView.separated(
          key: const Key('activities_list'),
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
          itemCount: activities.length,
          separatorBuilder: (_, _) => const SizedBox(height: 12),
          itemBuilder: (context, index) {
            final activity = activities[index];
            return ActivityListItem(
              key: Key('activity_item_${activity.id}'),
              activity: activity,
              onTap: () => _onActivityTapped(activity),
            );
          },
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
          onAddActivityPressed: _onAddActivityPressed,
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
        backgroundColor: colorScheme.inversePrimary,
        title: const Text(kAppTitle),
        centerTitle: true,
      ),
      body: SafeArea(child: _buildBody()),
      bottomNavigationBar: BottomNavigationBar(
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
          BottomNavigationBarItem(
            icon: Icon(Icons.person),
            label: 'Profil',
          ),
        ],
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
      clipBehavior: Clip.antiAlias,
      elevation: 1,
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(12),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              ClipRRect(
                borderRadius: BorderRadius.circular(8),
                child: SizedBox(
                  width: 88,
                  height: 88,
                  child: ActivityImage(imageUrl: activity.imageUrl),
                ),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      activity.title,
                      style: theme.textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.w600,
                      ),
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                    ),
                    const SizedBox(height: 6),
                    Row(
                      children: [
                        Icon(
                          Icons.place_outlined,
                          size: 16,
                          color: colorScheme.onSurfaceVariant,
                        ),
                        const SizedBox(width: 4),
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
                    const SizedBox(height: 8),
                    Text(
                      activity.formattedPrice,
                      style: theme.textTheme.titleSmall?.copyWith(
                        color: colorScheme.primary,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ],
                ),
              ),
              Icon(
                Icons.chevron_right,
                color: colorScheme.onSurfaceVariant,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
