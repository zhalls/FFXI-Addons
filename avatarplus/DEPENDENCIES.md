# Avatar+ dependencies and compatibility

## v5.0.0.1 lifecycle compatibility

Uses `vana.game.self()` (third return: main job ID) and `job_change`, `logout`, `zone_out` events documented in the supplied VanaCore 0.9.115 API Explorer reference. Main job 15 is Summoner in native game data. A present-time identity check is retained as a fallback. Maintainer live acceptance passed 12/12; quantitative dormant overhead and minimum supported VanaCore version remain unestablished.

## v5.0.0.0 — Stable release (REL01)

Stable v5.0.0.0 (REL01), based on maintainer-approved THEME02. Native VanaCore runtime, nine themes, eleven typography profiles, independent style and visual effects preferences, native multibox and Target Sync. No functional Lua changes since THEME02. Typography complete distribution passed 22/22 live checks; THEME02 received overall maintainer approval, not a separately itemized 21-check report. Offline release rerun: 730 unique checks and 29 Lua syntax checks. Native blur and animation remain deferred; minimum runtime and quantitative rendering overhead are not established.

## Font verification (TYPO01.1)

TYPO01.1 reconciles all 36 required static TTF variants against nine supplied upstream archives, including exact filenames, weight and italic metadata, absence of variable axes, and basic Latin UI glyph coverage. All 36 catalog names match; no runtime change is necessary. Original license notices for all nine packages are included in fonts/licenses/; exact archive members and SHA-256 hashes are listed in fonts/INVENTORY.md. The 578 unique mock checks and 27 Lua syntax checks were rerun successfully. The complete stable distribution bundles all 36 verified faces; native glyph rendering was accepted in TYPO01.1-complete.


Native VanaCore, recommended 0.9.111; minimum supported version not established. Install in `addons/vanacore/avatarplus/`. No external Ashita installation, MultiSend, common, sugar, switch, Ashita ImGui or d3d8 Lua library required. Native APIs provide state, resources, commands, lifecycle, input, IPC and JSON. Native ImGui provides rendering; LuaJIT FFI and bit remain in use. The host-provided `vana.ashita.object('device')` and D3DX texture bridge are intentionally retained, not a separate Ashita installation requirement. See NATIVE_MIGRATION.md for historical evidence.

Bundled custom fonts: ten open-source families, documented with official sources, license references and exact static TTF filenames in fonts/README.md. System uses installed Segoe UI and is the default. Bold and Italic select genuine variants; all 36 static variants are bundled in the complete release. Original upstream license notices for all ten families are included in fonts/licenses/. Toolbar art is third-party; provenance/redistribution limitations are in NOTICE.md.

Native IPC tag `AVATARPLUS_NATIVE`, version 1; matching Avatar+ builds required. Namespace isolation is not authentication. Preferences are local to Avatar+; no legacy migration.

---

## Historical checkpoint records

The original material below is retained for continuity. Commands, paths, status and test totals in historical sections apply to their named builds only; use the current section above.

# Dependencies and compatibility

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


SMNBar was built for CatsEyeXI around the capabilities of VanaCore. One of the goals throughout v4.x development has been to make SMNBar as self-contained as possible, without relying on additional plugins to deliver its features.

Whether you're playing a single Summoner or multiboxing multiple characters, the runtime requirements remain the same.

## What you need

### VanaCore

**Recommended for v4.4.4.0: 0.9.111** (native installation accepted; minimum version not established)

