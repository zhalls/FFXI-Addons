# Testing Avatar+

## v5.0.0.1 — Stable release: Automatic job-based activation

Stable release based on accepted JOB01 and v5.0.0.0. Avatar+ activates only when the logged-in character's main job is Summoner (native job ID 15). A support-job SMN does not qualify. Unknown player identity/job or zoning suspends operation. The native `job_change`, `logout` and `zone_out` events suspend the action controller, IPC and Target Sync; the present callback reconciles the native `vana.game.self()` identity before gameplay processing or drawing. Cold dormant loads defer hotbar textures. Dormant frames skip recast and pet state reads, hotbar rendering, normal typography preparation, coordination traffic and Target Sync. Keyboard hooks return immediately. Settings and preference persistence remain available, and opt-in profiling may still measure the lightweight callback. The same character's session mode and saved settings are retained; changing characters resets the session mode. Suspension clears pending addon-controlled actions, remote state and armed shortcuts; it cannot retract commands already accepted by the game. Reactivation starts fresh controllers and peer discovery; other clients may take the existing freshness/liveness timeout to notice the unavailable peer (remote snapshots expire after 3 seconds, IPC liveness after 15 seconds). Cached resources are retained until addon unload. No new slash commands or settings are required. Native API signatures and SMN ID verified against the supplied VanaCore 0.9.115 reference and job data. Maintainer live acceptance passed 12/12, including automatic reconnection and no noticeable dormant performance degradation. Quantitative dormant overhead remains unmeasured. Install the complete release over v5.0.0.0, preserving preferences. Rollback: stable v5.0.0.0.

Offline: 754 unique mock checks (293 native integration, 34 Target Sync, 153 typography, 153 hotbar, 16 performance, 11 textures, 44 storage, 42 theme effects, 8 additional mixed-build); 29 Lua files syntax checked. Includes 24 new lifecycle checks. No gameplay or rendering changes are intended while active.

## v5.0.0.0 — Stable release (REL01)

Stable v5.0.0.0 (REL01), based on maintainer-approved THEME02. Native VanaCore runtime, nine themes, eleven typography profiles, independent style and visual effects preferences, native multibox and Target Sync. No functional Lua changes since THEME02. Typography complete distribution passed 22/22 live checks; THEME02 received overall maintainer approval, not a separately itemized 21-check report. Offline release rerun: 730 unique checks and 29 Lua syntax checks. Native blur and animation remain deferred; minimum runtime and quantitative rendering overhead are not established.

## THEME02 — Enhanced visual identities

THEME02 refines the nine existing themes, retaining Arcane Glass as default and the approved VanaCore palette/control treatment with its curated effects off. Theme-specific rounded/angular/beveled controls, inset translucent vertical gradients, single/double trim, tactical corner marks, and selective deployed-avatar illumination use optional draw-list primitives. Native controls retain input ownership. The Appearance page exposes Theme/On/Off overrides for gradients, decorative borders and selection illumination, Theme or 0-12 px window rounding, and the existing relative hotbar opacity (0-100%) control. Restore theme effects resets only those overrides and opacity. The theme palette is resolved and cached by preference revision; no source palette mutation, new input targets or gameplay changes. Settings panel height is increased for the controls; hotbar dimensions, artwork, font profiles, IPC and action routing are unchanged. Modern Tactical segments its font-scale track, not the existing HP text. Native backdrop blur and animation are deferred. Gradients are inset to preserve rounded outer edges; native primitives may be unavailable on some hosts, in which case decorations are skipped. Maintainer subsequently approved THEME02 visually; quantitative performance measurements remain pending. Install the overlay on THEME01-B, retaining all 36 fonts and original licenses. Rollback: THEME01-B.

Offline: 730 unique regression checks (269 native integration, 34 Target Sync, 153 typography, 153 hotbar, 16 performance, 11 textures, 44 storage, 42 theme effects, 8 additional mixed-build); 29 Lua files syntax checked.

## THEME01-B — Expanded theme collection

Adds VanaCore Crystal, Obsidian, Classic XI, Crimson and Glacier; Verdant excluded. Nine themes total; Arcane Glass remains default. Crystal uses the source palette from VanaCore 0.9.115 vana/vana2.lua with existing VanaCore-style controls, flat surfaces and .90 hotbar opacity; no native blur or gradients. Other four use approved concept palettes with adapted secondary colors. Existing palettes, typography, geometry and gameplay unchanged. THEME01-A visually approved by maintainer; new themes await live acceptance. Offline: 679 unique regression checks (269 integration, 34 Target Sync, 153 typography, 152 hotbar, 16 performance, 11 textures, 36 storage, 8 additional mixed-build), 27 Lua syntax checks. Apply overlay atop THEME01-A with all installed fonts retained.

## v5.0.0.0-dev-THEME01-A — VanaCore theme

Based on the maintainer-accepted TYPO01.1-complete baseline (22/22 live checks). Adds a fourth optional theme, VanaCore, using the /vana palette in VanaCore 0.9.115 `addons/vanacore/vana/draw.lua` (M.P), with the supplied v0.9.112 screenshots as visual reference. Theme-specific cyan navigation selection and indicator, teal uppercase spaced section labels, blue rounded switches with pale knobs, fine borders, native slider colors and a decorative thin-track font-scale slider. Native widgets retain interaction; custom paint is guarded and skipped for text input. Existing layout sliders retain their native geometry. Hotbars use source-derived selection, status, timer and overlay colors while keeping icon art, spacing, dimensions and action routing. Arcane Glass remains default; no changes to the other three palettes, font files, typography engine, gameplay or IPC. No blur, dynamic theme inheritance, Crystal palette, gradients or global style mutations. Hotbar opacity factor .94 and rounding 4 are Avatar+ adaptation choices, not extracted settings. Offline: 598 unique mock checks and 27 Lua syntax checks passed. Live appearance and input validation pending. Development overlay contains changed files only; apply over the complete baseline, retaining all 36 fonts and original licenses. Rollback: TYPO01.1-complete.


## v5.0.0.0-dev-TYPO01.1 — Upstream font reconciliation

TYPO01.1 reconciles all 36 required static TTF variants against nine supplied upstream archives, including exact filenames, weight and italic metadata, absence of variable axes, and basic Latin UI glyph coverage. All 36 catalog names match; no runtime change is necessary. Original license notices for all nine packages are included in fonts/licenses/; exact archive members and SHA-256 hashes are listed in fonts/INVENTORY.md. The 578 unique mock checks and 27 Lua syntax checks were rerun successfully. Font binaries are not distributed; users extract the listed faces locally. Native glyph rendering remains pending.

## v5.0.0.0-dev-TYPO01 — Expanded typography

