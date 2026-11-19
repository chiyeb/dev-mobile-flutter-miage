import 'package:dev_mobile_flutter_miage/cart_repository.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('US#4 CartRepository total & price formatting', () {
    const itemA1 = CartItem(
      id: 'a1',
      activityId: 'a1',
      title: "Initiation à l'escalade",
      location: 'Paris',
      price: 25,
      imageUrl: 'https://example.com/a1.jpg',
    );
    const itemA2 = CartItem(
      id: 'a2',
      activityId: 'a2',
      title: 'Journée shopping',
      location: 'Lyon',
      price: 10,
      imageUrl: 'https://example.com/a2.jpg',
    );
    const itemA3 = CartItem(
      id: 'a3',
      activityId: 'a3',
      title: 'Visite du Louvre',
      location: 'Paris',
      price: 17.5,
      imageUrl: 'https://example.com/a3.jpg',
    );

    test('calculateTotal returns 0.0 for an empty cart', () {
      expect(CartRepository.calculateTotal(const <CartItem>[]), 0.0);
    });

    test('calculateTotal returns item price for a single item', () {
      expect(CartRepository.calculateTotal(const [itemA1]), 25.0);
      expect(CartRepository.calculateTotal(const [itemA3]), 17.5);
    });

    test('calculateTotal sums multiple integer and decimal items', () {
      const items = [itemA1, itemA2, itemA3];
      expect(CartRepository.calculateTotal(items), 52.5);
    });

    test('calculateTotal updates accurately after removing items', () {
      final items = [itemA1, itemA3];
      expect(CartRepository.calculateTotal(items), 42.5);

      final afterFirstRemoval = items.where((i) => i.id != 'a1').toList();
      expect(CartRepository.calculateTotal(afterFirstRemoval), 17.5);

      final afterLastRemoval = afterFirstRemoval
          .where((i) => i.id != 'a3')
          .toList();
      expect(CartRepository.calculateTotal(afterLastRemoval), 0.0);
    });

    test('formatPrice formats zero, integers and decimals consistently', () {
      expect(CartRepository.formatPrice(0), '0 €');
      expect(CartRepository.formatPrice(25), '25 €');
      expect(CartRepository.formatPrice(42.5), '42.50 €');
      expect(CartRepository.formatPrice(17.5), '17.50 €');
      expect(CartRepository.formatPrice(12.346), '12.35 €');
    });
  });
}
