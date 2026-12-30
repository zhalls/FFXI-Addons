# Testing SMNBar

SMNBar's reliability comes from testing its individual systems as well as how they behave together in the game. The development process combines automated regression tests, native API diagnostics and live gameplay checks. Each tells us something different about the addon; none replaces the others.

**Reference build:** v4.4.2.3  
**Live status:** The maintainer reports that v4.4.2.3 passed in-game acceptance. Individual current-version scenarios were not itemized. Historical baseline: v4.4.0.0 on VanaCore 0.9.101, CatsEyeXI, two local clients with MultiSend unloaded.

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
| `tests/mock-results.txt` | Recorded assertion results for v4.4.2.3. |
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
- [ ] Confirm DUAL, LOCAL / REMOTE and SOLO behavior and unchanged Blood Pact dispatch. Test manual casting separately; no independent manual-cast tracker is implemented.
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

### Coordinated gameplay (DUAL)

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
- [ ] Verify DUAL header, LOCAL / REMOTE labels, SOLO non-expansion and fit at normal scale, 50% and 150%.
- [ ] Exercise all four settings, independent HP/name filters, no-pet and unavailable HP, and reload persistence. Reset must preserve Multibox.
- [ ] Compare local and remote HP with in-game HP during damage, healing, regeneration, release, death and spirit/ avatar replacement. Check stale remote state clears.
- [ ] Verify `/smnbar dual`, `/smnbar local`, `/smnbar solo`, `/smnbar multibox on`, `/smnbar multibox off`, `/smnbar help` and `/smnbar ipc`. Former aliases must be rejected.
- [ ] Verify DUAL coordinated summons and complementary Blood Pacts; LOCAL/REMOTE independent commands; SOLO local-only actions, no IPC listener or discovery, no remote forwarding, and reconnect after enable.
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
| v4.4.2.3 | 141 standalone, seven mixed-build and 34 dedicated Target Sync mock checks passed; maintainer reports in-game acceptance passed. |
| v4.4.2.2 | 131 standalone, seven mixed-build and 34 dedicated Target Sync mock checks passed; maintainer reported successful live operation. |
| v4.4.2.1 | Documentation and metadata revision; 125 standalone and seven mixed-build checks against v4.4.1.1 rerun. No fresh live test claimed. |
| v4.4.2.0 | 125 standalone mock checks and seven mixed-build checks against v4.4.1.1 passed; maintainer reported successful live operation and appearance, without itemized results. |
| v4.4.1.0 | 92 standalone mock checks and seven optional mixed-build checks passed; individual targeted live results not recorded. |
| v4.4.0.0 | 69 original mock checks; maintainer reported 18/18 live gameplay checks passed and five resource-profiling scenarios completed on VanaCore 0.9.101 without MultiSend. |
| v4.3.1.1 | Previous rollback baseline for the original native IPC migration. Uses the older MultiSend-based transport. |

The historical v4.4.0.0 live checklist is reflected in the general regression areas above; the reported 18/18 result does not establish that every individual subcase was separately verified. Live Cait Sith testing was unavailable under the prior server configuration.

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

The checklists in this document are reusable test plans, not itemized records of the current-version acceptance. The maintainer reports that v4.4.2.3 passed in-game acceptance. Update the validation record when future tests are completed.
