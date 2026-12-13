import 'package:flutter_test/flutter_test.dart';
import 'package:washnow/core/validators.dart';

void main() {
  group('Validators White-box Tests', () {
    test('Philippine Mobile Number Validator', () {
      // Valid Philippine 11-digit numbers starting with 09
      expect(Validators.mobile('09171234567'), isNull);
      expect(Validators.mobile('09189876543'), isNull);
      expect(Validators.mobile('09991234567'), isNull);

      // Invalid formats
      expect(Validators.mobile(''), isNotNull);
      expect(Validators.mobile(null), isNotNull);
      expect(Validators.mobile('08171234567'), isNotNull); // Doesn't start with 09
      expect(Validators.mobile('+639171234567'), isNotNull); // Has country code prefix instead of 09
      expect(Validators.mobile('0917123456'), isNotNull); // Only 10 digits
      expect(Validators.mobile('091712345678'), isNotNull); // 12 digits
      expect(Validators.mobile('0917123456a'), isNotNull); // Contains non-digit
    });

    test('Email Validator', () {
      // Valid emails
      expect(Validators.email('customer@example.com'), isNull);
      expect(Validators.email('admin@dc.ph'), isNull);
      expect(Validators.email('maria.santos@gmail.com'), isNull);

      // Invalid emails
      expect(Validators.email(''), isNotNull);
      expect(Validators.email(null), isNotNull);
      expect(Validators.email('plainaddress'), isNotNull);
      expect(Validators.email('missingatsign.com'), isNotNull);
      expect(Validators.email('user@domain'), isNotNull);
    });

    test('Password Validator', () {
      // Valid passwords (>= 8 characters)
      expect(Validators.password('Password123'), isNull);
      expect(Validators.password('12345678'), isNull);
      expect(Validators.password('longpassword123'), isNull);

      // Invalid passwords (< 8 characters)
      expect(Validators.password(''), isNotNull);
      expect(Validators.password(null), isNotNull);
      expect(Validators.password('short'), isNotNull);
      expect(Validators.password('1234567'), isNotNull);
    });

    test('Confirm Password Validator', () {
      final validator = Validators.confirmPassword('SecretPass123');
      expect(validator('SecretPass123'), isNull);
      expect(validator('DifferentPass'), isNotNull);
      expect(validator(''), isNotNull);
      expect(validator(null), isNotNull);
    });

    test('Positive Number Validator', () {
      expect(Validators.positiveNumber('5'), isNull);
      expect(Validators.positiveNumber('3.5'), isNull);
      expect(Validators.positiveNumber('0.5'), isNull);

      expect(Validators.positiveNumber('0'), isNotNull);
      expect(Validators.positiveNumber('-2'), isNotNull);
      expect(Validators.positiveNumber('abc'), isNotNull);
      expect(Validators.positiveNumber(''), isNotNull);
      expect(Validators.positiveNumber(null), isNotNull);
    });
  });
}
