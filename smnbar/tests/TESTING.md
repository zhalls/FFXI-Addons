# SMNBar technical testing record

For current test procedures and rollback guidance, see [TEST.md](../TEST.md). This file preserves detailed diagnostic evidence and historical test plans. Historical labels and commands in those plans refer to the builds named, not current instructions.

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
