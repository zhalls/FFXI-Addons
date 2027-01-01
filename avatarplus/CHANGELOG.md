# Avatar+ changelog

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

## v5.0.0.0-dev-REN08 — Final rebranding baseline

Maintainer accepted REN07 documentation. REN08 verifies the approved Avatar+ brand, avatarplus runtime identity, all 18 /avatar command forms, independent IPC and preferences, and renamed GUI identifiers. No functional Lua changes; only the checkpoint comment is updated. Legacy references in production Lua are confined to attribution/history comments. No legacy migration or aliases. All 477 unique offline checks passed (including eight additional mixed-build isolation checks); 26 Lua files syntax checked. Original Apache license and 127 toolbar PNGs remain byte-identical to upstream. No font binaries or personal preferences packaged. The artwork redistribution caveat remains open. Live acceptance evidence is inherited from the prior checkpoints; no new full in-game test is claimed. TYPO01 is next; this is not the stable v5 release.

## v5.0.0.0-dev-REN07 — Documentation and attribution

REN06.2 accepted 8/8 by the maintainer. Consolidated current installation, commands, dependencies, architecture, testing and attribution; archived the former README as README_HISTORY.md. Historical checkpoint records are explicitly labeled. No behavior changes. Retain original Apache 2.0 license and upstream notices; clarify modified source headers, artwork provenance limitations and separate font notices. Expanded typography and themes remain deferred. Rollback: REN06.2.

REN07 offline validation: 477 unique checks passed (249 integration, 34 Target Sync, 62 typography, 80 hotbar, 16 performance, 11 texture, 17 storage, 8 additional mixed-build isolation). 26 Lua files syntax checked. Source comparison confirms only comment changes in production Lua; no test scripts changed. All 127 toolbar PNGs and the Apache 2.0 license match the original supplied archive byte-for-byte. No font binaries or user preferences bundled. This is a documentation checkpoint, not a new live acceptance claim.

## Historical records (through REN06.2)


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


From modernizing the original Summoner hotbar to introducing native multibox control, SMNBar has evolved considerably throughout the v4.x series.

This changelog follows that development, documenting new features, improvements, fixes and meaningful testing milestones.

Releases are listed newest first.

Current public terminology is used where appropriate: **SYNC** means coordinated control, **LOCAL / REMOTE** means independent control, and **SOLO** means Multibox disabled (introduced in v4.4.2.0). DUAL was the previous label for coordinated control; earlier labels included MSA / DUO and, in v4.4.1.0, SYNC / DUAL / REM. Historical command names and private protocol identifiers are retained where they matter. The `/smnbar dual` command selected independent control in v4.4.1.0 and coordinated control in v4.4.2.0 through v4.4.2.3, before being replaced by `/smnbar sync`.


---

## v4.4.4.0 — Stable native VanaCore release (2026-12-31)

- Complete NAT-01 through NAT-08 and promote accepted RC1 without behavioral changes.
- Native installation in `addons/vanacore/smnbar`; no external Ashita installation or MultiSend required. Retain the VanaCore-provided D3DX device bridge.
- Preserve all modes, settings, protocol identifiers, typography, textures and original attribution.
- Maintainer-reported acceptance: NAT-07.6 45/45 and NAT-08 RC1 10/10 on VanaCore 0.9.111, two clients. GUI-01–14 closed; no reported outstanding defects.
- Release verification: 398 offline regression checks and 25 Lua syntax checks. See [TEST.md](TEST.md) and [NATIVE_MIGRATION.md](NATIVE_MIGRATION.md).
- This is the frozen v4.x baseline; rename and expanded font options are deferred to future development.

## v4.4.4.0 — Live atlas typeface selection (development checkpoint: NAT-07.6)

NAT-07.6 addresses GUI-11 after NAT-07.5 did not restore the hotbar typeface. Live VanaCore 0.9.111 diagnostics NAT-07F-01 and NAT-07F-02 found 110 atlas entries, three registrations of each of the five Inter/Rajdhani variants, and successful direct native PushFont(atlas.Fonts[index], 22) with matching active debug names for Inter Regular, Rajdhani SemiBold and Rajdhani Bold (3/3). These tests verify the native selection contract, not SMNBar live glyph rendering. Resolve exact font debug names from the live atlas, reuse the first matching registered face, and retrieve the actual indexed font object for each push instead of retaining the registration return value. Register only missing faces with available local files; discover new registrations next frame. Refresh the inventory on profile/atlas changes, including selected-face replacement at unchanged count; invalidate measurements when the selected reference changes. Rajdhani body/tooltip can use SemiBold if Medium and Regular are absent. Preview verification compares the active debug name, and measurement caching requires the requested active face. Cleanup only removes registrations verified as created by SMNBar, not borrowed or duplicate pre-existing fonts. Existing icon colors, dimming, geometry, preferences and gameplay are unchanged. Offline: 398 checks (203 integration, 34 Target Sync, 62 typography, 72 hotbar, 16 performance, 11 texture) and 25 Lua syntax checks passed. Eleven new assertions cover direct atlas selection, reuse, fallback, ownership, reindexing, same-count replacement, registration-return mismatch and missing FontId. Subsequent maintainer acceptance on 0.9.111 passed all 45 live cases, including all four font profiles and gameplay. NAT-07.6 is the accepted baseline.

