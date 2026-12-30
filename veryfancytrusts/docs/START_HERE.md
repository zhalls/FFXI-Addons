# VeryFancyTrusts maintainer guide

**Current addon version: 0.4.8.0.** This guide points to documentation and source files tracked in this repository.

## Start with

- [`README.md`](../README.md) — current installation, migration, compatibility and acceptance instructions.
- [`CHANGELOG.md`](../CHANGELOG.md) — versioned feature and maintenance history.
- [`QA.txt`](../QA.txt) — recorded offline test results for the current source.
- [`REPRODUCE.md`](REPRODUCE.md) — offline tests and metadata-generation steps.
- [`DIAGNOSTICS.md`](DIAGNOSTICS.md) — diagnostic procedures and limits.
- [`LINEAGE.md`](LINEAGE.md) and [`SOURCE_REVIEW.md`](SOURCE_REVIEW.md) — project history, attribution and source-analysis scope.
- [`LICENSE`](../LICENSE) and [`WINDOWER_NOTICE.txt`](../WINDOWER_NOTICE.txt) — software license and third-party notices.

## Source map

- `veryfancytrusts.lua` — addon entrypoint, management interface and polling.
- `settings_migration.lua` — one-time migration from the legacy settings namespace.
- `trust_identity.lua`, `trust_source_identity.lua` and `trust_observer.lua` — identity resolution and passive observations.
- `trust_weaponskills.lua`, `trust_behavior.lua`, `trust_resource_map.lua`, `skillchain_rules.lua` and `skillchain_engine.lua` — bundled reference data and advisory calculations.
- `ui/` and `fonts/` — interface modules and licensed font assets.
- `dev/` — offline test harnesses, extractors and de-identified fixtures.

## Current validation status

The recorded v0.4.8.0 offline QA covers ten suites and 1,395 assertions. The maintainer reports that current-version in-game acceptance, including native rendering and settings migration, passed; see the current README and [`GUI_0480.md`](GUI_0480.md).
