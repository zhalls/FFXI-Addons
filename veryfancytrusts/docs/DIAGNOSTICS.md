# Diagnostics and QA methodology

## Principles

Use supplied source code first; verify exact runtime API signatures against installed VanaCore version; isolate one meaningful question at a time; use passive read-only observation for combat intelligence; avoid chat spam or repeated combat farming; keep live observations separate from inferred source metadata. Capture full error and line number, client version, zone/character context if needed (redact unrelated chat/personal info). Source snapshots may not match production. Mock tests cannot validate native C++ assertions, real rendering, live network state, or actual AI. Do not run unsafe or unsupported commands. Preserve prior build and settings for rollback.

## In-game contexts

- Normal FFXI chat: `/addon load veryfancytrusts`, `/addon unload veryfancytrusts`, `/vft show`, `/api` opens API Explorer; `!help` via `/say !help` previously used successfully. Do not paste Lua in ordinary chat. Remain out of combat for install, release, settings, identity/resource probes unless explicitly testing combat state.
- API Explorer: enter Lua code in its execution panel and run. Read-only examples below are new reusable versions of historical methodology, not literal recovered scripts. API Explorer supports returning tables. Check version and output; avoid flooding events. API Explorer is a separate runtime diagnostic tool, not a VFT dependency.

## A. Resource enumeration / capability discovery (Tests 20–23)

Out of combat, API Explorer:
```lua
local r={}
for _,k in ipairs({'weapon_skills','abilities','spells'}) do
  local n=0; local first,last
  for id,row in pairs(vana.gamedata[k]) do
    if type(id)=='number' and (k~='spells' or row.type=='trust') then n=n+1; first=not first and id or math.min(first,id); last=not last and id or math.max(last,id) end
  end
  r[k]={count=n,first=first,last=last}
end
return r
```
Historical native counts: WS 210, abilities 605, Trust spells 120. `pairs(vana.gamedata)` alone may not enumerate native resources; direct indexing is needed. Examine specific WS/abilities by ID; fields id/name/description/skillchains/skill_name/skill_level/jobs/main_only/range/radius/aoe/element/animation/animation_time/unlock_id were observed. Standard resource data is not a Trust assignment list. NPC special WS are in compatibility `monster_abilities.lua`. Avoid interpreting a failed resource lookup as proof a Trust cannot use a skill.

Learned Trust bitset (out of combat): `vana.game.spells()` returned a 128-byte bitset. Spell learned iff `bit.band(string.byte(bits,math.floor(id/8)+1) or 0,bit.lshift(1,id%8)) ~= 0`. Recasts sparse, 60 ticks/s in previous diagnostics. Compare to UI and live learned list; don't confuse learned spells with all source catalog.

## B. Identity, ACE, ownership and position (Tests 20–22C, 26–29)

Out of combat for baseline, repeat after zoning or during normal combat only if needed. API Explorer:
```lua
local id=vana.game.self()
local me=vana.game.entity_by_id(id)
local p=vana.game.party()
local out={self_id=id,self_index=me and me.index,leaders=p and p.party_leaders,rows={}}
for _,m in pairs(p and p.members or {}) do
  if m.active then
    local e=vana.game.entity(m.target_index)
    if e and e.id==m.id then
      out.rows[#out.rows+1]={slot=m.slot,name=e.name,id=e.id,index=e.index,owner=e.trust_owner_index,model=e.models and e.models[1],is_self=e.is_self,owned=me and e.trust_owner_index==me.index,party_tp=m.tp,entity_tp=e.tp,x=e.x,y=e.y,z=e.z,heading=e.heading,speed=e.speed,distance=e.distance_yalms,status=e.status,status_server=e.status_server,target_index=e.target_index,last_action_id=e.last_action_id}
    end
  end
end
return out
```
Compare primary party slots 0–5, `active` flag (stale rows after dismissal), exact server entity ID, self index, owner index, model. `is_self` can be true for Lunez and Market in ACE; never use it as sole identity. `vana.game.character()` returned local character; `vana.game.self()` returns server ID; party leader is separate `party.party_leaders[1]`. Entity indices can change on zoning. `vana.game.pet()` nil with four Trusts is not evidence they are absent. See `trust_identity.lua` for 19 verified name/model pairs; source identities are reference only. Verify original/II name collisions by model and family. Keep unrelated-player validation outstanding until actually tested.

Position observations: status 0 idle, 1 combat in earlier samples, target_index and last_action_id often zero even during combat. x/y/z, heading, speed and distance_yalms available; axis convention and target-relative distance require verification. Do not derive precise positioning from unverified axis assumption. For future healer test, record enemy/owner/healer coordinates at idle/start/mid-combat and actual healer casting and melee actions. Use normal movement and ordinary gameplay, no external movement control. Distinguish nominal configured distance, measured distance and AoE hit radius. Owner-follow tests not currently requested.

## C. Combat event discovery (Tests 23A–E)

Native listener candidates `action/chat/chat_received/incoming_text/text_in` were registered; only `text_in` delivered in earlier probe. `vana.on(name,fn,key)` and `vana.off(name,key)`; event callback table includes message, message_modified, mode/mode_modified, blocked/injected flags. Only use raw `message` for matching; formatted chat plugins may display differently. Native `action` is not a documented native event; Windower compatibility layer implements structured actions (source review). Future structured capture should be read-only and verify exact actor/skill IDs against live logs, not use injection.

