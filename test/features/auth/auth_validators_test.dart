import 'package:al_qari_mobile/features/auth/domain/auth_validators.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('AuthValidators.isValidEmail', () {
    test('accepts standard emails', () {
      expect(AuthValidators.isValidEmail('user@alqari.app'), isTrue);
      expect(AuthValidators.isValidEmail(' first.last+tag@mail.ru '), isTrue);
    });

    test('rejects invalid emails', () {
      expect(AuthValidators.isValidEmail(''), isFalse);
      expect(AuthValidators.isValidEmail('no-at-symbol.com'), isFalse);
      expect(AuthValidators.isValidEmail('user@domain'), isFalse);
    });
  });

  group('AuthValidators.extractMagicToken', () {
    test('extracts token from https magic link URL', () {
      const url = 'https://alqari.example/auth/verify?token=abc-123-uuid';
      expect(AuthValidators.extractMagicToken(url), 'abc-123-uuid');
    });

    test('extracts token from custom al-qari scheme URL', () {
      const url = 'al-qari://auth/verify?token=xyz-987';
      expect(AuthValidators.extractMagicToken(url), 'xyz-987');
    });

    test('accepts raw token string', () {
      expect(
        AuthValidators.extractMagicToken(
          '  550e8400-e29b-41d4-a716-446655440000  ',
        ),
        '550e8400-e29b-41d4-a716-446655440000',
      );
    });

    test(
      'rejects URL without token parameter or whitespace-containing input',
      () {
        expect(
          AuthValidators.extractMagicToken(
            'https://alqari.example/auth/verify',
          ),
          isNull,
        );
        expect(
          AuthValidators.extractMagicToken('invalid token spaces'),
          isNull,
        );
        expect(AuthValidators.extractMagicToken('   '), isNull);
      },
    );
  });
}
