import 'package:dev_mobile_flutter_miage/activity_repository.dart';
import 'package:dev_mobile_flutter_miage/auth_repository.dart';
import 'package:dev_mobile_flutter_miage/cart_repository.dart';
import 'package:dev_mobile_flutter_miage/main.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

const String _sampleDataUri =
    'data:image/png;base64,iVBORw0KGgoAAAANSUhEUgAAAAEAAAABCAYAAAAfFcSJAAAADUlEQVR42mNk+M9QDwADhgGAWjR9awAAAABJRU5ErkJggg==';

class _FakeAuthRepository implements AuthRepository {
  _FakeAuthRepository(this._users);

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

class _FakeActivityRepository implements ActivityRepository {
  _FakeActivityRepository(this._activities);

  final List<Activity> _activities;

  @override
  Future<List<Activity>> fetchActivities() async => _activities;

  @override
  Future<Activity> addActivity(Activity activity) async => activity;
}

class _FakeCartRepository implements CartRepository {
  final Map<String, Map<String, CartItem>> _cartsByUser = {};

  @override
  Future<void> addToCart(String userId, Activity activity) async {
    final userCart = _cartsByUser.putIfAbsent(userId, () => {});
    userCart[activity.id] = CartItem.fromActivity(activity);
  }

  @override
  Future<List<CartItem>> fetchCart(String userId) async {
    return _cartsByUser[userId]?.values.toList() ?? const [];
  }

  @override
  Future<void> removeFromCart(String userId, String cartItemId) async {
    _cartsByUser[userId]?.remove(cartItemId);
  }
}

void main() {
  testWidgets(
    'US#3 E2E: login -> activities list -> detail (6 fields) -> add to cart -> Retour -> list',
    (WidgetTester tester) async {
      final fakeAuthRepository = _FakeAuthRepository(const [
        AppUser(id: 'u1', login: 'alice', password: 'password123'),
      ]);
      final fakeActivityRepository = _FakeActivityRepository(const [
        Activity(
          id: 'a1',
          title: "Initiation à l'escalade",
          location: 'Paris',
          price: 25,
          imageUrl: _sampleDataUri,
          category: 'Sport',
          maxPeople: 8,
        ),
        Activity(
          id: 'a2',
          title: 'Visite du Louvre',
          location: 'Paris',
          price: 17.5,
          imageUrl: _sampleDataUri,
          category: 'Culture',
          maxPeople: 15,
        ),
      ]);
      final fakeCartRepository = _FakeCartRepository();

      await tester.pumpWidget(
        MyApp(
          authRepository: fakeAuthRepository,
          activityRepository: fakeActivityRepository,
          cartRepository: fakeCartRepository,
        ),
      );

      // Step 1: Login
      await tester.enterText(find.byKey(const Key('login_field')), 'alice');
      await tester.enterText(
        find.byKey(const Key('password_field')),
        'password123',
      );
      await tester.tap(find.byKey(const Key('login_button')));
      await tester.pumpAndSettle();

      expect(find.byType(NextPage), findsOneWidget);
      expect(find.byKey(const Key('activities_list')), findsOneWidget);

      // Step 2: Tap an activity
      await tester.tap(find.byKey(const Key('activity_item_a1')));
      await tester.pumpAndSettle();

      // Step 3: Verify all 6 detail fields
      expect(find.byType(ActivityDetailPage), findsOneWidget);
      expect(find.byType(ActivityImage), findsOneWidget);
      expect(find.text("Initiation à l'escalade"), findsWidgets);
      expect(find.byKey(const Key('detail_category')), findsOneWidget);
      expect(find.text('Sport'), findsOneWidget);
      expect(find.byKey(const Key('detail_location')), findsOneWidget);
      expect(find.text('Paris'), findsOneWidget);
      expect(find.byKey(const Key('detail_max_people')), findsOneWidget);
      expect(find.text('8 personnes'), findsOneWidget);
      expect(find.byKey(const Key('detail_price')), findsOneWidget);
      expect(find.text('25 €'), findsOneWidget);

      // Step 4: Tap Ajouter au panier and verify persistence
      await tester.tap(find.byKey(const Key('detail_add_to_cart_button')));
      await tester.pumpAndSettle();

      final items = await fakeCartRepository.fetchCart('u1');
      expect(items, hasLength(1));
      expect(items.first.activityId, 'a1');
      expect(items.first.title, "Initiation à l'escalade");
      expect(items.first.price, 25);
      expect(find.text('Activité ajoutée au panier'), findsOneWidget);

      // Step 5: Tap Retour and verify we are back on the activities list
      await tester.tap(find.byKey(const Key('detail_back_button')));
      await tester.pumpAndSettle();

      expect(find.byType(ActivityDetailPage), findsNothing);
      expect(find.byType(NextPage), findsOneWidget);
      expect(find.byKey(const Key('activities_list')), findsOneWidget);
    },
  );
}
