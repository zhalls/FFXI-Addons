# Avatar+ development and architecture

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


## Current architecture (TYPO01.1)

TYPO01.1 reconciles all 36 required static TTF variants against nine supplied upstream archives, including exact filenames, weight and italic metadata, absence of variable axes, and basic Latin UI glyph coverage. All 36 catalog names match; no runtime change is necessary. Original license notices for all nine packages are included in fonts/licenses/; exact archive members and SHA-256 hashes are listed in fonts/INVENTORY.md. The 578 unique mock checks and 27 Lua syntax checks were rerun successfully. Font binaries are not distributed; users extract the listed faces locally. Native glyph rendering remains pending.


`avatarplus.lua` owns native lifecycle, input, command setup and rendering orchestration. `actions.lua` validates and dispatches actions; `duo.lua` and `ipc.lua` coordinate peers; `target_sync.lua` mirrors selected targets independently. `preferences.lua` owns `/avatar` and per-character storage. `ui.lua`, `headers.lua`, `theme.lua`, `typography.lua`, `ui_constants.lua` implement presentation; `textures.lua` owns texture lifecycle via the retained host device bridge. `performance.lua` is opt-in instrumentation. Data modules define buttons and complementary pairs.

Technical name `avatarplus`, display name Avatar+, command `/avatar`, IPC `AVATARPLUS_NATIVE` v1. No legacy aliases or preference migration. Current release v5.0.0.0; earlier checkpoints below are historical.

`font_catalog.lua` declares 11 profiles, supported genuine style variants, filenames, system fallback and Rajdhani optical compensation. `preferences.lua` persists family, bold, italic and scale. Hybrid resolves to System. Typography now selects one face across roles while retaining role-specific sizes and cache/ownership safeguards. Font handling uses live atlas debug-name resolution and actual indexed font objects with ownership-aware cleanup. Keep the native font contract verified in NAT-07F-02; do not assume registration return values are usable. Preserve working rendering and gameplay behavior during documentation work.

---

## Historical checkpoint records

The original material below is retained for continuity. Commands, paths, status and test totals in historical sections apply to their named builds only; use the current section above.

# Inside SMNBar — Development and architecture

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


SMNBar has evolved from a graphical Summoner hotbar into a state-aware gameplay interface with its own action controller, configurable presentation layer and native inter-client communication system.

This document takes a closer look at how those systems work, why they were designed the way they are and what developers should consider when maintaining or extending them.

It is intended as a technical reference for developers and anyone curious about what happens behind the hotbar.

**Current reference:** SMNBar v4.4.4.0 stable (accepted NAT-08 RC1 baseline)  
**Tested release runtime:** VanaCore 0.9.111 (minimum version not established)  
**Communication protocol:** Avatar+ Native v1 (REN04; historical SMNBar protocol described below)

## Development philosophy

Several principles have shaped SMNBar throughout v4.x development.

### Understand the game before acting

A hotbar interaction should represent a request to perform an action, not an unconditional instruction to send a command.

By understanding the character's current state, SMNBar can determine whether an action is appropriate before attempting it.

### Every Summoner is an individual

Multiboxing should not assume that participating characters have identical summons, abilities, recasts or active pets.

Each Summoner independently evaluates its own state and remains responsible for executing its own actions.

### Reliability before complexity

Action validation, predictable execution and recovery from unexpected conditions take priority over introducing additional functionality.

Where an action cannot be safely confirmed or completed, SMNBar favors declining or abandoning it rather than repeatedly attempting execution.

### Do less unnecessary work

SMNBar runs alongside the game continuously. Resource lookups, state retrieval, packet processing and rendering should avoid unnecessary work wherever practical.

Optimization should preserve gameplay behavior rather than introduce changes simply to achieve lower benchmark numbers.

### Keep the experience self-contained

The transition to native VanaCore communication removed the need for external command-routing plugins.

SMNBar should continue to take advantage of the capabilities already provided by its runtime environment without introducing unnecessary dependencies.

## Development continuity and established decisions

These decisions are the starting point for future changes; revisit them deliberately rather than inadvertently undoing them.

| Decision | Rationale |
|---|---|
| Native VanaCore IPC, private routes `msa` and `duo` | Remove external command routing while preserving protocol v1 compatibility. |
| Public SYNC, LOCAL / REMOTE and SOLO terminology | Separate coordinated control, independent hotbars and disabled Multibox. Historical labels are mapped in [CHANGELOG.md](CHANGELOG.md). |
| Receiver validates its own action | Characters can have different learned summons, pets, recasts and targets. |
| Validate summon availability before Release | Prevent losing a usable pet when the requested summon is unavailable. |
| Single-flight controller and no automatic remote retries | Avoid overlapping or duplicate actions when delivery is uncertain. |
| Learned-only summon palette | Keep the interface compact and avoid unavailable controls. |
| Reuse existing state refresh and `vana.game.pet().hpp` | Avoid extra API calls, polling and listeners; see [tests/TESTING.md](tests/TESTING.md) for diagnostic evidence. |
| SOLO stops IPC | Ensure genuine local-only execution; accepted local commands may finish. |
| Per-character preferences and retained appearance keys | Preserve existing player configurations; reset does not reset Multibox. |
| One unified package with tests and documentation | Preserve development resources without maintaining two distributions. |
| Separate mock, API and live evidence | Do not treat simulated results as native gameplay verification. |

Use [TEST.md](TEST.md) as the current regression guide, [tests/TESTING.md](tests/TESTING.md) for historical evidence, and [CHANGELOG.md](CHANGELOG.md) for release history. Preserve exact source identifiers and historical commands where technically relevant, while using current public terminology in descriptive prose. Preserve the last working archive before a new implementation.

## Architecture

SMNBar is organized around several cooperating systems, with the action controller at its center.

The interface is responsible for presenting available actions. The controller decides whether those actions can be performed. VanaCore supplies game state, communication, command execution and ImGui rendering. Its low-level device bridge remains for textures.

### Inside the codebase

| Module | Responsibility |
|---|---|
| `smnbar.lua` | Addon lifecycle, event registration, input handling and subsystem coordination. |
| `actions.lua` | Game-state retrieval, resource resolution, action validation, execution and recovery. |
| `ui.lua` | Local and remote hotbars, tooltips, layout and visual presentation. |
| `textures.lua` | Texture loading, resource binding and construction of actionable hotbar buttons. |
| `ipc.lua` | Native client discovery, session management, message validation, action routing and acknowledgments. |
| `headers.lua` | Character header formatting, cached local character-name lookup and HP validation. |
| `duo.lua` | Remote character snapshots, remote hotbar state and independent action requests. |
| `preferences.lua` | Settings GUI, appearance configuration and character-specific persistence. |
| `target_sync.lua` | Optional local target mirroring using VanaCore entity, party and targeting APIs. |
| `msa_pairs.lua` | Bidirectional complementary Blood Pact definitions. |
| `buttons.lua` | Avatar and Blood Pact definitions. |
| `spirit_buttons.lua` | Elemental spirit and associated action definitions. |
| `ja_buttons.lua` | Summoner job ability definitions. |
| `util.lua` | Shared pet-state access. |

