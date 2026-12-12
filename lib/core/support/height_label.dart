import '../../l10n/generated/app_localizations.dart';

/// Heights are stored as 5'9" and shown as "5 ft 9 in" / "5 فٹ 9 انچ".
/// Anything else (an old free-text height) is shown as it was typed.
String heightLabel(AppLocalizations l10n, String? value) {
  if (value == null) return '';
  final m = RegExp(r'''^(\d+)'(\d+)"$''').firstMatch(value.trim());
  return m == null ? value : l10n.walkInHeightFeetInches(m.group(1)!, m.group(2)!);
}
