#!/usr/bin/env python3
"""Builds lib/src/countries.g.dart from data/countries.json.

data/countries.json is the source of truth: edit it, then run

    python3 tool/build_countries.py                    # regenerate the Dart file
    python3 tool/build_countries.py --fill-dial-codes  # first add missing "dial_code" values
    python3 tool/build_countries.py --fill-native-names  # first add missing "name_native" values

--fill-dial-codes needs `pip install phonenumbers` (Google's libphonenumber data) and only
fills countries that have no "dial_code" yet; it never overwrites one that is already there.

--fill-currencies needs `pip install babel` (CLDR, use a recent version: currencies change, e.g. the euro in
Croatia and Bulgaria). It gives every country without a "currency_code" its current legal tender (the first one
CLDR lists), with the CLDR symbol and Arabic/English names. It never overwrites a currency that is already in the
file, so the hand-written Arab-market symbols (د.ع, ر.س, ...) stay. Territories with no currency (Antarctica) get none.

--fill-native-names needs `pip install babel` (CLDR). It writes the country name in the country's
main official language ("name_native" + "native_lang"); the official language with the largest
population share wins. Arabic and English countries reuse name_ar / name_en from the file, so the
short names stay consistent. It only fills countries without "name_native".
The Dart file is generated: do not edit it by hand.
"""
import json
import sys
from pathlib import Path

ROOT = Path(__file__).resolve().parent.parent
SOURCE = ROOT / 'data' / 'countries.json'
TARGET = ROOT / 'lib' / 'src' / 'countries.g.dart'


def dart_string(value: str) -> str:
    escaped = value.replace('\\', '\\\\').replace("'", "\\'").replace('$', '\\$')
    return f"'{escaped}'"


def fill_dial_codes(countries: list) -> list:
    import phonenumbers  # imported here so plain regeneration needs no extra package

    filled = []
    for country in countries:
        if 'dial_code' not in country:
            number = phonenumbers.country_code_for_region(country['code'])
            # Regions without a calling code (Antarctica, Bouvet Island, ...) get no key.
            if number:
                updated = {}
                for key, value in country.items():
                    updated[key] = value
                    if key == 'name_ar':
                        updated['dial_code'] = f'+{number}'
                country = updated
        filled.append(country)
    return filled


# CLDR has no territory names in these languages; written by hand: code -> (language, name).
NATIVE_OVERRIDES = {
    'AS': ('sm', 'Amerika Sāmoa'),
    'CW': ('pap', 'Kòrsou'),
    'HT': ('ht', 'Ayiti'),
    'LS': ('st', 'Lesotho'),
    'MV': ('dv', 'ދިވެހިރާއްޖެ'),
    'PW': ('pau', 'Belau'),
    'PG': ('tpi', 'Papua Niugini'),
    'PY': ('es', 'Paraguay'),  # Guarani is co-official but Spanish is what people read
    'WS': ('sm', 'Sāmoa'),
    'TV': ('tvl', 'Tuvalu'),
    'VU': ('bi', 'Vanuatu'),
}

KEY_ORDER = ['code', 'name_en', 'name_ar', 'name_native', 'native_lang', 'dial_code', 'flag_url', 'flag']


def ordered(country: dict) -> dict:
    head = {k: country[k] for k in KEY_ORDER if k in country}
    return {**head, **{k: v for k, v in country.items() if k not in head}}


def main_language(code: str) -> str:
    from babel.core import get_global

    languages = get_global('territory_languages').get(code, {})
    official = {k: v for k, v in languages.items() if v.get('official_status')}
    pool = official or languages
    if not pool:
        raise SystemExit(f'no language data for {code}: add it to NATIVE_OVERRIDES')
    return max(pool.items(), key=lambda kv: kv[1].get('population_percent') or 0)[0]


