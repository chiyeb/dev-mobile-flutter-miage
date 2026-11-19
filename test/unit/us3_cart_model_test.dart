import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:dev_mobile_flutter_miage/activity_repository.dart';
import 'package:dev_mobile_flutter_miage/cart_repository.dart';
import 'package:flutter_test/flutter_test.dart';

// ignore: subtype_of_sealed_class
class _FakeDocumentSnapshot implements DocumentSnapshot<Map<String, dynamic>> {
  _FakeDocumentSnapshot(this._id, this._data);

  final String _id;
  final Map<String, dynamic>? _data;

  @override
  String get id => _id;

  @override
  Map<String, dynamic>? data() => _data;

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

void main() {
  group('US#3 CartItem & CartRepository models', () {
    test('CartItem.fromActivity copies all activity fields', () {
      const activity = Activity(
        id: 'a1',
        title: "Initiation à l'escalade",
        location: 'Paris',
        price: 25,
        imageUrl: 'https://example.com/climb.jpg',
        category: 'Sport',
        maxPeople: 8,
      );

      final item = CartItem.fromActivity(activity);

      expect(item.id, 'a1');
      expect(item.activityId, 'a1');
      expect(item.title, "Initiation à l'escalade");
      expect(item.location, 'Paris');
      expect(item.price, 25);
      expect(item.imageUrl, 'https://example.com/climb.jpg');
      expect(item.category, 'Sport');
      expect(item.maxPeople, 8);
      expect(item.formattedPrice, '25 €');
    });

    test('CartItem.toFirestoreMap serializes expected keys and values', () {
      const item = CartItem(
        id: 'a3',
        activityId: 'a3',
        title: 'Visite du Louvre',
        location: 'Paris',
        price: 17.5,
        imageUrl: 'data:image/png;base64,AAAA',
        category: 'Culture',
        maxPeople: 15,
      );

      expect(item.toFirestoreMap(), <String, dynamic>{
        'activityId': 'a3',
        'title': 'Visite du Louvre',
        'location': 'Paris',
        'price': 17.5,
        'imageUrl': 'data:image/png;base64,AAAA',
        'category': 'Culture',
        'maxPeople': 15,
      });
      expect(item.formattedPrice, '17.50 €');
    });

    test('CartItem.fromFirestore parses numeric and string fields safely', () {
      final doc = _FakeDocumentSnapshot('a2', <String, dynamic>{
        'activityId': 'a2',
        'title': 'Journée shopping',
        'location': 'Lyon',
        'price': '10.5',
        'image': 'https://example.com/shop.jpg',
        'category': 'Shopping',
        'maxPeople': '4',
      });

      final item = CartItem.fromFirestore(doc);

      expect(item.id, 'a2');
      expect(item.activityId, 'a2');
      expect(item.title, 'Journée shopping');
      expect(item.location, 'Lyon');
      expect(item.price, 10.5);
      expect(item.imageUrl, 'https://example.com/shop.jpg');
      expect(item.category, 'Shopping');
      expect(item.maxPeople, 4);
      expect(item.formattedPrice, '10.50 €');
    });

    test('CartRepository.formatPrice formats integers and decimals', () {
      expect(CartRepository.formatPrice(0), '0 €');
      expect(CartRepository.formatPrice(25), '25 €');
      expect(CartRepository.formatPrice(17.5), '17.50 €');
      expect(CartRepository.formatPrice(12.345), '12.35 €');
    });

    test('CartRepository.calculateTotal sums cart item prices', () {
      const items = [
        CartItem(
          id: 'a1',
          activityId: 'a1',
          title: 'Escalade',
          location: 'Paris',
          price: 25,
          imageUrl: '',
        ),
        CartItem(
          id: 'a3',
          activityId: 'a3',
          title: 'Louvre',
          location: 'Paris',
          price: 17.5,
          imageUrl: '',
        ),
      ];

      expect(CartRepository.calculateTotal(const []), 0.0);
      expect(CartRepository.calculateTotal(items), 42.5);
    });

    test('Activity.fromFirestore parses fields with fallbacks', () {
      final doc = _FakeDocumentSnapshot('act1', <String, dynamic>{
        'title': 'Atelier Poterie',
        'location': 'Nantes',
        'price': 32,
        'imageUrl': 'https://example.com/pottery.jpg',
        'category': 'Artisanat',
        'maxPeople': 6,
      });

      final activity = Activity.fromFirestore(doc);

      expect(activity.id, 'act1');
      expect(activity.title, 'Atelier Poterie');
      expect(activity.location, 'Nantes');
      expect(activity.price, 32.0);
      expect(activity.formattedPrice, '32 €');
      expect(activity.imageUrl, 'https://example.com/pottery.jpg');
      expect(activity.category, 'Artisanat');
      expect(activity.maxPeople, 6);
    });
  });
}
