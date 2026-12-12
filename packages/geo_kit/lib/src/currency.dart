/// A currency: ISO code, symbol and the names to show.
class Currency {
  /// Creates a currency.
  const Currency({required this.code, required this.symbol, required this.nameAr, required this.nameEn});

  /// ISO 4217, e.g. `IQD`.
  final String code;

  /// What to print next to an amount: `د.ع`, `ر.س`, `€`, `AFN`. Arab-market currencies carry their local
  /// abbreviation; the rest carry the CLDR symbol, which is the ISO code when the currency has no short symbol.
  final String symbol;

  /// The name in Arabic, e.g. `دينار عراقي`.
  final String nameAr;

  /// The name in English, e.g. `Iraqi Dinar`.
  final String nameEn;

  @override
  bool operator ==(Object other) => other is Currency && other.code == code;

  @override
  int get hashCode => code.hashCode;

  @override
  String toString() => 'Currency($code)';
}
