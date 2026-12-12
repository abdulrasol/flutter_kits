/// A city or province name in the languages the Capsula apps show.
class City {
  /// Creates a city.
  const City({required this.nameAr, required this.nameEn, this.nameKu, this.slug});

  /// The name in Arabic.
  final String nameAr;

  /// The name in English.
  final String nameEn;

  /// Kurdish (Sorani) name, when the data has one.
  final String? nameKu;

  /// Stable lowercase key the Capsula backend uses for the city (`baghdad`, `mosul`).
  /// It is not always the English name (`dyala`, `thiqar`, `mosul` for Nineveh).
  /// Null for a city the backend does not list yet (Halabja).
  final String? slug;

  /// The name for a language code (`ar`, `en`, `ku`); falls back to English.
  String name(String languageCode) => switch (languageCode) {
    'ar' => nameAr,
    'ku' => nameKu ?? nameEn,
    _ => nameEn,
  };

  @override
  bool operator ==(Object other) => other is City && other.nameEn == nameEn && other.nameAr == nameAr && other.nameKu == nameKu && other.slug == slug;

  @override
  int get hashCode => Object.hash(nameEn, nameAr, nameKu, slug);

  @override
  String toString() => 'City($nameEn)';
}