## v4.4.4.0 — Native typography correction (development checkpoint: NAT-07.5)

NAT-07.5 targets GUI-11, which remained unresolved in live NAT-07.4 testing. Font loading now prioritizes the native addon path and Windows-style separators, with module-source and compatibility addon roots as fallback; Windows fonts use WINDIR when available. Register only the requested profile's faces during frame preparation, following the archived native reference addon's pattern, and defer newly registered faces until the following frame. A later profile change retries missing files or registration failures without repeating an unidentified atlas mutation. The settings preview reports missing/unavailable faces, fallback faces or a mismatch between the requested and active FontId instead of silently claiming the selected face was applied. Font profile preferences and existing optical sizes are retained. No font binaries are included: preserve locally installed Inter/Rajdhani files. All hotbar rendering, dimming, colors, layout and action logic are unchanged. Offline: 387 checks (203 integration, 34 Target Sync, 51 typography, 72 hotbar, 16 performance, 11 texture) and 25 Lua syntax checks passed; ten additional checks cover path resolution, deferred/retry registration, preview feedback and active face matching. The exact live failure mechanism and corrective effectiveness remain unconfirmed. Rollback NAT-07.4 for typography only, or NAT-06 for the last fully accepted baseline.

## v4.4.4.0 — Deployed summon tile dimming (development checkpoint: NAT-07.4)

NAT-07.4 corrects GUI-14: when Dim deployed summon is enabled, the deployed summon backing and artwork both use the existing 45% RGB brightness factor, retaining alpha and the independently drawn selection outline. Avatars retain white backing when undimmed; spirits retain their existing theme backing when undimmed. Nondeployed icons, ability backgrounds, availability tinting, typography, geometry and routing are unchanged. The shared renderer covers local, remote and coordinated rows. Offline: 377 mock checks (202 integration, 34 Target Sync, 42 typography, 72 hotbar, 16 performance, 11 texture) and 25 Lua syntax checks passed. Twenty-four new checks exercise toggle state, deployed and nondeployed backing/tint, and outlines across all three themes. Live dimming and typography acceptance remain pending; rollback NAT-07.3 for this correction or NAT-06 for the last fully accepted baseline.

## v4.4.4.0 — Avatar contrast (development checkpoint: NAT-07.3)

NAT-07.3 restores opaque white avatar image backgrounds across all three themes in both local and remote summon rows. Spirit rows retain the NAT-07.2 theme button backing; Blood Pact and job ability images retain transparent backing over the existing dark themed controls. No changes to tint, deployed outlines, typography, geometry, artwork or action routing. Twelve new mock assertions cover local and remote avatar/spirit backgrounds across the three themes and unchanged remote ability backing. Offline: 353 mock checks and 25 Lua syntax checks passed. Live visual acceptance and NAT-07.2 typography confirmation remain pending; rollback NAT-06.

## v4.4.4.0 — Typography and icon contrast correction (development checkpoint: NAT-07.2)

NAT-07.1 window geometry was accepted by the maintainer, but font profile switching remained unresponsive and dark transparent avatar artwork lacked contrast. NAT-07.2 preserves native window flags, IDs and geometry. Register available font faces at load when the atlas is unlocked; retain existing deferred registration and fallback during rendering, and use native atlas registration if the top-level call fails without adding a font. Font pushes for settings and hotbars are scoped inside their native windows (including the settings content child). Existing user-installed font files must be preserved; binaries are not distributed. The live typography failure mechanism remains unconfirmed. Summon/spirit image buttons use the existing theme button color as an explicit opaque backing; ability image backgrounds remain transparent. Preserve original availability/deployed tint and action routing. This is a deliberate contrast adjustment rather than a proven pixel-identical restoration of NAT-06. Offline: 341 mock checks (202 integration, 34 Target Sync, 42 typography, 36 hotbar, 16 performance, 11 texture) and 25 Lua syntax checks. Live rendering pending; rollback NAT-06.

## v4.4.4.0 — Native ImGui correction (development checkpoint: NAT-07.1)