Developed by [CatsAndBoats](https://github.com/CatsAndBoats), VanaCore provides the foundation for modern SMNBar.

Its native APIs allow SMNBar to access character and pet state, learned summons, ability availability, recasts and game events. VanaCore also provides the native inter-client communication that makes SMNBar's multibox functionality possible.

- Project: [VanaCore on GitHub](https://github.com/CatsAndBoats/VanaCore)
- Developer: CatsAndBoats

### Native addon environment and retained device bridge

NAT-08 targets `addons/vanacore/smnbar` and explicit `/addon load smnbar vanacore`. No Ashita Lua compatibility libraries are imported. The VanaCore-provided `vana.ashita.object('device')` bridge and D3DX remain necessary for ImGui textures; VanaCore's own native drawing module uses the same approach. Native-folder operation passed all 10 live acceptance checks on two clients.

## No additional plugins required

Earlier versions of SMNBar relied on MultiSend to coordinate actions between characters.

Beginning with v4.4.0.0, that dependency was eliminated in favor of VanaCore's native inter-client communication.

Character discovery, state synchronization and remote action requests are now handled directly by SMNBar.

You don't need MultiSend, a separate IPC plugin or an external command-routing solution to use SMNBar's multibox features.

Simply run matching versions of SMNBar on your participating characters.

## Underlying technologies

SMNBar makes use of several technologies provided by its runtime environment.

These are not additional components you need to download or install separately.

| Technology | How SMNBar uses it |
|---|---|
| VanaCore native APIs | Character state, pet state, resource identity and ability metadata, ability availability, recasts, timing and game events. |
| VanaCore IPC and JSON | Direct communication, character discovery, remote actions and state synchronization. |
| VanaCore device bridge (`vana.ashita.object`) | Borrow the game device for ImGui textures. |
| Direct3D 8 / D3DX | Loading and managing graphical textures. |
| Dear ImGui | Rendering hotbars, tooltips and the settings interface. |
| LuaJIT FFI | Native data access, texture handling and packet processing. |
| LuaJIT bit library | Bitwise operations and interface flags. |

For a more detailed look at how these technologies work together, see [DEVELOPMENT.md](DEVELOPMENT.md).

## Compatibility

### CatsEyeXI

[CatsEyeXI](https://catseyexi.com/) is the primary development and testing environment for SMNBar.

The addon's behavior has been developed around the gameplay mechanics, available summons and abilities encountered on this server.

Other FFXI servers may have different mechanics or available content. Compatibility outside CatsEyeXI has not been verified.

### Runtime compatibility

| Environment | Compatibility |
|---|---|
| VanaCore 0.9.101 | Tested runtime. |
| VanaCore 0.9.111 | NAT-07.6 accepted; NAT-08 native-folder acceptance passed (10/10). |
| Earlier VanaCore versions | Not targeted or tested for the current release. |
| Ashita compatibility addon environment | Not targeted for v4.4.4.0; accepted NAT-07.6 rollback available. |
| Standalone Ashita | Not supported by the current implementation. |
| Native VanaCore addon environment | Accepted native installation for v4.4.4.0. |
| Windower | Not supported. |

### Multibox compatibility

All participating characters should run the same version of SMNBar.

The native communication system introduced in v4.4.0.0 is not compatible with the MultiSend-based implementation used in v4.3.x.

When upgrading, update SMNBar on all participating clients before using multibox functionality.

### Testing status

Native multibox communication and gameplay were successfully tested with SMNBar v4.4.0.0 on VanaCore 0.9.101 using two local clients on CatsEyeXI, without MultiSend.

v4.4.2.2 Target Sync uses existing VanaCore game APIs verified in API Explorer on 0.9.101; it adds no dependency on Sidekick, MultiSend or native IPC. The maintainer subsequently reported successful live operation; individual scenarios were not itemized.

The maintainer reported successful live operation and appearance of v4.4.2.0. v4.4.2.1 changes documentation and version metadata only; individual live regression cases were not separately reported. Avatar HP uses the existing VanaCore pet API; no dependency was added. See [TEST.md](TEST.md) for validation scope.

For development milestones and testing outcomes, see [CHANGELOG.md](CHANGELOG.md).

## Development tools

### API Explorer

API Explorer has been used extensively throughout SMNBar's development to better understand VanaCore's APIs, inspect game state, investigate action behavior and identify opportunities for performance improvements.

It has been particularly useful for:

- Inspecting player and pet state.
- Monitoring action events and packets.
- Investigating ability recasts.
- Profiling API execution.
- Validating assumptions about game behavior.

API Explorer is a development and diagnostic tool. It is not required to install or use SMNBar.

Additional technical information is available in [DEVELOPMENT.md](DEVELOPMENT.md).

## Third-party software

SMNBar does not redistribute the external runtime components described in this document.

These projects maintain their own licensing and distribution terms, separate from SMNBar's Apache License 2.0.

Please obtain external software through its respective authorized distribution channels.

For additional licensing and attribution information, see [NOTICE.md](NOTICE.md).

The v4.4.2.3 sidebar settings presentation uses existing ImGui controls and styles. The maintainer reports that the build passed in-game acceptance, including the settings menu; no new dependency is introduced.

## Optional typography assets

See [fonts/README.md](fonts/README.md). Inter and Rajdhani are optional (SIL OFL 1.1); Windows Segoe UI is used from the installed operating system when available. The inherited ImGui font is the final fallback. No additional plugin is required.

Adaptive typography targets the tested VanaCore 0.9.107 / Dear ImGui 1.92.3 WIP native dynamic font API. Earlier bindings are not validated.

## v4.4.3.3 dependency audit

The production addon no longer imports `d3d8`. Texture creation uses VanaCore's own D3DX interface and `vana.ashita.object('device')`, with explicit COM release. This follows bundled VanaCore 0.9.109 drawing code, not a separate DX12 API. The compatibility entry point, common/ImGui modules, resource metadata and command queue remain required. Native-only installation is not supported in this release. See DEVELOPMENT.md for the migration inventory; live texture compatibility is pending.


## v4.4.4.0 development checkpoint (NAT-03)

The production addon no longer requires the Ashita resource manager for ability names or descriptions. Native `vana.gamedata.find('abilities', name)` and `vana.gamedata.abilities[id]` supply both identity and metadata. The existing spell lookup remains separate. Direct VanaCore device access, explicit COM release, compatibility ImGui/common, command queue and compatibility entry point/event hooks are unchanged. Runtime data was inspected on VanaCore 0.9.109; live palette coverage is verified; in-game acceptance remains pending. This checkpoint does not establish native-only installation support or a new minimum supported runtime.

## NAT-04 development checkpoint

The Ashita chat manager is no longer required by production code. `vana.chat.run(line, 1, true)` is the native dispatch dependency. No new scheduling dependency: swap timing remains in the existing controller update loop. Compatibility event hooks, common/ImGui and low-level texture interfaces remain.

## NAT-05 development checkpoint

All four entry-point events now use `vana.on` (`load`, `present`, `key`, `unload`), with `vana.off` for explicit input/render removal. Windows scan codes preserve physical hotkey mapping and the existing non-consuming policy. The compatibility addon entry point, common/ImGui and texture device bridge remain; native-only installation is not yet supported.

## NAT-06 development checkpoint

Both direct `common` imports are removed. Source inspection found no use of its switch or sugar utilities in production SMNBar code. The archived VanaCore 0.9.100 compatibility ImGui 4.30 wrapper contains an unused `DisplayPopup` helper that relies on sugar and switch; SMNBar does not call it. Host initialization and transitive compatibility dependencies are not claimed eliminated. Compatibility ImGui and the device bridge remain.

## NAT-07 / NAT-07.1 development checkpoints

Production uses `vana.imgui` directly and `ui_constants.lua` contains the used public ImGui 1.92.3 enum values (checked against the archived VanaCore 0.9.100 docs and enum reference). No direct compatibility ImGui imports or global ImGui constants remain. NAT-07 was rejected after live visual regressions. NAT-07.1 uses the explicit ID-first ImageButton overload and one-element Begin open-state tables. Archived VanaCore 0.9.100 native binding inspection supports the ID-first signature and shows the texture-first overload has an extra frame-padding parameter. Native rendering on 0.9.109 remains subject to acceptance. Host initialization, `vana.ashita.object('device')`, D3DX and the compatibility addon directory remain out of scope.


## NAT-07.2

Native ImGui remains the sole production ImGui import. Native atlas registration fallback and load-time font registration use the same optional locally installed font assets; no new dependency or font binaries. The texture device bridge and compatibility installation directory remain out of scope.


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
