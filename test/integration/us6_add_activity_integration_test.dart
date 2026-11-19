import 'dart:convert';
import 'dart:typed_data';

import 'package:dev_mobile_flutter_miage/activity_repository.dart';
import 'package:dev_mobile_flutter_miage/auth_repository.dart';
import 'package:dev_mobile_flutter_miage/image_classifier.dart';
import 'package:dev_mobile_flutter_miage/image_picker_service.dart';
import 'package:dev_mobile_flutter_miage/main.dart';
import 'package:dev_mobile_flutter_miage/user_repository.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

final Uint8List _samplePngBytes = base64Decode(
  'iVBORw0KGgoAAAANSUhEUgAAAAEAAAABCAYAAAAfFcSJAAAADUlEQVR42mNk+M9QDwADhgGAWjR9awAAAABJRU5ErkJggg==',
);

class _FakeActivityRepository implements ActivityRepository {
  _FakeActivityRepository({this.throwOnAdd = false});

  final bool throwOnAdd;
  final List<Activity> activities = <Activity>[];
  int addCallCount = 0;

  @override
  Future<List<Activity>> fetchActivities() async =>
      List<Activity>.unmodifiable(activities);

  @override
  Future<Activity> addActivity(Activity activity) async {
    addCallCount++;
    if (throwOnAdd) {
      throw Exception('Simulated Firestore add failure');
    }
    final saved = Activity(
      id: 'new_${activities.length + 1}',
      title: activity.title,
      location: activity.location,
      price: activity.price,
      imageUrl: activity.imageUrl,
      category: activity.category,
      maxPeople: activity.maxPeople,
    );
    activities.add(saved);
    return saved;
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

class _FakeImagePickerService implements ImagePickerService {
  _FakeImagePickerService(this._pickedImage);

  final PickedImageData? _pickedImage;

  @override
  Future<PickedImageData?> pickImage() async => _pickedImage;
}

class _FakeImageClassifier implements ActivityImageClassifier {
  _FakeImageClassifier(this._category);

  final String _category;
  int classifyCallCount = 0;

  @override
  Future<String> classify(Uint8List imageBytes, {String? fileName}) async {
    classifyCallCount++;
    return _category;
  }
}

void main() {
  const testUser = AppUser(id: 'u1', login: 'alice', password: 'password123');

  testWidgets(
    'US#6 integration: ProfilePage button navigates to AddActivityPage',
    (WidgetTester tester) async {
      final activityRepo = _FakeActivityRepository();
      var navigated = false;

      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: Builder(
              builder: (context) => ProfilePage(
                user: testUser,
                userRepository: _FakeUserRepository(testUser),
                onLogout: () {},
                onAddActivityPressed: () {
                  navigated = true;
                  Navigator.of(context).push(
                    MaterialPageRoute<void>(
                      builder: (_) =>
                          AddActivityPage(activityRepository: activityRepo),
                    ),
                  );
                },
              ),
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();

      final addBtn = find.byKey(const Key('profile_add_activity_button'));
      expect(addBtn, findsOneWidget);
      await tester.ensureVisible(addBtn);
      await tester.tap(addBtn);
      await tester.pumpAndSettle();

      expect(navigated, isTrue);
      expect(find.byType(AddActivityPage), findsOneWidget);
    },
  );

  testWidgets(
    'US#6 integration: renders 6 fields, enforces read-only category and numeric price, validates and saves',
    (WidgetTester tester) async {
      final activityRepo = _FakeActivityRepository();
      final picker = _FakeImagePickerService(
        PickedImageData(
          bytes: _samplePngBytes,
          fileName: 'tennis.png',
          mimeType: 'image/png',
        ),
      );
      final classifier = _FakeImageClassifier('Sport');
      bool? poppedResult;

      await tester.pumpWidget(
        MaterialApp(
          home: Builder(
            builder: (context) => Scaffold(
              body: Center(
                child: ElevatedButton(
                  onPressed: () async {
                    poppedResult = await Navigator.of(context).push<bool>(
                      MaterialPageRoute<bool>(
                        builder: (_) => AddActivityPage(
                          activityRepository: activityRepo,
                          imagePickerService: picker,
                          imageClassifier: classifier,
                        ),
                      ),
                    );
                  },
                  child: const Text('Open'),
                ),
              ),
            ),
          ),
        ),
      );

      await tester.tap(find.text('Open'));
      await tester.pumpAndSettle();

      expect(
        find.byKey(const Key('add_activity_pick_image_button')),
        findsOneWidget,
      );
      expect(find.byKey(const Key('add_activity_title_field')), findsOneWidget);
      expect(
        find.byKey(const Key('add_activity_category_field')),
        findsOneWidget,
      );
      expect(
        find.byKey(const Key('add_activity_location_field')),
        findsOneWidget,
      );
      expect(
        find.byKey(const Key('add_activity_max_people_field')),
        findsOneWidget,
      );
      expect(find.byKey(const Key('add_activity_price_field')), findsOneWidget);
      expect(
        find.byKey(const Key('add_activity_submit_button')),
        findsOneWidget,
      );

      // Category field is strictly non-editable.
      final categoryField = tester.widget<TextField>(
        find.byKey(const Key('add_activity_category_field')),
      );
      expect(categoryField.readOnly, isTrue);
      expect(categoryField.enableInteractiveSelection, isFalse);
      await tester.enterText(
        find.byKey(const Key('add_activity_category_field')),
        'Pirate',
      );
      await tester.pump();
      expect(categoryField.controller?.text, isEmpty);

      // Submitting an incomplete form does not call repository.
      await tester.ensureVisible(
        find.byKey(const Key('add_activity_submit_button')),
      );
      await tester.tap(find.byKey(const Key('add_activity_submit_button')));
      await tester.pumpAndSettle();
      expect(activityRepo.addCallCount, 0);
      expect(find.text('Veuillez choisir une image.'), findsOneWidget);

      // Wait for SnackBar dismissal so it does not cover bottom buttons.
      await tester.pump(const Duration(seconds: 5));
      await tester.pumpAndSettle();

      // Picking an image shows preview and auto-populates category.
      await tester.ensureVisible(
        find.byKey(const Key('add_activity_pick_image_button')),
      );
      await tester.tap(find.byKey(const Key('add_activity_pick_image_button')));
      await tester.pumpAndSettle();

      expect(classifier.classifyCallCount, 1);
      expect(find.byType(Image), findsOneWidget);
      expect(categoryField.controller?.text, 'Sport');

      // Price field uses numeric keyboard and digits-only formatter.
      final priceField = tester.widget<TextField>(
        find.byKey(const Key('add_activity_price_field')),
      );
      expect(priceField.keyboardType, TextInputType.number);
      await tester.enterText(
        find.byKey(const Key('add_activity_price_field')),
        '45abc.5',
      );
      await tester.pump();
      expect(priceField.controller?.text, '455');

      // Fill remaining fields with valid values.
      await tester.enterText(
        find.byKey(const Key('add_activity_title_field')),
        'Cours de tennis',
      );
      await tester.enterText(
        find.byKey(const Key('add_activity_location_field')),
        'Nice',
      );
      await tester.enterText(
        find.byKey(const Key('add_activity_max_people_field')),
        '6',
      );
      await tester.enterText(
        find.byKey(const Key('add_activity_price_field')),
        '45',
      );

      await tester.ensureVisible(
        find.byKey(const Key('add_activity_submit_button')),
      );
      await tester.tap(find.byKey(const Key('add_activity_submit_button')));
      await tester.pumpAndSettle();

      expect(activityRepo.addCallCount, 1);
      expect(activityRepo.activities, hasLength(1));
      final saved = activityRepo.activities.first;
      expect(saved.title, 'Cours de tennis');
      expect(saved.category, 'Sport');
      expect(saved.location, 'Nice');
      expect(saved.maxPeople, 6);
      expect(saved.price, 45);
      expect(saved.imageUrl, startsWith('data:image/png;base64,'));
      expect(poppedResult, isTrue);
      expect(find.byType(AddActivityPage), findsNothing);
      expect(find.text('Activité ajoutée'), findsOneWidget);
    },
  );

  testWidgets(
    'US#6 integration: repository failure logs safely and keeps form open',
    (WidgetTester tester) async {
      final failingRepo = _FakeActivityRepository(throwOnAdd: true);
      final picker = _FakeImagePickerService(
        PickedImageData(
          bytes: _samplePngBytes,
          fileName: 'musee.png',
          mimeType: 'image/png',
        ),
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
            home: AddActivityPage(
              activityRepository: failingRepo,
              imagePickerService: picker,
              imageClassifier: const HeuristicActivityImageClassifier(),
            ),
          ),
        );

        await tester.tap(
          find.byKey(const Key('add_activity_pick_image_button')),
        );
        await tester.pumpAndSettle();

        await tester.enterText(
          find.byKey(const Key('add_activity_title_field')),
          'Visite guidée',
        );
        await tester.enterText(
          find.byKey(const Key('add_activity_location_field')),
          'Paris',
        );
        await tester.enterText(
          find.byKey(const Key('add_activity_max_people_field')),
          '10',
        );
        await tester.enterText(
          find.byKey(const Key('add_activity_price_field')),
          '20',
        );

        await tester.ensureVisible(
          find.byKey(const Key('add_activity_submit_button')),
        );
        await tester.tap(find.byKey(const Key('add_activity_submit_button')));
        await tester.pumpAndSettle();

        expect(failingRepo.addCallCount, 1);
        expect(logs.any((l) => l.contains('Error adding activity')), isTrue);
        expect(
          find.text("Impossible d'ajouter l'activité."),
          findsOneWidget,
        );
        expect(find.byType(AddActivityPage), findsOneWidget);
      } finally {
        debugPrint = previousDebugPrint;
      }
    },
  );
}