- NAT-07 was rejected after live screenshots showed clipped or oversized hotbars, exposed window titles, collapse/resize controls, scrollbars and white icon backgrounds. NAT-06 remains the accepted baseline.
- Native `Begin` now receives an explicit one-element open-state table and numeric flags. Hotbars request uncollapsed state before each Begin to recover stale collapse state from NAT-07 while retaining their existing window names and positions. The settings window honors its native close control in addition to the existing Close button.
- Use the native ID-first `ImageButton` overload with explicit transparent background and tint; the archived VanaCore 0.9.100 binding also has a texture-first overload with a frame-padding slot that the NAT-07 call omitted. Preserve the existing icon sizing, colors, selection outlines, tooltips, timers and action routing. The exact 0.9.109 window-flag failure mechanism remains unverified.
- Correct mock bitwise OR behavior; assert numeric hotbar flags, image argument positions, unique slot IDs, click routing and native settings close handling. All 337 mock checks and 25 Lua syntax checks passed. Actual native rendering acceptance remains pending. Rollback NAT-06.

### Earlier NAT-07 milestone (rejected in live testing)

- NAT-07: use `vana.imgui` for hotbars, settings and typography; local numeric ImGui 1.92.3 enum values replace compatibility globals. Explicit native window/child arguments preserve existing no-close/no-border behavior. Retain existing image-button call shape under the documented shared Lua binding contract; actual native rendering remains subject to live acceptance. All 329 mock checks and 25 Lua syntax checks passed. Rollback NAT-06.

### Earlier NAT-06 milestone

- NAT-06: remove the two direct `common` imports in `smnbar.lua` and `ui.lua`. No utility replacements needed; existing code uses standard Lua and host APIs. Compatibility ImGui remains, including unused helper code that may rely on `common` extensions.
- NAT-06: all 329 mock checks passed with compatibility utility imports forbidden in the entry-point and hotbar mocks; all 24 Lua files syntax-checked. Live acceptance passed per maintainer; historical rollback NAT-05 or stable v4.4.3.3.

### Earlier NAT-05 milestone

- NAT-05: replace the four entry-point Ashita event registrations with native `load`, `present`, `key` and `unload`. Translate Windows scan codes to existing physical hotbar indices, preserve release-triggered actions and non-consuming shortcuts, reject repeat arming and previously blocked input, and clear input state on unload. Native render and keyboard handlers are registered after initialization and removed before cleanup.
- NAT-05: 329 mock checks passed (201 integration, 34 Target Sync, 39 typography, 28 hotbar, 16 profiler, 11 texture lifecycle); 24 Lua files syntax-checked. NAT-03/NAT-04 consolidated live acceptance passed per maintainer. NAT-05 live acceptance passed per maintainer; historical rollback NAT-04 or stable v4.4.3.3.
- Live discovery on VanaCore 0.9.109 verified Windows key capture and conditional hotkey logic. Buffered DirectInput suppression failed in the tested conditions. Maintainer reported successful NAT-05 gameplay; detailed task ordering and resource cleanup were not independently verified. No additional standalone diagnostics required.

### Earlier NAT-03 / NAT-04 milestones

- Remove production `AshitaCore:GetResourceManager()` and `GetAbilityByName()`. Derive canonical tooltip names and descriptions from the same native ability lookup already used for action IDs and recast IDs. Update local, job-ability and remote tooltips to use native lowercase fields. Missing tooltip text does not suppress otherwise valid native records; unresolved resources still do not produce actions.
- Preserve configured command text, rank selection, availability checks, IPC, visual geometry, texture lifecycle and profiler.
- 313 mock checks passed (185 integration, 34 Target Sync, 39 typography, 28 hotbar, 16 profiler, 11 texture lifecycle). The archived 0.9.100 ability table resolves 109 of 130 distinct rank candidates across 107 configured definitions under case-insensitive exact lookup emulation. Six definitions have no matching rank; live 0.9.109 coverage matched exactly; consolidated NAT-03/NAT-04 acceptance subsequently passed.
- NAT-04: replace the sole Ashita command queue call with `vana.chat.run(line, 1, true)`; preserve confirmed-release swap timing, controller gating, IPC and command text. Correct settings version labels to 4.4.4.0. All 317 mock checks pass (189 integration).
- This is a checkpoint for the future v4.4.4.0 release, not a final release. Use v4.4.3.3 as the accepted baseline; BUG-01 remains intermittent and currently non-reproducible.

## v4.4.3.3 — VanaCore-first texture ownership and rendering optimization (OPT-C/D, OPT-06)

- Replace the `d3d8` Lua module dependency and automatic texture GC finalizers with VanaCore's device interface, D3DX creation and explicit COM Release. Share one owned texture per path, guard duplicate loads/unloads, clear borrowed button pointers before release and reacquire the device on reload. This is not a DX12-specific texture API migration.
- Add bounded owned-font measurement caching (2,048 entries), mode layout reuse and overlay fitting reuse (256 entries) with preference/typography invalidation. Host-font fallback measurements remain uncached. Reuse packed colors and preference-derived background colors; bound normalized name caching and avoid repeated deployed-pet comparisons. Keep live item geometry and direct overlay measurements.
- Retain the existing profiler, command dispatch, resource metadata, lifecycle/input events and compatibility ImGui bindings. No gameplay, IPC, Target Sync, saved preference or intended visual changes. Install in the same Ashita-compatible directory; a native-only entry point is not yet provided.
- 303 mock checks passed: 178 integration, 34 Target Sync, 39 typography, 25 hotbar, 16 profiler, 11 texture lifecycle. Native COM lifetime, image rendering and comparative performance await live validation. Rollback: v4.4.3.2 (or accepted stable v4.4.3.1).

