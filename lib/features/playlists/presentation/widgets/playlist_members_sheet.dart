import 'package:al_qari_mobile/core/error/app_failure.dart';
import 'package:al_qari_mobile/core/l10n/l10n_extension.dart';
import 'package:al_qari_mobile/core/theme/app_theme.dart';
import 'package:al_qari_mobile/core/widgets/user_avatar.dart';
import 'package:al_qari_mobile/features/playlists/domain/entities/playlist_entities.dart';
import 'package:al_qari_mobile/features/playlists/presentation/providers/playlist_providers.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

/// Full-width BottomSheet displaying playlist collaborators with owner removal controls.
class PlaylistMembersSheet extends ConsumerWidget {
  const PlaylistMembersSheet({
    required this.playlistId,
    required this.canManageMembers,
    this.owner,
    super.key,
  });

  final String playlistId;
  final bool canManageMembers;
  final PlaylistOwner? owner;

  static Future<void> show(
    BuildContext context, {
    required String playlistId,
    required bool canManageMembers,
    PlaylistOwner? owner,
  }) {
    final screenWidth = MediaQuery.sizeOf(context).width;
    return showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      showDragHandle: true,
      constraints: BoxConstraints(minWidth: screenWidth),
      builder: (_) => PlaylistMembersSheet(
        playlistId: playlistId,
        canManageMembers: canManageMembers,
        owner: owner,
      ),
    );
  }

  Widget _buildMemberTile(
    BuildContext context,
    WidgetRef ref, {
    required PlaylistMemberEntity member,
  }) {
    final l10n = context.l10n;
    final colors = context.appColors;
    final roleLabel = switch (member.role) {
      PlaylistRole.owner => l10n.playlistRoleOwner,
      PlaylistRole.editor => l10n.playlistRoleEditor,
      PlaylistRole.viewer => l10n.playlistRoleViewer,
    };
    final displayName = (member.user?.username.isNotEmpty ?? false)
        ? member.user!.username
        : (member.resolvedUserId.isNotEmpty
              ? member.resolvedUserId
              : roleLabel);
    final canRemove =
        canManageMembers &&
        member.role != PlaylistRole.owner &&
        member.resolvedUserId.isNotEmpty;

    return ListTile(
      contentPadding: EdgeInsets.zero,
      leading: UserAvatar(
        initial: member.user?.initial ?? 'U',
        avatarUrl: member.user?.avatarUrl,
        radius: 20,
      ),
      title: Text(displayName, style: TextStyle(color: colors.textHeading)),
      subtitle: Text(
        roleLabel,
        style: TextStyle(color: colors.textMuted, fontSize: 12),
      ),
      trailing: canRemove
          ? IconButton(
              tooltip: l10n.commonDelete,
              icon: Icon(Icons.person_remove_outlined, color: colors.accentRed),
              onPressed: () async {
                final result = await ref
                    .read(playlistActionsControllerProvider.notifier)
                    .removeMember(
                      playlistId: playlistId,
                      targetUserId: member.resolvedUserId,
                    );
                if (!context.mounted) return;
                if (result case FailureResult(:final failure)) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(content: Text(failure.toLocalizedMessage(l10n))),
                  );
                }
              },
            )
          : null,
    );
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final colors = context.appColors;
    final membersAsync = ref.watch(playlistMembersProvider(playlistId));
    final maxHeight = MediaQuery.sizeOf(context).height * 0.7;
    final ownerMember = owner == null
        ? null
        : PlaylistMemberEntity(
            playlistId: playlistId,
            userId: owner!.id,
            role: PlaylistRole.owner,
            user: owner,
          );

    return SizedBox(
      width: double.infinity,
      child: ConstrainedBox(
        constraints: BoxConstraints(maxHeight: maxHeight),
        child: Padding(
          padding: const EdgeInsets.fromLTRB(20, 4, 20, 24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(
                l10n.playlistMembersTitle,
                style: Theme.of(context).textTheme.titleLarge?.copyWith(
                  color: colors.textHeading,
                  fontWeight: FontWeight.w700,
                ),
              ),
              const SizedBox(height: 14),
              membersAsync.when(
                loading: () => const Center(
                  child: Padding(
                    padding: EdgeInsets.all(24),
                    child: CircularProgressIndicator(),
                  ),
                ),
                error: (err, _) => Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    if (ownerMember != null) ...[
                      _buildMemberTile(context, ref, member: ownerMember),
                      const Divider(height: 1),
                      const SizedBox(height: 12),
                    ],
                    Text(
                      err is AppFailure
                          ? err.toLocalizedMessage(l10n)
                          : l10n.errorUnknown,
                      style: TextStyle(color: colors.accentRed),
                    ),
                    const SizedBox(height: 12),
                    Align(
                      alignment: Alignment.centerLeft,
                      child: OutlinedButton.icon(
                        onPressed: () =>
                            ref.invalidate(playlistMembersProvider(playlistId)),
                        icon: const Icon(Icons.refresh_rounded, size: 18),
                        label: Text(l10n.commonRetry),
                      ),
                    ),
                  ],
                ),
                data: (members) {
                  final hasOwnerRow =
                      ownerMember != null &&
                      members.any(
                        (m) =>
                            m.role == PlaylistRole.owner ||
                            (m.resolvedUserId.isNotEmpty &&
                                m.resolvedUserId == ownerMember.resolvedUserId),
                      );
                  final displayMembers = <PlaylistMemberEntity>[
                    if (ownerMember != null && !hasOwnerRow) ownerMember,
                    ...members,
                  ];
                  if (displayMembers.isEmpty) {
                    return Padding(
                      padding: const EdgeInsets.symmetric(vertical: 20),
                      child: Text(
                        l10n.playlistMembersEmpty,
                        style: TextStyle(color: colors.textMuted),
                      ),
                    );
                  }
                  return Flexible(
                    child: ListView.separated(
                      shrinkWrap: true,
                      itemCount: displayMembers.length,
                      separatorBuilder: (_, _) => const Divider(height: 1),
                      itemBuilder: (context, index) => _buildMemberTile(
                        context,
                        ref,
                        member: displayMembers[index],
                      ),
                    ),
                  );
                },
              ),
            ],
          ),
        ),
      ),
    );
  }
}
