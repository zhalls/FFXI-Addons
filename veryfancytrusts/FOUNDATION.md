# Historical foundation documentation (v0.4.0, preserved)

This document describes the original foundation package, not installation or current v0.4.3 feature status. See README.md for current instructions.

# FancyTrusts v0.4.0 — Weapon skill foundation

This is a development package, not an installable addon update. The v0.3.3 addon is unchanged. No commands, event listeners, game state writes or packet operations are included.

## Files
- trust_weaponskills.lua: 120 Trusts keyed by spell ID; standard and NPC skill definitions keyed by `ws:<id>` and `npc:<id>`. Each assignment distinguishes public-source membership from live-observed execution. A live chat observation identifies a name, not a numeric action ID; inferred IDs are flagged.
- trust_behavior.lua: literal TP settings and movement calls from the individual public Trust scripts. Multiple calls may be conditional alternatives. Empty arrays mean no literal override found, not proof that no override exists. Controller defaults are advisory.
- skillchain_rules.lua: directional lookup extracted from the public `battleutils.cpp` skillchain map.
- skillchain_engine.lua: ordered-property resolution, multi-link sequences and directional Trust pairing. Returns theoretical compatibility, not a probability or timing prediction.
- coverage.csv: all 120 spell IDs, including empty source lists.
- assignments.csv: one row per source-defined or observed assignment with properties and provenance.
- coverage.json: source ZIP checksums, extraction totals, conflicts and coverage.
- extract_metadata.py: reproducible extraction utility; Python 3 standard library only.
- test_engine.lua / QA.txt: offline checks.

## Regeneration
Run `python extract_metadata.py catseyexi-base.zip VanaCore-0.9.104.zip --out .` from this directory (use full paths if needed). The extractor is deliberately scoped to the supplied 120 Trust spell IDs and this SQL/Lua format. It rejects unexpected counts of Trust IDs or skillchain rules. Review changed upstream formats before adapting it. It reads archives without executing source code.

## Example
```lua
local db = require('trust_weaponskills')
local engine = require('skillchain_engine')
for _, pair in ipairs(engine.pair(1010, 900)) do
    print(db.definitions[pair.opener].name,
          db.definitions[pair.closer].name, pair.result)
end
```
`pair(open_id, close_id, observed_only)` returns compatible enemy-targeted skill pairs, sorted by resulting tier then evidence and key. The default permits source-defined skills. `form(open_properties, close_properties)` follows source order and returns the first matching result, tier, and matched properties. `sequence({skill_key1, skill_key2, ...})` evaluates successive links using the resulting resonance property; returns nil and a reason when a link fails. No timing, Chainbound, level eligibility, equipment, party capacity, variant conflicts, target resistance or AI selection simulation is included. Same Trust spell IDs are excluded from pair results; other party restrictions must be checked by the future GUI.

## Results and limitations
120 Trust records, 47 populated public lists, 158 source assignments, 6 observed assignments (4 additional to source; 2 overlap), 162 combined assignment rows, zero unresolved assigned definition IDs, 29 directional rules. 18 used definitions have nonempty compatibility-client properties that disagree with the public server SQL; server properties take precedence. Empty source lists are unknown/incomplete, not necessarily no weapon skills. The public source can differ from the live server. Runtime skill IDs have not been independently captured. The extraction does not model dynamic Lua calls or the server's level-dependent TP skill loading logic. The public controller may gate skills by level and individual scripts may add or override behavior. The skillchain engine is an offline advisory calculator, not a live control mechanism. GUI, automatic observation persistence and in-game acceptance remain subsequent integration tasks. No direct Trust WS or follow-leader control is claimed.

## Source attribution
Public CatsEyeXI (CatsAndBoats/catseyexi): SQL files `spell_list`, `mob_pools`, `mob_skill_lists`, `mob_skills`, `weapon_skills`; individual `scripts/actions/spells/trust` files; `src/map/utils/battleutils.cpp` and `trustutils.cpp`; `scripts/enum/skillchain_type.lua`. Public VanaCore 0.9.104 (CatsAndBoats/VanaCore): bundled Windower compatibility resources `weapon_skills.lua` and `monster_abilities.lua`. Windower resource names and properties retain their third-party attribution. Derived package distributed under GPL-3.0 with upstream notices retained; see LICENSE and WINDOWER_NOTICE.txt. This package is not endorsed by either project. Source ZIPs are not redistributed here.
