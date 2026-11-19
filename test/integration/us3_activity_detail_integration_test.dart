import 'package:dev_mobile_flutter_miage/activity_repository.dart';
import 'package:dev_mobile_flutter_miage/auth_repository.dart';
import 'package:dev_mobile_flutter_miage/cart_repository.dart';
import 'package:dev_mobile_flutter_miage/main.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

// 1x1 transparent PNG encoded as base64 data URI.
const String _sampleDataUri =
    'data:image/png;base64,iVBORw0KGgoAAAANSUhEUgAAAAEAAAABCAYAAAAfFcSJAAAADUlEQVR42mNk+M9QDwADhgGAWjR9awAAAABJRU5ErkJggg==';

class _FakeActivityRepository implements ActivityRepository {
  _FakeActivityRepository(this._activities);

  final List<Activity> _activities;

  @override
  Future<List<Activity>> fetchActivities() async => _activities;

  @override
  Future<Activity> addActivity(Activity activity) async => activity;
}

class _FakeCartRepository implements CartRepository {
  _FakeCartRepository({this.shouldThrow = false});

  final bool shouldThrow;
  final Map<String, Map<String, CartItem>> _cartsByUser = {};
  int addCallCount = 0;

  @override
  Future<void> addToCart(String userId, Activity activity) async {
    addCallCount++;
    if (shouldThrow) {
      throw Exception('Simulated Firestore write failure');
    }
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
  const testUser = AppUser(id: 'u1', login: 'alice', password: 'password123');
  const testActivities = [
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
      title: 'Journée shopping',
      location: 'Lyon',
      price: 17.5,
      imageUrl: 'data:image/png;base64,invalid@@@',
      category: 'Shopping',
      maxPeople: 4,
    ),
  ];

  testWidgets(
    'US#3 integration: opens detail from NextPage, shows all 6 fields, adds to cart and pops back',
    (WidgetTester tester) async {
      final fakeCartRepo = _FakeCartRepository();

      await tester.pumpWidget(
        MaterialApp(
          home: NextPage(
            user: testUser,
            activityRepository: _FakeActivityRepository(testActivities),
            cartRepository: fakeCartRepo,
          ),
        ),
      );
      await tester.pumpAndSettle();

      await tester.tap(find.byKey(const Key('activity_item_a1')));
      await tester.pumpAndSettle();

      expect(find.byType(ActivityDetailPage), findsOneWidget);
      expect(find.byType(ActivityImage), findsOneWidget);
      expect(find.byType(Image), findsOneWidget);
      expect(find.text("Initiation à l'escalade"), findsWidgets);
      expect(find.byKey(const Key('detail_category')), findsOneWidget);
      expect(find.text('Sport'), findsOneWidget);
      expect(find.byKey(const Key('detail_location')), findsOneWidget);
      expect(find.text('Paris'), findsOneWidget);
      expect(find.byKey(const Key('detail_max_people')), findsOneWidget);
      expect(find.text('8 personnes'), findsOneWidget);
      expect(find.byKey(const Key('detail_price')), findsOneWidget);
      expect(find.text('25 €'), findsOneWidget);

      await tester.tap(find.byKey(const Key('detail_add_to_cart_button')));
      await tester.pumpAndSettle();

      expect(fakeCartRepo.addCallCount, 1);
      final savedItems = await fakeCartRepo.fetchCart('u1');
      expect(savedItems, hasLength(1));
      expect(savedItems.first.activityId, 'a1');
      expect(find.text('Activité ajoutée au panier'), findsOneWidget);

      // Tapping Retour returns to the activities list.
      await tester.tap(find.byKey(const Key('detail_back_button')));
      await tester.pumpAndSettle();

      expect(find.byType(ActivityDetailPage), findsNothing);
      expect(find.byType(NextPage), findsOneWidget);
      expect(find.byKey(const Key('activities_list')), findsOneWidget);
    },
  );

  testWidgets(
    'US#3 integration: repository error logs safely and keeps page functional',
    (WidgetTester tester) async {
      final failingCartRepo = _FakeCartRepository(shouldThrow: true);
      final logs = <String>[];
      final previousDebugPrint = debugPrint;
      debugPrint = (String? message, {int? wrapWidth}) {
        if (message != null) {
          logs.add(message);
        }
      };

      try {
        await tester.pumpWidget(
          MaterialApp(
            home: NextPage(
              user: testUser,
              activityRepository: _FakeActivityRepository(testActivities),
              cartRepository: failingCartRepo,
            ),
          ),
        );
        await tester.pumpAndSettle();

        await tester.tap(find.byKey(const Key('activity_item_a2')));
        await tester.pumpAndSettle();

        expect(find.byType(ActivityDetailPage), findsOneWidget);
        // Invalid data URI falls back gracefully to placeholder icon.
        expect(find.byIcon(Icons.image_outlined), findsOneWidget);

        await tester.tap(find.byKey(const Key('detail_add_to_cart_button')));
        await tester.pumpAndSettle();

        expect(failingCartRepo.addCallCount, 1);
        expect(
          logs.any((msg) => msg.contains('Error adding activity to cart')),
          isTrue,
        );
        expect(
          find.text("Impossible d'ajouter l'activité au panier."),
          findsOneWidget,
        );
        expect(find.byType(ActivityDetailPage), findsOneWidget);

        // User can still go back without error.
        await tester.tap(find.byKey(const Key('detail_back_button')));
        await tester.pumpAndSettle();
        expect(find.byType(NextPage), findsOneWidget);
      } finally {
        debugPrint = previousDebugPrint;
      }
    },
  );
}