Based on REN08. Added `font_catalog.lua` with System plus ten approved open-source font families. Retired Hybrid (existing preference resolves to System); System regular at 100% is the default. Added independent Bold and Italic preferences and controls, with Italic unavailable for Rajdhani/Cinzel. Genuine static variants only, applied to all text roles with existing role sizes; Rajdhani compensation retained. Register only requested face or needed fallback; reuse the shared atlas, invalidate caches on style changes and remove only owned faces. Increased Appearance panel height for the new controls. Existing themes, gameplay, IPC, icon backgrounds and remote waiting geometry remain unchanged. Static font files must be supplied locally; exact filenames, sources and license links are documented, no binaries redistributed. Existing Inter/Rajdhani license files retained. New complete upstream notice files could not be retrieved by the build environment; no new font binaries are bundled. Offline validation: 578 unique checks (254 integration, 34 Target Sync, 153 typography, 80 hotbar, 16 performance, 11 texture, 22 storage, 8 additional mixed-build isolation); 27 Lua syntax checks. Mock font registrations do not verify actual glyph rendering or specific static font releases in VanaCore. Live acceptance pending. Rollback: REN08. New themes deferred.

## Current validation — REN08

Use the commands in tests/TESTING.md. REN06.2 was accepted by the maintainer on all eight remote panel checks (padding, width, internal notch, outer corners, connected no-pet and deployed views, reconnection and LOCAL/SYNC appearance). Earlier accepted milestones: REN02 7/7; REN03 nine successful categories plus REN03.1 7/7 corrective transitions; REN04 8/8; REN05.1 5/5. REN06 and REN06.1 received targeted feedback and corrective builds, not separate complete checklist submissions.

REN07 was accepted by the maintainer. REN08 completes the offline rebranding audit with no behavioral changes. Existing live acceptance evidence is inherited; no separate full REN08 live test has been performed. No new standalone API Explorer diagnostics are required.

## v5.0.0.0-dev-REN08 — Final rebranding baseline

Maintainer accepted REN07 documentation. REN08 verifies the approved Avatar+ brand, avatarplus runtime identity, all 18 /avatar command forms, independent IPC and preferences, and renamed GUI identifiers. No functional Lua changes; only the checkpoint comment is updated. Legacy references in production Lua are confined to attribution/history comments. No legacy migration or aliases. All 477 unique offline checks passed (including eight additional mixed-build isolation checks); 26 Lua files syntax checked. Original Apache license and 127 toolbar PNGs remain byte-identical to upstream. No font binaries or personal preferences packaged. The artwork redistribution caveat remains open. Live acceptance evidence is inherited from the prior checkpoints; no new full in-game test is claimed. TYPO01 is next; this is not the stable v5 release.



---

REN07 offline validation: 477 unique checks passed (249 integration, 34 Target Sync, 62 typography, 80 hotbar, 16 performance, 11 texture, 17 storage, 8 additional mixed-build isolation). 26 Lua files syntax checked. Source comparison confirms only comment changes in production Lua; no test scripts changed. All 127 toolbar PNGs and the Apache 2.0 license match the original supplied archive byte-for-byte. No font binaries or user preferences bundled. This is a documentation checkpoint, not a new live acceptance claim.

## Historical checkpoint records

The original material below is retained for continuity. Commands, paths, status and test totals in historical sections apply to their named builds only; use the current section above.

# Testing SMNBar

## Avatar+ v5.0.0.0 — REN06.2 remote waiting panel refinement

While the remote state or main button list is unavailable, add eight pixels to each side of the native window padding (vertical padding unchanged). With character headers enabled, the custom background uses a single full-width rounded rectangle spanning the header and REMOTE body, eliminating the internal notch. The width is derived from measured header/body content and clamped to the current window bounds; native auto-fit may take a frame to settle. With headers disabled, retain the native single background and status text, with the same additional horizontal padding. The existing native-background fallback remains available. Connected REMOTE variants immediately resume the existing padding and two-part tab geometry. No changes to populated hotbars, local/SYNC layout, settings, fonts, themes, gameplay or IPC. Preserve preferences and optional fonts. Rollback: REN06.1. Typography and new themes remain deferred to TYPO01 and THEME01 respectively.

Offline validation: 477 unique checks passed (249 integration, 34 Target Sync, 62 typography, 80 hotbar, 16 performance, 11 textures, 17 independent storage, 8 additional mixed-build isolation). All 26 Lua files passed syntax validation. Six new geometry checks cover the single rounded silhouette, additional padding, header/body coverage, headerless native background, reconnection styling and balanced drawing scopes. Live visual acceptance remains pending; no standalone API diagnostics required.

## Avatar+ v5.0.0.0 — REN06.1 GUI cleanup checkpoint

Maintainer feedback on REN06 identified redundant configuration heading, outdated settings version, duplicate disconnected remote status, and repeated font-scale values. REN06.1 removes the configuration heading and places the version/character preferences label and right-aligned Close button on one row. Settings and About read `addon.version` rather than hard-coded version text. The remote waiting reason appears once in the header (or in the body if headers are disabled); the REMOTE tooltip retains diagnostic context. The font slider uses an empty numeric display format and the adjacent +/- row shows one quantized percentage, without an Applied label. Existing slider draft/commit-on-release behavior is intentionally retained to avoid resizing during a drag; +/- changes commit at the end of the current settings draw. No new font profiles, window IDs, gameplay or IPC changes. Preserve preferences and optional fonts. Rollback: REN06 for the immediate GUI changes, or accepted REN05.1.

Offline validation: 471 unique checks passed (249 integration, 34 Target Sync, 62 typography, 74 hotbar, 16 performance, 11 textures, 17 independent storage, 8 additional mixed-build isolation). All 26 Lua files passed syntax validation. Added checks cover header version and label removal, and disconnected remote status with headers on/off. Updated drag assertion covers the single percentage display while retaining staged input. Live REN06.1 visual acceptance remains pending.

## Avatar+ v5.0.0.0 — REN06 GUI identity checkpoint

REN05.1 was accepted 5/5 in live testing (maintainer report). REN06 replaces visible SMNBar branding with Avatar+, including settings title, configuration heading, About version and maintainer, remote waiting text and chat/error prefixes. All five hotbar window identifiers and the settings child and icon identifiers use the approved avatarplus names. Generic widget labels remain scoped by their renamed parent windows. No layout, typography, gameplay, IPC or preference logic changes. Original attribution and historical source notices remain intact. No legacy window coordinate migration: reposition hotbars once if needed. Preserve current Avatar+ preferences and optional fonts. Install on both clients; `/avatar` opens settings. Rollback: accepted REN05.1.

Offline validation: 468 unique checks passed (248 integration, 34 Target Sync, 62 typography, 72 hotbar, 16 performance, 11 textures, 17 independent storage, 8 additional mixed-build isolation). All 26 Lua files syntax checked. The live GUI identity acceptance is pending. Documentation and licensing consolidation remains scheduled for REN07.

## Avatar+ v5.0.0.0 — REN05.1 independent preferences checkpoint

REN04 live acceptance passed 8/8 on both clients (maintainer report). The maintainer subsequently withdrew the requirement for legacy preference and ImGui position migration because SMNBar has not been distributed. REN05 (automatic migration) is superseded and is not part of this build. REN05.1 is derived directly from accepted REN04; production behavior is unchanged, apart from the development checkpoint comment.

