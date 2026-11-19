import 'package:cloud_firestore/cloud_firestore.dart';

import 'package:dev_mobile_flutter_miage/auth_repository.dart';

abstract class UserRepository {
  Future<AppUser?> fetchUser(String userId);

  Future<void> updateUser(AppUser user);
}

class FirestoreUserRepository implements UserRepository {
  FirestoreUserRepository({this.firestore});

  final FirebaseFirestore? firestore;

  FirebaseFirestore get _db => firestore ?? FirebaseFirestore.instance;

  @override
  Future<AppUser?> fetchUser(String userId) async {
    final doc = await _db.collection('users').doc(userId).get();
    if (!doc.exists) {
      return null;
    }
    return AppUser.fromFirestore(doc);
  }

  @override
  Future<void> updateUser(AppUser user) async {
    await _db.collection('users').doc(user.id).update(<String, dynamic>{
      'password': user.password,
      'address': user.address,
      'postalCode': user.postalCode,
      'city': user.city,
      'birthday': user.birthday != null
          ? Timestamp.fromDate(user.birthday!)
          : FieldValue.delete(),
    });
  }
}