## v4.4.3.2 — Opt-in performance instrumentation (OPT-B)

- Add a local, session-only profiler using `vana.time.clock()`, disabled by default. Report count, mean, maximum and cumulative elapsed milliseconds for completed callback regions. No per-frame output or retained sample arrays.
- Instrument the hotbar present callback and its component regions, plus the separate native action update callback. Preserve rendering order, gameplay, IPC, settings and texture handling. Disabled instrumentation performs no clock reads or sample allocations; guard overhead remains.
- TEX-01 discovery on VanaCore 0.9.109 confirmed the active D3D12 renderer and bundled D3DX texture creation with explicit release. No replacement ImGui texture API or measured translation penalty was established. Explicit texture ownership is deferred to OPT-06; baseline textures.lua still uses gc_safe_release.
- 178 integration, 34 Target Sync, 31 typography, 25 hotbar and 16 profiler mock checks passed (284 total). Live profiler operated on both clients in four baseline scenarios; instrumentation overhead remains unquantified. Rollback: v4.4.3.1.

## v4.4.3.1 — Integrated Headers and Settings Refinement

- Implement HDR-02: content-sized integrated character header tabs for LOCAL, REMOTE, SOLO and combined SYNC headers. Preserve No Pet, avatar/HP visibility preferences, semantic HP colors, and the original full header in tooltips. Add a compact separator and improved header insets.
- Reserve a dedicated gutter for the mode accent and measure all four labels before choosing the common control width. Align text within the remaining region; the mode button may grow horizontally to prevent REMOTE clipping at larger font scales. Icon dimensions and artwork remain unchanged.
- Draw the tab and body in the existing window's background draw channel using non-overlapping fills and the selected theme opacity. Preserve window identity, input and stack placement. Probe capability on the first frame; use native full-width backgrounds if unavailable, and fall back for the remainder of the addon session after a custom drawing failure. Header-disabled bars retain native body-only backgrounds.
- Refine settings: themed title bar in active/inactive/collapsed states, compact sidebar, panel insets, pill-shaped native On/Off buttons with optional draw-list knobs, page-dependent panel height, grouped sections and a semantic-color typography preview. Keep native title/drag behavior, existing categories and controls; do not add separate card windows or icon fonts. Font scale draft/commit behavior is unchanged.
- 173 integration, 34 Target Sync, 31 typography and 25 dedicated hotbar mock checks passed (263 total). All three v4.4.3.0 themes and centered timers were visually reviewed; remaining mode-label/header whitespace refinements are incorporated here. Native draw-list channel signatures, actual clipping, switch styling, placement and performance need in-game acceptance. Rollback: v4.4.3.0.

## v4.4.3.0 — Hotbar Refinement

- Retain all three theme palettes and accepted adaptive typography. Separate character, avatar and HP header fields with inset spacing and semantic HP colors; coordinated headers retain their full peer list. Existing header preferences remain authoritative.
- Lighten mode and icon button backgrounds, remove inherited external frame borders, draw a subtle mode accent and deployed-avatar outline. Existing click targets, key handling, dimensions and artwork are unchanged.
- Render recasts centered over ability icons and shortcuts in the lower-right with themed backplates using item bounds and the window draw list. Keep the previous child-window path if direct drawing is unavailable or fails. No changes to settings controls except version text.
- 170 integration, 34 Target Sync, 31 typography and 12 dedicated hotbar mock checks passed (247 total). Native draw-list signatures, layout fit and actual performance require live validation. All three v4.4.2.9 themes were visually reviewed; rollback: v4.4.2.9.

## v4.4.2.9 — Shared Theme Engine

- Add three character-specific appearance themes: Arcane Glass (default), Modern Tactical and Aetheric Gold. Select under `/smnbar` > Appearance. Share palette tokens across settings, local/remote hotbars, overlays, mode controls and tooltips; scope ImGui colors and rounding to SMNBar.
- Existing opacity is a multiplier of theme hotbar alpha (86% Glass, 94% Tactical/Gold); fonts and icon sizes are unchanged. Preserve original image assets, action handling and child-window rendering. Custom draw-list components and layout redesign remain deferred.
- 170 integration, 34 Target Sync and 31 typography mock checks passed. Theme persistence, selection, default migration, applied colors/alpha and reset independence covered. Maintainer subsequently approved THEME02 visually. Maintainer accepted v4.4.2.8 typography. Rollback: v4.4.2.8.

## v4.4.2.8 — Optical Typography Normalization