Preferences use `addons/vanacore/avatarplus/preferences_<character ID>.cfg` and its local `.bak` and `.tmp` companions. The existing loader resolves the module directory, with native `addon.path` as a fallback. No legacy SMNBar or Ashita preference paths are searched, and no legacy data is imported or modified. A fresh installation initializes defaults in memory; a file is saved after a preference change. Existing Avatar+ settings and backup recovery retain their established behavior. Keep optional font files and Avatar+ preferences when updating. No separate preferences subdirectory is required. Legacy ImGui positions do not need migration; renamed window IDs in REN06 may require repositioning. LOCAL/SYNC selection remains session-only and keyboard assignments remain fixed in code.

Offline validation: 467 unique checks passed (247 integration, 34 Target Sync, 62 typography, 72 hotbar, 16 performance, 11 textures, 8 additional mixed-build isolation, 17 independent preference storage). All 26 Lua files passed syntax validation. `texlua tests/preferences_storage_mock.lua` tests default initialization, legacy isolation, local backup recovery, validation, character separation, persistence, and native path fallback. These tests use mocked filesystem and host APIs. Live REN05.1 acceptance passed 5/5 (maintainer report). Rollback: accepted REN04. No legacy installation or migration testing is required.

## Avatar+ v5.0.0.0 — REN04 IPC namespace checkpoint (historical; accepted 8/8)

REN03.1 live corrective acceptance passed 7/7 (maintainer report); all slash command categories are accepted. REN04 changes the IPC registration key to `avatarplus_v500_ipc` and message tag to `AVATARPLUS_NATIVE`. Avatar+ Native v1 retains the existing envelope version 1, private routes `msa` and `duo`, discovery, session validation, acknowledgments and dispatch behavior. Legacy SMNBar and earlier Avatar+ checkpoints using `SMNBAR_NATIVE` cannot establish readiness or exchange actions through the new protocol. Namespace separation is not authentication.

Install REN04 on both clients with the previous builds unloaded. Preserve preferences and optional fonts. Use `/avatar ipc` to verify readiness. Do not run both addons within the same client; GUI identifiers and settings migration are still pending REN05/REN06. Mixed-version clients will not coordinate. Rollback: accepted REN03.1 on all participating clients. Live REN04 acceptance subsequently passed 8/8.

Offline validation: 442/442 standard checks passed (247 integration, 34 Target Sync, 62 typography, 72 hotbar, 16 performance, 11 textures). Eight additional mixed-build assertions passed using independently extracted SMNBar v4.4.4.0 modules (255 integration checks including the standard 247; 450 unique checks overall). Run `texlua tests/native_ipc_mock.lua <legacy-smnbar-directory>` for mixed-build isolation; results in `tests/mixed-legacy-results.txt`. The optional mixed-build test now expects isolation, not interoperability. All 25 Lua files passed syntax validation. These are mocked host APIs, not a live IPC capture.

## Avatar+ v5.0.0.0 — REN03.1 corrective checkpoint (historical; accepted 7/7)

REN03 live acceptance passed 9/10; the operating-mode category failed because `/avatar sync` could not leave SOLO without a separate Multibox enable command. The maintainer approved a scoped correction: `/avatar sync` and `/avatar local` now enable Multibox when necessary and select their requested mode. `/avatar solo`, explicit Multibox on/off, and hotbar mode controls retain their existing behavior. Commands before character login are refused. When leaving SOLO during an active local action, either mode command is refused before changing preferences or starting IPC; retry once the action finishes. Existing peer discovery and dispatch safeguards remain intact.

Offline validation: 433/433 checks passed (238 integration, 34 Target Sync, 62 typography, 72 hotbar, 16 performance, 11 textures); 25 Lua syntax checks passed. Ten added assertions and two updated assertions cover all six directed mode transitions, repeated mode commands, blocked input and busy SOLO refusal. Live corrective acceptance subsequently passed 7/7; REN03.1 is the accepted rollback baseline. Install over REN03, retaining preferences and fonts; do not load legacy SMNBar concurrently until REN04 isolates IPC. Legacy GUI branding remains until REN06.

## Avatar+ v5.0.0.0 — REN03 development checkpoint (historical)

REN02 live acceptance passed 7/7 on both clients (maintainer report). REN03 replaces the command root with `/avatar` across the existing handler, help, validation messages and profiler usage; registers and unregisters `avatarplus_preferences`. No aliases are retained, and command matching remains case-insensitive with the existing token boundary and blocked-event handling. All 18 command forms retain their prior behavior; no new subcommands or keyboard changes. Legacy `[SMNBar]` message prefixes and visible GUI identifiers are deliberately retained until REN06.

Current installation: `addons/vanacore/avatarplus/`; load with `/addon load avatarplus vanacore`. Use `/avatar` to open settings. Keep existing preferences and optional local fonts. Do not load legacy SMNBar on either client while testing: IPC still uses the legacy namespace until REN04. Automatic preferences migration remains REN05. Live command collision and gameplay acceptance are pending; rollback to accepted REN02 if necessary.

Offline validation: 423 checks passed (228 integration, 34 Target Sync, 62 typography, 72 hotbar, 16 performance, 11 textures); 25 Lua syntax checks passed. 22 new assertions cover command event key, retired and unrelated commands, settings open/toggle, scale boundaries and invalid input, lock/unlock, case handling, help and bare profiler usage.

## Avatar+ v5.0.0.0 — REN02 development checkpoint (historical; accepted 7/7)

REN01 naming and ATTR05 attribution approved. REN02 changes the native folder and entry point to `avatarplus/` and `avatarplus.lua`, sets technical addon name `avatarplus`, version `5.0.0.0`, maintainer metadata `Lunez (zhalls)` and the approved project description. Native load/unload/present/key and action event registration keys use the approved Avatar+ identifiers. Original attribution and license notices remain intact. No gameplay or rendering logic changed.

This is a transitional development build, not the stable v5 release. Slash commands remain `/smnbar` until REN03; IPC still uses the legacy protocol and event key until REN04. Preferences are read from the new folder with the existing filename format; automatic migration is deferred to REN05. GUI branding and window IDs remain unchanged until REN06, so the About page still reports the legacy version. Full documentation and licensing review follows in REN07. Do not run this checkpoint alongside legacy SMNBar on either client: legacy commands and IPC are not yet isolated. Unload the old addon on all clients before loading Avatar+ on both. Copy existing `preferences_*.cfg` and optional font files into the new folder if needed; no bundled user data or font binaries. Preserve the frozen v4.4.4.0 installation for rollback.

Offline validation: 401 checks passed (206 integration, 34 Target Sync, 62 typography, 72 hotbar, 16 performance, 11 textures); 25 Lua syntax checks passed. Three added integration checks verify the approved name/maintainer, description and action event key. Subsequent maintainer live acceptance passed 7/7.


SMNBar's reliability comes from testing its individual systems as well as how they behave together in the game. The development process combines automated regression tests, native API diagnostics and live gameplay checks. Each tells us something different about the addon; none replaces the others.

