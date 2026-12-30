# Reproducible offline QA and metadata generation

The source-reference ZIPs used for historical metadata generation are external inputs; they are not tracked in this repository or included in addon downloads. Supply local copies when reproducing source-derived metadata. Normal installation and offline tests do not require those ZIPs.

Use Python 3 and Lua 5.4. `dev/run_lua54.py` uses ctypes and `liblua5.4.so.0` on Linux; alternatively use a Lua 5.4 executable and substitute `lua5.4` for `python dev/run_lua54.py`. Run from addon root so require() resolves modules. On Windows set environment variables via PowerShell or appropriate shell. The mock game/GUI/filesystem does not run native VanaCore C++ or CEXI server.

1. Extract a local VanaCore source snapshot to a scratch folder. Set `VANACORE_SETTINGS` to its `src/core/lua/settings.lua` absolute path and `OBSERVATIONS_FIXTURE` to the addon `dev/fixtures/observations.json` absolute path.
2. Run:
```sh
export VANACORE_SETTINGS=/absolute/path/VanaCore-0.9.104/src/core/lua/settings.lua
export OBSERVATIONS_FIXTURE="$PWD/dev/fixtures/observations.json"
for t in test_engine test_integration test_v042 test_v044 test_v045 test_v046 test_v0471 test_v0475 test_migration test_persistence; do
  python dev/run_lua54.py "dev/$t.lua" || exit 1
done
```
The recorded v0.4.8.0 suite totals are 574 + 194 + 160 + 46 + 254 + 72 + 8 + 18 + 25 + 44 = 1,395 distinct assertions across ten scripts. Integration prints intermediate subtotals; count only its last total. The fixture reconstructs user-provided saved observations without character names/paths; no actual player settings are installed. `QA.txt` records the executed results. Migration tests check fresh install, multiple characters, existing destinations, invalid JSON, failed writes, exact copies, idempotency and settings recovery. Native filesystem/path behavior still needs live validation. Historical 0.3.x suites not fully reconstructed.

## Regenerate metadata in scratch directory

Use local source-reference ZIPs matching the snapshots described in [`SOURCE_REVIEW.md`](SOURCE_REVIEW.md). Exact original archive hashes and commits are not recorded in this repository, so byte-identical regeneration cannot be guaranteed from this repository alone. `extract_metadata.py` reads SQL and resource Lua as text and never executes upstream scripts. It is tightly scoped to this snapshot's SQL layout, 120 IDs and 29 rules. Regenerating newer source may fail assertions; inspect schema rather than bypass them. Example from addon root:
```sh
mkdir -p /tmp/vft-regenerate
python dev/extract_metadata.py /absolute/path/catseyexi-base.zip /absolute/path/VanaCore-0.9.104-source-reference.zip --out /tmp/vft-regenerate
# For identity/map scripts, run in scratch so they don't overwrite the release:
cd /tmp/vft-regenerate
python /absolute/path/veryfancytrusts/dev/extract_identity.py /absolute/path/catseyexi-base.zip
python /absolute/path/veryfancytrusts/dev/extract_resource_map.py /absolute/path/catseyexi-base.zip /absolute/path/VanaCore-0.9.104-source-reference.zip
```
Compare generated `trust_weaponskills.lua`, `trust_behavior.lua`, `skillchain_rules.lua`, `trust_source_identity.lua`, `trust_resource_map.lua` byte/content against release. Compare coverage.json excluding input ZIP hash when reference archive is repacked; coverage.csv and assignments.csv should match. Preserve manually observed fingerprints and evidence; extracted source snapshot is not live server data. Don't overwrite production files blindly. `FOUNDATION.md` describes original algorithm and limitations.

## Source / release integrity

This repository does not contain historical release archives, source snapshots or archive manifests. Historical releases and external source snapshots are not part of the install package. To inspect a source archive you already have locally without extracting unnecessary assets, use Python `zipfile` or `unzip -p`. Do not place research archives in the VanaCore addon directory or commit them to this repository.

Run `python dev/run_lua54.py dev/test_v044.lua` for bundled observations and font/style stack checks.
