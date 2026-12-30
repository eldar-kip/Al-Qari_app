import 'package:al_qari_mobile/core/router/app_routes.dart';

/// Pure URI parser for incoming App Links, Universal Links, and custom `al-qari://` URIs.
abstract final class DeepLinkParser {
  /// Extracts a magic-link auth token from supported HTTPS, HTTP, or `al-qari://` URIs.
  ///
  /// Supported formats:
  /// - `https://<host>/auth/verify?token=<token>` (and trailing slash or extra query params)
  /// - `https://<host>/auth/verify/<token>`
  /// - `https://<host>/register?token=<token>` (and `/register/<token>`)
  /// - `https://<host>/#/auth/verify?token=<token>` (hash-routed links)
  /// - `al-qari://auth/verify?token=<token>`, `al-qari:///auth/verify?token=<token>`,
  ///   `al-qari://verify?token=<token>`, `al-qari://register?token=<token>`
  /// - Email redirector wrappers (e.g. Outlook Safe Links `?url=...`).
  static String? extractAuthVerifyToken(Uri uri) {
    final effectiveUri = _unwrapRedirector(uri);

    // 1. Check hash-fragment routing (e.g. https://al-qari.ru/#/auth/verify?token=...)
    if (effectiveUri.fragment.isNotEmpty) {
      final fragmentUri = Uri.tryParse(
        effectiveUri.fragment.startsWith('/')
            ? effectiveUri.fragment
            : '/${effectiveUri.fragment}',
      );
      if (fragmentUri != null) {
        final fromFragment = _extractFromNormalizedUri(
          scheme: effectiveUri.scheme.toLowerCase(),
          host: effectiveUri.host.toLowerCase(),
          path: fragmentUri.path,
          queryParameters: fragmentUri.queryParameters,
        );
        if (fromFragment != null) return fromFragment;
      }
    }

    // 2. Check standard path + query parameters.
    return _extractFromNormalizedUri(
      scheme: effectiveUri.scheme.toLowerCase(),
      host: effectiveUri.host.toLowerCase(),
      path: effectiveUri.path,
      queryParameters: effectiveUri.queryParameters,
    );
  }

  /// Resolves an incoming deep link URI into an internal `go_router` location,
  /// or returns `null` if the URI is not handled by this app.
  static String? resolveRoute(Uri uri) {
    final token = extractAuthVerifyToken(uri);
    if (token == null) return null;

    return Uri(
      path: AppRoutes.authVerify,
      queryParameters: {'token': token},
    ).toString();
  }

  static String? _extractFromNormalizedUri({
    required String scheme,
    required String host,
    required String path,
    required Map<String, String> queryParameters,
  }) {
    final normalizedPath = _normalizePath(path).toLowerCase();
    final isCustomScheme = scheme == 'al-qari';

    final queryToken = _findTokenParam(queryParameters);

    final isAuthVerifyPath =
        normalizedPath == '/auth/verify' ||
        normalizedPath.endsWith('/auth/verify') ||
        (isCustomScheme &&
            ((host == 'auth' && normalizedPath == '/verify') ||
                (host == 'verify' && normalizedPath.isEmpty)));

    final isRegisterPath =
        normalizedPath == '/register' ||
        normalizedPath.endsWith('/register') ||
        (isCustomScheme && host == 'register' && normalizedPath.isEmpty);

    if ((isAuthVerifyPath || isRegisterPath) && queryToken != null) {
      return queryToken;
    }

    // Support path-segment token form: /auth/verify/<token> or /register/<token>
    final segments = path
        .split('/')
        .where((s) => s.isNotEmpty)
        .toList(growable: false);
    if (segments.length >= 3 &&
        segments[segments.length - 3].toLowerCase() == 'auth' &&
        segments[segments.length - 2].toLowerCase() == 'verify') {
      final pathToken = Uri.decodeComponent(segments.last).trim();
      if (pathToken.isNotEmpty) return pathToken;
    }
    if (segments.length >= 2 &&
        segments[segments.length - 2].toLowerCase() == 'register') {
      final pathToken = Uri.decodeComponent(segments.last).trim();
      if (pathToken.isNotEmpty) return pathToken;
    }

    // Fallback for custom al-qari:// links carrying an explicit token parameter.
    if (isCustomScheme && queryToken != null) {
      return queryToken;
    }

    return null;
  }

  static String? _findTokenParam(Map<String, String> params) {
    for (final entry in params.entries) {
      if (entry.key.toLowerCase() == 'token') {
        final value = entry.value.trim();
        if (value.isNotEmpty) return value;
      }
    }
    return null;
  }

  static Uri _unwrapRedirector(Uri uri) {
    var current = uri;
    for (var depth = 0; depth < 3; depth++) {
      final host = current.host.toLowerCase();
      final isKnownWrapper =
          host.endsWith('safelinks.protection.outlook.com') ||
          current.queryParameters.containsKey('url');
      if (!isKnownWrapper) break;

      final wrapped =
          current.queryParameters['url'] ??
          current.queryParameters['u'] ??
          current.queryParameters['target'];
      if (wrapped == null || wrapped.trim().isEmpty) break;

      final parsed = Uri.tryParse(wrapped.trim());
      if (parsed == null || !parsed.hasScheme) break;
      current = parsed;
    }
    return current;
  }

  static String _normalizePath(String path) {
    if (path.isEmpty || path == '/') return '';
    return path.endsWith('/') ? path.substring(0, path.length - 1) : path;
  }
}
