# Changelog

## 0.1.0

- First version, moved out of `capsula_core`'s `geo` folder so every app can share it (the same way as `dio_kit`).
- 249 countries: ISO code, names in English / Arabic / the local language, flag emoji, dial code.
- A currency for every country except Antarctica, filled from CLDR; the Arab-market currencies keep their
  hand-written local symbols (`د.ع`, `ر.س`, ...).
- `Countries.find` / `Countries.currencyOf`: read a country from free text (code or name).
- Iraqi provinces with the Capsula backend slugs.
