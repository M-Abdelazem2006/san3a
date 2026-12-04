import 'package:flutter_test/flutter_test.dart';
import 'package:san3a/core/utils/validators.dart';

void main() {
  group('Validators', () {
    test('validates Egyptian mobile numbers', () {
      expect(Validators.isPhone('01012345678'), isTrue);
      expect(Validators.isPhone('01198765432'), isTrue);
      expect(Validators.isPhone('01234567890'), isTrue);
      expect(Validators.isPhone('01512345678'), isTrue);
      expect(Validators.isPhone('01312345678'), isFalse);
      expect(Validators.isPhone('010123456'), isFalse);
    });

    test('validates Egyptian 14-digit National ID', () {
      expect(Validators.nationalId('29504120102345'), isNull);
      expect(Validators.nationalId('30101010101234'), isNull);
      expect(Validators.nationalId('12345678901234'), isNotNull);
      expect(Validators.nationalId('2950412'), isNotNull);
    });

    test('validates email and password strength', () {
      expect(Validators.email('customer@san3a.app'), isNull);
      expect(Validators.email('bad-email'), isNotNull);
      expect(Validators.password('Customer123'), isNull);
      expect(Validators.password('short1'), isNotNull);
      expect(Validators.password('onlyletters'), isNotNull);
    });
  });
}