**Reference build:** v4.4.4.0 stable (accepted NAT-08 RC1 baseline)  
**Live status:** NAT-07.6 accepted (45/45); NAT-08 native-folder acceptance passed (10/10); historical NAT-07.1 typography and contrast regressions resolved by NAT-07.6; NAT-07 rejected for visual regressions; NAT-06 accepted by maintainer; NAT-05 maintainer-reported gameplay acceptance passed; NAT-03/NAT-04 consolidated acceptance passed; v4.4.3.3 passed 23 functional checks and completed comparative profiling; intermittent Eclipse Bite failure subsequently non-reproducible in all six client/mode checks; v4.4.3.2 profiler baseline recorded on both clients; v4.4.3.1 accepted by maintainer; v4.4.3.0 visually reviewed across all three themes with active recasts; mode accent proximity and full-width header whitespace reported; all three v4.4.2.9 themes visually reviewed; v4.4.2.8 typography accepted by maintainer; v4.4.2.7 slider and +/- controls confirmed working; v4.4.2.6 profile switching passed live testing but slider dragging was unstable. The maintainer reports that v4.4.2.4 passed in-game acceptance; individual scenarios were not itemized. Historical baseline: v4.4.0.0 on VanaCore 0.9.101, CatsEyeXI, two local clients with MultiSend unloaded.

## Running the automated tests

From the `smnbar` addon directory, run either of the following commands in a terminal:

```sh
lua tests/native_ipc_mock.lua
# Alternatively, with TeX Live installed:
texlua tests/native_ipc_mock.lua
```

The test harness requires Lua 5.2 or newer to create separate simulated module environments. The runtime addon itself retains Lua 5.1-compatible syntax.

| File | Purpose |
|---|---|
| `tests/native_ipc_mock.lua` | Standalone regression harness. |
| `tests/mock-results.txt` | Recorded integration assertion results for the NAT-07.6 checkpoint. |
| `tests/target_sync_mock.lua` | Dedicated Target Sync mock checks. |
| `tests/target-sync-results.txt` | Recorded Target Sync results. |

The harness runs outside FFXI and is never loaded by SMNBar during gameplay.

### What the tests cover

The suite loads the actual controller, IPC, remote-control and static palette modules in simulated clients. Additional checks exercise the addon entry point, preferences and mocked interface behavior.

| System | Coverage |
|---|---|
| Summoning | Learned-resource validation, avatar switching, differing active pets and Release sequencing. |
| Blood Pacts | Complementary pairings, exact-rank Healing Ruby, confirmed interactive targets and duplicate suppression. |
| Independent remote control | State snapshots, individual remote actions, same-zone requirements, multiple-peer protection and changed-pet rejection. |
| Native IPC | Handshakes, addressed delivery, acknowledgments, expiration, session replacement, malformed messages and payload limits. |
| Recovery | Offline clients, listener restarts, new processes, stale messages, unavailable IPC and local-only operation. |
| Input and interface | Mode commands and removed aliases, busy-state protection, shortcut cancellation, labels, tooltips and REMOTE behavior. |
| Preferences and lifecycle | Configuration parsing, retained appearance, startup behavior and listener cleanup. |

The host's events, clock, discovery, JSON codec, game resources, input context and command queue are simulated. Texture access and ImGui calls are substituted. The mock codec accounts for serialized size and retrieves cloned tables; it does not independently exercise VanaCore's actual JSON parser.

These tests establish behavior under controlled conditions, not successful live game execution, native rendering or FFI behavior.

### Recorded results — v4.4.2.2

131 standalone checks and seven additional mixed-build checks passed (138 combined). `texlua tests/target_sync_mock.lua` passed 34 additional checks. See the recorded results in `tests/`. For optional mixed-build checks, pass the extracted v4.4.2.1 `smnbar` directory to `texlua tests/native_ipc_mock.lua`. Private routes `msa` and `duo` retain protocol version 1; matching builds remain recommended for live gameplay.

## Settings sidebar regression procedure (v4.4.2.3)

141 standalone checks, seven additional mixed-build checks against v4.4.2.2 (148 combined), and 34 dedicated Target Sync checks passed. The regression harness exercises sidebar navigation, presets, slider mutation, +/- fallback, restore defaults, closing the menu and balanced GUI stacks. These are mocked APIs, not native rendering tests.

The latest rerun on Lua 5.5.0 passed the 141 standalone checks and 34 Target Sync checks. It did not rerun the seven mixed-build checks; the 148 combined result above is the previously recorded run.

The maintainer reports that in-game acceptance passed, including the settings menu. Individual scenarios were not itemized, so the checklist below is a reusable procedure rather than a record of completed cases.

- [ ] Open `/smnbar`, inspect all five pages, confirm text and controls fit at the current resolution.
- [ ] Test sliders, switches, presets, party leader dropdown, closing/reopening, and persistence across reload.
- [ ] Confirm the hotbars remain visually identical at unchanged preference values and Target Sync remains functional.

## Target Sync live validation (v4.4.2.2)

- [ ] On Market, enable Target Sync and select Lunez; verify target changes, manual override when disabled, and persistence after reload.
- [ ] Test hostile, friendly, NPC and cleared leader targets; cleared target must preserve the follower target.
- [ ] Test menu/subtarget protection, local action locks, engaged/dead follower, party departure/rejoin and zoning.
- [ ] Confirm SYNC, LOCAL / REMOTE and SOLO behavior and unchanged Blood Pact dispatch. Test manual casting separately; no independent manual-cast tracker is implemented.
- [ ] Confirm native dropdown rendering and settings reset. Test failed acquisition retry if reproducible.

## Live gameplay regression

The automated suite is useful for catching logic regressions, but the final test is how SMNBar behaves inside FFXI. Use the following checklist when preparing a functional release, selecting the cases relevant to the changes being made.

### Before testing

- [ ] Keep a copy of the last validated release and back up each character's preferences outside the addon directory.
- [ ] Unload the old addon on participating clients and install matching candidate builds.
- [ ] Load SMNBar with MultiSend unloaded; confirm the version and check for console errors.
- [ ] Run `/smnbar ipc` on both clients and confirm one ready peer each and no outstanding requests after discovery. If readiness fails, collect diagnostics before testing remote actions.

### Single-character gameplay

- [ ] Summon an avatar and an elemental spirit, then switch between them and use standalone Release.
- [ ] Confirm pet removal and the two-second minimum Release-to-summon delay during switching.
- [ ] Verify learned-resource checks, recasts, action locks and appropriate refusal of unavailable actions.
- [ ] Exercise hostile current-target abilities, self-targeted area healing, interactive beneficial targeting and Escape cancellation.
- [ ] Check job ability requirements, including Elemental Siphon and Mana Cede.
- [ ] Check keyboard arming, modifier changes, chat input, focus loss and repeat-key handling.

### Coordinated gameplay (SYNC)

- [ ] Start with no pets and request a known summon. Each eligible character should summon once.
- [ ] Repeat with a spirit and an avatar swap.
- [ ] Test the differing learned-summon case: with Light Spirit active on both characters, request Thunder Spirit when only one has learned it. The other should retain Light Spirit; a decline acknowledgment is expected.
- [ ] Verify complementary Blood Pacts, including both directions of a pairing.
- [ ] Test pet-specific abilities with matching and differing pets, plus universal Release, Assault and Retreat.
- [ ] Verify Healing Ruby I and II, Whispering Wind, confirmed interactive targets, and chat, recast and busy rejection.
- [ ] Confirm there is no receiver rebroadcast or unintended repeated command. Inspect dispatch acknowledgments and verify pending requests clear.

