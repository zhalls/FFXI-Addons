# Avatar+ technical testing record

## v5.0.0.0 — Stable release (REL01)

Stable v5.0.0.0 (REL01), based on maintainer-approved THEME02. Native VanaCore runtime, nine themes, eleven typography profiles, independent style and visual effects preferences, native multibox and Target Sync. No functional Lua changes since THEME02. Typography complete distribution passed 22/22 live checks; THEME02 received overall maintainer approval, not a separately itemized 21-check report. Offline release rerun: 730 unique checks and 29 Lua syntax checks. Native blur and animation remain deferred; minimum runtime and quantitative rendering overhead are not established.

## Current test commands (v5.0.0.1)

Offline: 730 unique regression checks (269 native integration, 34 Target Sync, 153 typography, 153 hotbar, 16 performance, 11 textures, 44 storage, 42 theme effects, 8 additional mixed-build); 29 Lua files syntax checked. Maintainer subsequently approved THEME02 visually.

Run from the addon root using LuaJIT or texlua (the mock suites support texlua):

```sh
texlua tests/native_ipc_mock.lua
texlua tests/target_sync_mock.lua
texlua tests/typography_mock.lua
texlua tests/hotbar_mock.lua
texlua tests/performance_mock.lua
texlua tests/textures_mock.lua
texlua tests/preferences_storage_mock.lua
texlua tests/theme_effects_mock.lua
# Optional mixed-build isolation: separately extract stable SMNBar v4.4.4.0
texlua tests/native_ipc_mock.lua /path/to/legacy/smnbar
```

The mixed run repeats the standard integration tests; count only its eight additional checks. `nat03_coverage.lua` is historical resource audit tooling, not part of the current regression total. See TEST.md for live acceptance history.


TYPO01: 578 unique checks passed (254 integration, 34 Target Sync, 153 typography, 80 hotbar, 16 performance, 11 textures, 22 storage, 8 extra mixed-build); 27 Lua files syntax checked. Mock tests exercise every profile and style combination, atlas ownership, deferred registration, style cache invalidation, unsupported italic, settings controls, Hybrid-to-System conversion, preference persistence and reset. Live glyph rendering subsequently passed in TYPO01.1-complete.

---

REN07 offline validation: 477 unique checks passed (249 integration, 34 Target Sync, 62 typography, 80 hotbar, 16 performance, 11 texture, 17 storage, 8 additional mixed-build isolation). 26 Lua files syntax checked. Source comparison confirms only comment changes in production Lua; no test scripts changed. All 127 toolbar PNGs and the Apache 2.0 license match the original supplied archive byte-for-byte. No font binaries or user preferences bundled. This is a documentation checkpoint, not a new live acceptance claim.

## Historical checkpoint records

The original material below is retained for continuity. Commands, paths, status and test totals in historical sections apply to their named builds only; use the current section above.

# SMNBar technical testing record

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


For current test procedures and rollback guidance, see [TEST.md](../TEST.md). This file preserves detailed diagnostic evidence and historical test plans. Historical labels and commands in those plans refer to the builds named, not current instructions.

## 4.4.4.0 NAT-07.2 development checkpoint

NAT-07.1 window geometry was accepted by the maintainer, but font profile switching remained unresponsive and dark transparent avatar artwork lacked contrast. NAT-07.2 preserves native window flags, IDs and geometry. Register available font faces at load when the atlas is unlocked; retain existing deferred registration and fallback during rendering, and use native atlas registration if the top-level call fails without adding a font. Font pushes for settings and hotbars are scoped inside their native windows (including the settings content child). Existing user-installed font files must be preserved; binaries are not distributed. The live typography failure mechanism remains unconfirmed. Summon/spirit image buttons use the existing theme button color as an explicit opaque backing; ability image backgrounds remain transparent. Preserve original availability/deployed tint and action routing. This is a deliberate contrast adjustment rather than a proven pixel-identical restoration of NAT-06. Offline: 341 mock checks (202 integration, 34 Target Sync, 42 typography, 36 hotbar, 16 performance, 11 texture) and 25 Lua syntax checks. Live rendering pending; rollback NAT-06.

## 4.4.4.0 NAT-07.1 development checkpoint

