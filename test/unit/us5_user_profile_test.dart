import 'package:dev_mobile_flutter_miage/auth_repository.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('US#5 Birthday helpers & AppUser.copyWith', () {
    test('formatBirthday returns empty string for null', () {
      expect(formatBirthday(null), '');
    });

    test('formatBirthday zero-pads single-digit day and month', () {
      expect(formatBirthday(DateTime(1995, 3, 5)), '05/03/1995');
      expect(formatBirthday(DateTime(2001, 12, 24)), '24/12/2001');
    });

    test('parseBirthday parses valid DD/MM/YYYY and ISO YYYY-MM-DD dates', () {
      expect(parseBirthday('05/03/1995'), DateTime(1995, 3, 5));
      expect(parseBirthday(' 29/02/2020 '), DateTime(2020, 2, 29));
      expect(parseBirthday('1995-03-05'), DateTime(1995, 3, 5));
      expect(parseBirthday('2020-02-29'), DateTime(2020, 2, 29));
    });

    test('parseBirthday rejects invalid calendar dates and formats', () {
      expect(parseBirthday(''), isNull);
      expect(parseBirthday('   '), isNull);
      expect(parseBirthday('31/02/2020'), isNull);
      expect(parseBirthday('29/02/2019'), isNull);
      expect(parseBirthday('32/01/2020'), isNull);
      expect(parseBirthday('00/01/2020'), isNull);
      expect(parseBirthday('01/13/2020'), isNull);
      expect(parseBirthday('2020-02-31'), isNull);
      expect(parseBirthday('1995/03/05'), isNull);
      expect(parseBirthday('not-a-date'), isNull);
    });

    test('AppUser.copyWith updates fields while preserving read-only login', () {
      final original = AppUser(
        id: 'u1',
        login: 'alice',
        password: 'old',
        address: '1 rue A',
        postalCode: '75001',
        city: 'Paris',
        birthday: DateTime(1995, 3, 5),
      );

      final updated = original.copyWith(
        password: 'new',
        address: '2 rue B',
        postalCode: '69001',
        city: 'Lyon',
        birthday: DateTime(1996, 4, 6),
      );

      expect(updated.id, 'u1');
      expect(updated.login, 'alice');
      expect(updated.password, 'new');
      expect(updated.address, '2 rue B');
      expect(updated.postalCode, '69001');
      expect(updated.city, 'Lyon');
      expect(updated.birthday, DateTime(1996, 4, 6));

      final cleared = updated.copyWith(clearBirthday: true);
      expect(cleared.birthday, isNull);
      expect(cleared.login, 'alice');
    });
  });
}