### Independent gameplay (LOCAL / REMOTE)

- [ ] Confirm exactly one eligible remote hotbar appears when two connected Summoners are in the same zone.
- [ ] Verify remote learned-only filtering, active pet, abilities and recast displays.
- [ ] Use local summon and keyboard controls; confirm they do not forward to the remote character.
- [ ] Use remote mouse controls for summons and Blood Pacts; confirm only the intended character acts.
- [ ] Change the remote pet or ability availability between snapshot and click; verify the receiver revalidates the request.
- [ ] Check target behavior, same-zone restrictions and multiple-peer protection where additional clients are available.

### Connection recovery

- [ ] Unload and reload a peer, then close and restart a peer process.
- [ ] Verify local gameplay remains available, stale remote controls disappear or become unavailable, and discovery recovers.
- [ ] Confirm missed requests are not replayed after reconnection.
- [ ] Test zoning and session changes.
- [ ] Use inert diagnostics or carefully controlled actions for lost-ACK tests. An unconfirmed request may have executed; do not automatically retry it.

### Interface and preferences

- [ ] Verify layout presets, icon sizes, spacing, expansion direction, position locking and saved appearance settings.
- [ ] Check Shift palettes, shortcut visibility, tooltip behavior and graphical assets.
- [ ] Confirm each character retains its own preferences after reload.
- [ ] Check unloading and reloading for unexpected console errors or lingering listeners.

## Targeted validation — character headers and Multibox (v4.4.2.x)

- [ ] Back up preferences and install matching candidate builds on both clients with MultiSend unloaded.
- [ ] Verify SYNC header, LOCAL / REMOTE labels, SOLO non-expansion and fit at normal scale, 50% and 150%.
- [ ] Exercise all four settings, independent HP/name filters, no-pet and unavailable HP, and reload persistence. Reset must preserve Multibox.
- [ ] Compare local and remote HP with in-game HP during damage, healing, regeneration, release, death and spirit/ avatar replacement. Check stale remote state clears.
- [ ] Verify `/smnbar sync`, `/smnbar local`, `/smnbar solo`, `/smnbar multibox on`, `/smnbar multibox off`, `/smnbar help` and `/smnbar ipc`. Retired commands `dual`, `duo`, `msa` and the indicator `remote` must be rejected.
- [ ] Verify SYNC coordinated summons and complementary Blood Pacts; LOCAL/REMOTE independent commands; SOLO local-only actions, no IPC listener or discovery, no remote forwarding, and reconnect after enable.
- [ ] Test toggling while a local action is in progress; existing local action should finish and deferred forwarding should not occur.
- [ ] Verify old preferences load and new settings persist per character. Restore the rollback build listed below if necessary.

**API Explorer evidence:** `vana.game.pet().hpp` returned numeric values 100, 85 and 63 for the same Fenrir instance; Garuda, Titan and LightSpirit also exposed HP. The diagnostic script reported `No Pet` in two samples after release. Nine preliminary diagnostics completed; exact game-display agreement and latency remain unverified.

## Native IPC validation — historical evidence

The detailed pre-implementation transport measurements and limitations are retained in [tests/TESTING.md](tests/TESTING.md), the primary historical diagnostic record. These establish transport feasibility, not full addon performance or arbitrary multibox scale.

## Performance testing

When investigating performance, identify the workload before interpreting measurements. Useful observations include native state-read frequency, packet decoding workload, resource resolution, snapshot size, IPC delivery timing and overall resource consumption.

Use API Explorer for native observations and the standalone harness for reproducible logic checks. Record the build, runtime, workload, sample count and observation period. Distinguish isolated benchmarks from actual game-client resource usage, and avoid comparing results from different environments as though they were equivalent.

Stop recurring diagnostic listeners and IPC workloads before ordinary gameplay regression testing.

The v4.4.0.0 development record includes five completed two-client resource-profiling scenarios. Earlier optimization benchmarks and their limitations are recorded in [CHANGELOG.md](CHANGELOG.md).

## Release validation and rollback

| Build | Recorded validation status |
|---|---|
| v4.4.2.9 | 170 integration, 34 Target Sync and 31 typography checks passed; live theme acceptance pending. |
| v4.4.2.8 | 159 integration, 34 Target Sync and 31 typography checks passed; maintainer accepted typography. |
| v4.4.2.7 | 159 integration, 34 Target Sync and 21 typography mock checks passed; maintainer confirmed slider and +/- controls work in-game. |
| v4.4.2.6 | 147 integration, 34 Target Sync and 21 typography mock checks passed; live acceptance pending. |
| v4.4.2.5 | 141 standalone, 34 Target Sync and 10 typography mock checks passed; live acceptance pending. |
| v4.4.2.4 | 141 standalone and 34 dedicated Target Sync mock checks passed; optional mixed-build checks against the validated v4.4.2.3 release not rerun; maintainer reported successful live operation. |
| v4.4.2.3 | 141 standalone, seven mixed-build and 34 dedicated Target Sync mock checks passed; maintainer reports in-game acceptance passed. |
| v4.4.2.2 | 131 standalone, seven mixed-build and 34 dedicated Target Sync mock checks passed; maintainer reported successful live operation. |
| v4.4.2.1 | Documentation and metadata revision; 125 standalone and seven mixed-build checks against v4.4.1.1 rerun. No fresh live test claimed. |
| v4.4.2.0 | 125 standalone mock checks and seven mixed-build checks against v4.4.1.1 passed; maintainer reported successful live operation and appearance, without itemized results. |
| v4.4.1.0 | 92 standalone mock checks and seven optional mixed-build checks passed; individual targeted live results not recorded. |
| v4.4.0.0 | 69 original mock checks; maintainer reported 18/18 live gameplay checks passed and five resource-profiling scenarios completed on VanaCore 0.9.101 without MultiSend. |
| v4.3.1.1 | Previous rollback baseline for the original native IPC migration. Uses the older MultiSend-based transport. |

The historical v4.4.0.0 live checklist is reflected in the general regression areas above; the reported 18/18 result does not establish that every individual subcase was separately verified. Live Cait Sith testing was unavailable under the prior server configuration.

The immediate rollback for v4.4.2.4 is the validated v4.4.2.3 release (not the experimental v4.4.2.3e archive). Its archive checksum was not available for this build.

The immediate rollback package for v4.4.2.3 is the unchanged `SMNBar_v4.4.2.2.zip` (SHA-256 `566e460d39d39d92a6eb8dc4eb66bca31ecef48d31f12e716d4ec9833649df04`).

The immediate rollback package for v4.4.2.2 is the unchanged `SMNBar_v4.4.2.1.zip` (SHA-256 `880f8c8019c3aa4a17b6ce5302bd324a0f53846a3462e524a6aee55564de01cd`).

