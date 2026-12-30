# Source audit — public snapshots, not live server

Source: user-supplied `catseyexi-base.zip` (CatsAndBoats/catseyexi, base branch snapshot; exact commit not established) and `VanaCore-0.9.104.zip` (CatsAndBoats/VanaCore). These source archives and their checksums are not tracked or distributed in this repository. The examined VanaCore reference copy excludes standalone font files; all relevant code/docs are unchanged. Read upstream files in the archive, do not execute arbitrary upstream scripts. Paths below are relative to upstream root. Source audit is targeted, not an exhaustive audit.

## CEXI server

| File | What to inspect / established finding |
|---|---|
| `sql/spell_list.sql`, `sql/mob_pools.sql` | Trust spell IDs 896–1019 excluding 1000–1003 in this snapshot; pool ID = spell ID + 5000, pool name/model/main/sub job/skill list. Model extraction uses little-endian bytes 2:4 of pool model data; compare live before trusting a new identity. |
| `sql/mob_skill_lists.sql`, `sql/mob_skills.sql`, `sql/weapon_skills.sql` | Assignments join through skill list ID, standard vs NPC namespaces; ordered primary/secondary/tertiary properties. |
| `src/map/utils/trustutils.cpp` | SQL join on spellid+5000 (~143, 241); reads skill_list_id (~271); distinguishes standard skill_id <=255 (~693) and NPC skills, loads property data, level constraints. |
| `scripts/actions/spells/trust/*.lua` | Literal per-Trust movement/TP settings and gambits. Dynamic calls/conditional variants not fully modeled. |
| `src/map/ai/helpers/gambits_container.cpp` | TP triggering/selection modes ASAP, OPENER, CLOSER, CLOSER_UNTIL_TP; RANDOM, HIGHEST, SPECIAL_AYAME. Inspect implementation, not label alone. Minimum 1000 TP before attempt; 3000 may override trigger, not guarantee execution. Ayame selection references summoner's last WS. |
| `src/map/utils/battleutils.cpp`, `scripts/enum/skillchain_type.lua` | Ordered server skillchain map; extractor intentionally handles close/open tuple order. 29 directional rules in snapshot. |
| `src/map/ai/controllers/trust_controller.cpp` | Combat movement is enemy-relative. NO_MOVE=-1 checks owner/target casting distance and may reposition toward 9y enemy-relative; MELEE=0; MID_RANGE=6; LONG_RANGE=12; positive custom distance supported via PathOutToDistance. Out-of-combat follows summoner / preceding Trust. Warp and path gates exist; `trust_controller.h` defines CastingDistance=15.0 and WarpDistance=30.0; not player-configurable. |
| `scripts/commands/trustengage.lua` | Source command toggles engagement timing, not movement or attacks; server setting default ENABLE_TRUST_CUSTOM_ENGAGEMENT=0. Not in live !help list; don't assume enabled. |

### Priority research: backline healers (not follow mechanics)

`kupipi.lua` sets `xi.mobMod.TRUST_DISTANCE` to NO_MOVE (line 57); no explicit `setAutoAttackEnabled(false)` in file. `cherukiki.lua` disables auto-attacks and MID_RANGE; `apururu_uc.lua` likewise; `yoran-oran_uc.lua` disables and LONG_RANGE; `monberaux.lua` and `koru-moru.lua` disable and NO_MOVE. `mihli_aliapoh.lua` requires separate review, no matching literal calls found in targeted grep. Source examples are not live validation. Kupipi's club attacks are a user observation. `trust_controller.cpp` ~49 explicitly gives custom distance 20 example, ~156–198 uses PathOutToDistance. Candidate **server-side** settings: `mob:setAutoAttackEnabled(false)` plus `mob:setMobMod(xi.mobMod.TRUST_DISTANCE, 18 or 20)` (choose/test actual numeric value). These are server Lua methods on a mob entity, NOT `vana` client functions. Need evaluate pathfinding, casting range, tank and party locations, AoE radius varies, casts/abilities may require shorter range, aggro and movement gating. No guarantee of AoE immunity. Determine whether a supported live player setting exists, otherwise propose narrowly scoped opt-in server enhancement or healer-specific change to maintainers. Test on authorized development server first; no production changes implied. Do not spend time implementing owner-follow or control-looking UI before an actual supported mechanism is available.

### Resource discrepancies

Public 47 populated lists and 73 empty lists; Halver empty but live Raiden Thrust/Impulse Drive/Penta Thrust; Valaineral public Red Lotus Blade/Swift Blade/Savage Blade/Uriel Blade but live Circle Blade/Sanguine Blade too. Semih Arching Arrow and Zeid II Ground Strike match source. Server properties take precedence over bundled client compatibility properties in theoretical engine; examples: Pirate Pummel (npc:3492) server Gravitation vs client Fusion/Impaction, Knuckle Sandwich (npc:3236) server Fusion/Compression/Impaction vs client Fusion/Compression. 18 assigned definition conflicts are preserved in dev/coverage.json. `Sanguine Blade` standard ws:47 public no chain properties; name mapping inferred. Do not infer live properties from source alone. Distinguish observed execution, source assignment, source properties, name inference and exact action ID.

## VanaCore client

| File | What to inspect / established finding |
|---|---|
| `docs/addons/01-getting-started.md`, `02-events.md`, `03-tasks-and-timing.md`, `04-game-data.md`, `05-chat-and-commands.md`, `06-drawing.md`, `07-game-interface.md`, `08-settings-and-files.md`, `13-ashita-and-windower.md`, `15-api-reference.md`, `16-character-menus-and-tables.md`, `19-sorting.md` | Native API/event/GUI/settings contracts. Use official docs before guessing signatures. |
| `src/core/lua_entity.cpp` ~108 | `is_self` = `(entity.spawn_flags & 0x0D) == 0x0D`, not direct self ID equality. |
| `src/core/lua/settings.lua` | Store paths keyed by addon folder, integer JSON keys decoded as numbers, global/per-character stores, changed callback, save/reload, atomic write via vana.fs.write. Actual implementation used in tests. |
| `src/core/lua/compat/windower.lua` ~2275, 2751–2780, 4274 | Compatibility `action`/`action message` events parsed from incoming 0x28/0x29; not native `vana.on('action')`. Read-only observational structured-event option, not yet integrated or live-validated. No packet injection. |
| `addons/vanacore/libs/windower/res/{weapon_skills,monster_abilities,monster_skills,action_messages}.lua` | Standard and NPC definitions/properties including NPC Oisoya, Pirate Pummel, Knuckle Sandwich; overlap and IDs matter. Native `vana.gamedata.weapon_skills` count 210, abilities 605 in runtime diagnostics; compatibility resources broader (3635 NPC abilities, 241 WS, 435 monster skills reported in audit). |
| `src/core/trusts.cpp`, `src/core/trusts.hpp` | Client-side Trust handling/visuals; no supported server AI setter identified. |
| `docs/addons/10-packets.md`, `11-memory-and-ffi.md` | Existence of packet/memory interfaces does not establish a supported Trust control protocol. No injection/memory manipulation experiments. |

## Audit workflow

Read docs and native binding implementation -> inspect server SQL/scripts/controller -> validate narrowly with API Explorer / normal FFXI chat -> record evidence status -> automate offline checks -> consolidated in-game review. Never replace live acceptance with mock tests. For newer snapshots, hash input archives, regenerate in scratch directory, diff, review schema changes and provenance, retain prior known-good release. Source-derived movement data is not permission to modify live server state.
