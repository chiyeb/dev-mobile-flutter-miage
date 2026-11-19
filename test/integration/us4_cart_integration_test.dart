import 'dart:async';

import 'package:dev_mobile_flutter_miage/activity_repository.dart';
import 'package:dev_mobile_flutter_miage/cart_repository.dart';
import 'package:dev_mobile_flutter_miage/main.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

const String _sampleDataUri =
    'data:image/png;base64,iVBORw0KGgoAAAANSUhEUgAAAAEAAAABCAYAAAAfFcSJAAAADUlEQVR42mNk+M9QDwADhgGAWjR9awAAAABJRU5ErkJggg==';

class _FakeCartRepository implements CartRepository {
  _FakeCartRepository({
    List<CartItem> initialItems = const [],
    this.throwOnFetch = false,
    this.throwOnRemove = false,
    this.removeCompleter,
  }) : _items = List<CartItem>.from(initialItems);

  final List<CartItem> _items;
  final bool throwOnFetch;
  final bool throwOnRemove;
  final Completer<void>? removeCompleter;

  int fetchCallCount = 0;
  final List<String> removedIds = <String>[];

  @override
  Future<void> addToCart(String userId, Activity activity) async {
    _items.removeWhere((item) => item.id == activity.id);
    _items.add(CartItem.fromActivity(activity));
  }

  @override
  Future<List<CartItem>> fetchCart(String userId) async {
    fetchCallCount++;
    if (throwOnFetch) {
      throw Exception('Simulated fetchCart error');
    }
    return List<CartItem>.from(_items);
  }

  @override
  Future<void> removeFromCart(String userId, String cartItemId) async {
    removedIds.add(cartItemId);
    if (removeCompleter != null) {
      await removeCompleter!.future;
    }
    if (throwOnRemove) {
      throw Exception('Simulated removeFromCart error');
    }
    _items.removeWhere((item) => item.id == cartItemId);
  }
}

void _expectOnlyCloseIconButtonsInsideCartPage(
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

  final iconButtonFinder = find.descendant(
    of: cartPageFinder,
    matching: find.byType(IconButton),
  );
  expect(iconButtonFinder, findsNWidgets(expectedCloseButtons));
  for (final element in iconButtonFinder.evaluate()) {
    final button = element.widget as IconButton;
    expect((button.icon as Icon).icon, Icons.close);
  }
}

