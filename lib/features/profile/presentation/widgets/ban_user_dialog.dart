import 'package:al_qari_mobile/core/l10n/l10n_extension.dart';
import 'package:al_qari_mobile/core/theme/app_theme.dart';
import 'package:material_ui/material_ui.dart';

/// Moderator dialog to ban a user with an optional moderation reason.
class BanUserDialog extends StatefulWidget {
  const BanUserDialog({required this.username, super.key});

  final String username;

  @override
  State<BanUserDialog> createState() => _BanUserDialogState();
}

class _BanUserDialogState extends State<BanUserDialog> {
  final _reasonController = TextEditingController();

  @override
  void dispose() {
    _reasonController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final colors = context.appColors;

    return AlertDialog(
      title: Text(l10n.profileBanTitle(widget.username)),
      content: TextField(
        controller: _reasonController,
        maxLines: 3,
        maxLength: 255,
        decoration: InputDecoration(
          labelText: l10n.profileBanReasonLabel,
          hintText: l10n.profileBanReasonHint,
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: Text(l10n.commonCancel),
        ),
        FilledButton(
          style: FilledButton.styleFrom(backgroundColor: colors.accentRed),
          onPressed: () =>
              Navigator.of(context).pop(_reasonController.text.trim()),
          child: Text(l10n.profileBanAction),
        ),
      ],
    );
  }
}
