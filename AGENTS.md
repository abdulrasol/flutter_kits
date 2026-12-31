# AGENTS.md

## Documentation rule

When you move a new kit into this repository, document it in the same change:

- Add it to the root [README.md](README.md): a row in the packages table, and a
  "What each kit contains" section listing what is in it, each with a short description.
- Give the kit its own `packages/<kit>/README.md`.
- Add it to the package list in [.github/workflows/ci.yml](.github/workflows/ci.yml), so every pull request analyzes and tests it.
- Give it a `CHANGELOG.md`, a `version` and an `analysis_options.yaml`.

## Keeping kits

- Do not remove a kit or its public API when `frosted_ui_kit` gains a replacement. Update
  [the migration guide](https://github.com/abdulrasol/frosted_ui_kit/blob/main/doc/MIGRATING_FROM_FLOATING_KIT.md) there instead.
