# FancyTrusts Native v0.4.2 (VanaCore 0.9.104)

## Trust intelligence update

Install by unloading the existing addon, extracting the complete archive over the existing addon directory, preserving settings, then loading and opening with `/ftn`. Keep v0.4.1 for rollback. No data migration is required. Do not delete weapon_observations.json.

- Catalog is scoped to the 120 Trust spell IDs in the supplied public CatsEyeXI snapshot. Genuine Ark Angel spell names AAHM, AAEV, AAMR, AATT and AAGK are retained, with explanatory labels in Skillchains. The earlier suspicion that these names are invalid was incorrect. Other client records outside the snapshot are excluded; future server additions require a refreshed catalog. Unknown capability placeholders are counted separately instead of appearing as weapon skills. The reported 235 rows are consistent with 162 base assignments + 1 new assignment + 72 empty-list placeholders.
- Passive discovery uses 120 unique name/model reference pairs extracted from mob_pools.sql, preferring the 19 previously live-validated fingerprints. Exact actor/model, primary party, self ownership, matched ready/use and ambiguity guards remain. The other 101 identities are source-derived and not yet validated on the live server. Existing management identity resolution is unchanged; source jobs are shown where available.
- New observations with uniquely matched standard WS names across the public standard and NPC definitions can acquire source properties automatically (139 name mappings). This is name-based inference, not exact action-ID verification. Ambiguous/unmapped names remain display-only. Sanguine Blade maps to ws:47 with no public-source skillchain properties, so it does not form a chain. The saved observation format remains unchanged and all prior observations are preserved.
- WS Library: distinct assignment/unknown counts, six sort fields (cycle Sort button; separate ascending/descending control), resizable native columns for skillchain tables, width-aware clipping and hover tooltips, readable AI modes, compact filtered selection list, clearer Opener/Closer labels. Native resizing and layout require in-game verification.
- Party Analysis: automatically reads currently owned, model-identified Trusts, displays public AI/movement settings and reference role coverage, and evaluates all distinct directional Trust pairs. Evidence filter applies. Unknown identities are counted and excluded. These are theoretical opportunities, not predictions or automated recommendations. No player WS, multi-step planner, AI simulation, party-wide ranking, or automatic preset changes.
- All discovery remains passive chat observation; structured combat events, shared cross-character observation storage, skillchain colors, automatic recommendation/optimization and supported direct control remain deferred. No new game commands or packet injection.
- Offline tests use Lua 5.4, mocked game/GUI and official VanaCore settings implementation with a supplied observation fixture. No in-game validation claimed for this build. The final v0.4.1 new-discovery persistence test is still deferred to normal gameplay.

Regeneration: from addon root run `python dev/extract_identity.py path/to/catseyexi-base.zip` and `python dev/extract_resource_map.py path/to/catseyexi-base.zip path/to/VanaCore-0.9.104.zip`. For the original foundation generator see FOUNDATION.md. No personal observation data is included in the distribution.

## Historical documentation (v0.4.1 and earlier)

# FancyTrusts Native v0.4.1 (VanaCore 0.9.104)

## v0.4.1 persistence hotfix (FT-012)

Reads numeric and legacy string Trust IDs from weapon_observations.json, merges case-insensitive duplicates, and writes new observations under canonical numeric IDs. Existing saved records are recovered without combat or manual migration. Preserve the character settings directory. No new gameplay or GUI features.

Installable preview build; keep v0.3.3 as rollback. Unload `fancytrusts_native`, extract this archive over the existing addon directory without deleting settings, then load the addon again. `/ftn` opens the window. Existing settings schema and ordered presets remain unchanged.

## New: Skillchains tab
- WS Library: searchable Trust, Job, weapon skill, public AI behavior, movement (via tooltip/search), and skillchain property. Toggle learned/all Trusts and observed/all evidence. Unknown source lists remain visible in all-evidence mode. Both = source and observation; Observed = execution evidence; Source = public data only.
- Trust Pairing: select an opener and closer using the Open/Close buttons, reverse direction, and review compatible offensive WS pairs. Results use ordered server properties and are theoretical, not predictions of live AI. Conflicting Trust families and same-Trust selections are blocked. Public source may differ from the live server; conflict tooltips identify known client/server property disagreements. Level, skill eligibility, timing, target and AI are not simulated.
- Discovery ON/OFF: passive `text_in` listener; confirms an owned Trust's readies/use pair (modes 110/25) within 20 seconds. It uses the current self ID, live party entities, unambiguous actor name and a validated model fingerprint. It does not issue combat commands, record damage, or modify game events. New discoveries are saved in a separate per-character `weapon_observations` settings store. No change to existing preset storage. Discovery is enabled by default; toggle off in Skillchains if desired.
- Discovery is intentionally restricted to the 19 known fingerprints. Newly observed names without a unique assigned definition are shown without guessed resource IDs or properties and excluded from calculations. Chat filtering/localization, missed events, and ambiguous names can prevent capture. Numeric action IDs are not confirmed from chat. Built-in live observations are shared reference evidence; additional observations are per-character. The original catalog includes 120 profiles and 162 known assignment rows (158 source assignments, 6 observed, 2 overlapping).
- Ownership now uses `vana.game.self()` and `vana.game.entity_by_id()` rather than `is_self` or a fixed party slot. It requires a matching current primary-party member. This was validated on Lunez in API Explorer; additional ACE and unrelated-party validation is pending.

