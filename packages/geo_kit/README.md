# geo_kit

A small, reusable **countries package**: pure Dart (no Flutter, no network, no dependencies). Nothing in it
knows about a particular app or server.

> العربية: مكتبة عامة للدول: الرمز، الاسم بالعربية والإنجليزية ولغة البلد، العلم، مفتاح الاتصال، **عملة لكل دولة**،
> ومحافظات العراق. نقية بلا Flutter ولا شبكة. تُنسخ البيانات من `data/countries.json` ويُولَّد منها ملف Dart.

## What you get

| Piece | What it gives |
|---|---|
| `Countries.all` | 249 countries, English-name order |
| `Countries.byCode('iq')` | a country by ISO code (any case) |
| `Countries.find('العراق')` | a country from free text: code, English, Arabic or native name |
| `Countries.currencyOf('AF')` | the country's `Currency` (`AFN`) or null |
| `Country.currency` | `code`, `symbol`, `nameAr`, `nameEn` — all countries but Antarctica |
| `Countries.dialable`, `byDialCode('+1')` | dial codes (shared codes return every country) |
| `Country.cities` | the Iraqi provinces, with the backend slugs |

## Install (path dependency)

```yaml
dependencies:
  geo_kit:
    path: ../geo_kit   # adjust to where you keep it
```

## Use

```dart
import 'package:geo_kit/geo_kit.dart';

final c = Countries.find('أفغانستان');       // Country(AF)
print(c?.currency?.code);                    // AFN
print(Countries.byCode('sa')?.currency?.symbol); // ر.س
```

## Changing the data

`data/countries.json` is the source of truth. Edit it, then:

```
python3 tool/build_countries.py                      # regenerate lib/src/countries.g.dart
python3 tool/build_countries.py --fill-currencies    # first add currencies to countries that have none
python3 tool/build_countries.py --fill-dial-codes    # same for dial codes (needs `pip install phonenumbers`)
python3 tool/build_countries.py --fill-native-names  # same for native names (needs `pip install babel`)
```

The `--fill-*` options never overwrite a value that is already in the file. `--fill-currencies` needs a **recent**
`babel` (CLDR) so that changes such as the euro in Croatia and Bulgaria are picked up.
The `.g.dart` file is generated: do not edit it by hand.

## Rules of the package

1. **No user-facing screens or localization here** — names are data; the app chooses the language.
2. **A country's currency is its current legal tender** (the first one CLDR lists). If your app prices in another
   currency, keep that choice in the app.
3. **Free-text matching is exact** (case and spaces ignored) — no fuzzy search; add aliases in the app if you need them.