337 mock checks passed (202 integration, 34 Target Sync, 39 typography, 35 hotbar, 16 performance, 11 texture lifecycle) and 25 Lua files passed syntax checks. Native argument-contract regression tests cover real numeric masks, explicit open-state tables, stale collapse recovery, ID-first icons, tint/background separation, unique icon IDs, click routing and native settings close. Actual live rendering acceptance remains pending; NAT-06 is the rollback baseline.

## 4.4.4.0 NAT-07 development checkpoint (rejected in live testing)

329 mock checks and 25 Lua syntax checks passed. Native ImGui mocks use local numeric enums and reject compatibility imports. Native icon rendering, widget overloads and hitboxes require live acceptance.

## 4.4.4.0 NAT-06 development checkpoint

329 mock checks passed (201 integration, 34 Target Sync, 39 typography, 28 hotbar, 16 profiler, 11 texture lifecycle); 24 syntax checks. Entry-point and hotbar mocks reject compatibility utility imports. Live acceptance passed per maintainer.

## 4.4.4.0 NAT-05 development checkpoint

329 mock checks passed (201 integration, 34 Target Sync, 39 typography, 28 hotbar, 16 profiler, 11 texture lifecycle); 24 Lua syntax checks. Native entry-point event registration and removal, release shortcuts, Shift selection, repeat and context guards tested with mocks. NAT-03/NAT-04 consolidated gameplay accepted; NAT-05 ordinary gameplay acceptance passed per maintainer; reload not separately itemized.

## 4.4.4.0 NAT-03 development checkpoint

313 checks passed across six mock suites (185 integration, 34 Target Sync, 39 typography, 28 hotbar, 16 profiler, 11 texture lifecycle). The integration mock provides native metadata and no Ashita resource manager; seven new checks cover metadata, command spelling, missing records/description, and rank fallback. Three additional hotbar assertions cover local pet, JA and remote native metadata tooltips. The separate read-only `nat03_coverage.lua` diagnostic tests exact configured palette coverage on the running client. The offline results are from archived VanaCore 0.9.100 data, not the live 0.9.109 host. Live acceptance pending.

## 4.4.3.3 texture ownership and rendering caches

303 mock checks passed: 178 integration, 34 Target Sync, 39 typography, 25 hotbar, 16 profiler, 11 texture lifecycle. Texture lifecycle tests exercise synthetic pointers, duplicate-path reuse, failed-load caching, duplicate load/unload and fresh reload. Typography tests cover cache hits, size/profile/scale changes, eviction, host fallback and failed pushes. Actual native FFI/COM and visual behavior remain pending live testing.

## 4.4.3.1 integrated headers and settings refinement

173 integration, 34 Target Sync, 31 typography and 25 hotbar checks passed (263 total). Added synthetic geometry coverage for content-width tabs, adjacent fills, combined SYNC, no-pet contraction, independently rendered REMOTE, accent gutter, disabled headers, channel/clip cleanup and sticky native fallback. Added settings toggle knob, title-state palette and stable panel height tests. Native visual and lifecycle acceptance pending.

## 4.4.3.0 hotbar refinement

170 integration, 34 Target Sync, 31 typography and 12 hotbar checks passed. Dedicated mocks cover segmented headers, mode accents, selection outline, local/remote/job overlays, compatibility fallback, visibility and balanced stacks. Native rendering and visual acceptance pending.

## 4.4.2.9 shared theme engine

170 integration, 34 Target Sync and 31 typography checks passed. Theme migration, selection, color and opacity routing, invalid-value rejection, independent typography reset, default reset and multi-word preference persistence covered. Live acceptance pending.

## 4.4.2.8 optical normalization

159 integration, 34 Target Sync and 31 typography mock checks passed. Ten additional assertions cover resolved-face compensation, unchanged Inter/System, rounding, scale extremes, size caps and fallback behavior. Maintainer subsequently approved THEME02 visually.

## 4.4.2.7 typography stabilization

159 integration, 34 Target Sync and 21 typography mock checks passed. Added multi-frame drag staging, stable geometry, release commit, cancellation and +/- fallback checks. Maintainer confirmed slider and +/- controls work in-game.

## 4.4.2.6 adaptive typography

147 integration, 34 Target Sync and 21 typography mock checks passed. See `../GUI_DIAGNOSTICS.md` for runtime evidence. Live acceptance pending.

## 4.4.2.5 typography

Run the native IPC, Target Sync and typography mocks from the addon root. Results: 141 native IPC, 34 Target Sync and 10 typography checks passed. Live font rasterization and layout require in-game validation.

