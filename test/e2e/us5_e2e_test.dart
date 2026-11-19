import 'package:dev_mobile_flutter_miage/activity_repository.dart';
import 'package:dev_mobile_flutter_miage/auth_repository.dart';
import 'package:dev_mobile_flutter_miage/cart_repository.dart';
import 'package:dev_mobile_flutter_miage/main.dart';
import 'package:dev_mobile_flutter_miage/user_repository.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

class _MutableUserStore {
  _MutableUserStore(List<AppUser> users)
    : _users = {for (final user in users) user.id: user};

  final Map<String, AppUser> _users;

  AppUser? authenticate(String login, String password) {
    for (final user in _users.values) {
      if (user.login == login && user.password == password) {
        return user;
      }
    }
    return null;
  }

  AppUser? getById(String userId) => _users[userId];

  void save(AppUser user) {
    final existing = _users[user.id];
    _users[user.id] = existing == null
        ? user
        : existing.copyWith(
            password: user.password,
            address: user.address,
            postalCode: user.postalCode,
            city: user.city,
            birthday: user.birthday,
            clearBirthday: user.birthday == null,
          );
  }
}

class _FakeAuthRepository implements AuthRepository {
  _FakeAuthRepository(this._store);

  final _MutableUserStore _store;

  @override
  Future<AppUser?> authenticate(String login, String password) async {
    return _store.authenticate(login, password);
  }
}

class _FakeUserRepository implements UserRepository {
  _FakeUserRepository(this._store);

  final _MutableUserStore _store;

  @override
  Future<AppUser?> fetchUser(String userId) async {
    return _store.getById(userId);
  }

  @override
  Future<void> updateUser(AppUser user) async {
    _store.save(user);
  }
}

class _FakeActivityRepository implements ActivityRepository {
  @override
  Future<List<Activity>> fetchActivities() async => const [
    Activity(
      id: 'a1',
      title: "Initiation à l'escalade",
      location: 'Paris',
      price: 25,
      imageUrl: '',
      category: 'Sport',
      maxPeople: 8,
    ),
  ];

  @override
  Future<Activity> addActivity(Activity activity) async => activity;
}

class _FakeCartRepository implements CartRepository {
  @override
  Future<void> addToCart(String userId, Activity activity) async {}

  @override
  Future<List<CartItem>> fetchCart(String userId) async => const [];

  @override
  Future<void> removeFromCart(String userId, String cartItemId) async {}
}

void main() {
  testWidgets(
    'US#5 E2E: login -> Profil -> verify/edit/save -> switch tabs -> logout -> re-login with new password',
    (WidgetTester tester) async {
      final store = _MutableUserStore([
        AppUser(
          id: 'u1',
          login: 'alice',
          password: 'password123',
          address: '10 rue Initiale',
          postalCode: '75001',
          city: 'Paris',
          birthday: DateTime(1995, 3, 5),
        ),
      ]);

      await tester.pumpWidget(
        MyApp(
          authRepository: _FakeAuthRepository(store),
          activityRepository: _FakeActivityRepository(),
          cartRepository: _FakeCartRepository(),
          userRepository: _FakeUserRepository(store),
        ),
      );

      // 1. Login as alice
      await tester.enterText(find.byKey(const Key('login_field')), 'alice');
      await tester.enterText(
        find.byKey(const Key('password_field')),
        'password123',
      );
      await tester.tap(find.byKey(const Key('login_button')));
      await tester.pumpAndSettle();

      expect(find.byType(NextPage), findsOneWidget);

      // 2. Navigate to Profil tab
      await tester.tap(find.text('Profil'));
      await tester.pumpAndSettle();
      expect(find.byType(ProfilePage), findsOneWidget);

      // 3. Verify loaded values
      expect(
        tester
            .widget<TextField>(find.byKey(const Key('profile_login_field')))
            .controller
            ?.text,
        'alice',
      );
      expect(
        tester
            .widget<TextField>(find.byKey(const Key('profile_birthday_field')))
            .controller
            ?.text,
        '05/03/1995',
      );
      expect(
        tester
            .widget<TextField>(find.byKey(const Key('profile_address_field')))
            .controller
            ?.text,
        '10 rue Initiale',
      );
      expect(
        tester
            .widget<TextField>(
              find.byKey(const Key('profile_postal_code_field')),
            )
            .controller
            ?.text,
        '75001',
      );
      expect(
        tester
            .widget<TextField>(find.byKey(const Key('profile_city_field')))
            .controller
            ?.text,
        'Paris',
      );

      // 4. Edit fields including password
      await tester.enterText(
        find.byKey(const Key('profile_password_field')),
        'newpass456',
      );
      await tester.enterText(
        find.byKey(const Key('profile_birthday_field')),
        '12/08/1997',
      );
      await tester.enterText(
        find.byKey(const Key('profile_address_field')),
        '42 avenue de Lyon',
      );
      await tester.enterText(
        find.byKey(const Key('profile_postal_code_field')),
        '69003',
      );
      await tester.enterText(
        find.byKey(const Key('profile_city_field')),
        'Lyon',
      );

      // 5. Save profile
      await tester.ensureVisible(find.byKey(const Key('profile_save_button')));
      await tester.tap(find.byKey(const Key('profile_save_button')));
      await tester.pumpAndSettle();
      expect(find.text('Profil mis à jour'), findsOneWidget);

      // 6. Switch to Activités and back to Profil to verify persistence
      await tester.tap(find.text('Activités'));
      await tester.pumpAndSettle();
      expect(find.byType(ProfilePage), findsNothing);

      await tester.tap(find.text('Profil'));
      await tester.pumpAndSettle();
      expect(find.byType(ProfilePage), findsOneWidget);

      expect(
        tester
            .widget<TextField>(find.byKey(const Key('profile_address_field')))
            .controller
            ?.text,
        '42 avenue de Lyon',
      );
      expect(
        tester
            .widget<TextField>(
              find.byKey(const Key('profile_postal_code_field')),
            )
            .controller
            ?.text,
        '69003',
      );
      expect(
        tester
            .widget<TextField>(find.byKey(const Key('profile_city_field')))
            .controller
            ?.text,
        'Lyon',
      );
      expect(
        tester
            .widget<TextField>(find.byKey(const Key('profile_birthday_field')))
            .controller
            ?.text,
        '12/08/1997',
      );

      // 7. Logout (wait for SnackBar dismissal so it does not cover bottom buttons)
      await tester.pump(const Duration(seconds: 5));
      await tester.pumpAndSettle();
      await tester.ensureVisible(find.byKey(const Key('profile_logout_button')));
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const Key('profile_logout_button')));
      await tester.pumpAndSettle();

      expect(find.byType(LoginPage), findsOneWidget);
      expect(find.byType(NextPage), findsNothing);

      // 8. Re-login with NEW password
      await tester.enterText(find.byKey(const Key('login_field')), 'alice');
      await tester.enterText(
        find.byKey(const Key('password_field')),
        'newpass456',
      );
      await tester.tap(find.byKey(const Key('login_button')));
      await tester.pumpAndSettle();

      expect(find.byType(NextPage), findsOneWidget);
    },
  );
}