### Target Sync (v4.4.2.2)

The entry point calls `target_sync:Update` from the native `present` callback. Disabled or unselected settings return before any Target Sync game reads. The saved name is resolved through the active same-zone party roster every 0.5 seconds; each eligible frame (approximately 60 Hz maximum) resolves the leader by server ID, checks local and leader state, validates the target, compares index and ID, and calls `set_target` only on mismatch. Failed readback is retried after three seconds unless the desired identity changes. Context changes reset transient state. The local live ID and zone must match the cached controller state. The module is independent of control modes and does not dispatch abilities or subscribe to packet events.

Safety scope: menu/subtarget, loading/zoning, non-idle local status and the existing SMNBar action lock suspend sync. A separate manual-casting or buff-state tracker is not implemented. Roster validation is periodic, not instantaneous; entity party slot is also checked per poll. No external source code or raw memory offsets are required. Sidekick served as a behavioral reference; implementation uses the VanaCore API Explorer findings.

### Addon lifecycle

The NAT-05 entry point registers four native VanaCore events:

- `load`
- `present`
- `key`
- `unload`

During loading, SMNBar initializes its action controller, rendering resources, remote control subsystem, native IPC transport and preferences.

During presentation, SMNBar updates input context, maintains peer connections, refreshes remote state where necessary and draws the appropriate hotbars.

The action controller advances through its existing native presentation callback.

During unloading, SMNBar saves pending preference changes, unregisters IPC and action listeners, stops remote control and releases graphical resources.

When extending the addon, use the existing lifecycle rather than introducing duplicate listeners, independent polling loops or parallel action schedulers.

### Key interfaces

| Subsystem | Important interfaces |
|---|---|
| Action controller | `Start`, `Stop`, `Update`, `State`, `Learned`, `Status`, `Get`, `GetPetAction`, `GetJaAction`, `CancelSelection`, `Busy` |
| Remote action handling | `Snapshot`, `Resolve`, `RemoteStatus`, `RemoteExecute`, `ReceiveMSA`, `Complement`, `SetIndependent`, `SetMultibox` |
| Rendering | `MainBar`, `PetBar`, `JaBar`, `RemoteBar`, `Load`, `Unload` |
| Texture management | `Buttons`, `SpiritButtons`, `JaButtons`, `PetButtons`, `PetDefinitions` |
| Remote control | `Toggle`, `Update`, `State`, `Name`, `Status`, `Click`, `Buttons`, `ReceiveData`, `ReceiveAction` |
| IPC | `Supported`, `Ready`, `Action`, `BroadcastAction`, `SendData`, `BroadcastData`, `Status`, `PrintStatus` |
| Preferences | `Start`, `Stop`, `Update`, `Draw`, `Set`, `Reset`, `Preset`, `Save` |

## The action controller

The action controller in `actions.lua` is one of the most significant differences between modern SMNBar and the original implementation.

All supported local and remote gameplay requests pass through this controller.

### Understanding character state

SMNBar retrieves native game-state information through VanaCore:

| Native API | Information |
|---|---|
| `vana.game.self()` | Character identity and zone. |
| `vana.game.pet()` | Current pet state. |
| `vana.game.abilities()` | Learned ability bitfield. |
| `vana.game.spells()` | Learned spell bitfield. |
| `vana.game.recasts()` | Spell and ability recasts. |
| `vana.game.zoning()` | Zone-transition state. |
| `vana.gamedata.find()` | Resource resolution. |

The internal `refresh(force)` function consolidates state retrieval into a reusable snapshot.

State is normally cached for up to 150 milliseconds. Relevant game events mark the snapshot dirty, while action submission forces a fresh read before execution.

This allows the interface to remain responsive without repeatedly retrieving the same information during every rendering operation.

Native state reads are protected against runtime errors. An unavailable snapshot should result in unavailable actions rather than assumptions about the character's state.

### Learned resources and recasts

Resource definitions are resolved through VanaCore and cached, including unsuccessful resource lookups.

Learned spells and abilities are evaluated through their respective bitfields:

- Spell indexes use the resource ID directly.
- Ability indexes use the resource ID plus 512.

Ability recasts use the resolved shared recast ID, while spell recasts use the spell resource ID.

Recast maps may contain numeric or string keys. A missing entry in an otherwise valid recast map is interpreted as zero.

Displayed recast values use 60 raw units per second.

Learning an ability does not necessarily mean it is ready to execute. Ownership and readiness are deliberately treated as separate concepts.

### Validating an action

Before dispatching an action, the controller evaluates:

- Whether the controller is active.
- Whether another action is pending.
- Whether the current action lock has expired.
- Character identity and zone validity.
- Learned spell or ability availability.
- Recast availability.
- Required pet state.
- Applicable targeting and input conditions.

Once accepted, the controller records the relevant resource, character, zone, pet, targeting context, route and timing information.

Only then is the gameplay command submitted through native VanaCore command dispatch.

```lua
vana.chat.run(command, 1, true)
```

The executing client issues its own normal `/ma`, `/pet` or `/ja` command.

A remote client never receives arbitrary gameplay command text to execute.

Native game restrictions, including MP requirements, remain authoritative.

### Single-flight execution

SMNBar maintains one pending controller action at a time.

This helps prevent overlapping requests from interfering with summon transitions, Blood Pact execution or action correlation.

A pending action remains associated with its original character, pet, resource and execution context until it completes, is declined or expires.

The controller does not automatically retry failed actions.

This protection applies to SMNBar-managed actions. It does not intercept or govern every command issued manually or through other addons.

### Avatar switching

Automatic avatar switching existed in the original SMNBar. The modern implementation expands it into a state-confirmed action sequence.

When requesting a different summon, SMNBar first validates the desired summon before releasing the existing pet.

The follow-up summon waits for:

1. Removal of the existing pet.
2. The two-second minimum Release delay.
3. Release acknowledgment or applicable recast evidence.
4. Successful revalidation of the desired summon.

Unexpected pet replacement, identity changes or zone changes cancel the sequence.

Local follow-up actions also require an appropriate focus and chat context. Remote follow-up actions may complete while the executing client is unfocused.

Atomos retains its target-based summoning behavior, while other summons use self-targeting.

This design is especially important in multibox configurations, where one character may know a summon that another does not.

### Completion and recovery

The following values describe the controller's current implementation defaults.

| Behavior | Timing |
|---|---:|
| Cached state lifetime | 150 ms |
| Minimum Release-to-summon delay | 2 seconds |
| Ordinary post-action lock | 1.1 seconds |
| Summon arrival or Atomos acknowledgment lock | 3.1 seconds |
| Observed Blood Pact recast fallback | 2.5 seconds, followed by ordinary lock |
| Standard pending-action deadline | 10 seconds |
| Initial interactive target-selection deadline | 30 seconds |
| Closed-selection cleanup | 150 ms |

Observed active target selection can extend the interactive deadline.

