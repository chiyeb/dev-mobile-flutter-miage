import 'package:cloud_firestore/cloud_firestore.dart';

import 'package:dev_mobile_flutter_miage/activity_repository.dart';

class CartItem {
  const CartItem({
    required this.id,
    required this.activityId,
    required this.title,
    required this.location,
    required this.price,
    required this.imageUrl,
    this.category = '',
    this.maxPeople = 0,
  });

  final String id;
  final String activityId;
  final String title;
  final String location;
  final double price;
  final String imageUrl;
  final String category;
  final int maxPeople;

  String get formattedPrice => CartRepository.formatPrice(price);

  factory CartItem.fromActivity(Activity activity) {
    return CartItem(
      id: activity.id,
      activityId: activity.id,
      title: activity.title,
      location: activity.location,
      price: activity.price,
      imageUrl: activity.imageUrl,
      category: activity.category,
      maxPeople: activity.maxPeople,
    );
  }

  factory CartItem.fromFirestore(DocumentSnapshot<Map<String, dynamic>> doc) {
    final data = doc.data() ?? const <String, dynamic>{};
    final rawPrice = data['price'];
    double parsedPrice = 0;
    if (rawPrice is num) {
      parsedPrice = rawPrice.toDouble();
    } else if (rawPrice is String) {
      parsedPrice = double.tryParse(rawPrice) ?? 0;
    }

    final rawMaxPeople = data['maxPeople'];
    int parsedMaxPeople = 0;
    if (rawMaxPeople is num) {
      parsedMaxPeople = rawMaxPeople.toInt();
    } else if (rawMaxPeople is String) {
      parsedMaxPeople = int.tryParse(rawMaxPeople) ?? 0;
    }

    return CartItem(
      id: doc.id,
      activityId: data['activityId'] as String? ?? doc.id,
      title: data['title'] as String? ?? '',
      location: data['location'] as String? ?? '',
      price: parsedPrice,
      imageUrl: (data['imageUrl'] ?? data['image']) as String? ?? '',
      category: data['category'] as String? ?? '',
      maxPeople: parsedMaxPeople,
    );
  }

  Map<String, dynamic> toFirestoreMap() {
    return <String, dynamic>{
      'activityId': activityId,
      'title': title,
      'location': location,
      'price': price,
      'imageUrl': imageUrl,
      'category': category,
      'maxPeople': maxPeople,
    };
  }
}

abstract class CartRepository {
  Future<void> addToCart(String userId, Activity activity);

  Future<List<CartItem>> fetchCart(String userId);

  Future<void> removeFromCart(String userId, String cartItemId);

  static double calculateTotal(List<CartItem> items) {
    return items.fold(0.0, (total, item) => total + item.price);
  }

  static String formatPrice(double price) {
    if (price == price.roundToDouble()) {
      return '${price.toInt()} €';
    }
    return '${price.toStringAsFixed(2)} €';
  }
}

class FirestoreCartRepository implements CartRepository {
  FirestoreCartRepository({this.firestore});

  final FirebaseFirestore? firestore;

  FirebaseFirestore get _db => firestore ?? FirebaseFirestore.instance;

  CollectionReference<Map<String, dynamic>> _cartCollection(String userId) {
    return _db.collection('users').doc(userId).collection('cart');
  }

  @override
  Future<void> addToCart(String userId, Activity activity) async {
    final payload = CartItem.fromActivity(activity).toFirestoreMap();
    payload['addedAt'] = FieldValue.serverTimestamp();
    // Use activity.id as document ID so repeated taps remain idempotent.
    await _cartCollection(userId).doc(activity.id).set(payload);
  }

  @override
  Future<List<CartItem>> fetchCart(String userId) async {
    final snapshot = await _cartCollection(userId).get();
    return snapshot.docs.map(CartItem.fromFirestore).toList();
  }

  @override
  Future<void> removeFromCart(String userId, String cartItemId) async {
    await _cartCollection(userId).doc(cartItemId).delete();
  }
}
