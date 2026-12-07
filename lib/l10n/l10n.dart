import 'package:flutter/widgets.dart';

import 'gen/app_localizations.dart';

export 'gen/app_localizations.dart';

/// Short access to the translated texts and the active locale.
///
/// ```dart
/// Text(context.l10n.commonSave)
/// DateFormat.yMMMd(context.localeName).format(date)
/// ```
extension AppLocalizationsContext on BuildContext {
  AppLocalizations get l10n => AppLocalizations.of(this);

  /// The active locale as an intl locale name, for example `en` or `vi`.
  String get localeName => Localizations.localeOf(this).toString();
}