These values are conservative engineering choices based on development observations. They should not be treated as universal FFXI timing guarantees.

Changes to these values should be supported by diagnostics and regression testing rather than assumptions.

## Game events and packet processing

SMNBar observes game events to correlate action requests with changes in game state.

This allows the controller to respond to actual action progress rather than relying exclusively on fixed delays.

SMNBar observes packets; it does not inject them.

### Packet responsibilities

| Packet | Purpose |
|---|---|
| Outgoing `0x01A` | Observe submitted actions and confirmed interactive targets. |
| Incoming `0x028` | Observe relevant player and pet action events. |
| Incoming `0x029` | Identify correlated action rejection messages. |
| Incoming `0x068` | Mark cached state dirty. |
| Incoming `0x0AC` | Mark cached state dirty. |

### Current packet field assumptions

| Packet | Field | Bit offset | Width |
|---|---|---:|---:|
| `0x01A` | Target ID | 32 | 32 |
| `0x01A` | Action category | 80 | 16 |
| `0x01A` | Resource parameter | 96 | 16 |
| `0x028` | Actor ID | 40 | 32 |
| `0x028` | Action category | 82 | 4 |
| `0x028` | Action parameter | 86 | 16 |
| `0x029` | Actor ID | 32 | 32 |
| `0x029` | Target ID | 64 | 32 |
| `0x029` | Message ID | 192 | 16 |

Current action correlation recognizes player ability category 6, summon category 4 and pet Blood Pact completion category 13.

Confirmed interactive Blood Pact targeting requires an unblocked outgoing action with category 9 and a nonzero target ID.

Correlated rejection handling recognizes message codes 88 and 202 modulo 32768, within two seconds of dispatch and before acknowledgment or completion.

These offsets, categories and message IDs describe the implementation's current assumptions. Validate them against runtime diagnostics before modifying packet handling.

### Decoding efficiently

The packet decoder assembles the bytes covering the requested field in little-endian order, then extracts the field using arithmetic operations.

Truncated packet input is guarded against.

Packet data is taken from available string data or a bounded FFI fallback of up to 96 bytes.

The controller avoids decoding unnecessary fields:

- Rejection processing requires a suitable pending request.
- Action category and parameter decoding is deferred until actor and pending-action checks pass.
- Unrelated packets do not require full action correlation.

This is an important example of SMNBar's optimization philosophy: avoid work that is not needed rather than simply performing the same work faster.

## Performance engineering

SMNBar uses several complementary strategies to reduce its continuous runtime workload.

| Strategy | Application |
|---|---|
| State caching | Reuse native game-state snapshots between relevant updates. |
| Dirty-state notifications | Refresh information when meaningful game events occur. |
| Resource caching | Avoid repeatedly resolving identical spell and ability definitions. |
| Metadata caching | Reuse tooltip descriptions and display information. |
| Texture caching | Reuse graphical resources rather than repeatedly loading them. |
| Revision tracking | Rebuild hotbar definitions when relevant state changes. |
| Deferred packet decoding | Decode action fields only when needed. |
| Snapshot encoding cache | Reuse unchanged remote bitfield encodings. |
| Compact recast maps | Omit zero-valued recasts from transmitted snapshots. |
| Reusable rendering arguments | Reduce unnecessary temporary allocations during rendering. |

These optimizations are intended to preserve the existing action lifecycle and gameplay behavior.

When profiling a proposed improvement, distinguish isolated execution benchmarks from total addon resource consumption.

A faster packet decoder does not necessarily translate into an equivalent percentage improvement in overall addon performance.

Historical benchmarks and development results are available in [CHANGELOG.md](CHANGELOG.md).

## Input management

Keyboard handling is coordinated through the addon entry point.

SMNBar distinguishes between a key being pressed, held and released rather than treating every keyboard event as an action request.

### Armed execution

A valid initial key press arms the associated action.

The action executes only when the matching key is released and the input context remains valid.

This allows SMNBar to cancel a pending shortcut if the player changes modifiers, begins typing, loses window focus or changes gameplay modes.

Repeated key-down events do not repeatedly arm an already-held key.

### Input context

The input handler considers:

- Native game-window focus.
- Active chat input.
- ImGui keyboard capture.
- ImGui text-input capture.
- Physical left and right Shift states.
- Ctrl, Alt and Windows/Super modifiers.

Physical Shift controls access to the elemental spirit and job ability palettes.

Ctrl, Alt and Windows/Super suppress SMNBar action shortcuts.

Escape cancels an unsent interactive selection through `CancelSelection`.

Keyboard events remain non-blocking.

### Local and remote input

Keyboard shortcuts index the actual local palette slots.

Remote hotbars are mouse-controlled, ensuring keyboard shortcuts do not unintentionally execute actions on the wrong character.

Mode changes use the same busy-guarded control path whether initiated through the interface or a slash command.

An actual mode change cancels armed keyboard input.

## Interface and rendering

The presentation layer is responsible for translating character state into a readable, actionable hotbar.

It should not independently make gameplay execution decisions that belong to the action controller.

### Textures and button definitions

`textures.lua` associates graphical assets, resource definitions and action callbacks.

Textures are cached by path, including failed-load sentinels, to avoid repeated loading attempts.

Local pet button definitions are rebuilt when the action revision or active pet changes.

Remote button definitions are cached according to the remote character's identity, pet and learned-resource bitfields.

### Adaptive hotbars

The interface uses learned-resource information and current pet state to determine which summons and abilities should be presented.

Ownership, readiness and deployed-summon appearance are separate visual concepts.

A learned summon may be on cooldown. An active summon may be dimmed to indicate deployment rather than unavailability.

Preserve these distinctions when modifying visual indicators.

### Layout management

The renderer responds to changes in preference revision rather than recreating its layout unnecessarily.

Local and remote rows use calculated bounds to avoid ordinary overlap, while ability rows can expand above or below their respective summon bars.

The current implementation does not provide automatic screen-edge fallback.

Developers modifying layout should preserve:

- Balanced ImGui window and style calls.
- Local and remote row alignment.
- Correct Shift-palette transitions.
- Preference-driven dimensions and spacing.
- Texture ownership and cleanup.

## Preferences and persistence

Appearance settings are managed through `preferences.lua`. As of v4.4.2.3, its Draw method provides a sidebar menu with five pages and local styling scoped to the settings window. All edits still flow through the original Set, Preset and Reset functions. Native integer sliders use the mutable value-table convention with +/- fallback on binding failure; navigation state is session-only. The renderer in `ui.lua` and gameplay modules are unchanged. No Sidekick code is imported.

Each character has an independent configuration file stored in the addon directory:

```text
preferences_<character-id>.cfg
```

Preference files use plain `key=value` data rather than executable Lua.

Unknown fields and invalid values are ignored. Supported numerical values are bounded and rounded according to their configuration definitions.

Reads are limited to 8,192 bytes.

### Configuration schema

