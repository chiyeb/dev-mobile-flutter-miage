import 'dart:convert';
import 'dart:typed_data';

import 'package:dev_mobile_flutter_miage/activity_repository.dart';
import 'package:dev_mobile_flutter_miage/auth_repository.dart';
import 'package:dev_mobile_flutter_miage/cart_repository.dart';
import 'package:dev_mobile_flutter_miage/image_classifier.dart';
import 'package:dev_mobile_flutter_miage/image_picker_service.dart';
import 'package:dev_mobile_flutter_miage/main.dart';
import 'package:dev_mobile_flutter_miage/user_repository.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

final Uint8List _samplePngBytes = base64Decode(
  'iVBORw0KGgoAAAANSUhEUgAAAAEAAAABCAYAAAAfFcSJAAAADUlEQVR42mNk+M9QDwADhgGAWjR9awAAAABJRU5ErkJggg==',
);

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

class _FakeUserRepository implements UserRepository {
  _FakeUserRepository(this._user);

  final AppUser _user;

  @override
  Future<AppUser?> fetchUser(String userId) async => _user;

  @override
  Future<void> updateUser(AppUser user) async {}
}

class _FakeActivityRepository implements ActivityRepository {
  _FakeActivityRepository(List<Activity> initial)
    : _activities = List<Activity>.from(initial);

  final List<Activity> _activities;

  @override
  Future<List<Activity>> fetchActivities() async =>
      List<Activity>.unmodifiable(_activities);

  @override
  Future<Activity> addActivity(Activity activity) async {
    final created = Activity(
      id: 'a${_activities.length + 1}',
      title: activity.title,
      location: activity.location,
      price: activity.price,
      imageUrl: activity.imageUrl,
      category: activity.category,
      maxPeople: activity.maxPeople,
    );
    _activities.add(created);
    return created;
  }
}

class _FakeCartRepository implements CartRepository {
  final Map<String, Map<String, CartItem>> _cartsByUser = {};

  @override
  Future<void> addToCart(String userId, Activity activity) async {
    final userCart = _cartsByUser.putIfAbsent(userId, () => {});
    userCart[activity.id] = CartItem.fromActivity(activity);
  }

  @override
  Future<List<CartItem>> fetchCart(String userId) async =>
      _cartsByUser[userId]?.values.toList() ?? const [];

  @override
  Future<void> removeFromCart(String userId, String cartItemId) async {
    _cartsByUser[userId]?.remove(cartItemId);
  }
}

class _FakeImagePickerService implements ImagePickerService {
  _FakeImagePickerService(this._picked);

  final PickedImageData _picked;

  @override
  Future<PickedImageData?> pickImage() async => _picked;
}

