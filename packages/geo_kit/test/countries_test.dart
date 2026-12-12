import 'package:geo_kit/geo_kit.dart';
import 'package:test/test.dart';

void main() {
  test('the list is complete and codes are unique', () {
    expect(Countries.all.length, 249);
    expect(Countries.all.map((c) => c.code).toSet().length, Countries.all.length);
  });

  test('Iraq has its dial code, currency and the 19 provinces', () {
    final iraq = Countries.iraq;
    expect(iraq.dialCode, '+964');
    expect(iraq.nameAr, 'العراق');
    expect(iraq.currency?.code, 'IQD');
    expect(iraq.cities, hasLength(19));
    expect(iraq.cities.first.name('ar'), 'بغداد');
    expect(iraq.cities.first.name('en'), 'Baghdad');
    expect(iraq.cities.first.name('ku'), 'بەغداد');
  });

  test('Iraq cities carry the backend slugs of the apps', () {
    final iraq = Countries.iraq;
    expect(iraq.cityBySlug('baghdad')?.nameEn, 'Baghdad');
    // Slugs that are not the English name:
    expect(iraq.cityBySlug('mosul')?.nameEn, 'Nineveh');
    expect(iraq.cityBySlug('diwaniya')?.nameEn, 'Al-Qadisiyyah');
    expect(iraq.cityBySlug('dyala')?.nameEn, 'Diyala');
    expect(iraq.cityBySlug('thiqar')?.nameEn, 'Dhi Qar');
    expect(iraq.cityBySlug('sulaimaniya')?.nameEn, 'Sulaymaniyah');
    expect(iraq.cityBySlug('nope'), isNull);
    expect(iraq.cityBySlug(null), isNull);
    // 18 slugs known to the apps; Halabja has none yet.
    expect(iraq.cities.where((c) => c.slug != null), hasLength(18));
    expect(iraq.cities.where((c) => c.slug == null).map((c) => c.nameEn), ['Halabja']);
    final slugs = iraq.cities.map((c) => c.slug).whereType<String>().toList();
    expect(slugs.toSet(), hasLength(slugs.length));
  });

  test('dial codes are well formed', () {
    final pattern = RegExp(r'^\+\d{1,4}$');
    for (final c in Countries.dialable) {
      expect(c.dialCode, matches(pattern), reason: c.code);
    }
  });

  test('regions without a calling code are not dialable', () {
    expect(Countries.byCode('AQ')?.dialCode, isNull);
    expect(Countries.dialable.any((c) => c.code == 'AQ'), isFalse);
    expect(Countries.dialable.length, 242);
  });

  test('well known codes', () {
    expect(Countries.byCode('sa')?.dialCode, '+966');
    expect(Countries.byCode('EG')?.dialCode, '+20');
    expect(Countries.byCode('TR')?.dialCode, '+90');
    expect(Countries.byCode('XX'), isNull);
  });

  test('shared dial codes return every country', () {
    final plusOne = Countries.byDialCode('+1').map((c) => c.code);
    expect(plusOne, containsAll(['US', 'CA', 'JM']));
  });

  test('every country has names and a flag', () {
    for (final c in Countries.all) {
      expect(c.nameEn, isNotEmpty, reason: c.code);
      expect(c.nameAr, isNotEmpty, reason: c.code);
      expect(c.flag, isNotEmpty, reason: c.code);
    }
  });

  test('every country has a native name and its language', () {
    for (final c in Countries.all) {
      expect(c.nameNative, isNotEmpty, reason: c.code);
      expect(c.nativeLang, isNot('und'), reason: c.code);
      expect(c.nativeLang, matches(RegExp(r'^[a-z]{2,3}(-[A-Z][a-z]{3})?$')), reason: c.code);
    }
  });

  test('native name examples', () {
    expect(Countries.iraq.nameNative, 'العراق');
    expect(Countries.iraq.nativeLang, 'ar');
    expect(Countries.byCode('CH')?.nameNative, 'Schweiz');
    expect(Countries.byCode('JP')?.nameNative, '日本');
    expect(Countries.byCode('IR')?.nativeLang, 'fa');
  });

  test('secondaryName follows the user language and hides repeats', () {
    final iraq = Countries.iraq;
    expect(iraq.secondaryName('ar'), isNull); // native already is the Arabic name
    expect(iraq.secondaryName('en'), 'Iraq');
    final japan = Countries.byCode('JP')!;
    expect(japan.secondaryName('ar'), 'اليابان');
    expect(japan.secondaryName('en'), 'Japan');
    final us = Countries.byCode('US')!;
    expect(us.secondaryName('en'), isNull);
    expect(us.secondaryName('ar'), 'الولايات المتحدة');
  });

  group('currencies', () {
    test('every country but Antarctica has a currency', () {
      final without = Countries.all.where((c) => c.currency == null).map((c) => c.code);
      expect(without, ['AQ']);
      for (final c in Countries.all.where((c) => c.currency != null)) {
        expect(c.currency!.code, matches(RegExp(r'^[A-Z]{3}$')), reason: c.code);
        expect(c.currency!.symbol, isNotEmpty, reason: c.code);
        expect(c.currency!.nameAr, isNotEmpty, reason: c.code);
        expect(c.currency!.nameEn, isNotEmpty, reason: c.code);
      }
    });

    test('Afghanistan has the afghani, not the dollar', () {
      expect(Countries.byCode('AF')?.currency?.code, 'AFN');
      expect(Countries.currencyOf('أفغانستان')?.code, 'AFN');
      expect(Countries.currencyOf('Afghanistan')?.code, 'AFN');
    });

    test('the Arab-market currencies keep their local symbols', () {
      const expected = {
        'IQ': ('IQD', 'د.ع'),
        'SA': ('SAR', 'ر.س'),
        'AE': ('AED', 'د.إ'),
        'KW': ('KWD', 'د.ك'),
        'QA': ('QAR', 'ر.ق'),
        'BH': ('BHD', 'د.ب'),
        'OM': ('OMR', 'ر.ع'),
        'JO': ('JOD', 'د.أ'),
        'LB': ('LBP', 'ل.ل'),
        'EG': ('EGP', 'ج.م'),
        'SD': ('SDG', 'ج.س'),
        'YE': ('YER', 'ر.ي'),
        'MA': ('MAD', 'د.م'),
        'LY': ('LYD', 'د.ل'),
        'DZ': ('DZD', 'د.ج'),
        'TN': ('TND', 'د.ت'),
        'SY': ('SYP', 'ل.س'),
        'PS': ('ILS', '₪'),
      };
      for (final e in expected.entries) {
        final currency = Countries.byCode(e.key)?.currency;
        expect(currency?.code, e.value.$1, reason: e.key);
        expect(currency?.symbol, e.value.$2, reason: e.key);
      }
    });

    test('the euro and the dollar are shared by many countries', () {
      for (final code in ['FR', 'DE', 'HR', 'BG']) {
        expect(Countries.byCode(code)?.currency?.code, 'EUR', reason: code);
      }
      expect(Countries.byCode('US')?.currency?.code, 'USD');
      expect(Countries.byCode('US')?.currency?.symbol, r'$');
      expect(Countries.byCode('AS')?.currency?.code, 'USD');
    });
  });

  group('find', () {
    test('reads a code or a name in any of the three languages', () {
      expect(Countries.find('iq')?.code, 'IQ');
      expect(Countries.find('  Iraq ')?.code, 'IQ');
      expect(Countries.find('العراق')?.code, 'IQ');
      expect(Countries.find('Schweiz')?.code, 'CH');
      expect(Countries.find('اليمن')?.code, 'YE');
    });

    test('returns null for unknown or empty text', () {
      expect(Countries.find('XX'), isNull);
      expect(Countries.find('Atlantis'), isNull);
      expect(Countries.find('   '), isNull);
      expect(Countries.find(''), isNull);
      expect(Countries.find(null), isNull);
      expect(Countries.currencyOf('Atlantis'), isNull);
    });
  });
}
