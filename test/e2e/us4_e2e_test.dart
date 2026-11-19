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

void _expectNoExtraActionButtonsOnCartPage(
  WidgetTester tester, {
  required int expectedCloseButtons,
}) {
  final cartPageFinder = find.byType(CartPage);
  expect(cartPageFinder, findsOneWidget);

  expect(
    find.descendant(
      of: cartPageFinder,
      matching: find.byType(ElevatedButton),
    ),
    findsNothing,
  );
  expect(
    find.descendant(
      of: cartPageFinder,
      matching: find.byType(FilledButton),
    ),
    findsNothing,
  );
  expect(
    find.descendant(
      of: cartPageFinder,
      matching: find.byType(OutlinedButton),
    ),
    findsNothing,
  );
  expect(
    find.descendant(
      of: cartPageFinder,
      matching: find.byType(TextButton),
    ),
    findsNothing,
  );
  expect(
    find.descendant(
      of: cartPageFinder,
      matching: find.byType(FloatingActionButton),
    ),
    findsNothing,
  );

  final iconButtons = find.descendant(
    of: cartPageFinder,
    matching: find.byType(IconButton),
  );
  expect(iconButtons, findsNWidgets(expectedCloseButtons));
  for (final element in iconButtons.evaluate()) {
    final iconButton = element.widget as IconButton;
    expect((iconButton.icon as Icon).icon, Icons.close);
  }
}

void main() {
  testWidgets(
    'US#4 E2E: login -> add a1 and a3 -> Panier tab -> remove a1 -> remove a3 -> empty cart',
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
          id: 'a3',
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

      // Step 1: Login as alice
      await tester.enterText(find.byKey(const Key('login_field')), 'alice');
      await tester.enterText(
        find.byKey(const Key('password_field')),
        'password123',
      );
      await tester.tap(find.byKey(const Key('login_button')));
      await tester.pumpAndSettle();

      expect(find.byType(NextPage), findsOneWidget);

      // Step 2: Add a1 (25 €) to cart
      await tester.tap(find.byKey(const Key('activity_item_a1')));
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const Key('detail_add_to_cart_button')));
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const Key('detail_back_button')));
      await tester.pumpAndSettle();

      // Step 3: Add a3 (17.50 €) to cart
      await tester.tap(find.byKey(const Key('activity_item_a3')));
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const Key('detail_add_to_cart_button')));
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const Key('detail_back_button')));
      await tester.pumpAndSettle();

      // Step 4: Switch to Panier tab
      await tester.tap(
        find.descendant(
          of: find.byKey(const Key('bottom_navigation_bar')),
          matching: find.text('Panier'),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.byType(CartPage), findsOneWidget);
      expect(find.byKey(const Key('cart_item_a1')), findsOneWidget);
      expect(find.byKey(const Key('cart_item_a3')), findsOneWidget);
      expect(find.text("Initiation à l'escalade"), findsOneWidget);
      expect(find.text('Visite du Louvre'), findsOneWidget);
      expect(find.text('25 €'), findsOneWidget);
      expect(find.text('17.50 €'), findsOneWidget);
      expect(
        tester.widget<Text>(find.byKey(const Key('cart_total'))).data,
        '42.50 €',
      );
      _expectNoExtraActionButtonsOnCartPage(tester, expectedCloseButtons: 2);

      // Step 5: Remove a1 via cross button
      await tester.tap(find.byKey(const Key('remove_cart_item_a1')));
      await tester.pumpAndSettle();

      expect(find.byKey(const Key('cart_item_a1')), findsNothing);
      expect(find.byKey(const Key('cart_item_a3')), findsOneWidget);
      expect(
        tester.widget<Text>(find.byKey(const Key('cart_total'))).data,
        '17.50 €',
      );
      _expectNoExtraActionButtonsOnCartPage(tester, expectedCloseButtons: 1);

      // Step 6: Remove a3 via cross button
      await tester.tap(find.byKey(const Key('remove_cart_item_a3')));
      await tester.pumpAndSettle();

      expect(find.byKey(const Key('cart_item_a3')), findsNothing);
      expect(find.text('Votre panier est vide.'), findsOneWidget);
      expect(
        tester.widget<Text>(find.byKey(const Key('cart_total'))).data,
        '0 €',
      );
      _expectNoExtraActionButtonsOnCartPage(tester, expectedCloseButtons: 0);
    },
  );
}