The immediate rollback package for v4.4.2.1 is the unchanged `SMNBar_v4.4.2.0.zip`. The earlier v4.4.2.0 rollback remains v4.4.1.1.

Recorded SHA-256:

```text
61fc32d01f3cba8bc69c73c3c3917fef9c47a9374fa147b03cb56e355aa77c0e
```

If a regression is found, unload the candidate on participating clients, restore the validated package and preserved preferences, and reload matching builds. Do not mix incompatible protocol generations. Rolling back the native IPC migration itself to v4.3.1.1 also requires its earlier dependency configuration.

## Further reading

- [DEVELOPMENT.md](DEVELOPMENT.md) — architecture, action lifecycle, IPC protocol and diagnostic methodology.
- [CHANGELOG.md](CHANGELOG.md) — historical release changes and testing milestones.
- [DEPENDENCIES.md](DEPENDENCIES.md) — runtime requirements and compatibility.

The checklists in this document are reusable test plans, not itemized records of current-version acceptance. The current release acceptance record is below; historical checkpoint results are retained for context.

### Typography live acceptance

Rollback: unchanged v4.4.2.4 archive. Verify first load, reload, all modes, headers, timers (including two digits), shortcuts, tooltips, settings pages and dropdowns, compact/standard presets, different HUD scales, and another addon's font before and after SMNBar drawing. Test with and without optional Inter files.

## Adaptive typography live acceptance

Run `texlua tests/native_ipc_mock.lua`, `texlua tests/target_sync_mock.lua` and `texlua tests/typography_mock.lua` from addon root. Test all four profiles with optional files present and absent; compare 75%, 100%, 150% and minimum icon sizes; verify overlays, mode controls, headers, tooltips, navigation and scrollable settings panels. Confirm profile/scale persistence after reload and character changes, typography-only reset, unchanged icon sizes, and no global font changes. Compare atlas count before and after repeated unload/reload with other addons unchanged; investigate cleanup warnings. The API Explorer reference is [GUI_DIAGNOSTICS.md](GUI_DIAGNOSTICS.md). No native render benchmark or live acceptance is claimed.

## Typography stabilization live acceptance

Preserve installed optional fonts and character preferences. Drag slowly across 75–150% in both directions, pause mid-drag, and confirm that the settings window does not resize or flicker until release. Confirm the pending percentage tracks the drag and the applied percentage changes only after release. Test click, keyboard adjustment if supported, +/- buttons at both bounds, reset, navigation and closing mid-edit. Reload both clients and verify the applied value persists independently of icon scale. Rollback: unchanged v4.4.2.6 ZIP.

### v4.4.2.8 optical normalization acceptance

Compare Hybrid and Rajdhani against Inter and System at identical scale; inspect headers, mode labels, recasts, shortcuts and settings at 75%, 100% and 150%. Verify icon sizes, slider release, +/- controls and saved preferences. Confirm missing Rajdhani fonts do not enlarge fallback faces.

### v4.4.2.9 theme foundation acceptance

Select all three themes in Appearance. Inspect settings, SYNC, SOLO, LOCAL and REMOTE hotbars, spirit and ability rows, hover/pressed colors, tooltips, recast and shortcut overlays. Confirm theme changes do not alter font or icon settings; check 0%, 50%, 100% background opacity. Verify reload and per-character persistence, typography reset independence, Restore defaults, position locking, and other addons' style isolation. Existing layout is retained; no advanced draw-list changes are expected. Rollback: v4.4.2.8.

### v4.4.3.0 hotbar refinement acceptance

Run `texlua tests/hotbar_mock.lua` (12 checks), plus the native IPC (170), Target Sync (34) and typography (31) suites. Inspect all three themes, all modes, both clients, Shift/job ability rows, recast countdowns and shortcut visibility. Check icon selection and dispatch, hover tooltips, deployed-avatar dimming and outlines, header toggles and valid HP values. Test smallest/largest icon and font scales, spacing, position lock, expansion direction, theme opacity and persistence. Compare live geometry and sustained performance before making performance claims. Rollback: v4.4.2.9.


### v4.4.3.1 integrated header and settings acceptance

Run `texlua tests/native_ipc_mock.lua`, `texlua tests/target_sync_mock.lua`, `texlua tests/typography_mock.lua`, and `texlua tests/hotbar_mock.lua` from the addon root. Results: 173 + 34 + 31 + 25 = 263 checks. These mock checks do not exercise the real ImGui rasterizer.

- Check LOCAL / REMOTE, SOLO and combined SYNC with pets present/absent, including long spirit names, low/zero HP, all header visibility preferences, and both expansion directions. The tab should end after its content; native compatibility fallback retains the old silhouette.
- Verify mode-label clearance, especially REMOTE at 115% and 150% font scales and minimum icon size, without changing icon dimensions. Verify ability-row alignment, click targets, recast and shortcut overlays, move/lock behavior, and saved position after reload.
- Inspect all three themes with focused, unfocused and collapsed settings. Verify toggle state, navigation, scroll access to all controls, theme/profile persistence, stable font-scale drag, +/- controls, reset and close. Check at 75%, 100%, 115% and 150% font scale.
- If tab drawing fails in the compatibility runtime, the native full-width background is retained on subsequent frames; a transient first failure frame can lack the intended background. Do not claim a performance gain from mock results. Rollback: v4.4.3.0.

## v4.4.3.2 profiler acceptance

Run `texlua tests/performance_mock.lua` from the addon root (16 dedicated checks). Integration suite: 178; Target Sync: 34; typography: 31; hotbar: 25. Total: 284.

On each client, confirm normal hotbars with profiling disabled. Keep DX12, frame generation, focus/background caps, zone, pet state, visible bars and settings constant across comparable runs. Start with Lunez only: `/smnbar perf start`, leave the same scene and UI state for 60 seconds, then `/smnbar perf stop` and `/smnbar perf report`. Save the complete report externally if needed. Repeat three times under matched conditions before changing builds; separate collapsed, expanded and independent remote scenarios. Confirm reset clears results, reload starts disabled, and commands affect only the issuing client. Compare mean and max callback durations and counts, not generated FPS. Enabled instrumentation overhead is unmeasured. The maintainer recorded the four baseline scenarios on both clients.

## v4.4.3.3 migration acceptance

Run `texlua tests/textures_mock.lua` plus the existing five mock suites. Total: 303 checks. Texture mocks simulate FFI/COM and do not execute native code. First test on one client: load with profiler disabled, inspect icons, switch pets, unload/reload at least three times, check error output and icon stability. Then install matching builds on both and validate all modes, avatar swaps, recasts, Target Sync and settings changes (themes, fonts, scales, opacity), including host-font fallback. Preserve preferences and optional fonts. Compare the same profiler regions with the baseline below; keep renderer, focus, frame limits and scene as similar as possible.

