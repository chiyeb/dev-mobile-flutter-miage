import 'package:cloud_firestore/cloud_firestore.dart';

String formatBirthday(DateTime? date) {
  if (date == null) {
    return '';
  }
  final day = date.day.toString().padLeft(2, '0');
  final month = date.month.toString().padLeft(2, '0');
  final year = date.year.toString().padLeft(4, '0');
  return '$day/$month/$year';
}

DateTime? parseBirthday(String input) {
  final trimmed = input.trim();
  if (trimmed.isEmpty) {
    return null;
  }

  final frMatch = RegExp(r'^(\d{1,2})/(\d{1,2})/(\d{4})$').firstMatch(trimmed);
  if (frMatch != null) {
    final day = int.parse(frMatch.group(1)!);
    final month = int.parse(frMatch.group(2)!);
    final year = int.parse(frMatch.group(3)!);
    return _validatedDate(year, month, day);
  }

  final isoMatch = RegExp(r'^(\d{4})-(\d{2})-(\d{2})$').firstMatch(trimmed);
  if (isoMatch != null) {
    final year = int.parse(isoMatch.group(1)!);
    final month = int.parse(isoMatch.group(2)!);
    final day = int.parse(isoMatch.group(3)!);
    return _validatedDate(year, month, day);
  }

  return null;
}

DateTime? _validatedDate(int year, int month, int day) {
  if (year < 1 || month < 1 || month > 12 || day < 1 || day > 31) {
    return null;
  }
  final date = DateTime(year, month, day);
  if (date.year != year || date.month != month || date.day != day) {
    return null;
  }
  return date;
}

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

  AppUser copyWith({
    String? id,
    String? login,
    String? password,
    String? address,
    String? postalCode,
    String? city,
    DateTime? birthday,
    bool clearBirthday = false,
  }) {
    return AppUser(
      id: id ?? this.id,
      login: login ?? this.login,
      password: password ?? this.password,
      address: address ?? this.address,
      postalCode: postalCode ?? this.postalCode,
      city: city ?? this.city,
      birthday: clearBirthday ? null : (birthday ?? this.birthday),
    );
  }

  factory AppUser.fromFirestore(DocumentSnapshot<Map<String, dynamic>> doc) {
    final data = doc.data() ?? const <String, dynamic>{};
    final rawBirthday = data['birthday'];
    DateTime? parsedBirthday;
    if (rawBirthday is Timestamp) {
      parsedBirthday = rawBirthday.toDate();
    } else if (rawBirthday is String && rawBirthday.isNotEmpty) {
      parsedBirthday =
          parseBirthday(rawBirthday) ?? DateTime.tryParse(rawBirthday);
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
