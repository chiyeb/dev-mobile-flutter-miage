import 'package:dev_mobile_flutter_miage/activity_repository.dart';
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

class FakeActivityRepository implements ActivityRepository {
  FakeActivityRepository(this._activities);

  final List<Activity> _activities;

  @override
  Future<List<Activity>> fetchActivities() async => _activities;

  @override
  Future<Activity> addActivity(Activity activity) async => activity;
}

void main() {
  late FakeAuthRepository fakeAuthRepository;
  late FakeActivityRepository fakeActivityRepository;

  setUp(() {
    fakeAuthRepository = FakeAuthRepository(const [
      AppUser(id: 'u1', login: 'alice', password: 'password123'),
    ]);
    fakeActivityRepository = FakeActivityRepository(const [
      Activity(
        id: 'a1',
        title: "Initiation à l'escalade",
        location: 'Paris',
        price: 25,
        imageUrl: 'https://picsum.photos/seed/a1/600/400',
        category: 'Sport',
        maxPeople: 8,
      ),
      Activity(
        id: 'a2',
        title: 'Journée shopping',
        location: 'Lyon',
        price: 10,
        imageUrl: 'https://picsum.photos/seed/a2/600/400',
        category: 'Shopping',
        maxPeople: 4,
      ),
      Activity(
        id: 'a3',
        title: 'Visite du Louvre',
        location: 'Paris',
        price: 17.5,
        imageUrl: 'https://picsum.photos/seed/a3/600/400',
        category: 'Culture',
        maxPeople: 15,
      ),
    ]);
  });

  testWidgets(
    'US#1: displays header with app name, Login/Password fields (obscured) and Se connecter button',
    (WidgetTester tester) async {
      await tester.pumpWidget(
        MyApp(
          authRepository: fakeAuthRepository,
          activityRepository: fakeActivityRepository,
        ),
      );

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
        await tester.pumpWidget(
          MyApp(
            authRepository: fakeAuthRepository,
            activityRepository: fakeActivityRepository,
          ),
        );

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
        await tester.pumpWidget(
          MyApp(
            authRepository: fakeAuthRepository,
            activityRepository: fakeActivityRepository,
          ),
        );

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
    'US#1 & US#2: redirects after login to main page with BottomNavigationBar (Activités selected)',
    (WidgetTester tester) async {
      await tester.pumpWidget(
        MyApp(
          authRepository: fakeAuthRepository,
          activityRepository: fakeActivityRepository,
        ),
      );

      await tester.enterText(find.byKey(const Key('login_field')), 'alice');
      await tester.enterText(
        find.byKey(const Key('password_field')),
        'password123',
      );
      await tester.tap(find.byKey(const Key('login_button')));
      await tester.pumpAndSettle();

      expect(find.byType(NextPage), findsOneWidget);

      final bottomNavFinder = find.byType(BottomNavigationBar);
      expect(bottomNavFinder, findsOneWidget);

      final bottomNav = tester.widget<BottomNavigationBar>(bottomNavFinder);
      expect(bottomNav.items.length, 3);
      expect(bottomNav.items[0].label, 'Activités');
      expect(bottomNav.items[1].label, 'Panier');
      expect(bottomNav.items[2].label, 'Profil');
      expect(bottomNav.currentIndex, 0);
      expect(bottomNav.selectedItemColor, isNotNull);
      expect(bottomNav.unselectedItemColor, isNotNull);
      expect(
        bottomNav.selectedItemColor,
        isNot(equals(bottomNav.unselectedItemColor)),
      );

      expect(find.byIcon(Icons.local_activity), findsOneWidget);
      expect(find.byIcon(Icons.shopping_cart), findsOneWidget);
      expect(find.byIcon(Icons.person), findsOneWidget);
    },
  );

  testWidgets(
    'US#2: displays scrollable list of activities with image, title, location and price',
    (WidgetTester tester) async {
      await tester.pumpWidget(
        MaterialApp(
          home: NextPage(
            user: const AppUser(
              id: 'u1',
              login: 'alice',
              password: 'password123',
            ),
            activityRepository: fakeActivityRepository,
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.byKey(const Key('activities_list')), findsOneWidget);
      expect(find.byType(ListView), findsOneWidget);
      expect(find.byType(ActivityListItem), findsNWidgets(3));
      expect(find.byType(ActivityImage), findsNWidgets(3));

      expect(find.text("Initiation à l'escalade"), findsOneWidget);
      expect(find.text('Journée shopping'), findsOneWidget);
      expect(find.text('Visite du Louvre'), findsOneWidget);

      expect(find.text('Paris'), findsNWidgets(2));
      expect(find.text('Lyon'), findsOneWidget);

      expect(find.text('25 €'), findsOneWidget);
      expect(find.text('10 €'), findsOneWidget);
      expect(find.text('17.50 €'), findsOneWidget);
    },
  );

  testWidgets(
    'US#2: tapping an activity opens its detail page',
    (WidgetTester tester) async {
      await tester.pumpWidget(
        MaterialApp(
          home: NextPage(
            user: const AppUser(
              id: 'u1',
              login: 'alice',
              password: 'password123',
            ),
            activityRepository: fakeActivityRepository,
          ),
        ),
      );
      await tester.pumpAndSettle();

      await tester.tap(find.byKey(const Key('activity_item_a1')));
      await tester.pumpAndSettle();

      expect(find.byType(ActivityDetailPage), findsOneWidget);
      expect(find.text("Initiation à l'escalade"), findsWidgets);
      expect(find.text('Paris'), findsOneWidget);
      expect(find.text('25 €'), findsOneWidget);
    },
  );
}
