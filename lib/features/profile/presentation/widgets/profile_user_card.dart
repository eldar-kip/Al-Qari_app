import 'package:al_qari_mobile/core/l10n/l10n_extension.dart';
import 'package:al_qari_mobile/core/theme/app_theme.dart';
import 'package:al_qari_mobile/core/widgets/user_avatar.dart';
import 'package:al_qari_mobile/features/auth/domain/entities/auth_session.dart';
import 'package:al_qari_mobile/features/profile/domain/entities/user_profile.dart';
import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';

/// Displays user identity, inline username editor, avatar picker trigger, and details.
class ProfileUserCard extends StatefulWidget {
  const ProfileUserCard({
    required this.profile,
    required this.isOwnProfile,
    required this.isUploadingAvatar,
    required this.isSavingUsername,
    required this.onPickAvatar,
    required this.onSaveUsername,
    this.usernameError,
    super.key,
  });

  final UserProfile profile;
  final bool isOwnProfile;
  final bool isUploadingAvatar;
  final bool isSavingUsername;
  final String? usernameError;
  final VoidCallback onPickAvatar;
  final Future<bool> Function(String newUsername) onSaveUsername;

  @override
  State<ProfileUserCard> createState() => _ProfileUserCardState();
}

class _ProfileUserCardState extends State<ProfileUserCard> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _usernameController;
  bool _isEditing = false;

  @override
  void initState() {
    super.initState();
    _usernameController = TextEditingController(text: widget.profile.username);
  }

  @override
  void didUpdateWidget(covariant ProfileUserCard oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.profile.username != widget.profile.username && !_isEditing) {
      _usernameController.text = widget.profile.username;
    }
  }

  @override
  void dispose() {
    _usernameController.dispose();
    super.dispose();
  }

  Future<void> _submitUsername() async {
    if (!(_formKey.currentState?.validate() ?? false)) return;
    final ok = await widget.onSaveUsername(_usernameController.text.trim());
    if (ok && mounted) {
      setState(() => _isEditing = false);
    }
  }

  String _roleLabel(BuildContext context, UserRole role) {
    final l10n = context.l10n;
    return switch (role) {
      UserRole.user => l10n.roleUser,
      UserRole.premium => l10n.rolePremium,
      UserRole.moderator => l10n.roleModerator,
      UserRole.admin => l10n.roleAdmin,
    };
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final colors = context.appColors;
    final primary = Theme.of(context).colorScheme.primary;
    final joinedStr = DateFormat.yMMMd(
      Localizations.localeOf(context).languageCode,
    ).format(widget.profile.createdAt.toLocal());

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              children: [
                Stack(
                  children: [
                    UserAvatar(
                      initial: widget.profile.avatarInitial,
                      avatarUrl: widget.profile.avatarUrl,
                      radius: 36,
                      isUploading: widget.isUploadingAvatar,
                    ),
                    if (widget.isOwnProfile)
                      Positioned(
                        right: 0,
                        bottom: 0,
                        child: Material(
                          color: primary,
                          shape: const CircleBorder(),
                          child: InkWell(
                            customBorder: const CircleBorder(),
                            onTap: widget.isUploadingAvatar
                                ? null
                                : widget.onPickAvatar,
                            child: Padding(
                              padding: const EdgeInsets.all(6),
                              child: Icon(
                                Icons.camera_alt_outlined,
                                size: 16,
                                color: Theme.of(context).colorScheme.onPrimary,
                              ),
                            ),
                          ),
                        ),
                      ),
                  ],
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        widget.profile.username,
                        style: Theme.of(context).textTheme.titleLarge?.copyWith(
                          color: colors.textHeading,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      const SizedBox(height: 6),
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 10,
                          vertical: 4,
                        ),
                        decoration: BoxDecoration(
                          color: primary.withValues(alpha: 0.14),
                          borderRadius: BorderRadius.circular(8),
                          border: Border.all(
                            color: primary.withValues(alpha: 0.35),
                          ),
                        ),
                        child: Text(
                          _roleLabel(context, widget.profile.role),
                          style: TextStyle(
                            color: primary,
                            fontSize: 12,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                if (widget.isOwnProfile && !_isEditing)
                  IconButton(
                    tooltip: l10n.commonEdit,
                    onPressed: () {
                      _usernameController.text = widget.profile.username;
                      setState(() => _isEditing = true);
                    },
                    icon: const Icon(Icons.edit_outlined),
                  ),
              ],
            ),
            if (_isEditing) ...[
              const SizedBox(height: 16),
              Form(
                key: _formKey,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    TextFormField(
                      controller: _usernameController,
                      maxLength: 24,
                      enabled: !widget.isSavingUsername,
                      decoration: InputDecoration(
                        labelText: l10n.profileUsername,
                        hintText: l10n.profileUsernameHint,
                        errorText: widget.usernameError,
                      ),
                      validator: (value) {
                        if (value == null ||
                            !ProfileValidators.isValidUsername(value)) {
                          return l10n.profileUsernameInvalid;
                        }
                        return null;
                      },
                    ),
                    const SizedBox(height: 8),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.end,
                      children: [
                        TextButton(
                          onPressed: widget.isSavingUsername
                              ? null
                              : () => setState(() => _isEditing = false),
                          child: Text(l10n.commonCancel),
                        ),
                        const SizedBox(width: 8),
                        FilledButton(
                          onPressed: widget.isSavingUsername
                              ? null
                              : _submitUsername,
                          child: widget.isSavingUsername
                              ? const SizedBox(
                                  width: 16,
                                  height: 16,
                                  child: CircularProgressIndicator(
                                    strokeWidth: 2,
                                  ),
                                )
                              : Text(l10n.commonSave),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ],
            const Divider(height: 28),
            if (widget.profile.email != null) ...[
              _InfoRow(
                label: l10n.profileEmail,
                value: widget.profile.email!,
                icon: Icons.email_outlined,
              ),
              const SizedBox(height: 12),
            ],
            _InfoRow(
              label: l10n.profileUserId,
              value: widget.profile.id,
              icon: Icons.fingerprint_rounded,
            ),
            const SizedBox(height: 12),
            _InfoRow(
              label: l10n.profileJoined,
              value: joinedStr,
              icon: Icons.calendar_today_outlined,
            ),
          ],
        ),
      ),
    );
  }
}

class _InfoRow extends StatelessWidget {
  const _InfoRow({
    required this.label,
    required this.value,
    required this.icon,
  });

  final String label;
  final String value;
  final IconData icon;

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;

    return Row(
      children: [
        Icon(icon, size: 18, color: colors.textMuted),
        const SizedBox(width: 10),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                label,
                style: TextStyle(color: colors.textMuted, fontSize: 12),
              ),
              const SizedBox(height: 2),
              Text(
                value,
                style: TextStyle(
                  color: colors.textBase,
                  fontSize: 14,
                  fontWeight: FontWeight.w500,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}