| v4.4.3.2 scenario | Lunez callbacks / seconds / mean ms / max ms | Market callbacks / seconds / mean ms / max ms |
|---|---|---|
| B01 collapsed | 3256 / 101.93 / .1539 / 1.7921 | 5307 / 101.91 / .1485 / 1.6925 |
| B02 expanded (visibility unverified) | 4043 / 130.93 / .1492 / 1.4045 | 6658 / 130.94 / .1448 / 1.9989 |
| B03 combat | 12955 / 261.60 / .3328 / 14.4535 | 8290 / 261.60 / .3376 / 16.7400 |
| B04 settings | 7387 / 170.33 / .2220 / 2.8891 | 6765 / 170.34 / .2450 / 1.9063 |

54,661 total callbacks. B02 pet/remote visibility was not verified; B03 focus distribution differs from B01/B02. Timing includes scheduler effects and instrumentation; no GPU timing. Context-state maxima during B03 were 14.1253 and 16.2672 ms; frequency and causes are unknown. Rollback: v4.4.3.2.


### v4.4.3.3 live comparative results

| Scenario | Lunez callbacks / seconds / mean ms / max ms | Market callbacks / seconds / mean ms / max ms |
|---|---|---|
| C04 collapsed | 5888 / 118.33 / .1414 / 1.2689 | 3846 / 118.36 / .1531 / 5.4514 |
| C05 expanded (pet and remote visible) | 6792 / 135.88 / .3472 / 2.6868 | 4164 / 135.89 / .3866 / 2.8664 |
| C06 combat | 17136 / 370.56 / .2525 / 2.9467 | 11032 / 370.55 / .3089 / 21.5448 |
| C07 settings | 10918 / 260.65 / .2113 / 17.6526 | 11204 / 260.62 / .2252 / 1.8545 |

70,980 total callbacks; 125,641 combined with the prior baseline. Maintainer confirmed C01/C02/C03 (23 functional checks), including reloads, all modes, avatar swaps, textures, themes, IPC and Target Sync. B02 and C05 are non-equivalent: SYNC collapses the remote hotbar, and B02 did not record remote rendering or substantial pet bar work. C06 Lunez remote rendering occurred for 8,752 of 17,136 callbacks versus every B03 callback. Overall mean improved in five of six broadly comparable client/scenario pairs; not a controlled FPS or individual-optimization claim. Context-state spikes in both builds may include alt-tab scheduling; OPT-07 deferred. BUG-01 Eclipse Bite intermittently failed in LOCAL/REMOTE during C06 but all six subsequent client/mode checks passed; possible zoning reset, cause unknown. Monitor for recurrence. v4.4.3.3 accepted as development baseline; v4.4.3.2 rollback.

## v4.4.4.0 NAT-03 development checkpoint

313 mock checks: 185 integration, 34 Target Sync, 39 typography, 28 hotbar, 16 profiler, 11 texture lifecycle. Integration now runs without any Ashita resource manager mock and tests shared local/remote native metadata, configured command spelling, missing description fallback, missing record handling and descending rank selection. Hotbar mocks exercise native-field pet, JA and remote tooltips and stack balance. Run the existing six mock suites from the addon root; syntax checking is separate. These are not native runtime or rendered UI tests.

`tests/nat03_coverage.lua` is a read-only API Explorer diagnostic generated from the actual palette definitions (107 unique command/rank combinations; 130 distinct names). Execute the complete script on the existing live client; no installation or gameplay changes necessary. It reports missing rank candidates, unresolved definitions, incomplete descriptions/names and canonical-name mismatches. `tests/nat03-coverage-archive-results.txt` records offline coverage against the 0.9.100 archived ability table using an emulated case-insensitive exact lookup, not the running host. The archived scan resolved 109 candidates with no incomplete metadata; six configured families had no matching rank. Do not treat missing rank alternatives as missing entire actions. Live 0.9.109 NAT-03E confirmed the same 109/130 candidates and six unresolved definitions, with no incomplete metadata or name mismatches.

Before release, verify local and remote tooltip names/descriptions, JA tooltips, ranked BP selection (e.g. Fire II/IV and Healing Ruby I/II), pet commands, all modes, learned/unlearned actions, and Eclipse Bite after zoning. Use the same native record for local/remote actions and metadata. See NAT-04 below for command dispatch migration.

## NAT-04 development checkpoint

317 mock checks passed: 189 integration, 34 Target Sync, 39 typography, 28 hotbar, 16 profiler, 11 texture lifecycle. Syntax validation passed for all 24 Lua files. The integration mock now requires native `chat.run` mode 1 and `from_addon=true`; no Ashita chat manager mock is provided. Four added assertions cover dispatch exceptions, no broadcast on local failure, clearing pending state and recovery. Mock submission is synchronous bookkeeping, not actual host scheduling.

NAT-04C live echo diagnostics passed ordering, injected mode, event visibility and cancellation; six gameplay probes returned without Lua errors but gameplay execution was not explicitly confirmed. Before final acceptance test summon/release/swap, self-target Ward, enemy-target Rage, JA, interactive `<stpc>` selection/cancellation, explicit remote target, all operating modes, zone transitions and unload during a pending swap. Native queue cancellation after submission is not established.

## NAT-05 acceptance

Offline: 329 checks across six mock suites; 24 Lua syntax checks. The integration mock exercises the actual entry point without Ashita event registration, including release activation, repeat suppression, both Shift keys, blocked events, chat/ImGui bypass, focus loss, extended scan codes and explicit handler removal. Mock tests do not establish actual host lifecycle or resource cleanup.

Live: load matching NAT-05 builds on both clients, play normally with existing hotbars and shortcuts, and reload once. Report only regressions. No additional API Explorer diagnostics required. Roll back to NAT-04 if needed; v4.4.3.3 remains the stable fallback.

## NAT-06 acceptance

Offline: 329 checks across the existing six suites; 24 Lua syntax checks. Entry-point and hotbar mocks explicitly reject imports of common, sugar and switch. Host compatibility initialization and native rendering are not modeled by these mocks.

Live: install matching NAT-06 builds and play normally. Report only regressions; no API Explorer diagnostics. Roll back to NAT-05 if needed.

## NAT-07 acceptance

Offline: 329 checks across six suites (201 integration, 34 Target Sync, 39 typography, 28 hotbar, 16 performance, 11 texture lifecycle); 25 Lua syntax checks. Mocks reject compatibility imports and no longer supply global ImGui enums. These tests do not validate native widget overloads, rendering or actual hitboxes. Live: install in the same directory, open settings and use the hotbars normally, then report regressions. No API Explorer diagnostics. Rollback NAT-06.

## NAT-07.1 acceptance

Offline: 337 checks across six suites (202 integration, 34 Target Sync, 39 typography, 35 hotbar, 16 performance, 11 texture lifecycle); 25 Lua syntax checks. Tests now enforce numeric window masks instead of stubbing them, ID-first ImageButton argument positions, transparent background and tint, unique slot IDs, action routing and native settings close. The rejected NAT-07 screenshots remain the regression reference. Live: install in the same directory, visually check ordinary hotbar/settings operation and play normally. No settings resets or API Explorer diagnostics. Rollback NAT-06. The exact 0.9.109 window-flag behavior is not reproduced offline.


## NAT-07.2 acceptance

