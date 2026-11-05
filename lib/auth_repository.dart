import 'package:cloud_firestore/cloud_firestore.dart';

class AppUser {
  const AppUser({
    required this.id,
    required this.login,
    required this.password,
    this.address = '',
    this.postalCode = '',
    this.city = '',
    this.birthday,
  });

  final String id;
  final String login;
  final String password;
  final String address;
  final String postalCode;
  final String city;
  final DateTime? birthday;

  factory AppUser.fromFirestore(DocumentSnapshot<Map<String, dynamic>> doc) {
    final data = doc.data() ?? const <String, dynamic>{};
    final rawBirthday = data['birthday'];
    DateTime? parsedBirthday;
    if (rawBirthday is Timestamp) {
      parsedBirthday = rawBirthday.toDate();
    } else if (rawBirthday is String && rawBirthday.isNotEmpty) {
      parsedBirthday = DateTime.tryParse(rawBirthday);
    }

    return AppUser(
      id: doc.id,
      login: data['login'] as String? ?? '',
      password: data['password'] as String? ?? '',
      address: data['address'] as String? ?? '',
      postalCode: data['postalCode']?.toString() ?? '',
      city: data['city'] as String? ?? '',
      birthday: parsedBirthday,
    );
  }
}

abstract class AuthRepository {
  Future<AppUser?> authenticate(String login, String password);
}

class FirestoreAuthRepository implements AuthRepository {
  FirestoreAuthRepository({this.firestore});

  final FirebaseFirestore? firestore;

  FirebaseFirestore get _db => firestore ?? FirebaseFirestore.instance;

  @override
  Future<AppUser?> authenticate(String login, String password) async {
    final snapshot = await _db
        .collection('users')
        .where('login', isEqualTo: login)
        .where('password', isEqualTo: password)
        .limit(1)
        .get();

    if (snapshot.docs.isEmpty) {
      return null;
    }

    return AppUser.fromFirestore(snapshot.docs.first);
  }
}
