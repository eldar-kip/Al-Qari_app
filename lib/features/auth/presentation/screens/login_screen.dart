import 'package:al_qari_mobile/core/l10n/l10n_extension.dart';
import 'package:al_qari_mobile/core/router/app_routes.dart';
import 'package:al_qari_mobile/core/theme/app_settings_provider.dart';
import 'package:al_qari_mobile/core/theme/app_theme.dart';
import 'package:al_qari_mobile/core/widgets/app_gradient_background.dart';
import 'package:al_qari_mobile/features/auth/domain/auth_validators.dart';
import 'package:al_qari_mobile/features/auth/domain/entities/auth_session.dart';
import 'package:al_qari_mobile/features/auth/presentation/providers/auth_providers.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

/// Passwordless email magic-link login screen.
class LoginScreen extends ConsumerStatefulWidget {
  const LoginScreen({super.key});

  @override
  ConsumerState<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends ConsumerState<LoginScreen> {
  final _formKey = GlobalKey<FormState>();
  final _emailController = TextEditingController();

  @override
  void dispose() {
    _emailController.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (!(_formKey.currentState?.validate() ?? false)) return;
    final lang = ref.read(appLocaleProvider).languageCode;
    await ref
        .read(magicLinkRequestControllerProvider.notifier)
        .request(email: _emailController.text, lang: lang);
  }

  @override
  Widget build(BuildContext context) {
    ref.listen<AuthSession?>(authSessionProvider, (previous, next) {
      if (previous == null && next != null && context.mounted) {
        final router = GoRouter.maybeOf(context);
        router?.go(AppRoutes.home);
      }
    });

    final l10n = context.l10n;
    final colors = context.appColors;
    final state = ref.watch(magicLinkRequestControllerProvider);
    final primary = Theme.of(context).colorScheme.primary;

    return AppGradientBackground(
      child: Scaffold(
        backgroundColor: Colors.transparent,
        appBar: AppBar(
          leading: IconButton(
            tooltip: l10n.commonBack,
            icon: const Icon(Icons.arrow_back_rounded),
            onPressed: () {
              final router = GoRouter.maybeOf(context);
              if (router != null) {
                if (router.canPop()) {
                  router.pop();
                } else {
                  router.go(AppRoutes.home);
                }
              } else {
                Navigator.of(context).maybePop();
              }
            },
          ),
          title: Text(l10n.navLogin),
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
                      MagicLinkSent(:final email) => _SentConfirmationView(
                        email: email,
                        onEnterToken: () => context.push(AppRoutes.authVerify),
                        onResend: () => ref
                            .read(magicLinkRequestControllerProvider.notifier)
                            .reset(),
                      ),
                      _ => Form(
                        key: _formKey,
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            Icon(
                              Icons.mark_email_read_outlined,
                              size: 48,
                              color: primary,
                            ),
                            const SizedBox(height: 16),
                            Text(
                              l10n.loginTitle,
                              textAlign: TextAlign.center,
                              style: Theme.of(context).textTheme.headlineSmall
                                  ?.copyWith(
                                    color: colors.textHeading,
                                    fontWeight: FontWeight.w700,
                                  ),
                            ),
                            const SizedBox(height: 8),
                            Text(
                              l10n.loginSubtitle,
                              textAlign: TextAlign.center,
                              style: Theme.of(context).textTheme.bodyMedium
                                  ?.copyWith(color: colors.textMuted),
                            ),
                            const SizedBox(height: 24),
                            TextFormField(
                              controller: _emailController,
                              keyboardType: TextInputType.emailAddress,
                              autofillHints: const [AutofillHints.email],
                              textInputAction: TextInputAction.done,
                              enabled: state is! MagicLinkSending,
                              onFieldSubmitted: (_) => _submit(),
                              decoration: InputDecoration(
                                labelText: l10n.loginEmailLabel,
                                hintText: l10n.loginEmailHint,
                                prefixIcon: const Icon(Icons.email_outlined),
                              ),
                              validator: (value) {
                                if (value == null ||
                                    !AuthValidators.isValidEmail(value)) {
                                  return l10n.loginEmailInvalid;
                                }
                                return null;
                              },
                            ),
                            if (state case MagicLinkError(:final failure)) ...[
                              const SizedBox(height: 12),
                              Text(
                                failure.toLocalizedMessage(l10n),
                                style: TextStyle(
                                  color: colors.accentRed,
                                  fontSize: 13,
                                ),
                              ),
                            ],
                            const SizedBox(height: 20),
                            FilledButton(
                              onPressed: state is MagicLinkSending
                                  ? null
                                  : _submit,
                              child: state is MagicLinkSending
                                  ? Row(
                                      mainAxisAlignment:
                                          MainAxisAlignment.center,
                                      children: [
                                        const SizedBox(
                                          width: 18,
                                          height: 18,
                                          child: CircularProgressIndicator(
                                            strokeWidth: 2,
                                          ),
                                        ),
                                        const SizedBox(width: 10),
                                        Text(l10n.loginSending),
                                      ],
                                    )
                                  : Text(l10n.loginSendLink),
                            ),
                            const SizedBox(height: 12),
                            TextButton(
                              onPressed: () =>
                                  context.push(AppRoutes.authVerify),
                              child: Text(l10n.loginHaveToken),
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
    );
  }
}

class _SentConfirmationView extends StatelessWidget {
  const _SentConfirmationView({
    required this.email,
    required this.onEnterToken,
    required this.onResend,
  });

  final String email;
  final VoidCallback onEnterToken;
  final VoidCallback onResend;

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
          l10n.loginSuccessTitle,
          textAlign: TextAlign.center,
          style: Theme.of(context).textTheme.headlineSmall?.copyWith(
            color: colors.textHeading,
            fontWeight: FontWeight.w700,
          ),
        ),
        const SizedBox(height: 8),
        Text(
          l10n.loginSuccessSubtitle(email),
          textAlign: TextAlign.center,
          style: Theme.of(context).textTheme.bodyMedium
              ?.copyWith(color: colors.textMuted),
        ),
        const SizedBox(height: 24),
        FilledButton(onPressed: onEnterToken, child: Text(l10n.verifySubmit)),
        const SizedBox(height: 8),
        TextButton(onPressed: onResend, child: Text(l10n.loginResend)),
      ],
    );
  }
}
