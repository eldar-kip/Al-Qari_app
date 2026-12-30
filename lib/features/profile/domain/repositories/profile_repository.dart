import 'package:al_qari_mobile/core/error/app_failure.dart';
import 'package:al_qari_mobile/features/profile/domain/entities/user_profile.dart';

/// Domain contract for user profile retrieval, editing, avatar upload, and moderation.
abstract interface class ProfileRepository {
  Future<Result<UserProfile>> getUserProfile(
    String userId, {
    bool forceRefresh = false,
  });

  Future<Result<void>> updateUsername({
    required String currentUserId,
    required String username,
  });

  Future<Result<String>> uploadAvatar({
    required String currentUserId,
    required List<int> bytes,
    required String filename,
  });

  Future<Result<void>> deleteAccount(String currentUserId);

  Future<Result<void>> banUser(String targetUserId, {String? reason});

  Future<Result<void>> unbanUser(String targetUserId);
}
