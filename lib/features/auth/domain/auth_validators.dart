import 'package:al_qari_mobile/core/router/deep_link_parser.dart';

/// Pure validation and parsing helpers for email & magic-link inputs.
abstract final class AuthValidators {
  static final RegExp _emailRegex = RegExp(
    r'^[a-zA-Z0-9._%+-]+@[a-zA-Z0-9.-]+\.[a-zA-Z]{2,}$',
  );

  static bool isValidEmail(String input) => _emailRegex.hasMatch(input.trim());

  /// Extracts a magic-link token from either a raw token string or a full URL
  /// (e.g. `https://al-qari.ru/auth/verify?token=<uuid>` or `al-qari://auth/verify?token=<uuid>`).
  static String? extractMagicToken(String rawInput) {
    final trimmed = rawInput.trim();
    if (trimmed.isEmpty) return null;

    final uri = Uri.tryParse(trimmed);
    if (uri != null && uri.hasScheme) {
      final parsed = DeepLinkParser.extractAuthVerifyToken(uri);
      if (parsed != null) return parsed;
      final queryToken = uri.queryParameters['token']?.trim();
      if (queryToken != null && queryToken.isNotEmpty) {
        return queryToken;
      }
      return null;
    }

    // Reject whitespace inside raw tokens.
    if (RegExp(r'\s').hasMatch(trimmed)) {
      return null;
    }
    return trimmed;
  }
}
