import 'package:geo_kit/src/countries.g.dart';
import 'package:geo_kit/src/country.dart';
import 'package:geo_kit/src/currency.dart';

/// Lookups over the generated country list.
abstract final class Countries {
  /// All countries, English-name order.
  static const List<Country> all = kCountries;

  /// Countries a phone number can be dialed in (everything with a dial code).
  static final List<Country> dialable = List<Country>.unmodifiable(all.where((c) => c.dialCode != null));

  static final Map<String, Country> _byCode = {for (final c in all) c.code: c};

  static final Map<String, Country> _byName = _buildNameIndex();

  static Map<String, Country> _buildNameIndex() {
    final index = <String, Country>{};
    for (final c in all) {
      for (final name in [c.nameEn, c.nameAr, c.nameNative]) {
        index.putIfAbsent(_key(name), () => c);
      }
    }
    return index;
  }

  static String _key(String text) => text.trim().toLowerCase();

  /// By ISO alpha-2 code, case-insensitive. Null when unknown.
  static Country? byCode(String code) => _byCode[code.toUpperCase()];

  /// A country from free text: its ISO code (`iq`) or its English, Arabic or native name (`Iraq`, `العراق`), ignoring
  /// case and surrounding spaces. Null when nothing matches, and for empty text.
  static Country? find(String? text) {
    if (text == null) return null;
    final key = _key(text);
    if (key.isEmpty) return null;
    return _byCode[key.toUpperCase()] ?? _byName[key];
  }

  /// The currency of a country given as a code or a name (see [find]), or null when the country is unknown or has no
  /// currency.
  static Currency? currencyOf(String? text) => find(text)?.currency;

  /// Every country that uses a dial code such as `+1` (there can be many).
  static List<Country> byDialCode(String dialCode) => [
    for (final c in all)
      if (c.dialCode == dialCode) c,
  ];

  /// Iraq.
  static Country get iraq => _byCode['IQ']!;
}