def fill_native_names(countries: list) -> list:
    from babel import Locale

    filled = []
    for country in countries:
        if 'name_native' not in country:
            code = country['code']
            if code in NATIVE_OVERRIDES:
                lang, name = NATIVE_OVERRIDES[code]
            else:
                lang = main_language(code)
                if lang == 'ar':
                    name = country['name_ar']
                elif lang in ('en', 'und'):  # 'und': uninhabited, no language
                    lang = 'en'
                    name = country['name_en']
                else:
                    name = Locale.parse(lang).territories.get(code)
                    if not name:
                        raise SystemExit(f'no {lang} name for {code}: add it to NATIVE_OVERRIDES')
            country = {**country, 'name_native': name, 'native_lang': lang.replace('_', '-')}  # BCP 47, e.g. zh-Hant
        filled.append(ordered(country))
    return filled


def fill_currencies(countries: list) -> list:
    from babel.numbers import get_currency_name, get_currency_symbol, get_territory_currencies

    filled = []
    for country in countries:
        if 'currency_code' not in country:
            codes = get_territory_currencies(country['code'])
            if codes:
                code = codes[0]
                country = {
                    **country,
                    'currency_code': code,
                    'currency_symbol': get_currency_symbol(code, locale='en'),
                    'currency_name_ar': get_currency_name(code, locale='ar'),
                    'currency_name_en': get_currency_name(code, locale='en'),
                }
        filled.append(country)
    return filled


def render_country(c: dict) -> str:
    parts = [
        f"code: {dart_string(c['code'])}",
        f"nameEn: {dart_string(c['name_en'])}",
        f"nameAr: {dart_string(c['name_ar'])}",
        f"nameNative: {dart_string(c['name_native'])}",
        f"nativeLang: {dart_string(c['native_lang'])}",
        f"flag: {dart_string(c['flag'])}",
    ]
    if 'dial_code' in c:
        parts.append(f"dialCode: {dart_string(c['dial_code'])}")
    if 'currency_code' in c:
        parts.append(
            'currency: Currency('
            f"code: {dart_string(c['currency_code'])}, "
            f"symbol: {dart_string(c['currency_symbol'])}, "
            f"nameAr: {dart_string(c['currency_name_ar'])}, "
            f"nameEn: {dart_string(c['currency_name_en'])})"
        )
    if c.get('cities'):
        cities = ',\n'.join(
            '      City('
            f"nameAr: {dart_string(x['name_ar'])}, "
            f"nameEn: {dart_string(x['name_en'])}"
            + (f", nameKu: {dart_string(x['name_ku'])}" if 'name_ku' in x else '')
            + (f", slug: {dart_string(x['slug'])}" if 'slug' in x else '')
            + ')'
            for x in c['cities']
        )
        parts.append(f'cities: <City>[\n{cities},\n    ]')
    return '  Country(' + ', '.join(parts) + '),'


def main() -> None:
    countries = json.loads(SOURCE.read_text(encoding='utf-8'))
    if any(f in sys.argv for f in ('--fill-dial-codes', '--fill-native-names', '--fill-currencies')):
        if '--fill-dial-codes' in sys.argv:
            countries = fill_dial_codes(countries)
        if '--fill-native-names' in sys.argv:
            countries = fill_native_names(countries)
        if '--fill-currencies' in sys.argv:
            countries = fill_currencies(countries)
        SOURCE.write_text(json.dumps(countries, ensure_ascii=False, indent=2) + '\n', encoding='utf-8')

    codes = [c['code'] for c in countries]
    missing = [c['code'] for c in countries if 'name_native' not in c]
    assert not missing, f'run with --fill-native-names first: {missing}'
    assert len(codes) == len(set(codes)), 'duplicate country codes'

    lines = [
        '// GENERATED CODE - DO NOT MODIFY BY HAND.',
        '// Source: data/countries.json. Regenerate with `python3 tool/build_countries.py`.',
        '// dart format off',
        '// ignore_for_file: type=lint',
        '',
        "import 'package:geo_kit/src/city.dart';",
        "import 'package:geo_kit/src/country.dart';",
        "import 'package:geo_kit/src/currency.dart';",
        '',
        '/// Every country, in the order of data/countries.json (English name).',
        'const List<Country> kCountries = <Country>[',
        *[render_country(c) for c in countries],
        '];',
        '',
    ]
    TARGET.write_text('\n'.join(lines), encoding='utf-8')
    print(f'{len(countries)} countries -> {TARGET.relative_to(ROOT)}')


if __name__ == '__main__':
    main()