| Key | Default | Accepted values |
|---|---:|---|
| `scale` | 100 | 50–150 |
| `summon` | 44 | 24–64 |
| `ability` | 32 | 20–54 |
| `hgap` | 2 | 0–8 |
| `vgap` | 2 | 0–8 |
| `window` | 2 | 0–6 |
| `frame` | 2 | 0–6 |
| `opacity` | 100 | 0–100 |
| `hide` | true | Boolean |
| `dim` | true | Boolean |
| `up` | true | Boolean |
| `headers` | true | Boolean |
| `avatar` | true | Boolean |
| `avatarhp` | true | Boolean |
| `multibox` | true | Boolean |
| `locked` | false | Boolean |
| `shortcuts` | true | Boolean |

### Saving preferences

Preference changes increment the configuration revision and mark the configuration dirty.

Writes are debounced by 750 milliseconds to avoid saving repeatedly while the player adjusts a slider.

If a save fails, the next attempt is delayed by ten seconds.

The save process uses:

1. A temporary `.tmp` file.
2. Rotation of the existing configuration to `.bak`.
3. Renaming of the temporary file into place.
4. Attempted restoration if replacement fails.

Character changes flush the previous character's dirty preferences before loading the new character's configuration.

Unloading also flushes pending changes.

### Presets and reset behavior

Layout presets modify scale, icon sizes, spacing and padding.

Reset restores the appearance defaults without resetting ImGui-managed window position.

Preferences remain local to the executing client and are not forwarded to other characters.

The Multibox preference is persisted per character; SYNC versus LOCAL is not. As of v4.4.2.4, `/smnbar sync` selects coordinated control and replaces `/smnbar dual`; private IPC identifiers remain unchanged. Existing appearance keys, including `headers`, retain their saved values; missing new keys inherit defaults. Reset preserves Multibox. On disable, IPC stops, pending outbound acknowledgments and remote snapshots are cleared, and deferred target forwarding is removed. Already accepted local game commands are not revoked. On enable, discovery restarts with a new outer session and SYNC presentation. Other clients may retain the disabled peer in their readiness list until the existing 15-second liveness timeout; remote snapshots expire after three seconds. The disabled client neither accepts nor sends IPC actions.

## Native inter-client communication

Native IPC was introduced in v4.4.0.0 to replace MultiSend as SMNBar's external command transport.

The objective was not simply to remove a dependency, but to consolidate discovery, remote state and action requests into a single communication architecture.

### One transport, two gameplay approaches

`ipc.lua` provides a shared transport for coordinated actions and independent remote control.

A single native IPC registration handles discovery, readiness, action requests, acknowledgments and remote state messages.

Registration key:

```text
avatarplus_v500_ipc
```

The transport requires callable native IPC, JSON and client-discovery APIs.

Successful native registration must return the registration key or literal true.

Transport maintenance runs through the existing frame-driven lifecycle. A second native presentation subscription is not necessary.

If IPC becomes unavailable, local gameplay remains independent of the remote transport.

### Protocol v1

SMNBar communicates using structured JSON messages.

The public mode names changed in v4.4.2.0, but private route identifiers remain `msa` and `duo`.

These identifiers are part of the internal protocol rather than user-facing terminology.

Each message contains an envelope:

```text
tag = AVATARPLUS_NATIVE
v = 1
kind
id
pid
name
zone
session
to
target_session
seq
stamp
body
```

| Field | Purpose |
|---|---|
| `tag` | Identifies Avatar+ native messages. |
| `v` | Protocol version. |
| `kind` | Message category. |
| `id` | Sending character ID. |
| `pid` | Sending process ID. |
| `name` | Lowercased discovery name. |
| `zone` | Sending character's current zone. |
| `session` | Sending client session token. |
| `to` | Destination character ID. |
| `target_session` | Expected destination session. |
| `seq` | Monotonically increasing sequence number within a session. |
| `stamp` | Timestamp from `vana.time.clock()`. |
| `body` | Message-specific data. |

Session tokens are decimal strings derived from the microsecond clock and advanced across local context changes within the loaded module.

Except for broadcast discovery messages, messages require the correct destination identity and session.

### Message types

| Type | Body | Purpose |
|---|---|---|
| `hello` | Empty table | Discover a peer or issue a session-addressed challenge. |
| `welcome` | `ref` | Respond to a recent discovery challenge. |
| `action` | `route`, `intent` | Request a validated gameplay action. |
| `ack` | `ref`, `ok` | Report whether an action was dispatched. |
| `data` | `route`, `data` | Exchange remote control requests and snapshots. |

Broadcast discovery uses destination ID zero and an empty target session.

Welcome messages correlate their reference with a recently transmitted hello sequence.

Other message types require an established ready peer.

### Discovery and readiness

Client discovery uses `vana.clients.list()`.

Discovering another FFXI process does not establish that it is running SMNBar or ready to receive gameplay requests.

Readiness is established through a valid challenge-response exchange between SMNBar clients.

A peer can become unavailable due to:

- Process termination.
- Character identity changes.
- Zone transitions.
- Session replacement.
- Liveness expiration.
- Runtime communication failures.

Local context changes invalidate the existing session and associated pending and peer state.

Peer-session replacement invalidates references to the previous session.

Discovery is polled, so process changes may not be observed immediately.

### Transport defaults

| Setting | Value |
|---|---:|
| Maximum serialized payload | 8,000 bytes |
| Discovery interval | 2 seconds |
| Heartbeat interval | 5 seconds |
| Challenge validity | 5 seconds |
| Peer liveness timeout | 15 seconds |
| Action freshness window | 2 seconds |
| Other message freshness window | 5 seconds |
| Future-clock tolerance | 250 ms |
| Acknowledgment deadline | 1 second |
| Maintenance cadence | Approximately 100 ms |
| Pending action limit | 128 per client |
| Automatic gameplay retries | None |
| Offline action queue | None |

These are implementation choices informed by development diagnostics. They are not proven worst-case guarantees for every host or workload.

### Delivery and execution are different things

One of the most important lessons from native IPC development is that successful transport submission does not establish successful gameplay execution.

The communication path has several distinct stages:

1. Message serialization.
2. Native transport acceptance.
3. Recipient message validation.
4. Recipient action-controller acceptance.
5. Local command submission.
6. Game acknowledgment and action completion.

The native transport can accept a message even if its intended recipient is unavailable.

Similarly, an acknowledgment indicating controller dispatch does not establish that the game successfully completed the action.

### Acknowledgments and expiration

Pending requests are recorded before transport submission.

They are removed following transport rejection, a matching acknowledgment, expiration or peer/session loss.

Acknowledgments arriving at or after their deadline are not treated as successful confirmations.

| Outcome | Meaning |
|---|---|
| `ack_dispatched` | The receiving controller accepted and dispatched the request. |
| `ack_declined` | The receiving controller declined the request. |
| `unconfirmed` | Dispatch was not confirmed before timeout or cancellation. |

An unconfirmed action may still have reached the receiving controller.

A request accepted near the freshness boundary can execute after the sender's acknowledgment deadline has passed.

For this reason, SMNBar must not automatically retry unconfirmed gameplay requests.

