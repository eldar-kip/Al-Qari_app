import 'package:al_qari_mobile/core/error/app_failure.dart';
import 'package:al_qari_mobile/core/l10n/l10n_extension.dart';
import 'package:al_qari_mobile/core/router/app_routes.dart';
import 'package:al_qari_mobile/core/theme/app_theme.dart';
import 'package:al_qari_mobile/core/widgets/app_gradient_background.dart';
import 'package:al_qari_mobile/features/auth/presentation/providers/auth_providers.dart';
import 'package:al_qari_mobile/features/profile/presentation/providers/profile_providers.dart';
import 'package:al_qari_mobile/features/profile/presentation/widgets/ban_user_dialog.dart';
import 'package:al_qari_mobile/features/profile/presentation/widgets/profile_guest_banner.dart';
import 'package:al_qari_mobile/features/profile/presentation/widgets/profile_user_card.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:image_picker/image_picker.dart';
import 'package:material_ui/material_ui.dart';

/// Displays own or another user's profile with edit, avatar upload, logout, and moderation.
class ProfileScreen extends ConsumerStatefulWidget {
  const ProfileScreen({required this.userId, super.key});

  final String userId;

  @override
  ConsumerState<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends ConsumerState<ProfileScreen> {
  final _imagePicker = ImagePicker();
  bool _isUploadingAvatar = false;
  bool _isSavingUsername = false;
  String? _usernameError;

  Future<bool> _handleSaveUsername(String newUsername) async {
    setState(() {
      _isSavingUsername = true;
      _usernameError = null;
    });

    final result = await ref
        .read(profileControllerProvider(widget.userId).notifier)
        .updateUsername(newUsername);

    if (!mounted) return false;
    setState(() => _isSavingUsername = false);

    switch (result) {
      case Success():
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(context.l10n.profileUsernameSaved)),
        );
        return true;
      case FailureResult(:final failure):
        setState(() {
          _usernameError = failure is ValidationFailure
              ? context.l10n.profileUsernameTaken
              : failure.toLocalizedMessage(context.l10n);
        });
        return false;
    }
  }

  Future<void> _handlePickAvatar() async {
    final picked = await _imagePicker.pickImage(
      source: ImageSource.gallery,
      maxWidth: 1024,
      maxHeight: 1024,
      imageQuality: 90,
    );
    if (picked == null || !mounted) return;

    setState(() => _isUploadingAvatar = true);
    final bytes = await picked.readAsBytes();
    final result = await ref
        .read(profileControllerProvider(widget.userId).notifier)
        .uploadAvatar(bytes: bytes, filename: picked.name);

    if (!mounted) return;
    setState(() => _isUploadingAvatar = false);

    switch (result) {
      case Success():
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(context.l10n.profileAvatarUpdated)),
        );
      case FailureResult(:final failure):
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(failure.toLocalizedMessage(context.l10n))),
        );
    }
  }

  Future<void> _confirmLogout() async {
    final l10n = context.l10n;
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(l10n.profileLogoutConfirmTitle),
        content: Text(l10n.profileLogoutConfirmBody),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(false),
            child: Text(l10n.commonCancel),
          ),
          FilledButton(
            onPressed: () => Navigator.of(ctx).pop(true),
            child: Text(l10n.profileLogout),
          ),
        ],
      ),
    );
    if (confirmed != true || !mounted) return;

    await ref.read(authSessionProvider.notifier).signOut();
    if (mounted) {
      context.go(AppRoutes.home);
    }
  }

  Future<void> _confirmDeleteAccount() async {
    final l10n = context.l10n;
    final colors = context.appColors;
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(l10n.profileDeleteConfirmTitle),
        content: Text(l10n.profileDeleteConfirmBody),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(false),
            child: Text(l10n.commonCancel),
          ),
          FilledButton(
            style: FilledButton.styleFrom(backgroundColor: colors.accentRed),
            onPressed: () => Navigator.of(ctx).pop(true),
            child: Text(l10n.commonDelete),
          ),
        ],
      ),
    );
    if (confirmed != true || !mounted) return;

    final result = await ref
        .read(profileControllerProvider(widget.userId).notifier)
        .deleteAccount();
    if (!mounted) return;

    switch (result) {
      case Success():
        context.go(AppRoutes.home);
      case FailureResult(:final failure):
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(failure.toLocalizedMessage(l10n))),
        );
    }
  }

  Future<void> _handleBan(String username) async {
    final reason = await showDialog<String>(
      context: context,
      builder: (_) => BanUserDialog(username: username),
    );
    if (reason == null || !mounted) return;

    final result = await ref
        .read(profileControllerProvider(widget.userId).notifier)
        .banUser(reason: reason);
    if (result case FailureResult(:final failure) when mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(failure.toLocalizedMessage(context.l10n))),
      );
    }
  }

  Future<void> _handleUnban() async {
    final result = await ref
        .read(profileControllerProvider(widget.userId).notifier)
        .unbanUser();
    if (result case FailureResult(:final failure) when mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(failure.toLocalizedMessage(context.l10n))),
      );
    }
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
    final session = ref.watch(authSessionProvider);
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
            title: Text(l10n.profileTitle),
          ),
          body: session == null
              ? const ProfileGuestBanner()
              : _buildAuthenticatedBody(
                  context,
                  session.userId,
                  session.isStaff,
                  colors,
                ),
        ),
      ),
    );
  }

  Widget _buildAuthenticatedBody(
    BuildContext context,
    String currentUserId,
    bool isCurrentUserStaff,
    AppThemeExtension colors,
  ) {
    final l10n = context.l10n;
    final profileAsync = ref.watch(profileControllerProvider(widget.userId));
    final isOwnProfile = currentUserId == widget.userId;

    return profileAsync.when(
      loading: () => const Center(child: CircularProgressIndicator()),
      error: (err, _) {
        final message = err is AppFailure
            ? err.toLocalizedMessage(l10n)
            : l10n.errorUnknown;
        return Center(
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  message,
                  textAlign: TextAlign.center,
                  style: TextStyle(color: colors.textMuted),
                ),
                const SizedBox(height: 16),
                FilledButton(
                  onPressed: () => ref
                      .read(profileControllerProvider(widget.userId).notifier)
                      .refresh(),
                  child: Text(l10n.commonRetry),
                ),
              ],
            ),
          ),
        );
      },
      data: (profile) {
        final isOwn = isOwnProfile || currentUserId == profile.id;
        return RefreshIndicator(
          onRefresh: () => ref
              .read(profileControllerProvider(widget.userId).notifier)
              .refresh(),
          child: ListView(
            padding: const EdgeInsets.all(16),
            children: [
              if (profile.isBanned) ...[
                Container(
                  padding: const EdgeInsets.all(14),
                  decoration: BoxDecoration(
                    color: colors.accentRed.withValues(alpha: 0.14),
                    borderRadius: BorderRadius.circular(14),
                    border: Border.all(
                      color: colors.accentRed.withValues(alpha: 0.4),
                    ),
                  ),
                  child: Row(
                    children: [
                      Icon(Icons.block_rounded, color: colors.accentRed),
                      const SizedBox(width: 10),
                      Expanded(
                        child: Text(
                          l10n.profileBannedBanner,
                          style: TextStyle(
                            color: colors.accentRed,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 16),
              ],
              Opacity(
                opacity: profile.isBanned ? 0.7 : 1,
                child: ProfileUserCard(
                  profile: profile,
                  isOwnProfile: isOwn && !profile.isBanned,
                  isUploadingAvatar: _isUploadingAvatar,
                  isSavingUsername: _isSavingUsername,
                  usernameError: _usernameError,
                  onPickAvatar: _handlePickAvatar,
                  onSaveUsername: _handleSaveUsername,
                ),
              ),
              const SizedBox(height: 20),
              if (isCurrentUserStaff && !isOwn) ...[
                if (profile.isBanned)
                  OutlinedButton.icon(
                    onPressed: _handleUnban,
                    icon: Icon(
                      Icons.lock_open_rounded,
                      color: colors.accentGreen,
                    ),
                    label: Text(
                      l10n.profileUnbanAction,
                      style: TextStyle(color: colors.accentGreen),
                    ),
                  )
                else
                  OutlinedButton.icon(
                    onPressed: () => _handleBan(profile.username),
                    icon: Icon(Icons.gavel_rounded, color: colors.accentRed),
                    label: Text(
                      l10n.profileBanAction,
                      style: TextStyle(color: colors.accentRed),
                    ),
                  ),
              ],
              if (isOwn) ...[
                if (!(GoRouter.maybeOf(context)?.canPop() ?? true)) ...[
                  FilledButton.icon(
                    onPressed: () => context.go(AppRoutes.home),
                    icon: const Icon(Icons.home_rounded),
                    label: Text(l10n.verifyReturnToApp),
                  ),
                  const SizedBox(height: 12),
                ],
                OutlinedButton.icon(
                  onPressed: _confirmLogout,
                  icon: Icon(Icons.logout_rounded, color: colors.accentRed),
                  label: Text(
                    l10n.profileLogout,
                    style: TextStyle(color: colors.accentRed),
                  ),
                ),
                const SizedBox(height: 10),
                TextButton(
                  onPressed: _confirmDeleteAccount,
                  child: Text(
                    l10n.profileDeleteAccount,
                    style: TextStyle(color: colors.textMuted),
                  ),
                ),
              ],
            ],
          ),
        );
      },
    );
  }
}
