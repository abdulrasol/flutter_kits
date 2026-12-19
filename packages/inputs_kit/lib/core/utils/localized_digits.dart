import 'package:flutter/widgets.dart';
import 'package:intl/intl.dart' show DateFormat;

/// The app shows Western digits (0-9) in every language, Arabic included.
/// Numbers are still routed through here, so the choice lives in one place.
String localizeDigits(String text, String languageCode) => text;

/// [text] with Arabic-Indic (٠-٩) and Persian (۰-۹) digits, the Arabic decimal
/// and thousands separators, as plain ASCII, so what a person typed on an
/// Arabic keyboard can be parsed and stored.
String westernDigits(String text) {
  final out = StringBuffer();
  for (final c in text.runes) {
    if (c >= 0x660 && c <= 0x669) {
      out.writeCharCode(0x30 + c - 0x660);
    } else if (c >= 0x6F0 && c <= 0x6F9) {
      out.writeCharCode(0x30 + c - 0x6F0);
    } else if (c == 0x66B) {
      out.write('.'); // ٫
    } else if (c == 0x66C) {
      // ٬ thousands separator: dropped
    } else {
      out.writeCharCode(c);
    }
  }
  return out.toString();
}

/// `double.tryParse` that also understands Arabic-Indic digits.
double? parseDouble(String? text) =>
    text == null ? null : double.tryParse(westernDigits(text.trim()));

/// `int.tryParse` that also understands Arabic-Indic digits.
int? parseInt(String? text) =>
    text == null ? null : int.tryParse(westernDigits(text.trim()));

/// [localizeDigits] for a value that may be free text.
String localizeNumericText(String text, String languageCode) => text;

/// Keeps `DateFormat` on Western digits for Arabic dates and times. Plain
/// `NumberFormat` already uses them for `ar`.
///
/// Call once at startup, before any date is formatted.
void useWesternNumbers() {
  DateFormat.useNativeDigitsByDefaultFor('ar', false);
}

extension LocalizedDigitsContext on BuildContext {
  /// [value] as text, with the digits the app displays.
  /// See [localizeDigits].
  String digits(Object value) =>
      localizeDigits('$value', Localizations.localeOf(this).languageCode);

  /// Like [digits], but leaves free text alone. See [localizeNumericText].
  String digitsIfNumeric(Object value) =>
      localizeNumericText('$value', Localizations.localeOf(this).languageCode);
}
