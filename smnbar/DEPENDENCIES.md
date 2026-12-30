# Dependencies and compatibility

SMNBar was built for CatsEyeXI around the capabilities of VanaCore. One of the goals throughout v4.x development has been to make SMNBar as self-contained as possible, without relying on additional plugins to deliver its features.

Whether you're playing a single Summoner or multiboxing multiple characters, the runtime requirements remain the same.

## What you need

### VanaCore

**Required version: 0.9.101 or newer**

Developed by [CatsAndBoats](https://github.com/CatsAndBoats), VanaCore provides the foundation for modern SMNBar.

Its native APIs allow SMNBar to access character and pet state, learned summons, ability availability, recasts and game events. VanaCore also provides the native inter-client communication that makes SMNBar's multibox functionality possible.

- Project: [VanaCore on GitHub](https://github.com/CatsAndBoats/VanaCore)
- Developer: CatsAndBoats

### Ashita compatibility environment

SMNBar operates through VanaCore's Ashita-compatible addon environment, retaining compatibility interfaces for addon loading, event registration, resource access and local command execution.

Install SMNBar in your active Ashita-compatible addon directory, rather than the native `addons/vanacore` directory.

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
| VanaCore native APIs | Character state, pet state, ability availability, recasts, timing and game events. |
| VanaCore IPC and JSON | Direct communication, character discovery, remote actions and state synchronization. |
| Ashita compatibility interfaces | Addon lifecycle, game resources and local command execution. |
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
| Newer VanaCore versions | Intended compatibility; not individually verified. |
| Earlier VanaCore versions | Not targeted or tested for the current release. |
| Ashita compatibility environment within VanaCore | Required. |
| Standalone Ashita | Not supported by the current implementation. |
| Native VanaCore addon environment | Not supported by the current implementation. |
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
