import 'dart:async';

import 'package:al_qari_mobile/core/router/app_router.dart';
import 'package:al_qari_mobile/core/router/deep_link_parser.dart';
import 'package:al_qari_mobile/features/auth/presentation/providers/auth_providers.dart';
import 'package:app_links/app_links.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

/// Listens to incoming App Links, Universal Links (`NSUserActivity`), and
/// `al-qari://` custom scheme URIs and forwards auth links to `/auth/verify?token=...`.
///
/// Combines both [AppLinks.getInitialLink] and [AppLinks.uriLinkStream] with a
/// short time-window deduplication guard so:
/// - Cold-start links are never missed if the stream attaches after launch.
/// - Duplicate cold-start delivery (initial + stream) never double-verifies a
///   single-use token.
/// - Navigation always waits for the first frame so `MaterialApp.router` is ready.
class DeepLinkListener extends ConsumerStatefulWidget {
  const DeepLinkListener({required this.child, super.key});

  final Widget child;

  @override
  ConsumerState<DeepLinkListener> createState() => _DeepLinkListenerState();
}

class _DeepLinkListenerState extends ConsumerState<DeepLinkListener>
    with WidgetsBindingObserver {
  static const Duration _dedupWindow = Duration(seconds: 3);

  StreamSubscription<Uri>? _subscription;
  String? _lastHandledToken;
  DateTime? _lastHandledAt;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    unawaited(_initLinks());
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) {
      unawaited(ref.read(authSessionProvider.notifier).syncFromStorage());
    }
  }

  Future<void> _initLinks() async {
    try {
      final appLinks = AppLinks();
      _subscription = appLinks.uriLinkStream.listen((uri) {
        if (mounted) _handleUri(uri);
      }, onError: (_) {});

      final initialUri = await appLinks.getInitialLink();
      if (initialUri != null && mounted) {
        _handleUri(initialUri);
      }
    } on MissingPluginException {
      // Safe no-op in widget tests where native platform channel is absent.
    } catch (_) {
      // Ignore unexpected platform errors during cold-start deep link check.
    }
  }

  void _handleUri(Uri uri) {
    final token = DeepLinkParser.extractAuthVerifyToken(uri);
    if (token == null) return;

    final now = DateTime.now();
    if (token == _lastHandledToken &&
        _lastHandledAt != null &&
        now.difference(_lastHandledAt!) < _dedupWindow) {
      return;
    }

    final target = DeepLinkParser.resolveRoute(uri);
    if (target == null) return;

    _lastHandledToken = token;
    _lastHandledAt = now;

    // Defer until after the current frame so MaterialApp.router is mounted on cold start.
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      ref.read(goRouterProvider).go(target);
    });
    WidgetsBinding.instance.ensureVisualUpdate();
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    unawaited(_subscription?.cancel());
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => widget.child;
}