NAT-07.1 window geometry was accepted by the maintainer, but font profile switching remained unresponsive and dark transparent avatar artwork lacked contrast. NAT-07.2 preserves native window flags, IDs and geometry. Register available font faces at load when the atlas is unlocked; retain existing deferred registration and fallback during rendering, and use native atlas registration if the top-level call fails without adding a font. Font pushes for settings and hotbars are scoped inside their native windows (including the settings content child). Existing user-installed font files must be preserved; binaries are not distributed. The live typography failure mechanism remains unconfirmed. Summon/spirit image buttons use the existing theme button color as an explicit opaque backing; ability image backgrounds remain transparent. Preserve original availability/deployed tint and action routing. This is a deliberate contrast adjustment rather than a proven pixel-identical restoration of NAT-06. Offline: 341 mock checks (202 integration, 34 Target Sync, 42 typography, 36 hotbar, 16 performance, 11 texture) and 25 Lua syntax checks. Live rendering pending; rollback NAT-06.

Live acceptance: switch font profiles in Appearance and check summon icons against their themed backing. No standalone diagnostics or settings reset.


## NAT-07.3 — Avatar contrast

NAT-07.3 restores opaque white avatar image backgrounds across all three themes in both local and remote summon rows. Spirit rows retain the NAT-07.2 theme button backing; Blood Pact and job ability images retain transparent backing over the existing dark themed controls. No changes to tint, deployed outlines, typography, geometry, artwork or action routing. Twelve new mock assertions cover local and remote avatar/spirit backgrounds across the three themes and unchanged remote ability backing. Offline: 353 mock checks and 25 Lua syntax checks passed. Live visual acceptance and NAT-07.2 typography confirmation remain pending; rollback NAT-06.

## NAT-07.4 — Deployed summon tile dimming

NAT-07.4 corrects GUI-14: when Dim deployed summon is enabled, the deployed summon backing and artwork both use the existing 45% RGB brightness factor, retaining alpha and the independently drawn selection outline. Avatars retain white backing when undimmed; spirits retain their existing theme backing when undimmed. Nondeployed icons, ability backgrounds, availability tinting, typography, geometry and routing are unchanged. The shared renderer covers local, remote and coordinated rows. Offline: 377 mock checks (202 integration, 34 Target Sync, 42 typography, 72 hotbar, 16 performance, 11 texture) and 25 Lua syntax checks passed. Twenty-four new checks exercise toggle state, deployed and nondeployed backing/tint, and outlines across all three themes. Live dimming and typography acceptance remain pending; rollback NAT-07.3 for this correction or NAT-06 for the last fully accepted baseline.

## NAT-07.5 — Native typography registration and preview feedback

NAT-07.5 targets GUI-11, which remained unresolved in live NAT-07.4 testing. Font loading now prioritizes the native addon path and Windows-style separators, with module-source and compatibility addon roots as fallback; Windows fonts use WINDIR when available. Register only the requested profile's faces during frame preparation, following the archived native reference addon's pattern, and defer newly registered faces until the following frame. A later profile change retries missing files or registration failures without repeating an unidentified atlas mutation. The settings preview reports missing/unavailable faces, fallback faces or a mismatch between the requested and active FontId instead of silently claiming the selected face was applied. Font profile preferences and existing optical sizes are retained. No font binaries are included: preserve locally installed Inter/Rajdhani files. All hotbar rendering, dimming, colors, layout and action logic are unchanged. Offline: 387 checks (203 integration, 34 Target Sync, 51 typography, 72 hotbar, 16 performance, 11 texture) and 25 Lua syntax checks passed; ten additional checks cover path resolution, deferred/retry registration, preview feedback and active face matching. The exact live failure mechanism and corrective effectiveness remain unconfirmed. Rollback NAT-07.4 for typography only, or NAT-06 for the last fully accepted baseline.


## NAT-07.6 — Live atlas typeface selection

NAT-07.6 addresses GUI-11 after NAT-07.5 did not restore the hotbar typeface. Live VanaCore 0.9.111 diagnostics NAT-07F-01 and NAT-07F-02 found 110 atlas entries, three registrations of each of the five Inter/Rajdhani variants, and successful direct native PushFont(atlas.Fonts[index], 22) with matching active debug names for Inter Regular, Rajdhani SemiBold and Rajdhani Bold (3/3). These tests verify the native selection contract, not SMNBar live glyph rendering. Resolve exact font debug names from the live atlas, reuse the first matching registered face, and retrieve the actual indexed font object for each push instead of retaining the registration return value. Register only missing faces with available local files; discover new registrations next frame. Refresh the inventory on profile/atlas changes, including selected-face replacement at unchanged count; invalidate measurements when the selected reference changes. Rajdhani body/tooltip can use SemiBold if Medium and Regular are absent. Preview verification compares the active debug name, and measurement caching requires the requested active face. Cleanup only removes registrations verified as created by SMNBar, not borrowed or duplicate pre-existing fonts. Existing icon colors, dimming, geometry, preferences and gameplay are unchanged. Offline: 398 checks (203 integration, 34 Target Sync, 62 typography, 72 hotbar, 16 performance, 11 texture) and 25 Lua syntax checks passed. Eleven new assertions cover direct atlas selection, reuse, fallback, ownership, reindexing, same-count replacement, registration-return mismatch and missing FontId. Subsequent maintainer acceptance on 0.9.111 passed all 45 live cases, including all four font profiles and gameplay. NAT-07.6 is the accepted baseline.

## NAT-08 — Native installation accepted

NAT-07.6 passed 45/45 live acceptance checks and NAT-08 RC1 passed 10/10 native installation checks on VanaCore 0.9.111 (maintainer-reported, two clients). Both are accepted. Stable v4.4.4.0 promotes RC1 without behavioral changes and retains VanaCore's documented low-level D3DX device bridge. See [native migration audit](NATIVE_MIGRATION.md) for evidence, installation, rollback and completed acceptance.

## Stable release acceptance record — 2026-12-31

Maintainer-reported live results, VanaCore 0.9.111, two clients:

| NAT-07.6 category | Passed |
|---|---:|
| Initialization and lifecycle | 4/4 |
| Hotbar layout | 5/5 |
| Typography | 7/7 |
| Themes and icon appearance | 8/8 |
| Deployed summon dimming | 4/4 |
| Settings interface | 5/5 |
| Gameplay and input | 6/6 |
| Multibox functionality | 6/6 |
| **Total** | **45/45** |

NAT-08 RC1 native installation checks (all passed):

1. Native addon loads on both clients.
2. Avatar, spirit and ability icons render.
3. Preferences and positions retained.
4. Settings, themes and font switching work.
5. Summon, release and swap work.
6. Blood Pacts and job abilities work.
7. Keyboard shortcuts and chat input behave correctly.
8. SOLO, SYNC, LOCAL and REMOTE work.
9. Target Sync works.
10. Unload, reload and persistence work.

No reported failures or pending checks. These 55 checks include overlapping scenarios across checkpoints, not 55 unique scenarios. Stable promotion is metadata/documentation only; live results are inherited from the accepted candidate, not a separate live run of the final archive. All six offline suites rerun: 398 checks; 25 Lua files syntax checked.
