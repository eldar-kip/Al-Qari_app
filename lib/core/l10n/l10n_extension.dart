import 'package:al_qari_mobile/core/error/app_failure.dart';
import 'package:al_qari_mobile/core/l10n/generated/app_localizations.dart';
import 'package:flutter/widgets.dart';

extension AppLocalizationsContext on BuildContext {
  AppLocalizations get l10n => AppLocalizations.of(this)!;
}

extension AppFailureLocalization on AppFailure {
  String toLocalizedMessage(AppLocalizations l10n) {
    return switch (this) {
      NetworkFailure(:final message) => message ?? l10n.errorNetwork,
      UnauthorizedFailure(:final message) => message ?? l10n.errorUnauthorized,
      ForbiddenFailure(:final message) => message ?? l10n.errorForbidden,
      NotFoundFailure(:final message) => message ?? l10n.errorNotFound,
      ValidationFailure(:final message) => message ?? l10n.errorUnknown,
      ServerFailure(:final message) => message ?? l10n.errorServer,
      UnknownFailure(:final message) => message ?? l10n.errorUnknown,
    };
  }
}
