import 'package:flutter_test/flutter_test.dart';
import 'package:totalx/core/utils/validators.dart';

void main() {
  group('Validators', () {
    test('validateName rejects empty and accepts non-empty names', () {
      expect(Validators.validateName(null), isNotNull);
      expect(Validators.validateName('   '), isNotNull);
      expect(Validators.validateName('Martin'), isNull);
    });

    test('validateAge rejects invalid ages and accepts 1..120', () {
      expect(Validators.validateAge('0'), isNotNull);
      expect(Validators.validateAge('121'), isNotNull);
      expect(Validators.validateAge('abc'), isNotNull);
      expect(Validators.validateAge('25'), isNull);
    });

    test('validatePhone rejects empty or short numbers', () {
      expect(Validators.validatePhone(null), isNotNull);
      expect(Validators.validatePhone(''), isNotNull);
      expect(Validators.validatePhone('123456'), isNotNull);
    });

    test('validatePhone accepts 7+ digit numbers', () {
      expect(Validators.validatePhone('9876543210'), isNull);
      expect(Validators.validatePhone('1234567'), isNull);
    });

    test('isValidOtp and validateOtp validate exact numeric length', () {
      expect(Validators.isValidOtp('123456'), isTrue);
      expect(Validators.isValidOtp('12345'), isFalse);
      expect(Validators.isValidOtp('12a456'), isFalse);
      expect(Validators.validateOtp('123456'), isNull);
      expect(Validators.validateOtp('123'), isNotNull);
    });
  });
}
