import 'package:al_qari_mobile/core/router/deep_link_parser.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('DeepLinkParser', () {
    test('extracts token from HTTPS /auth/verify App Link', () {
      final uri = Uri.parse(
        'https://al-qari.ru/auth/verify?token=550e8400-e29b-41d4-a716-446655440000',
      );
      expect(
        DeepLinkParser.extractAuthVerifyToken(uri),
        '550e8400-e29b-41d4-a716-446655440000',
      );
      expect(
        DeepLinkParser.resolveRoute(uri),
        '/auth/verify?token=550e8400-e29b-41d4-a716-446655440000',
      );
    });

    test('extracts token from HTTPS /register alias with trailing slash', () {
      final uri = Uri.parse(
        'https://www.al-qari.ru/register/?token=reg-456&utm_source=mail',
      );
      expect(DeepLinkParser.extractAuthVerifyToken(uri), 'reg-456');
      expect(DeepLinkParser.resolveRoute(uri), '/auth/verify?token=reg-456');
    });

    test('extracts token from hash fragment and path-segment forms', () {
      final hashUri = Uri.parse(
        'https://al-qari.ru/#/auth/verify?Token=hash-tok-1',
      );
      final pathUri = Uri.parse('https://al-qari.ru/auth/verify/path-tok-2');

      expect(DeepLinkParser.extractAuthVerifyToken(hashUri), 'hash-tok-1');
      expect(DeepLinkParser.extractAuthVerifyToken(pathUri), 'path-tok-2');
    });

    test(
      'extracts token from custom al-qari:// scheme variants (2 or 3 slashes)',
      () {
        final verifyUri = Uri.parse('al-qari://auth/verify?token=custom-1');
        final tripleSlash = Uri.parse('al-qari:///auth/verify?token=custom-2');
        final shortVerify = Uri.parse('al-qari://verify?token=custom-3');
        final registerUri = Uri.parse('al-qari://register?token=custom-4');

        expect(DeepLinkParser.extractAuthVerifyToken(verifyUri), 'custom-1');
        expect(DeepLinkParser.extractAuthVerifyToken(tripleSlash), 'custom-2');
        expect(DeepLinkParser.extractAuthVerifyToken(shortVerify), 'custom-3');
        expect(DeepLinkParser.extractAuthVerifyToken(registerUri), 'custom-4');
      },
    );

    test('unwraps Outlook Safe Links wrapping HTTPS magic link', () {
      final safeLink = Uri.parse(
        'https://eur01.safelinks.protection.outlook.com/?url='
        'https%3A%2F%2Fal-qari.ru%2Fauth%2Fverify%3Ftoken%3Dsafe-789&data=test',
      );
      expect(DeepLinkParser.extractAuthVerifyToken(safeLink), 'safe-789');
      expect(
        DeepLinkParser.resolveRoute(safeLink),
        '/auth/verify?token=safe-789',
      );
    });

    test('returns null for missing token or unrelated path', () {
      expect(
        DeepLinkParser.extractAuthVerifyToken(
          Uri.parse('https://al-qari.ru/auth/verify'),
        ),
        isNull,
      );
      expect(
        DeepLinkParser.extractAuthVerifyToken(
          Uri.parse('https://al-qari.ru/auth/verify?token=%20%20'),
        ),
        isNull,
      );
      expect(
        DeepLinkParser.resolveRoute(
          Uri.parse('https://al-qari.ru/quran/1?token=ignored'),
        ),
        isNull,
      );
    });
  });
}