The receiver consumes increasing action sequence numbers before dispatch, including declined actions. Duplicate, late or out-of-order action sequences are discarded rather than replayed.

### Trust boundaries

The transport validates protocol version, serialized size, message age, field types, discovery identity, destination identity, zone and peer session.

Remote action names and resources are resolved through explicit allowlists.

Arbitrary remote command execution is not supported.

Logical character and process addressing is not cryptographic authentication. SMNBar's native IPC is designed for trusted local-client communication, not as an authenticated or encrypted network protocol.

Messages are not fragmented. Oversized messages are rejected.

## Coordinated actions — SYNC

Coordinated gameplay is implemented through the shared action controller and native IPC transport.

SYNC is the startup mode when Multibox is enabled; otherwise SOLO is used.

The local controller uses `shared_summon`, `shared_pet` and `shared_ja` to submit eligible local actions and forward corresponding requests to ready peers.

Each peer receives an addressed intent using the internal `msa` route.

### Action intent

```text
kind = summon | ja | pet
name
pet (when applicable)
target_id
```

Names are normalized into lowercase alphanumeric keys and resolved against fixed summon, job ability and pet ability definitions.

A zero target ID indicates definition-based targeting. Interactive abilities require an explicit nonzero target ID.

### Independent validation

The receiving client's `ReceiveMSA` handler resolves the requested action against its own state.

It evaluates character availability, zoning, chat state, learned resources, recasts and pet requirements.

Universal pet commands such as Assault, Retreat and Release can operate across different pet types.

Pet-specific Blood Pacts require a matching normalized pet identity.

Elemental Siphon requires an appropriate elemental spirit, while Mana Cede requires a pet.

Receiving a valid request does not guarantee the receiving character is eligible to execute it.

### Complementary abilities

Complementary Blood Pact definitions are maintained in `msa_pairs.lua`.

The local character attempts the selected ability, while receiving characters resolve the complementary counterpart where one is defined.

The mappings are bidirectional.

Ability rank selection is performed independently on each character, except where exact ranks are necessary to preserve targeting behavior, particularly Healing Ruby I and II.

When adding or changing a pairing, verify both directions and ensure that the receiving action resolves correctly through the existing ability definitions.

### Interactive targeting

Interactive target selections are not immediately forwarded.

SMNBar waits until a matching outgoing action confirms the selected target.

The forwarding context is consumed once, preventing repeated dispatch.

Receiving clients resolve the explicit target through `vana.game.entity_by_id`. Target names must satisfy the existing ordinary alphabetic-name restriction.

Invalid targets are declined rather than opening a remote selection cursor in SYNC.

### Independent outcomes

SYNC does not require same-zone or same-party membership at the transport level.

Normal game restrictions still apply.

A coordinated action may succeed on some characters while being declined by others.

Receiving actions never re-enter outbound SYNC dispatch, preventing rebroadcast loops.

## Independent remote control — LOCAL

LOCAL uses the same native transport but adds remote state snapshots and individually addressed gameplay requests.

The remote hotbar is a representation of another character's state, not a copy of the local character's available actions.

### Selecting a remote Summoner

LOCAL requests remote state approximately once per second.

Ready peers may respond even when their own local operating mode is SYNC.

Remote control requires exactly one responding peer in the same zone.

If multiple eligible peers respond, remote actions are disabled rather than selecting a character arbitrarily.

Remote snapshots expire after three seconds.

Changes in local character identity, zone or peer session invalidate the existing remote state.

### Remote snapshots

The LOCAL data route exchanges state requests and responses.

Request structure:

```text
kind = request
id
zone
seq
session
```

State response:

```text
kind = state
id
to
zone
seq
session
busy
pet = false or {id, name, hpp?}
abilities
spells
recasts = {abilities, spells}
```

The optional numeric `hpp` field is validated as an integer from 0 to 100; missing or invalid HP is omitted. It is sampled from the existing `vana.game.pet()` state. Snapshot expiry suppresses remote HP; no new polling or packet listener is introduced.

The inner LOCAL session and request sequence correlate remote snapshots and action requests.

The outer native IPC session associates the exchange with the actual peer process and current context.

Both layers must remain valid.

### Encoding remote state

Learned ability and spell data are transferred as hexadecimal strings.

| Bitfield | Raw size | Encoded size |
|---|---:|---:|
| Abilities | 224 bytes | 448 characters |
| Spells | 128 bytes | 256 characters |

Encoded bitfields are cached until their values change.

Recast maps omit zero-valued entries, since a missing entry in a valid map is already interpreted as zero.

This helps keep remote snapshots within the 8,000-byte transport limit, but does not guarantee that every possible runtime snapshot will fit.

Oversized snapshots are rejected.

### Displayed state and authoritative state

Remote cooldown displays can extrapolate elapsed time from snapshot receipt.

However, the receiving character's current state remains authoritative when an action is requested.

The remote hotbar must not assume that an apparently available ability is still available at the moment of execution.

### Remote action requests

A remote hotbar interaction produces an addressed action through the internal `duo` route.

```text
zone
pet
request
session
kind
resource_id
```

The action kind is summon, pet or job ability.

A pet ID of zero represents the absence of an active pet.

The receiver verifies the requester, recent snapshot context, inner and outer sessions, current or previous request sequence, duplicate consumption, pet identity and allowlisted resource.

`RemoteExecute` then revalidates the character's current state before submitting the action.

Remote clicks are throttled by 1.1 seconds.

### Targeting and mode changes

Target tokens are resolved on the executing character.

Hostile actions use the executing character's target, while interactive beneficial abilities may still require interaction with that client.

Changing the local operating mode does not cancel a remote action that has already been accepted.

## Diagnostics and investigation

API Explorer has been particularly valuable throughout SMNBar's development.

It provides a way to investigate native VanaCore behavior rather than relying on assumptions about game state, timing or event delivery.

### Useful areas of investigation

| Area | What to examine |
|---|---|
| Character state | Identity, zone and transitions. |
| Pet state | Pet identity, removal, replacement and arrival. |
| Learned resources | Spell and ability bitfields. |
| Recasts | Resource associations, shared cooldowns and raw values. |
| Action events | Actor identity, category, resource and timing. |
| Targeting | Blocked and unblocked outgoing actions. |
| Performance | State-read frequency, unchanged updates and decoder workload. |
| IPC | Payload delivery, discovery, timing, acknowledgment and recovery. |

When investigating an issue, identify the expected behavior, capture the relevant observations and compare them against the controller's actual decision path.

Avoid drawing broad conclusions from a single diagnostic observation.

### IPC diagnostics

The `/smnbar ipc` command provides a view of current transport state.

It can report discovered peers, readiness, pending actions, message errors, duplicate or invalid messages and acknowledgment outcomes.

These counters are maintained in memory and reset when SMNBar is reloaded.

They describe communication and dispatch behavior, not successful in-game action completion.

Offline clients are absent from the discovery list.

### Profiling

Useful performance reports should identify:

