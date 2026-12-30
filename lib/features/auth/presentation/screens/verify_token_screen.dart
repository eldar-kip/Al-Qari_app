import 'package:al_qari_mobile/core/l10n/l10n_extension.dart';
import 'package:al_qari_mobile/core/router/app_routes.dart';
import 'package:al_qari_mobile/core/theme/app_theme.dart';
import 'package:al_qari_mobile/core/widgets/app_gradient_background.dart';
import 'package:al_qari_mobile/features/auth/domain/auth_validators.dart';
import 'package:al_qari_mobile/features/auth/presentation/providers/auth_providers.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

/// Verifies a magic-link token automatically (from deep link) or via manual paste.
class VerifyTokenScreen extends ConsumerStatefulWidget {
  const VerifyTokenScreen({this.initialToken, super.key});

  final String? initialToken;

  @override
  ConsumerState<VerifyTokenScreen> createState() => _VerifyTokenScreenState();
}

class _VerifyTokenScreenState extends ConsumerState<VerifyTokenScreen> {
  final _formKey = GlobalKey<FormState>();
  final _tokenController = TextEditingController();
  String? _lastAutoVerifiedToken;

  @override
  void initState() {
    super.initState();
    _maybeAutoVerify(widget.initialToken);
  }

  @override
  void didUpdateWidget(covariant VerifyTokenScreen oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.initialToken != oldWidget.initialToken) {
      _maybeAutoVerify(widget.initialToken);
    }
  }

  void _maybeAutoVerify(String? rawToken) {
    final initial = rawToken?.trim();
    if (initial == null || initial.isEmpty) return;
    if (initial == _lastAutoVerifiedToken) return;

    _lastAutoVerifiedToken = initial;
    _tokenController.text = initial;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      ref.read(magicLinkVerifyControllerProvider.notifier).verify(initial);
    });
  }

  @override
  void dispose() {
    _tokenController.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (!(_formKey.currentState?.validate() ?? false)) return;
    final extracted = AuthValidators.extractMagicToken(_tokenController.text);
    if (extracted == null) return;
    await ref
        .read(magicLinkVerifyControllerProvider.notifier)
        .verify(extracted);
  }

  void _navigateBackOrHome(BuildContext context) {
    final router = GoRouter.maybeOf(context);
    if (router != null) {
      if (router.canPop()) {
        router.pop();
      } else {
        router.go(AppRoutes.home);
      }
      return;
    }
    Navigator.of(context).maybePop();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final colors = context.appColors;
    final primary = Theme.of(context).colorScheme.primary;
    final state = ref.watch(magicLinkVerifyControllerProvider);
    final router = GoRouter.maybeOf(context);
    final canPop = router?.canPop() ?? Navigator.of(context).canPop();

    return PopScope(
      canPop: canPop,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) {
          _navigateBackOrHome(context);
        }
      },
      child: AppGradientBackground(
        child: Scaffold(
          backgroundColor: Colors.transparent,
          appBar: AppBar(
            leading: IconButton(
              tooltip: l10n.commonBack,
              icon: const Icon(Icons.arrow_back_rounded),
              onPressed: () => _navigateBackOrHome(context),
            ),
            title: Text(l10n.verifyTitle),
          ),
          body: SafeArea(
            child: Center(
              child: SingleChildScrollView(
                padding: const EdgeInsets.all(20),
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 440),
                  child: Card(
                    child: Padding(
                      padding: const EdgeInsets.all(24),
                      child: switch (state) {
                        VerifyLoading() => Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            const CircularProgressIndicator(),
                            const SizedBox(height: 16),
                            Text(
                              l10n.verifyLoading,
                              textAlign: TextAlign.center,
                              style: Theme.of(context).textTheme.bodyMedium
                                  ?.copyWith(color: colors.textMuted),
                            ),
                          ],
                        ),
                        VerifySuccess(:final result) => _VerifySuccessView(
                          onReturnToApp: () => context.go(AppRoutes.home),
                          onOpenProfile: () =>
                              context.go('/profile/${result.userId}'),
                        ),
                        _ => Form(
                          key: _formKey,
                          child: Column(
                            mainAxisSize: MainAxisSize.min,
                            crossAxisAlignment: CrossAxisAlignment.stretch,
                            children: [
                              Icon(
                                Icons.vpn_key_outlined,
                                size: 44,
                                color: primary,
                              ),
                              const SizedBox(height: 16),
                              Text(
                                l10n.verifyTitle,
                                textAlign: TextAlign.center,
                                style: Theme.of(context).textTheme.headlineSmall
                                    ?.copyWith(
                                      color: colors.textHeading,
                                      fontWeight: FontWeight.w700,
                                    ),
                              ),
                              const SizedBox(height: 8),
                              Text(
                                l10n.verifySubtitle,
                                textAlign: TextAlign.center,
                                style: Theme.of(context).textTheme.bodyMedium
                                    ?.copyWith(color: colors.textMuted),
                              ),
                              const SizedBox(height: 20),
                              TextFormField(
                                controller: _tokenController,
                                textInputAction: TextInputAction.done,
                                onFieldSubmitted: (_) => _submit(),
                                decoration: InputDecoration(
                                  labelText: l10n.verifyTokenLabel,
                                  hintText: l10n.verifyTokenHint,
                                  prefixIcon: const Icon(Icons.link_rounded),
                                ),
                                validator: (value) {
                                  if (value == null ||
                                      AuthValidators.extractMagicToken(value) ==
                                          null) {
                                    return l10n.verifyTokenRequired;
                                  }
                                  return null;
                                },
                              ),
                              if (state case VerifyError(:final failure)) ...[
                                const SizedBox(height: 12),
                                Text(
                                  failure.message ?? l10n.verifyInvalid,
                                  style: TextStyle(
                                    color: colors.accentRed,
                                    fontSize: 13,
                                  ),
                                ),
                              ],
                              const SizedBox(height: 20),
                              FilledButton(
                                onPressed: _submit,
                                child: Text(l10n.verifySubmit),
                              ),
                              const SizedBox(height: 8),
                              TextButton(
                                onPressed: () => context.go(AppRoutes.login),
                                child: Text(l10n.verifyBackToLogin),
                              ),
                            ],
                          ),
                        ),
                      },
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _VerifySuccessView extends StatelessWidget {
  const _VerifySuccessView({
    required this.onReturnToApp,
    required this.onOpenProfile,
  });

  final VoidCallback onReturnToApp;
  final VoidCallback onOpenProfile;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final colors = context.appColors;

    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Icon(
          Icons.check_circle_outline_rounded,
          size: 56,
          color: colors.accentGreen,
        ),
        const SizedBox(height: 16),
        Text(
          l10n.verifySuccessTitle,
          textAlign: TextAlign.center,
          style: Theme.of(context).textTheme.headlineSmall?.copyWith(
            color: colors.textHeading,
            fontWeight: FontWeight.w700,
          ),
        ),
        const SizedBox(height: 8),
        Text(
          l10n.verifySuccessSubtitle,
          textAlign: TextAlign.center,
          style: Theme.of(context).textTheme.bodyMedium
              ?.copyWith(color: colors.textMuted),
        ),
        const SizedBox(height: 24),
        FilledButton.icon(
          onPressed: onReturnToApp,
          icon: const Icon(Icons.home_rounded),
          label: Text(l10n.verifyReturnToApp),
        ),
        const SizedBox(height: 10),
        OutlinedButton.icon(
          onPressed: onOpenProfile,
          icon: const Icon(Icons.person_outline_rounded),
          label: Text(l10n.verifyOpenProfile),
        ),
      ],
    );
  }
}