- Apply a 1.15 optical size multiplier to resolved Rajdhani faces, including the Regular fallback for Medium. Inter, Segoe UI and host fallback remain unchanged. Round once after applying user scale and compensation; retain existing icon fit limits and slider interaction.
- 159 integration, 34 Target Sync and 31 typography mock checks passed. Live optical balance and clipping acceptance pending. Rollback: v4.4.2.7.

## v4.4.2.7 — Typography Stabilization

- Font scale drag stages a quantized draft while the applied scale and settings geometry remain unchanged. Commit once after release, after closing the current ImGui drawing scopes. Single-click edits and precise +/- 5% controls remain supported; buttons also work if slider lifecycle APIs are unavailable.
- Discard unfinished drafts on navigation, close, reset, character change or unload. Preserve per-character preference persistence, font profiles, icon dimensions and gameplay behavior.
- Added FONT-08A/B evidence and slider interaction regression coverage. 159 integration, 34 Target Sync and 21 typography mock checks passed. Maintainer confirmed slider and +/- controls work in-game. Rollback: v4.4.2.6.

## v4.4.2.6 — Adaptive Typography

- Added Hybrid, Inter, Rajdhani and System font profiles, independent 75–150% font scale in 5% increments, preview and typography-only reset under Appearance. Preferences are character-specific; existing files migrate through defaults.
- Increased semantic role sizes (body 20, heading/header/mode 22, recast 20, shortcut 14 px). Uses native dynamic `PushFont(font, size)` validated on VanaCore 0.9.107 / ImGui 1.92.3 WIP. New faces are usable on the next frame. Optional fonts and fallbacks documented in `fonts/README.md`.
- Lazy registration by face, balanced nested pushes, measured mode and overlay sizing, settings layout scaling and selective owned-font cleanup when the atlas is safe. Overlay text may shrink to fit small icons; icon dimensions and artwork remain unchanged.
- Added diagnostic reference `GUI_DIAGNOSTICS.md`. Three themes and direct draw-list overhaul remain deferred. Gameplay modules and IPC protocol unchanged.
- Mock results: 147 integration, 34 Target Sync and 21 typography checks. Live layout, font lifecycle and performance acceptance pending. Rollback: v4.4.2.5 (or v4.4.2.4 for pre-typography).

## v4.4.2.5 — Typography foundation

- Added scoped font selection for local/remote hotbars, mode labels, headers, timers, shortcuts, tooltips and settings. Regular text uses 14 px and compact overlays use 11 px semibold; existing layout constants and preferences are unchanged.
- Optional Inter fonts may be placed in `fonts/`; otherwise use Windows Segoe UI, then the inherited host font. Load once, defer use until the next frame, and preserve the shared font atlas. No new plugin dependency.
- All icon artwork and gameplay modules are unchanged. VD-01 Arcane Glass, VD-02 Modern Tactical and VD-03 Aetheric Gold are planned themes, not implemented in this release.
- 141 standalone, 34 Target Sync and 10 dedicated typography mock checks passed. Mixed-build tests not rerun. Rollback: v4.4.2.4, reported working in-game by the maintainer. Live typography acceptance pending.

## v4.4.2.4 — Mode terminology refinement

- Renamed coordinated control from DUAL to SYNC across hotbars, headers, tooltips, settings, slash commands and documentation. `/smnbar sync` replaces `/smnbar dual`; retired aliases remain rejected.
- Retained LOCAL / REMOTE, SOLO, Target Sync, persisted preferences, private IPC routes and protocol version. No gameplay or asset changes.
- Updated regression assertions and regenerated standalone results: 141 native IPC and 34 Target Sync checks passed. Optional mixed-build checks against the validated v4.4.2.3 release were not rerun; maintainer subsequently reported successful live operation. Immediate rollback: v4.4.2.3.

## v4.4.2.3 — Sidebar settings menu

- Redesigned only the `/smnbar` settings window with General, Layout, Multibox, Target Sync and About navigation, a dark slate palette, aligned controls and a persistent footer.
- Added native integer sliders with existing increment/decrement controls as a compatibility fallback, colored On/Off buttons, and a consistently sized content area. Existing preference defaults, bounds, presets, commands and persistence remain intact.
- No hotbar rendering, artwork, action dispatch, Target Sync behavior, native IPC or dependency changes. Immediate rollback: v4.4.2.2, reported working in-game by the maintainer.
- 141 standalone regression checks, seven mixed-build checks against v4.4.2.2, and 34 Target Sync checks passed. The maintainer reports that v4.4.2.3 passed in-game acceptance, including the settings menu; individual scenarios were not itemized.

## v4.4.2.2 — Target Sync