- The tested SMNBar and VanaCore versions.
- The runtime and test workload.
- Sample counts and observation periods.
- Whether measurements are isolated or collected during live gameplay.
- Known limitations of the test.

Stop recurring diagnostic listeners and IPC workloads before conducting ordinary gameplay regression tests.

Temporary investigation code should not become part of the distributed addon without a deliberate development decision.

## Testing and regression

SMNBar's development process combines isolated tests, mocked runtime behavior, API Explorer diagnostics and live gameplay validation.

Each provides a different kind of evidence.

| Testing method | What it establishes |
|---|---|
| Syntax validation | Lua source can be parsed by the tested interpreter. |
| Mock regression testing | Expected behavior under controlled simulated conditions. |
| Native API diagnostics | Observed runtime and game-state behavior. |
| Live gameplay testing | Actual behavior in the tested game environment. |
| Resource profiling | Measured resource consumption under a defined workload. |

Passing mock tests does not establish that the live renderer, host APIs or game mechanics behave identically.

### Automated regression suite

The repository includes:

```text
tests/native_ipc_mock.lua
tests/mock-results.txt
tests/TESTING.md
```

The isolated mock suite exercises controller behavior, native transport, remote control, entry-point handling and interface-related logic.

See [TEST.md](TEST.md) for current execution instructions and live regression procedures; [tests/TESTING.md](tests/TESTING.md) retains detailed evidence and historical coverage.

### Regression areas

Changes to SMNBar should be tested against the systems they affect.

- [ ] Addon loading, unloading and listener cleanup.
- [ ] Avatar and spirit summoning.
- [ ] State-confirmed avatar switching and standalone Release.
- [ ] Learned-resource and recast validation.
- [ ] Hostile and beneficial targeting.
- [ ] Interactive target-selection cancellation.
- [ ] Pending-action handling and timeout recovery.
- [ ] Keyboard modifiers, focus and chat safeguards.
- [ ] Coordinated and complementary Blood Pacts.
- [ ] Characters with differing learned summons and active pets.
- [ ] Independent remote hotbars and action execution.
- [ ] Remote connection loss, stale snapshots and session replacement.
- [ ] Mode switching while idle and busy.
- [ ] Layout, scaling, presets and visibility settings.
- [ ] Character-specific preference persistence.
- [ ] Standalone gameplay and multibox communication without MultiSend.

This checklist identifies areas to verify. It is not a record of completed tests for the current release.

### Historical validation context

SMNBar v4.4.0.0 successfully completed live two-client regression testing and resource-profiling scenarios on CatsEyeXI using VanaCore 0.9.101, without MultiSend.

v4.4.2.0 introduces the new mode labels, persistent Multibox gate and native pet HP headers while retaining private IPC routes. The standalone mock suite and mixed-build tests against v4.4.1.1 are recorded in `tests/mock-results.txt`. The maintainer subsequently reported successful live operation and appearance on v4.4.2.0, without individual case results. v4.4.2.1 is a documentation-only maintenance revision with updated version metadata; its immediate rollback is v4.4.2.0. See [TEST.md](TEST.md) for current validation and historical baselines.

## Contributing to SMNBar

Contributions should help preserve the reliability, flexibility and maintainability of the addon.

When developing a change:

- Keep the scope focused.
- Understand the subsystem before modifying it.
- Reuse existing action validation and communication paths.
- Avoid introducing unnecessary runtime dependencies.
- Preserve original attribution and licensing notices.
- Consider both local and multibox behavior.
- Provide reproducible testing evidence.
- Update the relevant documentation.

Protocol changes deserve particular attention because they can affect communication between independently running clients.

If a change introduces incompatibility with previous builds, document it clearly and identify the affected versions.

Bug reports and proposed changes should be submitted through the SMNBar GitHub repository.

## Looking ahead

SMNBar's architecture provides a foundation for continued development without requiring every future improvement to introduce another independent subsystem.

Areas worth exploring include:

- Additional live testing with newer VanaCore releases.
- Larger multibox configurations.
- Compatibility with additional FFXI environments.
- Further validation of summons and abilities unavailable in the current development environment.
- Continued refinement of interface behavior and customization.
- Expanded automated regression coverage.

These are development opportunities rather than committed features or release promises.

The goal remains the same: make Summoner gameplay more intuitive and flexible while keeping the underlying implementation reliable and maintainable.

For project history, see [UPSTREAM.md](UPSTREAM.md).

For individual release changes, see [CHANGELOG.md](CHANGELOG.md).

For runtime requirements, see [DEPENDENCIES.md](DEPENDENCIES.md).

## Typography foundation (v4.4.2.5)

`typography.lua` loads optional Inter or Windows Segoe UI once per addon instance before drawing, waits one frame for the shared atlas, and pairs every successful font push with a pop. It does not clear the host atlas. Font sizes are independent of the existing icon scale in this milestone. Planned themes: Arcane Glass, Modern Tactical and Aetheric Gold, with a future settings dropdown.

## Adaptive typography (v4.4.2.6)

See [GUI_DIAGNOSTICS.md](GUI_DIAGNOSTICS.md) for validated native API behavior. `typography.lua` resolves semantic roles to a profile's face and scaled size. Prepare runs before drawing; lazy registrations become eligible on the next frame. Only owned faces are removed on unload when the atlas identity, lock state and current font permit it. Failed cleanup is logged; no shared atlas clear/compaction is attempted. The module never borrows other addons' registered faces. Preferences persist profile and scale per character; no changes to protocol or action logic. Child-window overlays are retained and fit text to icon dimensions; direct draw-list rendering and themes are deferred. Actual unload timing and clipping require live testing.

## Typography stabilization (v4.4.2.7)

`preferences.lua` holds a transient quantized font-scale draft while the slider is active. Item lifecycle queries immediately follow SliderInt; only a completed edit or a discrete click queues a commit. The commit occurs after the settings drawing scopes are closed, keeping the applied scale and derived geometry fixed throughout a drag. +/- buttons provide discrete adjustments and a compatibility fallback. Navigation, close, reset, character change and unload discard drafts. Existing font resource ownership and gameplay paths are unchanged. The maintainer subsequently confirmed slider and +/- controls work in-game.

## Optical typography normalization (v4.4.2.8)

Resolve the actual ready face before computing the effective role size: round(base * scale / 100 * multiplier), where multiplier is 1.15 for Rajdhani and 1 otherwise. Both Size and Push use the same resolution and rounding; Measure and icon-fit limits remain consistent. No extra registrations or global scale changes. The multiplier is a visual design estimate, not a measured optical equivalence.

## Shared theme engine (v4.4.2.9)

`theme.lua` owns the three palettes, semantic colors, opacity and rounding. `preferences.lua` validates and persists a theme name (including spaces); legacy preferences default to Arcane Glass. The settings renderer consumes palette tokens and scopes style pushes to its window. `smnbar.lua` scopes hotbar style pushes around the existing render calls; `ui.lua` uses theme overlay, text, highlight, mode and background colors. Global style values are not assigned directly. Optional style constants are skipped if unavailable. The existing background opacity is multiplied by theme alpha. Typography is unchanged; no additional font resources are needed. The existing renderer and action dispatch remain intact; custom draw-list geometry is deferred. Live style appearance and host binding behavior require acceptance.