## Not implemented
Direct Trust weapon skill activation, holding TP, combat follow/reposition controls, party-wide optimization, multi-step chain builder UI and native structured action observation. No new game commands beyond the existing summon/release functions. No packet injection. Existing experimental capacity recognition remains unchanged.

## Verification
See QA.txt for this build's offline checks. Native rendering, settings persistence on VanaCore and live event capture must be accepted in-game. Source and regeneration notes: FOUNDATION.md; development extraction utility and regression tests are in dev/. GPL-3.0 and third-party notices are included for derived foundation data.

## Prior release documentation (v0.3.3)

# FancyTrusts Native 0.3.3
Target: VanaCore 0.9.103 / CatsEyeXI. Original FancyTrusts concept: Arielfy.

## Upgrade
1. `/addon unload fancytrusts_native`
2. Extract the complete `fancytrusts_native/` directory over the previous addon. Preserve settings and preset data.
3. `/addon load fancytrusts_native` and `/ftn` to toggle visibility.
4. Keep the accepted 0.3.2 archive for rollback. New settings are additive; the ordered preset schema is unchanged.

## Changes
- Main library: separate Trust, Job, Role, Key abilities and Action columns. Click Trust, Job or Role to sort ascending/descending. Key abilities and Action are not sortable. Name is the ascending tie-breaker. Sorting occurs after filtering. Sort settings for the main library and available preset Trusts are independent and saved.
- Active roster: separate Trust and Job columns, retaining party order, HP/MP/TP and release controls.
- Preset overview: saved preset table (name, size, readiness/block reason), selected preset details table (order, Trust, Job, Role, Key abilities, status), composition summary and existing management controls. Execution order is never changed by sorting the available library.
- Preset editor: separate Trust/Job columns on both panels, sortable available Trust/Job/Role columns, selected order remains manual. Selected entries say Added; conflicting entries say Conflict. Panels stack at narrower widths. Metadata details remain on hover.
- Capacity: Max Trusts replaces Configured limit; the preset editor reflects the effective limit and prevents adding more than it. Existing oversized presets remain stored/editable, never silently truncated; preflight prevents execution over the limit. The manual setting remains authoritative as a ceiling. Set yours to 4.
- Experimental server rejection observation: the documented text_in event watches the exact English maximum-alter-egos message during an outstanding addon summon. A matching rejection cancels the pending request and stops a running preset. If 3 or 4 owned Trusts were present and the count/context are unchanged, the addon may infer a lower session-only limit. The manual setting is not overwritten. Reset the observed limit in Settings or choose a manual maximum again. Logout, character change or addon reload clears the observation. This is not a progression unlock lookup, and localized/control-coded messages may not match.
- Settings: background opacity choices (60/80/90/100 percent), subject to native binding support. Other concise action labels updated. Native table fallback retained.
- Identity, metadata and core release/summon logic from accepted 0.3.2 retained except the capacity checks and rejection handler above. All 19 runtime fingerprints and 120-resource catalog support remain. Existing 5.6-second preset gap and interruption/cancellation safeguards retained.

## Deferred / limitations
Live VanaCore validation is pending. Native table headers use explicit clickable buttons instead of unverified TableGetSortSpecs structure access. Native resizable columns, frozen headers, visibility settings, drag/drop, role colors and direct progression/key-item capacity detection are deferred. Ability metadata is incomplete; unknown information remains unknown. Native assertions are not necessarily recoverable through Lua pcall. Existing foreign ownership live testing and previous target restoration remain outstanding. Combat intelligence is not implemented.

## In-game acceptance
1. Load; check settings and presets preserved, and current max is 4. Inspect the main roster and library at narrow and wide window sizes.
2. Click Trust, Job and Role twice each. Check ascending/descending, tie behavior, filtering and persistence across reload. Verify abilities/actions do not sort.
3. Open Presets and inspect saved and selected tables, composition and statuses. Edit a preset and sort available Trusts. Verify the selected order does not change, and Added/Max Trusts labels appear appropriately. Verify an existing five-member preset is retained but blocked at cap 4.
4. Summon/release Mihli and Semih, then additional Trusts up to 4. Confirm capacity blocking and freed slots. Execute/cancel/interrupt a preset; verify reload identity and settings.
5. Optionally test server-rejection recognition by temporarily setting manual cap 5 while four Trusts are active. Attempt one additional summon; verify the server message is still visible, effective cap becomes 4 if recognized, and no more dispatches occur. Restore manual cap 4. If no recognition occurs, send chat output; do not repeatedly retry.
6. Test opacity settings and hover details. Send screenshots of the main Trusts page sorted by Job and the preset overview/editor.

## Local QA
97 assertions passed under LuaTeX Lua 5.3 with mocked game, settings, chat and ImGui APIs, using the prior 120-spell fixture and 19 learned fingerprints. Includes 71 baseline assertions and 26 new checks. Lua syntax compilation and archive integrity verified. Mock checks are not actual VanaCore rendering or gameplay validation. Earlier archives preserved by SHA-256.