- Added opt-in, character-specific Target Sync and Party Leader selection in settings. No new commands, dependencies, action routing or IPC protocol changes.
- Implemented VanaCore server-ID leader resolution, frame-based polling capped at approximately 60 Hz, separate 0.5-second roster validation, target identity checks and immediate acquisition readback.
- Retained the follower target when the leader has no valid target; suppress repeated failed acquisition attempts for three seconds, with new targets eligible immediately.
- Pause during zoning/loading, menus, subtargets, non-idle local status and SMNBar action locks. No independent manual-cast tracker was added.
- API Explorer on VanaCore 0.9.101: 6/6 prototype acquisitions, 893 polls over 30.0118 seconds, zero failures. Packaged build: 131 standalone regression checks, seven mixed-build checks against v4.4.2.1, and 34 dedicated Target Sync checks passed. Live integration subsequently reported working by the maintainer; individual scenarios were not itemized.
- Immediate rollback: v4.4.2.1. Existing hotbars and assets unchanged.

## v4.4.2.1 — Documentation continuity and repository housekeeping

- Consolidated current terminology, architecture decisions, validation evidence and rollback guidance across the documentation.
- Renamed `tests/README.md` to `tests/TESTING.md`; retained the harness and generated results in the single unified package.
- Refreshed source metrics, corrected documentation links and updated version metadata.
- Recorded maintainer-reported successful live operation and appearance of v4.4.2.0; individual live scenarios were not separately reported.
- No gameplay, configuration schema, assets or IPC protocol changes. Immediate rollback: v4.4.2.0. v4.5.0.0 remains reserved for the eventual feature release.

## v4.4.2.0 — Character-aware hotbars and solo configuration

*Development build; v4.5.0.0 reserved for the validated feature release.*

- Renamed coordinated control to DUAL and independent hotbars to LOCAL / REMOTE; added non-expandable SOLO when Multibox is disabled.
- Added character-name headers, pet name and native HP percentage filters, including `No Pet` and optional HP in remote snapshots.
- Added persistent Multibox setting; disabling stops discovery, remote requests and incoming action handling while preserving local execution.
- Replaced legacy mode commands with `/smnbar dual`, `/smnbar local`, `/smnbar solo` and `/smnbar multibox on|off`. The meaning of `dual` changed; `sync`, `msa` and `duo` were removed.
- Preserved private wire routes and protocol version, original assets, and existing saved appearance preferences.
- Updated automated regression coverage and documentation; the maintainer subsequently reported successful live operation and appearance (individual case results not recorded).
- Immediate rollback: unmodified v4.4.1.1 archive.

## v4.4.1.1 — Documentation and cleanup

Documentation revisions and minor cleanup supplied as the development baseline. The archive's internal addon version remained 4.4.1.0.

## v4.4.1.0 — Refining the multibox experience

*Release candidate*

### Changed

- Refined labels for coordinated and independent control (then SYNC and DUAL; now SYNC and LOCAL / REMOTE).
- Introduced `/smnbar sync` and `/smnbar dual` for direct mode selection.
- Retained `/smnbar msa` and `/smnbar duo` as compatibility aliases.
- Adjusted hotbar controls to accommodate the updated mode labels.
- Updated tooltips and user documentation to reflect the new terminology.

### Preserved

The native communication protocol, action controller, state synchronization, appearance preferences and gameplay behavior remain unchanged.

### Validation

Targeted live interface results were not separately recorded for this build. At that milestone, v4.4.0.0 was the rollback baseline.

---

## v4.4.0.0 — Moving beyond MultiSend

*Major development milestone*

This release represents one of the most significant architectural changes in SMNBar's development: the transition to entirely native inter-client communication.

Multiboxing no longer requires MultiSend or another external command-routing plugin.

### Added

- Dedicated native IPC communication module.
- Automatic client discovery and connection management.
- Addressed remote action requests.
- Independent receiving-client action validation.
- Action acknowledgments and timeout handling.
- Connection health monitoring and diagnostic counters.
- `/smnbar ipc` for inspecting connection status.
- Automated regression tests for the communication and action-management systems.

### Changed

- Coordinated actions now use structured requests delivered through VanaCore's native IPC.
- Remote hotbars and coordinated actions share a unified communication system.
- Remote state snapshots have been optimized to reduce unnecessary data transmission.
- Unconfirmed or expired remote actions are discarded rather than automatically retried.
- Local gameplay remains independent of remote client availability.
- Minimum targeted VanaCore version increased to 0.9.101.

### Removed

- MultiSend dependency.
- External `/mso` command forwarding.
- Legacy private command-routing handlers.

The new communication system is not compatible with the multibox implementation used in v4.3.x.

### Validation

Development and live testing included:

- 459 successful transport performance and payload deliveries.
- 103 successful request-response round trips, excluding two deliberately induced timeouts.
- Successful delivery of 8,000-byte messages.
- Verification of oversized message rejection.
- Background-client and ungrouped-client communication.
- Connection recovery across local game processes.
- 69 successful mock regression checks.
- 18 successful live two-client regression scenarios.
- Five completed resource-profiling scenarios.