## Hotbar refinement (v4.4.3.0)

`ui.lua` captures button item bounds immediately after the button, then draws recast/shortcut backplates and text through the current window draw list. Font selection is scoped and restored; geometry is constrained to the item rectangle. Failed or unavailable direct drawing retains the legacy nested-child renderer. The actual renderer is not exercised by the mocks. Header fields are rendered with independent semantic colors, while the full original header string remains available to mode tooltips. The theme scope explicitly removes inherited frame borders; icon artwork, layout preferences, typography and gameplay modules are unchanged. No atlas-wide operations or global style assignments are introduced. Run `texlua tests/hotbar_mock.lua` in addition to the three existing suites.


## Integrated headers and settings refinement (v4.4.3.1)

The integrated tab is a presentation-only silhouette in the existing `smnbar` / `smnbar_remote` window. After a capability probe frame, `begin_tab` suppresses the native window background, splits the draw list, and renders the original native widgets in channel 1. `draw_header` records the actual rightmost item and next-row position; the main/remote icon row records the mode/button rectangles. `finish_tab` switches to channel 0, draws two adjacent non-overlapping rounded fills, restores clipping, and merges channels. Geometry is bounded by the current window; auto-resize may settle on the following frame. The tab width follows header content, subject to window bounds. The existing full-width background remains the fallback if the compatibility binding lacks the necessary methods or fails; a detected failure is latched for that window until addon reload, avoiding repeated fallback oscillation. Headers off use the normal body-only window. No change to window IDs, native move targets, icon dimensions, anchor computations, or ability rows. The empty transparent region is still part of the existing ImGui window rectangle.

Mode width is derived from the maximum measured width/height of SYNC, LOCAL, REMOTE and SOLO, plus explicit accent gutter and frame padding. Native ButtonTextAlign shifts label centering into the remaining text region; if unavailable, the widened control preserves a clearance margin. The shared control width is allowed to grow when the selected typography needs more room. The original mode labels and click behavior remain intact.

Settings retain native window/child widgets, scoped title-state colors, compact page-specific panel heights, inset navigation and content, and semantic preview colors. Pill toggles use native buttons for input and optional draw-list circles; no extra font resources are registered. The applied scale determines panel dimensions, never the pending font-slider draft. Distinct card windows and navigation icons are deliberately deferred to avoid additional clipping/layout complexity. Native draw-list behavior still requires live acceptance; `tests/hotbar_mock.lua` models geometry, draw-channel ordering, fallback and stack balance, but does not run the real renderer.

## OPT-B: callback performance profiler (v4.4.3.2)

`performance.lua` maintains a fixed set of aggregate counters per local client. `vana.time.clock()` supplies elapsed seconds, converted to milliseconds. Disabled hooks do not read the clock or allocate samples. Enabled hooks add timing and aggregation overhead; the reported present total includes internal instrumentation. There is no percentile estimate, GPU timestamp, process CPU utilization or allocation measurement. The clock is elapsed time, not exclusive CPU time. Only completed regions count; conditionally skipped IPC and remote bar calls are omitted. Theme push and pop are two separate calls in the theme row. Settings and bar functions can return early, so their counts represent calls, not visible frames. Actions update is a separate native callback, not included in the present total. Do not sum nested regions with present or interpret counts as displayed FPS. Report output is on demand and can disturb live measurement; stop before reporting. Clock failures disable profiling. Sessions are not persisted.

TEX-01 on VanaCore 0.9.109: graphics.info confirmed running d3d12; bundled documentation identifies ui.add_image as a file import and ui.image as a managed box, neither a drop-in ImGui texture loader. Native menu and Auction House use D3DX with game device and explicit COM Release. Ashita 4.16/4.30 helpers warn against gc_safe_release for textures. The v4.4.3.2 textures.lua used that helper and a path cache; v4.4.3.3 replaces it with explicit ownership. No DX12-specific rewrite or performance gain has been demonstrated. The no-argument image probe unexpectedly opened a dialog; use documentation and source inspection rather than repeating it.

## OPT-C/D and OPT-06 (v4.4.3.3)

The texture subsystem now uses `vana.ashita.object('device')`, D3DX file creation and explicit COM Release. The path cache owns one pointer holder per successful load; duplicate requests borrow it, failures are cached, and duplicate Load/Unload calls are guarded. The device is borrowed, not released by SMNBar. Button references are cleared before texture destruction; remote snapshots are cleared by duo:Stop before ui:Unload. No DX12-specific API or speedup is claimed. Native COM calls must be validated in game; protected calls do not guarantee protection against native crashes.

Owned-face text measurement cache: 2,048 entries, indexed by resolved face, effective pixel size and text. Invalidate on profile/scale/ready-face changes or cleanup. Unowned host fallback and failed pushes are not cached. Mode width/height and overlay fitting reuse depend on the typography generation and preference revision; overlay cache bounded to 256 entries. Actual item rectangles and final direct overlay measurements remain live. Theme colors are immutable; packed color cache uses weak table keys, and opacity-derived colors are rebuilt on preference revisions. Normalized pet/button names use a 128-entry cache.

### Dependency audit

| Interface | Classification / disposition |
|---|---|
| Native state, recasts, IPC, target sync, clock, preferences commands | NATIVE; unchanged |
| d3d8 Lua module | MIGRATE; removed from production texture/UI imports |
| vana.ashita.object, D3DX, FFI, bit | VanaCore low-level interface/runtime; retain |
| common | REMOVED as a direct dependency in NAT-06; host transitive use not excluded |
| compatibility imgui | REMOVED as direct import in NAT-07; NAT-07 rejected; NAT-07.6 accepted (45/45); NAT-08 native-folder acceptance passed (10/10) |
| AshitaCore resource metadata | MIGRATED in NAT-03 checkpoint; live palette coverage verified |
| AshitaCore QueueCommand | MIGRATED in NAT-04 checkpoint; gameplay acceptance passed |
| ashita.events load/present/key_data/unload | MIGRATED in NAT-05; maintainer-reported live acceptance passed |

This release is a VanaCore-first migration step, not a native-only addon. Continue using the existing installation directory. OPT-07 context-state spike analysis is deferred; the profiler remains unchanged for comparison.


## NAT-03: native resource metadata (v4.4.4.0 development checkpoint)

NAT-03B on VanaCore 0.9.109 resolved 22 of 24 representative names with string names/descriptions and recast IDs. Aero and Aero III were not ability records; NAT-03C confirmed spell IDs 154 and 156, with Aero II/IV separately resolving to ability IDs 593/597 and spell IDs 155/157. NAT-03C scanned 605 records in the 0–2047 range, finding 118 in the selected recast groups with complete name and description metadata. These include 70 Rage and 43 Ward records (including their generic commands) and five other pet/SMN records. Eclipse Bite is the canonical ability name (ID 534), already spelled correctly in the palette. These results establish metadata availability for the tested records, not exact equivalence to every historical Ashita tooltip.

