import 'package:geo_kit/src/city.dart';
import 'package:geo_kit/src/currency.dart';

/// A country with its names, flag, dial code, currency and (for Iraq) provinces.
class Country {
  /// Creates a country.
  const Country({
    required this.code,
    required this.nameEn,
    required this.nameAr,
    required this.nameNative,
    required this.nativeLang,
    required this.flag,
    this.dialCode,
    this.currency,
    this.cities = const <City>[],
  });

  /// ISO 3166-1 alpha-2, e.g. `IQ`.
  final String code;

  /// The name in English.
  final String nameEn;

  /// The name in Arabic.
  final String nameAr;

  /// The name in the country's main official language, as its people write it
  /// (`Schweiz`, `日本`, `ایران`). The same text as [nameAr] / [nameEn] where
  /// that is the official language.
  final String nameNative;

  /// Language code of [nameNative] (`de`, `ja`, `fa`, ...).
  final String nativeLang;

  /// A flag emoji.
  final String flag;

  /// With the plus sign, e.g. `+964`. Null for the few regions with no calling
  /// code (Antarctica, Bouvet Island, ...). Several countries share one code
  /// (`+1`, `+44`), so it is not a key.
  final String? dialCode;

  /// The country's current legal tender (the first one when several are in use), or null for a territory with none
  /// (Antarctica). Arab countries carry their local symbol (`د.ع`); the rest carry the CLDR one.
  final Currency? currency;

  /// Provinces / cities. Only Iraq has them for now.
  final List<City> cities;

  /// The city with this backend [City.slug], or null.
  City? cityBySlug(String? slug) {
    if (slug == null) return null;
    for (final city in cities) {
      if (city.slug == slug) return city;
    }
    return null;
  }

  /// The name in the user's language: Arabic for `ar`, English otherwise.
  String name(String languageCode) => languageCode == 'ar' ? nameAr : nameEn;

  /// The user-language name to show next to [nameNative], or null when it
  /// would only repeat it (Iraq for an Arabic user).
  String? secondaryName(String languageCode) {
    final localized = name(languageCode);
    return localized == nameNative ? null : localized;
  }

  @override
  bool operator ==(Object other) => other is Country && other.code == code;

  @override
  int get hashCode => code.hashCode;

  @override
  String toString() => 'Country($code)';
}
