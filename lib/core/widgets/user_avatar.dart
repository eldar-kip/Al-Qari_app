import 'package:al_qari_mobile/core/theme/app_theme.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:material_ui/material_ui.dart';

/// Reusable circular user avatar with cached network image and fallback initial.
class UserAvatar extends StatelessWidget {
  const UserAvatar({
    required this.initial,
    this.avatarUrl,
    this.radius = 24,
    this.isUploading = false,
    super.key,
  });

  final String initial;
  final String? avatarUrl;
  final double radius;
  final bool isUploading;

  @override
  Widget build(BuildContext context) {
    final primary = Theme.of(context).colorScheme.primary;
    final colors = context.appColors;
    final hasImage = avatarUrl != null && avatarUrl!.trim().isNotEmpty;

    return Stack(
      alignment: Alignment.center,
      children: [
        CircleAvatar(
          radius: radius,
          backgroundColor: primary.withValues(alpha: 0.16),
          backgroundImage: hasImage
              ? CachedNetworkImageProvider(avatarUrl!)
              : null,
          child: hasImage
              ? null
              : Text(
                  initial,
                  style: TextStyle(
                    color: primary,
                    fontSize: radius * 0.78,
                    fontWeight: FontWeight.w700,
                  ),
                ),
        ),
        if (isUploading)
          Container(
            width: radius * 2,
            height: radius * 2,
            decoration: BoxDecoration(
              color: colors.surfaceColor.withValues(alpha: 0.72),
              shape: BoxShape.circle,
            ),
            child: const Center(
              child: SizedBox(
                width: 22,
                height: 22,
                child: CircularProgressIndicator(strokeWidth: 2.2),
              ),
            ),
          ),
      ],
    );
  }
}