`actions.lua` now builds `resource.metadata` from the same native ability record already used for action identity. The resource cache remains keyed by lowercase configured name and retains configured command spelling (`resource.name`) separately from canonical display name (`metadata.name`). `metadata.description` is a string, with empty fallback if absent. If a native record is absent, return no resource; preserve the existing descending rank search, ability availability checks, spell category and recast semantics. No separate Ashita metadata call/cache or new runtime dependency. Local pet and JA tooltips and remote tooltips consume `.name`/`.description`. Texture and remote button constructors forward the metadata table unchanged, requiring no edits.

The audit of the actual palette Lua modules yields 107 distinct command/rank definitions and 130 distinct rank candidates. An exact case-insensitive lookup emulation against the archived VanaCore 0.9.100 `abilities.lua` resolves 109 candidates, with complete metadata for those candidates. Six definitions have no matching rank (Bitter Elegy, Chinook, Katabatic Blades, Lunatic Voice, Regal Gash, Wind's Blessing); do not remove definitions or create guessed resource IDs. The other missing candidates are lower/intermediate rank alternatives. The native action path already required a native ability record, so archived absence alone does not establish a new regression. NAT-03E on live 0.9.109 confirmed identical coverage: 109 candidates resolved, no incomplete metadata or name mismatches, six unresolved definitions. Native-only entry point and lifecycle migration remain pending.

## NAT-04: native command dispatch

NAT-04B runtime documentation identifies `vana.chat.run(line, mode, from_addon)` as next-frame command submission, with mode 1 for typed input and `true` for addon-originated alias handling. NAT-04C observed five ordered, unblocked injected mode-1 command events, with mean dispatch-to-event latency 12.62 ms (range 11.12–14.46 ms); the cancelled task did not run. Scheduled 250/500 ms callbacks ran at 257.58/502.46 ms. Six gameplay probes returned without Lua errors (delayed swap scheduling only); gameplay outcomes were not explicitly confirmed.

`actions.lua` replaces the sole production `QueueCommand(-1, line)` call with `vana.chat.run(line, 1, true)` inside the existing protected dispatch path. Command text, pending state, IPC, target placeholders, packet acknowledgment and confirmed-release minimum two-second follow-up remain unchanged. No new task scheduler is introduced: the existing update loop revalidates the summon and cancels pending controller work on stop/context change. Already submitted native command cancellation is not established. Do not infer server completion from dispatch or assume exact equivalence of the old -1 queue mode and native mode 1.

## NAT-05: native lifecycle and keyboard

The entry point registers native load/unload and attaches render/input handlers after initialization, so the action controller is registered first. Explicitly remove the input/render handlers before existing subsystem shutdown. The native `key(wparam, lparam, blocked)` callback uses scan bits 16–23, extended bit 24, repeat bit 30 and release bit 31. Preserve the existing physical hotkey layout, release-triggered activation, Shift selection, Escape cancellation and non-consuming return value. Ignore previously blocked actions and prevent orphan repeats from arming. Cancel armed keys on modifier/context changes; clear held keys on observed focus loss and unload. Ctrl/Alt/Super continue to use the existing ImGui context. Native key suppression was verified for W, but is intentionally not enabled in SMNBar because NAT-04 returned false. Live conditional Shift+1 logic passed; actual addon lifecycle, focus edge cases and held-number repeat behavior require normal acceptance. The final standalone async diagnostic returned no observable result, so it does not establish task ordering or actual unload behavior.

## NAT-06: remove direct common dependency

Removed the two imports from `smnbar.lua` and `ui.lua`; no utility replacement was necessary. Audited production imports and Lua extension usage against the archived VanaCore 0.9.100 common wrapper. Its sugar/switch helpers are not used directly by SMNBar. The archived compatibility ImGui 4.30 DisplayPopup helper uses these extensions but is not called by SMNBar. No host-level independence claim. Entry-point and hotbar mocks now reject common, sugar and switch imports; all six suites passed (329 checks) and all 24 Lua files passed syntax checks. Live acceptance passed per maintainer; no diagnostic scripts required.

## NAT-07: native ImGui

Three import sites now use `vana.imgui`. Theme, preferences and UI use scoped numeric constants from `ui_constants.lua` instead of host globals. Begin uses nil p_open; BeginChild uses explicit zero child/window flags. Preserve texture pointers, ImageButton argument shape, font ownership, draw-list fallback, layout names and gameplay logic. The archived VanaCore 0.9.100 drawing docs describe native and Ashita Lua call equivalence; exact live ImageButton and draw-list behavior is not proven by mocks. All six suites passed (329 checks) and 25 Lua files syntax-checked. Native-only installation remains pending NAT-08.

## NAT-07.1: native ImGui corrective build

NAT-07 live visual acceptance failed. The corrective build uses the ID-first native ImageButton signature (`id, texture, size, uv0, uv1, background, tint`), supported by offline inspection of the archived 0.9.100 native binding. Its texture-first overload reads frame padding in slot five, background in six and tint in seven; NAT-07 omitted the padding argument. Native Begin now receives a documented one-item boolean table rather than nil, and hotbars explicitly clear stale collapse state. The archived binding reads flags from argument three even with nil, so the exact cause of ignored flags on live 0.9.109 remains unverified. The documented native open-state contract is selected defensively; the settings native close control updates the existing menu state. Existing enums, window identifiers, settings schema, layout and gameplay controller are unchanged.

The prior mocks discarded or replaced bitwise flag combinations with sentinel values and asserted the obsolete image call shape. Corrected mocks assert real masks, transparent background, final tint, unique IDs, local/remote routing and settings close. 337 checks (202 integration, 34 Target Sync, 39 typography, 35 hotbar, 16 performance, 11 texture) and 25 syntax checks passed. No native runtime rendering claim. Roll back to NAT-06 if the correction fails. No standalone diagnostics required.


## NAT-07.2: typography and icon contrast

NAT-07.1 window geometry was accepted by the maintainer, but font profile switching remained unresponsive and dark transparent avatar artwork lacked contrast. NAT-07.2 preserves native window flags, IDs and geometry. Register available font faces at load when the atlas is unlocked; retain existing deferred registration and fallback during rendering, and use native atlas registration if the top-level call fails without adding a font. Font pushes for settings and hotbars are scoped inside their native windows (including the settings content child). Existing user-installed font files must be preserved; binaries are not distributed. The live typography failure mechanism remains unconfirmed. Summon/spirit image buttons use the existing theme button color as an explicit opaque backing; ability image backgrounds remain transparent. Preserve original availability/deployed tint and action routing. This is a deliberate contrast adjustment rather than a proven pixel-identical restoration of NAT-06. Offline: 341 mock checks (202 integration, 34 Target Sync, 42 typography, 36 hotbar, 16 performance, 11 texture) and 25 Lua syntax checks. Live rendering pending; rollback NAT-06.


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
