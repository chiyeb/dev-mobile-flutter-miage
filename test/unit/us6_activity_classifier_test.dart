import 'dart:typed_data';

import 'package:dev_mobile_flutter_miage/activity_repository.dart';
import 'package:dev_mobile_flutter_miage/image_classifier.dart';
import 'package:dev_mobile_flutter_miage/image_picker_service.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('mapImageLabelsToCategory', () {
    test('maps labels across all 6 French categories', () {
      expect(
        mapImageLabelsToCategory(const ['mountain bike, all-terrain bike']),
        'Sport',
      );
      expect(
        mapImageLabelsToCategory(const ['shopping cart']),
        'Shopping',
      );
      expect(
        mapImageLabelsToCategory(const ['grand piano', 'stage']),
        'Culture',
      );
      expect(
        mapImageLabelsToCategory(const ['seashore, coast']),
        'Détente',
      );
      expect(
        mapImageLabelsToCategory(const ['espresso', 'coffee']),
        'Gastronomie',
      );
      expect(
        mapImageLabelsToCategory(const ['carousel', 'amusement']),
        'Loisirs',
      );
    });

    test('prioritizes labels before fileName and falls back to Loisirs', () {
      expect(
        mapImageLabelsToCategory(
          const ['tennis racket'],
          fileName: 'restaurant_paris.jpg',
        ),
        'Sport',
      );
      expect(
        mapImageLabelsToCategory(
          const ['unknown_object'],
          fileName: 'visite_musee.jpg',
        ),
        'Culture',
      );
      expect(
        mapImageLabelsToCategory(
          const ['abstract_texture'],
          fileName: 'photo_123.png',
        ),
        'Loisirs',
      );
      expect(mapImageLabelsToCategory(const ['cliff, drop, drop-off']), 'Sport');
      expect(mapImageLabelsToCategory(const ['soccer ball']), 'Sport');
      expect(
        mapImageLabelsToCategory(const ['promontory, headland, head, foreland']),
        'Détente',
      );
      expect(mapImageLabelsToCategory(const ['lakeside, lakeshore']), 'Détente');
    });
  });

  group('detectImageMimeType', () {
    test('detects PNG, WebP and JPEG magic bytes and falls back to extension', () {
      expect(
        detectImageMimeType(Uint8List.fromList([0x89, 0x50, 0x4E, 0x47, 0x0D])),
        'image/png',
      );
      expect(
        detectImageMimeType(
          Uint8List.fromList([
            0x52, 0x49, 0x46, 0x46,
            0x00, 0x00, 0x00, 0x00,
            0x57, 0x45, 0x42, 0x50,
          ]),
        ),
        'image/webp',
      );
      expect(
        detectImageMimeType(Uint8List.fromList([0xFF, 0xD8, 0xFF, 0xE0])),
        'image/jpeg',
      );
      expect(
        detectImageMimeType(
          Uint8List.fromList([0x01, 0x02, 0x03]),
          fileName: 'illustration.PNG',
        ),
        'image/png',
      );
      expect(
        detectImageMimeType(
          Uint8List.fromList([0x01, 0x02, 0x03]),
          fileName: 'photo.webp',
        ),
        'image/webp',
      );
      expect(
        detectImageMimeType(Uint8List.fromList([0x01, 0x02, 0x03])),
        'image/jpeg',
      );
    });
  });

  group('HeuristicActivityImageClassifier', () {
    const classifier = HeuristicActivityImageClassifier();

    test('uses fileName keywords first when present', () async {
      final bytes = Uint8List.fromList([1, 2, 3, 4]);
      expect(
        await classifier.classify(bytes, fileName: 'session_escalade.png'),
        'Sport',
      );
      expect(
        await classifier.classify(bytes, fileName: 'spa_detente.jpg'),
        'Détente',
      );
    });

    test(
      'deterministically maps arbitrary bytes into valid categories',
      () async {
        final bytesA = Uint8List.fromList(List<int>.generate(64, (i) => i * 3));
        final first = await classifier.classify(bytesA, fileName: 'img.jpg');
        final second = await classifier.classify(bytesA, fileName: 'img.jpg');

        expect(first, equals(second));
        expect(kActivityCategories, contains(first));
      },
    );

    test('handles empty bytes by returning Loisirs', () async {
      expect(await classifier.classify(Uint8List(0)), 'Loisirs');
    });
  });

  group('encodeImageToDataUri & inferImageMimeType', () {
    test('infers mime types from explicit type or extension', () {
      expect(inferImageMimeType('photo.png'), 'image/png');
      expect(inferImageMimeType('photo.WEBP'), 'image/webp');
      expect(inferImageMimeType('photo.jpg'), 'image/jpeg');
      expect(
        inferImageMimeType('blob', explicitMimeType: 'image/png'),
        'image/png',
      );
    });

    test('encodes non-empty bytes within size limit', () {
      final uri = encodeImageToDataUri(
        Uint8List.fromList([1, 2, 3]),
        mimeType: 'image/png',
      );
      expect(uri, 'data:image/png;base64,AQID');
    });

    test('rejects empty bytes', () {
      expect(
        () => encodeImageToDataUri(Uint8List(0)),
        throwsA(isA<FormatException>()),
      );
    });

    test('rejects encoded data URIs larger than 700 KB', () {
      // 530 KB raw bytes encode to > 706 KB base64 (> 700 * 1024).
      final oversized = Uint8List(530 * 1024);
      expect(
        () => encodeImageToDataUri(oversized),
        throwsA(isA<FormatException>()),
      );
    });
  });

  group('Activity.toFirestoreMap', () {
    test('serializes all expected Firestore fields', () {
      const activity = Activity(
        id: 'ignored-doc-id',
        title: 'Cours de cuisine',
        location: 'Lyon',
        price: 45,
        imageUrl: 'data:image/png;base64,AQID',
        category: 'Gastronomie',
        maxPeople: 6,
      );

      expect(activity.toFirestoreMap(), {
        'title': 'Cours de cuisine',
        'location': 'Lyon',
        'price': 45,
        'imageUrl': 'data:image/png;base64,AQID',
        'category': 'Gastronomie',
        'maxPeople': 6,
      });
    });
  });
}
