import 'package:dev_mobile_flutter_miage/auth_repository.dart';
import 'package:dev_mobile_flutter_miage/pages/profile_page.dart';
import 'package:dev_mobile_flutter_miage/user_repository.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

class FakeUserRepository implements UserRepository {
  FakeUserRepository({
    this.storedUser,
    this.throwOnFetch = false,
    this.throwOnUpdate = false,
  });

  AppUser? storedUser;
  final bool throwOnFetch;
  final bool throwOnUpdate;
  int fetchCallCount = 0;
  int updateCallCount = 0;
  AppUser? lastUpdatedUser;

  @override
  Future<AppUser?> fetchUser(String userId) async {
    fetchCallCount++;
    if (throwOnFetch) {
      throw Exception('Simulated fetchUser error');
    }
    return storedUser;
  }

  @override
  Future<void> updateUser(AppUser user) async {
    updateCallCount++;
    if (throwOnUpdate) {
      throw Exception('Simulated updateUser error');
    }
    storedUser = user;
    lastUpdatedUser = user;
  }
}

void main() {
  final initialUser = AppUser(
    id: 'u1',
    login: 'alice',
    password: 'password123',
    address: '10 rue de la Paix',
    postalCode: '75002',
    city: 'Paris',
    birthday: DateTime(1998, 5, 14),
  );

  testWidgets(
    'US#5: loads profile from UserRepository, displays 6 fields with constraints, and hides add activity button',
    (WidgetTester tester) async {
      final repo = FakeUserRepository(
        storedUser: initialUser.copyWith(
          address: '20 avenue Victor Hugo',
          postalCode: '69002',
          city: 'Lyon',
        ),
      );

      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: ProfilePage(
              user: initialUser,
              userRepository: repo,
              onLogout: () {},
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(repo.fetchCallCount, 1);
      expect(find.text('Ajouter une activité'), findsNothing);

      final loginField = tester.widget<TextField>(
        find.byKey(const Key('profile_login_field')),
      );
      expect(loginField.readOnly, isTrue);
      expect(loginField.controller?.text, 'alice');

      final passwordField = tester.widget<TextField>(
        find.byKey(const Key('profile_password_field')),
      );
      expect(passwordField.obscureText, isTrue);
      expect(passwordField.controller?.text, 'password123');

      final birthdayField = tester.widget<TextField>(
        find.byKey(const Key('profile_birthday_field')),
      );
      expect(birthdayField.controller?.text, '14/05/1998');
      expect(find.byIcon(Icons.calendar_today), findsOneWidget);

      final addressField = tester.widget<TextField>(
        find.byKey(const Key('profile_address_field')),
      );
      expect(addressField.controller?.text, '20 avenue Victor Hugo');

      final postalCodeField = tester.widget<TextField>(
        find.byKey(const Key('profile_postal_code_field')),
      );
      expect(postalCodeField.keyboardType, TextInputType.number);
      expect(postalCodeField.controller?.text, '69002');

      final cityField = tester.widget<TextField>(
        find.byKey(const Key('profile_city_field')),
      );
      expect(cityField.controller?.text, 'Lyon');

      // Postal code accepts digits only
      await tester.enterText(
        find.byKey(const Key('profile_postal_code_field')),
        '75a01b',
      );
      await tester.pump();
      expect(postalCodeField.controller?.text, '7501');
    },
  );

  testWidgets(
    'US#5: tapping Valider persists changes without modifying login and notifies onUserUpdated',
    (WidgetTester tester) async {
      final repo = FakeUserRepository(storedUser: initialUser);
      AppUser? callbackUser;

      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: ProfilePage(
              user: initialUser,
              userRepository: repo,
              onLogout: () {},
              onUserUpdated: (updated) => callbackUser = updated,
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();

      await tester.enterText(
        find.byKey(const Key('profile_password_field')),
        'newSecret99',
      );
      await tester.enterText(
        find.byKey(const Key('profile_birthday_field')),
        '03/11/1999',
      );
      await tester.enterText(
        find.byKey(const Key('profile_address_field')),
        '5 boulevard Haussmann',
      );
      await tester.enterText(
        find.byKey(const Key('profile_postal_code_field')),
        '75009',
      );
      await tester.enterText(
        find.byKey(const Key('profile_city_field')),
        'Paris',
      );

      await tester.ensureVisible(find.byKey(const Key('profile_save_button')));
      await tester.tap(find.byKey(const Key('profile_save_button')));
      await tester.pumpAndSettle();

      expect(repo.updateCallCount, 1);
      expect(repo.lastUpdatedUser?.login, 'alice');
      expect(repo.lastUpdatedUser?.password, 'newSecret99');
      expect(repo.lastUpdatedUser?.birthday, DateTime(1999, 11, 3));
      expect(repo.lastUpdatedUser?.address, '5 boulevard Haussmann');
      expect(repo.lastUpdatedUser?.postalCode, '75009');
      expect(repo.lastUpdatedUser?.city, 'Paris');
      expect(callbackUser, isNotNull);
      expect(callbackUser?.password, 'newSecret99');
      expect(find.text('Profil mis à jour'), findsOneWidget);
    },
  );

  testWidgets(
    'US#5: handles invalid birthday, fetchUser failure and updateUser failure gracefully',
    (WidgetTester tester) async {
      final logs = <String>[];
      final previousDebugPrint = debugPrint;
      debugPrint = (String? message, {int? wrapWidth}) {
        if (message != null) {
          logs.add(message);
        }
      };

      try {
        final repo = FakeUserRepository(
          storedUser: initialUser,
          throwOnFetch: true,
          throwOnUpdate: true,
        );

        await tester.pumpWidget(
          MaterialApp(
            home: Scaffold(
              body: ProfilePage(
                user: initialUser,
                userRepository: repo,
                onLogout: () {},
              ),
            ),
          ),
        );
        await tester.pumpAndSettle();

        // Fallback to widget.user when fetchUser fails
        expect(
          tester
              .widget<TextField>(find.byKey(const Key('profile_login_field')))
              .controller
              ?.text,
          'alice',
        );
        expect(logs.any((l) => l.contains('Error loading user profile')), isTrue);

        // Invalid birthday is blocked before calling updateUser
        await tester.enterText(
          find.byKey(const Key('profile_birthday_field')),
          '31/02/2020',
        );
        await tester.ensureVisible(find.byKey(const Key('profile_save_button')));
        await tester.tap(find.byKey(const Key('profile_save_button')));
        await tester.pumpAndSettle();

        expect(repo.updateCallCount, 0);
        expect(
          find.text('Format de date invalide (JJ/MM/AAAA).'),
          findsOneWidget,
        );

        // Valid birthday triggers updateUser and handles error without crash
        await tester.enterText(
          find.byKey(const Key('profile_birthday_field')),
          '14/05/1998',
        );
        await tester.tap(find.byKey(const Key('profile_save_button')));
        await tester.pumpAndSettle();

        expect(repo.updateCallCount, 1);
        expect(
          logs.any((l) => l.contains('Error updating user profile')),
          isTrue,
        );
        expect(
          find.text('Impossible de mettre à jour le profil.'),
          findsOneWidget,
        );
      } finally {
        debugPrint = previousDebugPrint;
      }
    },
  );

  testWidgets('US#5: calendar button opens DatePicker and updates birthday field', (
    WidgetTester tester,
  ) async {
    final repo = FakeUserRepository(storedUser: initialUser);

    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: ProfilePage(
            user: initialUser,
            userRepository: repo,
            onLogout: () {},
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();

    await tester.tap(find.byIcon(Icons.calendar_today));
    await tester.pumpAndSettle();

    expect(find.byType(DatePickerDialog), findsOneWidget);
    await tester.tap(find.text('20'));
    await tester.tap(find.text('OK'));
    await tester.pumpAndSettle();

    final birthdayField = tester.widget<TextField>(
      find.byKey(const Key('profile_birthday_field')),
    );
    expect(birthdayField.controller?.text, '20/05/1998');
  });

  testWidgets('US#5: tapping Se déconnecter triggers onLogout callback', (
    WidgetTester tester,
  ) async {
    final repo = FakeUserRepository(storedUser: initialUser);
    var loggedOut = false;

    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: ProfilePage(
            user: initialUser,
            userRepository: repo,
            onLogout: () => loggedOut = true,
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();

    await tester.ensureVisible(find.byKey(const Key('profile_logout_button')));
    await tester.tap(find.byKey(const Key('profile_logout_button')));
    await tester.pump();

    expect(loggedOut, isTrue);
  });
}
