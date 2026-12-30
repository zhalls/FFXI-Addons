# SMNBar — Changelog

From modernizing the original Summoner hotbar to introducing native multibox control, SMNBar has evolved considerably throughout the v4.x series.

This changelog follows that development, documenting new features, improvements, fixes and meaningful testing milestones.

Releases are listed newest first.

Current public terminology is used where appropriate: **SYNC** means coordinated control, **LOCAL / REMOTE** means independent control, and **SOLO** means Multibox disabled (introduced in v4.4.2.0). DUAL was the previous label for coordinated control; earlier labels included MSA / DUO and, in v4.4.1.0, SYNC / DUAL / REM. Historical command names and private protocol identifiers are retained where they matter. The `/smnbar dual` command selected independent control in v4.4.1.0 and coordinated control in later versions.


---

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

- Refined labels for coordinated and independent control (then SYNC and DUAL; now DUAL and LOCAL / REMOTE).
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

- Coordinated gameplay (now DUAL).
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
