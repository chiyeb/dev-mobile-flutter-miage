import 'package:cloud_firestore/cloud_firestore.dart';

class Activity {
  const Activity({
    required this.id,
    required this.title,
    required this.location,
    required this.price,
    required this.imageUrl,
    this.category = '',
    this.maxPeople = 0,
  });

  final String id;
  final String title;
  final String location;
  final double price;
  final String imageUrl;
  final String category;
  final int maxPeople;

  String get formattedPrice {
    if (price == price.roundToDouble()) {
      return '${price.toInt()} €';
    }
    return '${price.toStringAsFixed(2)} €';
  }

  factory Activity.fromFirestore(DocumentSnapshot<Map<String, dynamic>> doc) {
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

    return Activity(
      id: doc.id,
      title: data['title'] as String? ?? '',
      location: data['location'] as String? ?? '',
      price: parsedPrice,
      imageUrl: (data['imageUrl'] ?? data['image']) as String? ?? '',
      category: data['category'] as String? ?? '',
      maxPeople: parsedMaxPeople,
    );
  }

  Map<String, dynamic> toFirestoreMap() {
    return {
      'title': title,
      'location': location,
      'price': price,
      'imageUrl': imageUrl,
      'category': category,
      'maxPeople': maxPeople,
    };
  }
}

abstract class ActivityRepository {
  Future<List<Activity>> fetchActivities();
  Future<Activity> addActivity(Activity activity);
}

class FirestoreActivityRepository implements ActivityRepository {
  FirestoreActivityRepository({this.firestore});

  final FirebaseFirestore? firestore;

  FirebaseFirestore get _db => firestore ?? FirebaseFirestore.instance;

  @override
  Future<List<Activity>> fetchActivities() async {
    final snapshot = await _db.collection('activities').get();
    return snapshot.docs.map(Activity.fromFirestore).toList();
  }

  @override
  Future<Activity> addActivity(Activity activity) async {
    final docRef = await _db
        .collection('activities')
        .add(activity.toFirestoreMap());
    return Activity(
      id: docRef.id,
      title: activity.title,
      location: activity.location,
      price: activity.price,
      imageUrl: activity.imageUrl,
      category: activity.category,
      maxPeople: activity.maxPeople,
    );
  }
}