Optional bounded passive probe in API Explorer, before normal combat (not needed if VFT discovery works). Captures max 50 ready/use messages, no full combat log. Stop after sample. If the environment doesn't retain `_G` across API Explorer calls, use the documented event lifetime / current addon instead; earlier probe vanished once.
```lua
vana.off('text_in','vft_diag_ws')
_G.vft_diag_ws={rows={}}
vana.on('text_in',function(e)
  local d=_G.vft_diag_ws
  if not d or #d.rows>=50 or e.injected or e.blocked or type(e.message)~='string' then return end
  if e.mode~=110 and e.mode~=25 then return end
  local s=e.message:gsub('[^ -~]',' '):gsub('%s+',' ')
  local verb=e.mode==110 and 'readies' or 'uses'
  local actor,skill=s:match('^(.-) '..verb..' ([^.]+)%.')
  if actor and skill then d.rows[#d.rows+1]={time=os.time(),mode=e.mode,actor=actor,skill=skill} end
end,'vft_diag_ws')
return 'passive probe started'
```
Retrieve/stop after combat in API Explorer:
```lua
local data=_G.vft_diag_ws
vana.off('text_in','vft_diag_ws')
_G.vft_diag_ws=nil
return data
```
Earlier live samples included Halver `readies Impulse Drive`/`uses Impulse Drive`, Semih Arching Arrow, Zeid II Ground Strike, Halver Penta Thrust. Normalize non-printing control bytes; mode 110 ready, 25 execution, 65 targeted JA/spells, 106 self JA, 105 enemy ready, 107 enemy uses, 32 enemy damage; modes are not exclusive. TP snapshots at ready can already show consumed TP (e.g. Halver 85); not activation threshold. `os.time()` coarse. VFT actual parser matches owned exact actor/model and party context, 20s ready/use window, ignores blocked/injected, dedupes. Failed/missed WS still execution evidence if paired; no damage stats tracked. Test with genuine new observations from any supported Trust naturally. No need to watch Valaineral fight.

## D. Public command discovery (Tests 24A–C)

Out of combat, normal chat. Previously executed `/say !help`, `/say !help config`, `/say !help skills`, `/say !help wspoints`, `/say !config`. Returned list: artifacts campaign chef claimcheck codex config currency dailies delexp essences fatigue forbidden help hunter lsstats maat mog moolix newadventurer points pops prestige quest re rifts rubyweather sanction sigil signet skills skipfloor squire trials vault venture ventures vision visitant wspoints (each with ! prefix). `!config` displayed OUTPOST_PAY_GIL, WARP_SCROLLS, EMILIA_SIGNET, SKIP_FURNACE_RP, SKIP_VENTURE_RP, VENTURE_LIST_FULL, PRESTIGE_HIDDEN, NO_EQUIP_MESSAGES, NO_GIL_MESSAGES, NO_AFTERGLOW. None related to Trust behavior. No supported player movement/auto-attack/WS setter identified. Do not repeat known tests unless source/version changed or maintainers provide new documented command. Source `!trustengage` default disabled, only engagement timing. Avoid guessing commands that modify settings or trigger server actions.

## E. Live functional acceptance and failure handling

One consolidated review after install: verify loaded version/title and `/vft`, existing max=4 if unchanged, saved ordered presets, roster/HP/MP/TP, basic summon/release if safe and idle, Skillchains library and Party Analysis render, Valaineral six rows and Ayame Tachi: Kasha observed evidence; report all anomalies at once. Don't require combat just to verify migration. For a settings issue, unload, back up both directories, inspect JSON without editing, compare saved vs rendered records, use actual VanaCore settings decoder offline. v0.4.0 bug reproduced by decoder converting numeric JSON object keys to numbers. v0.4.1 fixed key normalization; v0.4.3 namespace migration is separate. If duplicate/new settings conflict, keep both and resolve manually; existing new files win.

Historical management QA: active roster ignores stale dismissed rows, max 3/4/5 manual ceiling (actual test user max 4), summon/release confirmation and cooldown, variant conflict, selected preset order unaffected by sorting, oversized presets retained but blocked, 5.6s summon gap, stop on failure/interruption, no automatic retries. Targeted `/retr` changes current target and verifies before dispatch; previous target restoration not implemented. `/retr all` releases all owned Trusts; test only when intended. Server rejection exact message `You have called forth your maximum number of alter egos.` may infer session-only lower cap; not direct progression detection. UI width/opacity/sort settings and saved presets should persist. Live historical full suite not rerun for v0.4.3.

Historical library checks: Valaineral all evidence six rows, observed only four, Fragmentation two, Ground Strike learned/observed Zeid II one, learned/all 59/235 in v0.4.1 including placeholders, nonsense zero. v0.4.2 separates placeholder counts. Pairing Zeid II→Ayame Ground Strike/Kasha Light and Ground Strike/Gekko Distortion; reverse Light only; observed-only Light; no compatible Kupipi/Ayame rows; same Trust and Tenzen/Tenzen II rejected. No live chain timing proof. Skillchains currently frozen; no need repeat every toggle.

## F. Offline QA / source audit methodology

Use exact upstream snapshots, hashes, scratch extraction and diff. Extract SQL relations and script literal calls, keep provenance fields and resource namespaces, flag conflicting properties, preserve observed evidence. Use test_engine.lua for 120 IDs/assignments/rules and ordered skillchain math, test_integration.lua for mock native GUI/event/entrypoint/command dispatch, test_persistence.lua with actual settings.lua and de-identified saved JSON, test_v042.lua for 120 identities/mapping/sorting/party, test_migration.lua for first-run rebrand. See REPRODUCE.md for commands. Historical counts are recorded, not cumulative proof of live safety. Final packaging check: ZIP test, SHA256, prior archive unchanged, no user settings or fonts, syntax/load smoke tests. Never silently mark unperformed tests as passed.