## 4.4.2.4 mode terminology

Run `texlua tests/native_ipc_mock.lua` and `texlua tests/target_sync_mock.lua`. Updated assertions cover the SYNC command, case-insensitivity, idempotence, retired DUAL command rejection, help text, busy-state protection and disabled Multibox. Standalone results: 141 and 34 checks passed, respectively. Maintainer subsequently reported successful live operation.

## 4.4.2.3 settings sidebar

Run `texlua tests/native_ipc_mock.lua` and `texlua tests/target_sync_mock.lua`. The standalone suite passed 141 checks; passing the extracted v4.4.2.2 addon directory as the first argument adds seven mixed-build checks. The Target Sync suite passed 34 checks. Added menu navigation, presets, slider mutation/fallback, restore defaults, close and GUI stack checks. The maintainer reports that v4.4.2.3 passed in-game acceptance.

## 4.4.2.2 Target Sync

VanaCore 0.9.101 API Explorer evidence: all three entity lookup methods resolved the same leader; average lookup times were 3.1104 us by index, 4.8544 us by ID and 7.328 us by name (500 each). The read-only server-ID polling benchmark measured 9.9838 us unmatched, 8.2615 us matched and 6.3514 us with no leader target. Packet monitoring first observed seven changes in frame callbacks and zero in packet callbacks, without establishing causal packet IDs or end-to-end latency. The 30.0118-second prototype recorded 920 frames, 893 polls, 887 matched, six successful immediate readbacks and zero failed acquisitions. No blocked, no-target or retry branches were exercised in that prototype. NPC detection was verified separately, not NPC acquisition. These measurements precede production integration and exclude added safeguards.

Packaged integration: 131 standalone and seven mixed-build checks against v4.4.2.1; 34 dedicated Target Sync mock checks. Run `texlua tests/target_sync_mock.lua` and `texlua tests/native_ipc_mock.lua` from the addon root. The maintainer later reported successful live operation, without itemized scenarios.

## 4.4.2.1 maintenance build

Run `texlua tests/native_ipc_mock.lua` from the addon root. For optional mixed-build coverage, pass the extracted v4.4.1.1 `smnbar` directory. Historical results: 125 standalone checks and 132 combined checks. The suite includes the original controller/transport cases plus the new modes, settings, HP validation, remote snapshots and SOLO isolation. Live regression instructions are in [TEST.md](../TEST.md). The maintainer reported successful v4.4.2.0 operation and appearance; no separate live test of v4.4.2.1 is claimed.

### Avatar HP API Explorer evidence (v4.4.2.0)

| Diagnostic | Observation | Time | Returned bytes |
|---|---|---:|---:|
| 1 | Garuda, native pet API, hpp 100 | 0.04 ms | 220 |
| 2 | Garuda, entity lookup, hpp 100 | 0.64 ms | 2439 |
| 3A | Fenrir, hpp 100, numeric | 0.04 ms | 166 |
| 3B | Same Fenrir, hpp 85 | 0.15 ms | 172 |
| 3C | Same Fenrir, hpp 63 | 0.11 ms | 172 |
| 3D | No Pet after release | 0.02 ms | 25 |
| 3E | No Pet 73 seconds later | 0.11 ms | 25 |
| 3F | Titan, hpp 100 | 0.10 ms | 165 |
| 3G | LightSpirit, hpp 100 | 0.07 ms | 171 |

The native `vana.game.pet()` result already contains `hpp`; reuse it instead of the larger entity lookup. The eight native pet samples averaged 0.08 ms; timings are isolated samples, not sustained benchmarks. HP changed across samples for the same pet ID, and the new avatar and spirit returned new identities and numeric HP. Exact display agreement, transition latency, healing and death were not independently measured in these diagnostics.

## 4.4.1.0 historical terminology refinement

The rollback baseline at that milestone was the unchanged `SMNBar_v4.4.0.0.zip` (SHA-256 `46249b5f0bf16b0833155b2198b4f0c0fd24e80058dda4b19770ce5d7e8a77ae`). That baseline subsequently passed 18 live gameplay checks and completed five two-client resource profiling scenarios with MultiSend unloaded. Individual targeted live results for v4.4.1.0 were not recorded.