Live testing was conducted on CatsEyeXI using VanaCore 0.9.101, without MultiSend.

These results describe the tested environment rather than guaranteeing identical behavior across every possible client configuration.

---

## v4.3.1.1 — Preparing SMNBar for distribution

### Added

- Dedicated authorship and attribution documentation.
- Upstream project history and technical comparison.
- Dependency and compatibility reference.
- Technical development documentation.
- Consolidated release history.

### Changed

- Reorganized the README into a comprehensive user guide.
- Standardized addon metadata and developer attribution.
- Expanded licensing and third-party notices.
- Added modification and license identifiers to applicable Lua source files.

### Removed

- Inherited upstream funding configuration.
- Redundant internal development instructions from the public-facing README.

This release focused exclusively on documentation, attribution and packaging. No gameplay changes were intended.

The original Apache 2.0 license, graphical assets and applicable upstream attribution were preserved.

---

## v4.3.1 — Make it your own

This release introduced the ability to personalize SMNBar directly from within the game.

### Added

- In-game appearance settings.
- Minimal, Compact and Standard layout presets.
- Adjustable overall scale and individual icon sizes.
- Configurable spacing, padding and background opacity.
- Options for summon visibility, deployed-summon dimming and expansion direction.
- Character headers, position locking and keyboard shortcut visibility controls.
- Character-specific appearance preferences.
- Automatic preference saving and backup recovery.
- Appearance configuration commands.

### Validation

Syntax checks and mocked preference tests covered configuration bounds, presets, character isolation and persistence.

Subsequent live GUI testing was completed successfully by the maintainer.

---

## v4.3.0 — A more compact Summoner hotbar

### Changed

- Redesigned local and remote hotbar layouts to reduce unnecessary screen space.
- Introduced smaller default summon and ability icons.
- Reduced spacing and padding.
- Improved alignment of local and remote controls.
- Removed unnecessary visible layout placeholders.
- Moved additional character information into tooltips.
- Displayed only learned avatars and spirits by default.
- Improved visual identification of the currently deployed summon.

Remote hotbars now adapt to each character's learned summons rather than requiring both characters to display identical palettes.

---

## v4.2.2 — Keeping abilities within reach

### Changed

- Local ability hotbars expand above the main summon bar.
- Remote hotbars are positioned above the visible local interface.
- Remote ability rows expand above their respective summon bars.

These changes improve vertical organization without altering action execution.

---

## v4.2.1 — Improving remote hotbar placement

### Changed

- Positioned the remote Summoner hotbar above the local interface.
- Improved positioning during mode changes and automatic window resizing.
- Refined layout handling when character headers are displayed.

No communication protocol or gameplay changes were introduced.

---

## v4.2.0 — Summoners working together

*Major development milestone*

This release significantly expanded coordinated multibox gameplay beyond avatar summoning.

### Added

- Coordinated summon, pet and supported job ability actions.
- 13 bidirectional complementary Blood Pact pairings.
- Independent Blood Pact rank resolution on receiving characters.
- Coordinated universal pet commands.
- Expanded receiving-client action validation.

### Fixed

- Healing Ruby II and Whispering Wind now use appropriate self-targeting.
- Improved handling of Healing Ruby ability ranks.
- Interactive target selections are forwarded only after confirmation.
- Improved cancellation and cleanup when target selection is abandoned.

### Validation

Historical mock testing included 1,887 assertions covering avatar and spirit ability definitions, complementary pairings, job abilities, summons, routing, action refusal and avatar switching.

Live testing confirmed self-targeted area healing and appropriate handling of characters with different learned summons.

Cait Sith remained unavailable for live testing in the development environment.

---

## v4.1.1 — Independent character validation

### Changed

- Replaced raw summon and Release command broadcasts with independently validated action requests.
- Improved avatar switching when participating characters have different active pets.
- Added same-pet resynchronization behavior.
- Refined elemental spirit action forwarding.

This release established an important principle for subsequent multibox development: every Summoner should evaluate its own ability to perform an action.

### Validation

182 historical mock assertions covered summon availability, differing active pets, resynchronization, action refusal and cleanup.

---

## v4.1.0 — Introducing independent remote control

*Major development milestone*

SMNBar introduced two distinct multibox gameplay modes, including the ability to control another Summoner from within the active game window.

### Added

- Coordinated gameplay (now SYNC).
- Independent remote gameplay (now LOCAL / REMOTE).
- A second Summoner hotbar within the local game window.
- Remote character and pet state synchronization through native IPC.
- Remote ability and summon resolution.
- Addressed action forwarding through MultiSend.
- Same-zone remote character selection.
- Stale-state protection.
- Remote ability timers and duplicate action suppression.

### Validation

Historical testing included 34 mocked two-client scenarios.

Native state transfer had also been observed through API Explorer. Mocked command forwarding did not independently establish live MultiSend behavior.

---

## v4.0.5msa-shift3 — Expanding spirit coordination

