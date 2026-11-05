import 'package:dev_mobile_flutter_miage/auth_repository.dart';
import 'package:dev_mobile_flutter_miage/main.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

class FakeAuthRepository implements AuthRepository {
  FakeAuthRepository(this._users);

  final List<AppUser> _users;

  @override
  Future<AppUser?> authenticate(String login, String password) async {
    for (final user in _users) {
      if (user.login == login && user.password == password) {
        return user;
      }
    }
    return null;
  }
}

void main() {
  late FakeAuthRepository fakeRepository;

  setUp(() {
    fakeRepository = FakeAuthRepository(const [
      AppUser(id: 'u1', login: 'alice', password: 'password123'),
    ]);
  });

  testWidgets(
    'US#1: displays header with app name, Login/Password fields (obscured) and Se connecter button',
    (WidgetTester tester) async {
      await tester.pumpWidget(MyApp(authRepository: fakeRepository));

      expect(
        find.descendant(of: find.byType(AppBar), matching: find.text(kAppTitle)),
        findsOneWidget,
      );
      expect(find.widgetWithText(TextField, 'Login'), findsOneWidget);
      expect(find.widgetWithText(TextField, 'Password'), findsOneWidget);
      expect(
        find.widgetWithText(ElevatedButton, 'Se connecter'),
        findsOneWidget,
      );

      final passwordField = tester.widget<TextField>(
        find.byKey(const Key('password_field')),
      );
      expect(passwordField.obscureText, isTrue);
    },
  );

  testWidgets(
    'US#1: keeps app functional when both fields are empty on click',
    (WidgetTester tester) async {
      final logs = <String>[];
      final previousDebugPrint = debugPrint;
      debugPrint = (String? message, {int? wrapWidth}) {
        if (message != null) {
          logs.add(message);
        }
      };
      try {
        await tester.pumpWidget(MyApp(authRepository: fakeRepository));

        await tester.tap(find.byKey(const Key('login_button')));
        await tester.pumpAndSettle();

        expect(find.byType(LoginPage), findsOneWidget);
        expect(logs, isNotEmpty);
      } finally {
        debugPrint = previousDebugPrint;
      }
    },
  );

  testWidgets(
    'US#1: logs to console and stays on LoginPage when user does not exist',
    (WidgetTester tester) async {
      final logs = <String>[];
      final previousDebugPrint = debugPrint;
      debugPrint = (String? message, {int? wrapWidth}) {
        if (message != null) {
          logs.add(message);
        }
      };
      try {
        await tester.pumpWidget(MyApp(authRepository: fakeRepository));

        await tester.enterText(find.byKey(const Key('login_field')), 'unknown');
        await tester.enterText(
          find.byKey(const Key('password_field')),
          'wrong',
        );
        await tester.tap(find.byKey(const Key('login_button')));
        await tester.pumpAndSettle();

        expect(find.byType(LoginPage), findsOneWidget);
        expect(logs.any((log) => log.contains('unknown')), isTrue);
      } finally {
        debugPrint = previousDebugPrint;
      }
    },
  );

  testWidgets(
    'US#1: redirects to the next page when user exists in database',
    (WidgetTester tester) async {
      await tester.pumpWidget(MyApp(authRepository: fakeRepository));

      await tester.enterText(find.byKey(const Key('login_field')), 'alice');
      await tester.enterText(
        find.byKey(const Key('password_field')),
        'password123',
      );
      await tester.tap(find.byKey(const Key('login_button')));
      await tester.pumpAndSettle();

      expect(find.byType(NextPage), findsOneWidget);
      expect(find.text('Bienvenue alice'), findsOneWidget);
    },
  );
}