void main() {
  const item1 = CartItem(
    id: 'a1',
    activityId: 'a1',
    title: "Initiation à l'escalade",
    location: 'Paris',
    price: 25,
    imageUrl: _sampleDataUri,
    category: 'Sport',
    maxPeople: 8,
  );
  const item2 = CartItem(
    id: 'a3',
    activityId: 'a3',
    title: 'Visite du Louvre',
    location: 'Paris',
    price: 17.5,
    imageUrl: _sampleDataUri,
    category: 'Culture',
    maxPeople: 15,
  );

  testWidgets(
    'US#4 integration: displays cart items, Total général, removes items and forbids extra buttons',
    (WidgetTester tester) async {
      final fakeRepo = _FakeCartRepository(initialItems: const [item1, item2]);

      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: CartPage(userId: 'u1', cartRepository: fakeRepo),
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(fakeRepo.fetchCallCount, 1);
      expect(find.byKey(const Key('cart_list')), findsOneWidget);
      expect(find.byKey(const Key('cart_item_a1')), findsOneWidget);
      expect(find.byKey(const Key('cart_item_a3')), findsOneWidget);

      expect(find.byType(ActivityImage), findsNWidgets(2));
      expect(find.text("Initiation à l'escalade"), findsOneWidget);
      expect(find.text('Visite du Louvre'), findsOneWidget);
      expect(find.text('Paris'), findsNWidgets(2));
      expect(find.text('25 €'), findsOneWidget);
      expect(find.text('17.50 €'), findsOneWidget);

      expect(find.byKey(const Key('cart_total_section')), findsOneWidget);
      expect(find.text('Total général'), findsOneWidget);
      expect(
        tester.widget<Text>(find.byKey(const Key('cart_total'))).data,
        '42.50 €',
      );

      _expectOnlyCloseIconButtonsInsideCartPage(
        tester,
        expectedCloseButtons: 2,
      );

      // Remove first item via cross icon.
      await tester.tap(find.byKey(const Key('remove_cart_item_a1')));
      await tester.pumpAndSettle();

      expect(fakeRepo.removedIds, ['a1']);
      expect(find.byKey(const Key('cart_item_a1')), findsNothing);
      expect(find.byKey(const Key('cart_item_a3')), findsOneWidget);
      expect(
        tester.widget<Text>(find.byKey(const Key('cart_total'))).data,
        '17.50 €',
      );
      _expectOnlyCloseIconButtonsInsideCartPage(
        tester,
        expectedCloseButtons: 1,
      );

      // Remove last item via cross icon.
      await tester.tap(find.byKey(const Key('remove_cart_item_a3')));
      await tester.pumpAndSettle();

      expect(fakeRepo.removedIds, ['a1', 'a3']);
      expect(find.byKey(const Key('cart_list')), findsNothing);
      expect(find.text('Votre panier est vide.'), findsOneWidget);
      expect(
        tester.widget<Text>(find.byKey(const Key('cart_total'))).data,
        '0 €',
      );
      _expectOnlyCloseIconButtonsInsideCartPage(
        tester,
        expectedCloseButtons: 0,
      );
    },
  );

  testWidgets(
    'US#4 integration: prevents double-tap while removal is in flight',
    (WidgetTester tester) async {
      final completer = Completer<void>();
      final fakeRepo = _FakeCartRepository(
        initialItems: const [item1],
        removeCompleter: completer,
      );

      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: CartPage(userId: 'u1', cartRepository: fakeRepo),
          ),
        ),
      );
      await tester.pumpAndSettle();

      await tester.tap(find.byKey(const Key('remove_cart_item_a1')));
      await tester.pump();
      await tester.tap(find.byKey(const Key('remove_cart_item_a1')));
      await tester.pump();

      expect(fakeRepo.removedIds, ['a1']);

      completer.complete();
      await tester.pumpAndSettle();

      expect(find.text('Votre panier est vide.'), findsOneWidget);
    },
  );

  testWidgets(
    'US#4 integration: handles fetchCart error safely without retry button',
    (WidgetTester tester) async {
      final fakeRepo = _FakeCartRepository(throwOnFetch: true);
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
            home: Scaffold(
              body: CartPage(userId: 'u1', cartRepository: fakeRepo),
            ),
          ),
        );
        await tester.pumpAndSettle();

        expect(find.text('Impossible de charger le panier.'), findsOneWidget);
        expect(find.byKey(const Key('cart_total_section')), findsOneWidget);
        expect(
          tester.widget<Text>(find.byKey(const Key('cart_total'))).data,
          '0 €',
        );
        expect(logs.any((m) => m.contains('Error loading cart')), isTrue);
        _expectOnlyCloseIconButtonsInsideCartPage(
          tester,
          expectedCloseButtons: 0,
        );
      } finally {
        debugPrint = previousDebugPrint;
      }
    },
  );

  testWidgets(
    'US#4 integration: handles removeFromCart error safely and keeps list intact',
    (WidgetTester tester) async {
      final fakeRepo = _FakeCartRepository(
        initialItems: const [item1],
        throwOnRemove: true,
      );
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
            home: Scaffold(
              body: CartPage(userId: 'u1', cartRepository: fakeRepo),
            ),
          ),
        );
        await tester.pumpAndSettle();

        await tester.tap(find.byKey(const Key('remove_cart_item_a1')));
        await tester.pumpAndSettle();

        expect(fakeRepo.removedIds, ['a1']);
        expect(find.byKey(const Key('cart_item_a1')), findsOneWidget);
        expect(
          tester.widget<Text>(find.byKey(const Key('cart_total'))).data,
          '25 €',
        );
        expect(
          find.text("Impossible de retirer l'activité du panier."),
          findsOneWidget,
        );
        expect(logs.any((m) => m.contains('Error removing cart item')), isTrue);
        _expectOnlyCloseIconButtonsInsideCartPage(
          tester,
          expectedCloseButtons: 1,
        );
      } finally {
        debugPrint = previousDebugPrint;
      }
    },
  );
}
