# Inside SMNBar — Development and architecture

SMNBar has evolved from a graphical Summoner hotbar into a state-aware gameplay interface with its own action controller, configurable presentation layer and native inter-client communication system.

This document takes a closer look at how those systems work, why they were designed the way they are and what developers should consider when maintaining or extending them.

It is intended as a technical reference for developers and anyone curious about what happens behind the hotbar.

**Current reference:** SMNBar v4.4.2.3  
**Target runtime:** VanaCore 0.9.101 or newer  
**Communication protocol:** SMNBar Native v1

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

The interface is responsible for presenting available actions. The controller decides whether those actions can be performed. VanaCore provides game-state information and inter-client communication, while the Ashita compatibility environment supplies local command execution and rendering interfaces.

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

The entry point calls `target_sync:Update` from the existing `d3d_present` callback. Disabled or unselected settings return before any Target Sync game reads. The saved name is resolved through the active same-zone party roster every 0.5 seconds; each eligible frame (approximately 60 Hz maximum) resolves the leader by server ID, checks local and leader state, validates the target, compares index and ID, and calls `set_target` only on mismatch. Failed readback is retried after three seconds unless the desired identity changes. Context changes reset transient state. The local live ID and zone must match the cached controller state. The module is independent of control modes and does not dispatch abilities or subscribe to packet events.

Safety scope: menu/subtarget, loading/zoning, non-idle local status and the existing SMNBar action lock suspend sync. A separate manual-casting or buff-state tracker is not implemented. Roster validation is periodic, not instantaneous; entity party slot is also checked per poll. No external source code or raw memory offsets are required. Sidekick served as a behavioral reference; implementation uses the VanaCore API Explorer findings.

### Addon lifecycle

The entry point registers four Ashita-compatible events:

- `load`
- `d3d_present`
- `key_data`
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

Only then is the gameplay command submitted through the Ashita-compatible command queue.

```lua
AshitaCore:GetChatManager():QueueCommand(-1, command)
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

The Multibox preference is persisted per character; SYNC versus LOCAL is not. Existing appearance keys, including `headers`, retain their saved values; missing new keys inherit defaults. Reset preserves Multibox. On disable, IPC stops, pending outbound acknowledgments and remote snapshots are cleared, and deferred target forwarding is removed. Already accepted local game commands are not revoked. On enable, discovery restarts with a new outer session and SYNC presentation. Other clients may retain the disabled peer in their readiness list until the existing 15-second liveness timeout; remote snapshots expire after three seconds. The disabled client neither accepts nor sends IPC actions.

## Native inter-client communication

Native IPC was introduced in v4.4.0.0 to replace MultiSend as SMNBar's external command transport.

The objective was not simply to remove a dependency, but to consolidate discovery, remote state and action requests into a single communication architecture.

### One transport, two gameplay approaches

`ipc.lua` provides a shared transport for coordinated actions and independent remote control.

A single native IPC registration handles discovery, readiness, action requests, acknowledgments and remote state messages.

Registration key:

```text
smnbar_v440_ipc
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
tag = SMNBAR_NATIVE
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
| `tag` | Identifies SMNBar native messages. |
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