*Experimental build*

### Changed

- Extended coordinated gameplay to Assault, Retreat and standalone Release for recognized elemental spirits.
- Retained local execution for avatar-specific abilities and job abilities.

Independent remote action validation had not yet been introduced.

---

## v4.0.5msa-shift2 — Coordinated spirit summoning

*Experimental build*

### Changed

- Extended coordinated summoning to all eight elemental spirits.
- Coordinated Release when switching between summons.
- Preserved local execution for standalone pet commands and job abilities.

---

## v4.0.5msa-shift1 — Refining keyboard controls

*Experimental build*

### Changed

- Introduced physical left- and right-Shift detection for palette selection.
- Improved cancellation when modifier keys change.
- Improved cleanup when the game window loses focus.
- Repurposed the Windows modifier as an input safeguard.

---

## v4.0.5msa — The beginning of multibox SMNBar

*Experimental build*

### Added

- Initial coordinated avatar summoning through MultiSend.
- Coordinated Release during avatar switching.

Built upon the stable v4.0.5 release, this experiment established the foundation for SMNBar's eventual multibox capabilities.

The initial raw command-forwarding approach was later replaced by independently validated action requests.

---

## v4.0.5 — Optimizing action packet processing

### Improved

- Replaced bit-by-bit packet field extraction with more efficient byte-based decoding.
- Preserved existing packet field definitions and action timing.

### Validation

Offline testing compared 1,150,013 decoder results without identifying a mismatch.

An isolated decoder benchmark reduced median execution time from approximately 2.69 seconds to 0.28 seconds across 554,400 calls per trial.

This benchmark was conducted under Lua 5.4 and represents the isolated decoding operation, not overall addon performance or live LuaJIT performance.

The maintainer subsequently confirmed stable gameplay.

---

## v4.0.4 — Reducing unnecessary state reads

### Improved

- Eliminated recurring full native player-table reads.
- Retained the identity, zone and availability checks required for reliable action management.

### Validation

Historical live diagnostics collected 1,081 samples without detecting validation mismatches or API errors.

Testing included zoning but did not cover login or unexpected disconnection scenarios.

---

## v4.0.3 — More efficient packet handling

### Improved

- Deferred packet-field decoding until the information was needed by a pending action.
- Reduced unnecessary processing of unrelated action packets.
- Preserved existing action correlation and execution timing.

---

## v4.0.2 — Refining the hotbar's internal workload

### Improved

- Reused previously resolved display information.
- Cached ability tooltip metadata.
- Reused static rendering arguments.
- Consolidated redundant pet-state reads.

These optimizations reduced unnecessary internal work without changing action timing or command execution.

---

## v4.0.1 — Bringing SMNBar into the VanaCore era

*Foundational v4.x release*

The initial modernization established the architecture upon which the rest of SMNBar v4.x was built.

### Changed

- Introduced native game-state awareness.
- Reworked action execution around a dedicated action controller.
- Added learned-summon, ability and recast validation.
- Introduced pending-action tracking and timeout recovery.
- Improved avatar switching through pet-state confirmation.
- Refined Blood Pact targeting.
- Expanded keyboard input safeguards.
- Introduced resource, state and texture caching.

### Validation

Historical syntax checks and synthetic controller tests supported the initial modernization.

Version 4.0.1 was subsequently identified as a stable, user-verified baseline.

The exact distribution of initial modernization changes across earlier experimental builds is not fully established, so those changes are consolidated here.

---

## v2.0.0 — The original SMNBar

*2020 — Original upstream project*

Developed by Yarbles - Asura ([ddumont](https://github.com/ddumont)), the original SMNBar introduced graphical Summoner hotbars, avatar and spirit selection, contextual Blood Pact controls, automatic ability rank selection, keyboard shortcuts and automatic avatar switching.

The original implementation established the foundations upon which SMNBar v4.x has been developed.

For a detailed comparison and project history, see [UPSTREAM.md](UPSTREAM.md).

---

## Versioning

SMNBar uses a versioning convention inspired by semantic versioning:

| Component | Purpose |
|---|---|
| Major | Significant architectural or breaking changes. |
| Minor | New functionality or substantial feature expansion. |
| Patch | Functional improvements and bug fixes. |
| Revision | Optional fourth component for documentation, metadata and packaging revisions. |

Historical experimental builds retain their original version suffixes.

Historical release dates are included only where reliably established. Validation results are preserved from development records and are not represented as newly performed tests.

## NAT-08 — Native installation accepted

NAT-07.6 passed 45/45 live acceptance checks and NAT-08 RC1 passed 10/10 native installation checks on VanaCore 0.9.111 (maintainer-reported, two clients). Both are accepted. Stable v4.4.4.0 promotes RC1 without behavioral changes and retains VanaCore's documented low-level D3DX device bridge. See [native migration audit](NATIVE_MIGRATION.md) for evidence, installation, rollback and completed acceptance.
