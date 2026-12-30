# VeryFancyTrusts v0.4.8.0

Native VanaCore addon for FFXI Trust management and intelligence, targeting CatsEyeXI and VanaCore 0.9.104. Inspired by Arielfy's original Ashita FancyTrusts v0.3.1. The independent native lineage starts at v0.1.0; v0.4.3 is the first release distributed under the VeryFancyTrusts name. Earlier releases were distributed as FancyTrusts Native; their archives remain unchanged. See CHANGELOG.md and docs/LINEAGE.md.

CatsEyeXI is the confirmed target environment; compatibility with other FFXI servers or server/client combinations has not been verified.

## Install / upgrade (out of combat)

1. Back up any existing `fancytrusts_native` and `veryfancytrusts` addon folders and their settings directories. Keep the legacy addon and settings intact until migration is verified.
2. In FFXI chat run `/addon unload fancytrusts_native`. Also unload the original Ashita FancyTrusts if loaded. Do not run both native generations concurrently.
3. Extract the entire `veryfancytrusts` folder from the latest published `VeryFancyTrusts_vX.Y.Z.W.zip` into the same **native addons** directory containing the old addon (not over its folder). If no package is listed, download the repository source and use its `veryfancytrusts` folder.
4. `/addon load veryfancytrusts`, then `/vft show` (or `/vft` to toggle). `/veryfancytrusts show` and `/ftn show` are supported. `/fancytrusts` is intentionally not claimed, to avoid conflicting with the original addon. `/addon unload veryfancytrusts` unloads the new build.
5. Check the Trust limit, presets, opacity, and Valaineral's six weapon-skill rows. If a migration error is printed, stop and retain both settings directories. Do not delete or overwrite them.

### Migration

Before registering settings, `settings_migration.lua` copies missing global settings.json and per-character settings.json / weapon_observations.json from the old settings namespace to the new one, using the documented VanaCore filesystem API and JSON decoder. All valid character folders are enumerated, including logged-out characters. Existing destination files win; no automatic merge or overwrite occurs. Source files stay untouched. This is a one-time copy per missing file, not ongoing synchronization; backups remain important. An invalid legacy file, inaccessible directory or failed write causes the addon to fail loading with a migration error rather than quietly accept defaults. A partial copy can be safely retried; resolve conflicting destination files manually while unloaded. Do not load both addons concurrently. A fresh install with no legacy folder starts normally. Other arbitrary legacy files are not copied.

To roll back a VeryFancyTrusts update, unload the addon and restore the saved pre-update `veryfancytrusts` folder and matching settings backup. To return to FancyTrusts Native, unload `veryfancytrusts` and load the preserved `fancytrusts_native` addon with `/ftn`. Its settings remain in the old namespace; VeryFancyTrusts changes do not sync backward. Do not load both generations at once.

## Current release

v0.4.8.0 opens in Compact Mode by default and retains the last preset selection. See [CHANGELOG.md](CHANGELOG.md) for the complete version history and [docs/GUI_0480.md](docs/GUI_0480.md) for release details. The maintainer reports that v0.4.8.0 passed in-game acceptance; see [QA.txt](QA.txt) for recorded test results.

## Maintainer documentation

Start at `docs/START_HERE.md` and `docs/DIAGNOSTICS.md`. `dev/` contains the extractors, data coverage, tests and a non-identifying observation fixture. `QA.txt` is the current executed test log. `HISTORICAL_README.md` preserves the previous release's original text, including superseded instructions; use this README for v0.4.8.0. `FOUNDATION.md` describes the original data foundation, not current installation.

## Attribution and notices

Original FancyTrusts concept and original Ashita addon: Arielfy. This native successor does not require the original addon or fonts. Public source-derived data from CatsAndBoats/catseyexi, CatsAndBoats/VanaCore 0.9.104, and bundled Windower compatibility resources. Retain LICENSE and WINDOWER_NOTICE.txt. No endorsement by upstream projects. Architecture review is not a complete legal provenance audit; see docs/LINEAGE.md.

## Acceptance

The maintainer reports that v0.4.8.0 passed in-game acceptance, including native settings migration and rendering. This current-version result supersedes older notes that those checks were pending.