void main() {
  testWidgets(
    'US#6 E2E: login -> Profil -> Ajouter une activité -> image/classify -> Valider -> Activités -> Detail -> Panier',
    (WidgetTester tester) async {
      const alice = AppUser(id: 'u1', login: 'alice', password: 'password123');
      final activityRepo = _FakeActivityRepository(const [
        Activity(
          id: 'a1',
          title: 'Visite du Louvre',
          location: 'Paris',
          price: 17,
          imageUrl: '',
          category: 'Culture',
          maxPeople: 15,
        ),
      ]);
      final cartRepo = _FakeCartRepository();
      final picker = _FakeImagePickerService(
        PickedImageData(
          bytes: _samplePngBytes,
          fileName: 'tennis_match.png',
          mimeType: 'image/png',
        ),
      );

      await tester.pumpWidget(
        MyApp(
          authRepository: _FakeAuthRepository(const [alice]),
          userRepository: _FakeUserRepository(alice),
          activityRepository: activityRepo,
          cartRepository: cartRepo,
          imagePickerService: picker,
          imageClassifier: const HeuristicActivityImageClassifier(),
        ),
      );

      // 1. Login
      await tester.enterText(find.byKey(const Key('login_field')), 'alice');
      await tester.enterText(
        find.byKey(const Key('password_field')),
        'password123',
      );
      await tester.tap(find.byKey(const Key('login_button')));
      await tester.pumpAndSettle();

      // 2. Navigate to Profil
      await tester.tap(
        find.descendant(
          of: find.byKey(const Key('bottom_navigation_bar')),
          matching: find.text('Profil'),
        ),
      );
      await tester.pumpAndSettle();
      expect(find.byType(ProfilePage), findsOneWidget);

      // 3. Tap Ajouter une activité
      final addBtn = find.byKey(const Key('profile_add_activity_button'));
      await tester.ensureVisible(addBtn);
      await tester.tap(addBtn);
      await tester.pumpAndSettle();
      expect(find.byType(AddActivityPage), findsOneWidget);

      // 4. Pick fake image and verify auto-filled non-editable category
      await tester.tap(find.byKey(const Key('add_activity_pick_image_button')));
      await tester.pumpAndSettle();

      expect(find.byType(Image), findsOneWidget);
      final categoryField = tester.widget<TextField>(
        find.byKey(const Key('add_activity_category_field')),
      );
      expect(categoryField.readOnly, isTrue);
      expect(categoryField.enableInteractiveSelection, isFalse);
      expect(categoryField.controller?.text, 'Sport');

      // 5. Fill remaining fields and submit
      await tester.enterText(
        find.byKey(const Key('add_activity_title_field')),
        'Tournoi de tennis',
      );
      await tester.enterText(
        find.byKey(const Key('add_activity_location_field')),
        'Marseille',
      );
      await tester.enterText(
        find.byKey(const Key('add_activity_max_people_field')),
        '12',
      );
      await tester.enterText(
        find.byKey(const Key('add_activity_price_field')),
        '30',
      );

      await tester.ensureVisible(
        find.byKey(const Key('add_activity_submit_button')),
      );
      await tester.tap(find.byKey(const Key('add_activity_submit_button')));
      await tester.pumpAndSettle();

      expect(find.byType(AddActivityPage), findsNothing);
      expect(find.text('Activité ajoutée'), findsOneWidget);

      // Wait for SnackBar dismissal before interacting with bottom navigation.
      await tester.pump(const Duration(seconds: 5));
      await tester.pumpAndSettle();

      // 6. Switch to Activités tab and verify new activity appears
      await tester.tap(
        find.descendant(
          of: find.byKey(const Key('bottom_navigation_bar')),
          matching: find.text('Activités'),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('Tournoi de tennis'), findsOneWidget);
      expect(find.text('Marseille'), findsOneWidget);
      expect(find.text('30 €'), findsOneWidget);

      // 7. Open detail and verify image & category
      await tester.tap(find.byKey(const Key('activity_item_a2')));
      await tester.pumpAndSettle();

      expect(find.byType(ActivityDetailPage), findsOneWidget);
      expect(find.byType(ActivityImage), findsOneWidget);
      expect(find.byType(Image), findsOneWidget);
      expect(find.text('Sport'), findsOneWidget);
      expect(find.text('Marseille'), findsOneWidget);
      expect(find.text('12 personnes'), findsOneWidget);
      expect(find.text('30 €'), findsOneWidget);

      // 8. Add to cart, return, and verify in Panier
      await tester.tap(find.byKey(const Key('detail_add_to_cart_button')));
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const Key('detail_back_button')));
      await tester.pumpAndSettle();

      await tester.tap(
        find.descendant(
          of: find.byKey(const Key('bottom_navigation_bar')),
          matching: find.text('Panier'),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.byType(CartPage), findsOneWidget);
      expect(find.byKey(const Key('cart_item_a2')), findsOneWidget);
      expect(find.text('Tournoi de tennis'), findsOneWidget);
      expect(
        tester.widget<Text>(find.byKey(const Key('cart_total'))).data,
        '30 €',
      );
    },
  );
}