- Original 69 controller/transport mock checks retained and rerun.
- 23 additional mock checks cover the actual addon entrypoint, preference parsing, new commands and aliases, idempotence, local-only mode selection, GUI labels/tooltips, REM indicator, busy rejection, shortcut cancellation, reload startup and listener cleanup.
- Seven optional mixed-build checks passed against the independently extracted 4.4.0.0 package. Private wire routes remain `msa` and `duo`, protocol version 1. Matching versions remain recommended for live operation.
- The historical combined run recorded 99 passing assertions. The ordinary standalone invocation runs 92; to run all 99, provide the extracted 4.4.0.0 `smnbar` directory as the first argument, for example `texlua tests/native_ipc_mock.lua /path/to/4.4.0.0/smnbar`.
- Rendering tests use mocked ImGui calls, not the native renderer; actual font fit, layout and live command dispatch must still be verified. No saved mode setting exists in either version, so no preference migration is necessary.

### Targeted live regression for 4.4.1.0

1. Back up the 4.4.0.0 installation and character preferences; install 4.4.1.0 on both clients with MultiSend unloaded. Verify version, retained appearance and one ready peer each.
2. Verify SYNC startup, DUAL and REM rendering, mode tooltips, and label fit at the usual scale (also at 50% and 150% if practical). Restore normal scale afterward.
3. Use `/smnbar dual`, `/smnbar sync`, `/smnbar duo`, `/smnbar msa` and `/smnbar help`. Repeated selection must not toggle; the other client's mode must remain unchanged. Busy mode changes must be refused. GUI toggle must behave identically.
4. In SYNC, verify coordinated summoning and a complementary Blood Pact. In DUAL, verify independent local and remote summoning, remote Blood Pact, and no unexpected forwarding. Confirm zero pending ACKs after dispatch. Verify REM is not selectable.
5. Reload and verify SYNC startup, retained appearance and reconnect. If any regression is found, restore 4.4.0.0. No full resource profiling repeat is required unless live testing identifies a problem.

## 4.4.0.0 historical validation record

The original native IPC migration was based on the unchanged `SMNBar_v4.3.1.1.zip` rollback archive. The following transport evidence and original test plan are retained for historical context.

## Pre-implementation live transport evidence

VanaCore 0.9.101, two local clients (Lunez and Market), API Explorer; native IPC communication tested with MultiSend unloaded. This is evidence supplied by the maintainer during the diagnostic session, not a fresh run of these tests against the new addon.

| Test | Result |
|---|---|
| Background performance and payload runs | 459/459 accepted messages delivered; no missing, duplicate, out-of-order, integrity or JSON decode failures observed in these runs |
| Sustained workload | 200 messages; about 30.8 messages/sec (frame-paced sender) |
| Immediate burst | 100/100 received within one receiver frame; 2.3332 ms reception span; instantaneous rates not sustained throughput |
| Forward RTT benchmark | 50/50; mean 29.0957 ms, maximum 53.7055 ms |
| Reverse RTT benchmark | 50/50; mean 42.3269 ms, maximum 78.6674 ms |
| Combined 100 benchmark RTTs | Mean 35.7113 ms |
| Clock comparison | Compatible Market-minus-Lunez offset -0.3878 to +0.0762 ms, conditional on stable clock offset and nonnegative delivery delays across the two tests |
| Exact payload boundary | 8,000 serialized bytes accepted and intact; 8,001 rejected without runtime exception |
| Intentional missing ACKs | Two: application listener removed and entire recipient process closed; native send still returned true; pending requests manually expired |
| Listener recovery | 37.3621 ms RTT; no replay observed after restoration |
| Process restart recovery | 28.6476 ms RTT; new peer process discovered, ungrouped clients, no replay observed after new listener registration |
| Oversized rejection recovery | 8,157 bytes rejected; subsequent valid 172-byte ping acknowledged in 32.6148 ms |
| Total successful RTT exchanges | 103/103 intended successful exchanges; excludes two intentional timeouts |
| Diagnostic cleanup | Listed globals cleared and expected active listeners removed on both clients; internal registry not independently audited |

Limitations: early IPC capture attempts were unsuccessful for an undetermined reason; one earlier client crash had an unknown cause. Clock offset bounds apply to short observed windows, not all future sessions. Native replay monitoring only covered the registered observation periods. Two-client testing is not proof of arbitrary multibox scale. No direct performance comparison to MultiSend was performed. Native transport feasibility was established before implementation; subsequent live gameplay checks were completed on 4.4.0.0.

## Local integration checks

From the addon root, run:

```sh
lua tests/native_ipc_mock.lua
# or, in a TeX Live environment:
texlua tests/native_ipc_mock.lua
```

The isolated harness requires Lua 5.2+ for separate module environments. Runtime addon source retains Lua 5.1-compatible syntax. The harness loads actual `ipc.lua`, `actions.lua`, `duo.lua`, and static palette/pair modules in separate simulated client states. Host events, time, discovery, JSON encoding/decoding, game resources, chat/focus and command queue are mocks. Texture access is substituted; no FFXI connection, VanaCore native execution, GUI/FFI execution or actual gameplay is performed. The mock codec serializes data for size accounting and retrieves cloned tables; it does not independently test the host's JSON parser.

The original 69 assertions (retained in the current suite) cover bidirectional handshake, coordinated summon and swap/learned-resource protection, complementary and exact-rank Blood Pacts, explicit interactive target forwarding and no rebroadcast, independent remote state and click behavior, multi-peer guard, action ACK and timeout (including late ACK), offline and new-process recovery, same-PID listener restart, stale/duplicate/session validation, malformed and oversized input, transport rejection, fallback to local-only behavior, chat protection, zone changes, recast compaction, changed-pet rejection and bounded pending requests.

At that historical milestone, all 12 top-level Lua modules and the mock test script passed syntax checks using the available TeX Live Lua compiler. This is not a LuaJIT runtime test. The release ZIP was checked for integrity; original assets, license, artwork notice and unchanged modules were compared byte-for-byte with the supplied baseline. The test harness is never loaded by the addon.

## Historical live regression plan for 4.4.0.0

This original plan is retained as a record of intended coverage, not a claim that every subcase was individually verified. The maintainer subsequently reported 18/18 live checks passed.

1. Preserve the 4.3.1.1 archive and back up both characters' preferences outside the addon path. Unload the existing addon on both clients. Install matching 4.4.0.0 files and load them with MultiSend unloaded. Confirm the version and no console errors.
2. Regroup the clients normally. Run `/smnbar ipc` on both; verify one ready peer and zero pending requests after the handshake. If not ready, stop before remote action tests and collect both console outputs.
3. In MSA, start with no pets. Click one known avatar on Lunez; verify both independently summon once. Check `/smnbar ipc` for a dispatched ACK, pending=0, and no unexpected counters. Repeat with a spirit, then an avatar swap and the 2-second minimum release sequencing.
4. Reproduce the different learned-spirit case: Lunez knows Thunder Spirit; Market does not. With Light Spirit active, switch to Thunder Spirit. Verify Lunez switches and Market retains Light Spirit. A decline ACK is expected; no automatic retry.
5. MSA pet actions: matching and different pets, universal Release/Assault/Retreat, complementary Blood Pacts, exact-rank Healing Ruby I/II and Whispering Wind, hostile and friendly target selection, ESC cancellation, JA guards, chat/recast/busy rejection, no repeated command.
6. Toggle DUO while idle. Verify exactly one remote row, correct learned-only filtering, pet and recast display, local-only summon/keyboard actions, independent remote mouse actions, same-zone guard and target behavior. Test a pet change and cooldown between snapshot and click.
7. Unload/reload one addon and close/restart a peer; verify local-only actions remain available, no stale remote row, no replay and handshake recovery. Exercise a lost-ACK scenario only with inert diagnostics or controlled actions; inspect uncertain outcomes rather than retrying automatically. Test zone transitions and local session changes.
8. Verify all existing GUI layouts, settings, shortcuts, position persistence, lock behavior, palette artwork, unload/reload cleanup and no unexpected console errors. Test additional clients if available; live Cait Sith testing remains unavailable on the prior server configuration.

If a production regression is observed, unload 4.4.0.0 and restore the untouched 4.3.1.1 package and its required prior configuration. Do not mix protocol versions across clients.

## OPT-B profiler
Run `texlua tests/performance_mock.lua`; see `performance-results.txt` and TEST.md for live baseline procedure.


## NAT-07.3 — Avatar contrast

NAT-07.3 restores opaque white avatar image backgrounds across all three themes in both local and remote summon rows. Spirit rows retain the NAT-07.2 theme button backing; Blood Pact and job ability images retain transparent backing over the existing dark themed controls. No changes to tint, deployed outlines, typography, geometry, artwork or action routing. Twelve new mock assertions cover local and remote avatar/spirit backgrounds across the three themes and unchanged remote ability backing. Offline: 353 mock checks and 25 Lua syntax checks passed. Live visual acceptance and NAT-07.2 typography confirmation remain pending; rollback NAT-06.

