import 'package:al_qari_mobile/core/error/app_failure.dart';
import 'package:al_qari_mobile/core/l10n/l10n_extension.dart';
import 'package:al_qari_mobile/core/theme/app_theme.dart';
import 'package:al_qari_mobile/core/widgets/user_avatar.dart';
import 'package:al_qari_mobile/features/playlists/domain/entities/playlist_entities.dart';
import 'package:al_qari_mobile/features/playlists/presentation/providers/playlist_providers.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

/// BottomSheet displaying playlist collaborators with owner removal controls.
class PlaylistMembersSheet extends ConsumerWidget {
  const PlaylistMembersSheet({
    required this.playlistId,
    required this.canManageMembers,
    super.key,
  });

  final String playlistId;
  final bool canManageMembers;

  static Future<void> show(
    BuildContext context, {
    required String playlistId,
    required bool canManageMembers,
  }) {
    return showModalBottomSheet<void>(
      context: context,
      useSafeArea: true,
      showDragHandle: true,
      builder: (_) => PlaylistMembersSheet(
        playlistId: playlistId,
        canManageMembers: canManageMembers,
      ),
    );
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final colors = context.appColors;
    final membersAsync = ref.watch(playlistMembersProvider(playlistId));

    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 4, 20, 24),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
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
            error: (err, _) => Padding(
              padding: const EdgeInsets.all(16),
              child: Text(
                err is AppFailure
                    ? err.toLocalizedMessage(l10n)
                    : l10n.errorUnknown,
                style: TextStyle(color: colors.accentRed),
              ),
            ),
            data: (members) {
              if (members.isEmpty) {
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
                  itemCount: members.length,
                  separatorBuilder: (_, _) => const Divider(height: 1),
                  itemBuilder: (context, index) {
                    final member = members[index];
                    final roleLabel = switch (member.role) {
                      PlaylistRole.owner => l10n.playlistRoleOwner,
                      PlaylistRole.editor => l10n.playlistRoleEditor,
                      PlaylistRole.viewer => l10n.playlistRoleViewer,
                    };
                    return ListTile(
                      contentPadding: EdgeInsets.zero,
                      leading: UserAvatar(
                        initial: member.user?.initial ?? 'U',
                        avatarUrl: member.user?.avatarUrl,
                        radius: 20,
                      ),
                      title: Text(
                        member.user?.username ?? member.resolvedUserId,
                        style: TextStyle(color: colors.textHeading),
                      ),
                      subtitle: Text(
                        roleLabel,
                        style: TextStyle(color: colors.textMuted, fontSize: 12),
                      ),
                      trailing:
                          canManageMembers && member.resolvedUserId.isNotEmpty
                          ? IconButton(
                              tooltip: l10n.commonDelete,
                              icon: Icon(
                                Icons.person_remove_outlined,
                                color: colors.accentRed,
                              ),
                              onPressed: () async {
                                await ref
                                    .read(
                                      playlistActionsControllerProvider
                                          .notifier,
                                    )
                                    .removeMember(
                                      playlistId: playlistId,
                                      targetUserId: member.resolvedUserId,
                                    );
                              },
                            )
                          : null,
                    );
                  },
                ),
              );
            },
          ),
        ],
      ),
    );
  }
}