## NAT-07.4 — Deployed summon tile dimming

NAT-07.4 corrects GUI-14: when Dim deployed summon is enabled, the deployed summon backing and artwork both use the existing 45% RGB brightness factor, retaining alpha and the independently drawn selection outline. Avatars retain white backing when undimmed; spirits retain their existing theme backing when undimmed. Nondeployed icons, ability backgrounds, availability tinting, typography, geometry and routing are unchanged. The shared renderer covers local, remote and coordinated rows. Offline: 377 mock checks (202 integration, 34 Target Sync, 42 typography, 72 hotbar, 16 performance, 11 texture) and 25 Lua syntax checks passed. Twenty-four new checks exercise toggle state, deployed and nondeployed backing/tint, and outlines across all three themes. Live dimming and typography acceptance remain pending; rollback NAT-07.3 for this correction or NAT-06 for the last fully accepted baseline.

## NAT-07.5 — Native typography registration and preview feedback

NAT-07.5 targets GUI-11, which remained unresolved in live NAT-07.4 testing. Font loading now prioritizes the native addon path and Windows-style separators, with module-source and compatibility addon roots as fallback; Windows fonts use WINDIR when available. Register only the requested profile's faces during frame preparation, following the archived native reference addon's pattern, and defer newly registered faces until the following frame. A later profile change retries missing files or registration failures without repeating an unidentified atlas mutation. The settings preview reports missing/unavailable faces, fallback faces or a mismatch between the requested and active FontId instead of silently claiming the selected face was applied. Font profile preferences and existing optical sizes are retained. No font binaries are included: preserve locally installed Inter/Rajdhani files. All hotbar rendering, dimming, colors, layout and action logic are unchanged. Offline: 387 checks (203 integration, 34 Target Sync, 51 typography, 72 hotbar, 16 performance, 11 texture) and 25 Lua syntax checks passed; ten additional checks cover path resolution, deferred/retry registration, preview feedback and active face matching. The exact live failure mechanism and corrective effectiveness remain unconfirmed. Rollback NAT-07.4 for typography only, or NAT-06 for the last fully accepted baseline.


## NAT-07.6 — Live atlas typeface selection

NAT-07.6 addresses GUI-11 after NAT-07.5 did not restore the hotbar typeface. Live VanaCore 0.9.111 diagnostics NAT-07F-01 and NAT-07F-02 found 110 atlas entries, three registrations of each of the five Inter/Rajdhani variants, and successful direct native PushFont(atlas.Fonts[index], 22) with matching active debug names for Inter Regular, Rajdhani SemiBold and Rajdhani Bold (3/3). These tests verify the native selection contract, not SMNBar live glyph rendering. Resolve exact font debug names from the live atlas, reuse the first matching registered face, and retrieve the actual indexed font object for each push instead of retaining the registration return value. Register only missing faces with available local files; discover new registrations next frame. Refresh the inventory on profile/atlas changes, including selected-face replacement at unchanged count; invalidate measurements when the selected reference changes. Rajdhani body/tooltip can use SemiBold if Medium and Regular are absent. Preview verification compares the active debug name, and measurement caching requires the requested active face. Cleanup only removes registrations verified as created by SMNBar, not borrowed or duplicate pre-existing fonts. Existing icon colors, dimming, geometry, preferences and gameplay are unchanged. Offline: 398 checks (203 integration, 34 Target Sync, 62 typography, 72 hotbar, 16 performance, 11 texture) and 25 Lua syntax checks passed. Eleven new assertions cover direct atlas selection, reuse, fallback, ownership, reindexing, same-count replacement, registration-return mismatch and missing FontId. Subsequent maintainer acceptance on 0.9.111 passed all 45 live cases, including all four font profiles and gameplay. NAT-07.6 is the accepted baseline.

## NAT-08 — Native installation accepted

NAT-07.6 passed 45/45 live acceptance checks and NAT-08 RC1 passed 10/10 native installation checks on VanaCore 0.9.111 (maintainer-reported, two clients). Both are accepted. Stable v4.4.4.0 promotes RC1 without behavioral changes and retains VanaCore's documented low-level D3DX device bridge. See [native migration audit](../NATIVE_MIGRATION.md) for evidence, installation, rollback and completed acceptance.
