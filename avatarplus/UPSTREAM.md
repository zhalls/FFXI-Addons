# Avatar+ project lineage

**Developed and maintained by Lunez (zhalls).**

Avatar+ is a substantially redeveloped successor to SMNBar, originally created by Yarbles - Asura (ddumont). The project has evolved into a comprehensive native VanaCore addon for Summoner management, multibox coordination and avatar control.

The original code and assets remain part of the project lineage. The historical v4.x account follows.

# The evolution of SMNBar

SMNBar has come a long way since its original release in 2020.

What began as a graphical Summoner hotbar has evolved into a state-aware gameplay interface with intelligent action management, customizable layouts and native multibox capabilities.

This document explores where SMNBar started, what we've retained from the original project and how the v4.x series has expanded upon its foundations.

## Where it all started

The original SMNBar was developed by **Yarbles - Asura ([ddumont](https://github.com/ddumont))** for an earlier generation of Ashita.

It brought a graphical interface to Summoner gameplay, giving players direct access to their avatars, spirits, Blood Pacts and job abilities without relying entirely on traditional macros and in-game menus.

The original addon already introduced several useful concepts:

- Graphical avatar and spirit selection.
- Contextual Blood Pact hotbars.
- Automatic avatar switching.
- Automatic Blood Pact rank selection.
- Keyboard shortcuts and mouse controls.
- Ability tooltips and a movable interface.

These ideas form the foundation of SMNBar today.

**Original project information**

| | |
|---|---|
| Author | Yarbles - Asura (ddumont) |
| Repository | [ddumont/smnbar](https://github.com/ddumont/smnbar) |
| Source baseline | v2.0.0 — August 2020 |
| Baseline commit | [2ab42b0](https://github.com/ddumont/smnbar/commit/2ab42b0fa8389d06b3e1fbd403ae7ef615d79096) |
| Software license | Apache License 2.0 |

## Bringing SMNBar into the VanaCore era

The v4.x series began with the goal of bringing the original SMNBar into the CatsEyeXI environment.

Rather than simply updating its compatibility with newer runtime interfaces, development expanded into rethinking how the addon manages character state, executes actions and responds to the player.

VanaCore's native APIs opened up possibilities that went well beyond the original implementation.

SMNBar could now evaluate learned summons, monitor pet state, track recasts, validate actions and respond to changes in the game itself. This provided the foundation for a more intelligent and responsive hotbar.

From there, development expanded into performance optimization, interface customization and eventually coordinated control of multiple Summoners.

What started as a modernization project became a substantially different gameplay experience.

## From command-driven to state-aware

One of the most significant changes in SMNBar v4.x is how actions are handled.

The original addon primarily translated player interactions into FFXI commands, with basic pet detection and ability resolution.

SMNBar v4.x introduces a dedicated action controller that evaluates the character's current state before deciding how to handle a requested action.

### Intelligent avatar switching

Automatic avatar switching was already part of the original SMNBar.

The original implementation released the active avatar, waited two seconds and attempted to summon the newly selected avatar.

The modern implementation retains that minimum delay but adds pet-state confirmation, learned-summon validation, action tracking and recovery safeguards.

This becomes particularly useful when playing multiple Summoners with different available summons. A character that hasn't learned the requested avatar won't unnecessarily release its current pet.

### Smarter action execution

Rather than treating every hotbar interaction as an unconditional command, SMNBar now considers:

- The character's active pet.
- Learned summons and abilities.
- Current recasts.
- Pending actions.
- Targeting requirements.
- Action completion and timeout conditions.

These checks help prevent conflicting requests and inappropriate actions while providing more predictable gameplay.

### Improved targeting

Blood Pact targeting has also been refined throughout v4.x development.

Hostile Blood Pacts can use the character's current target directly, while area healing abilities such as Healing Ruby II and Whispering Wind receive dedicated self-targeting behavior.

The objective is to reduce unnecessary targeting prompts while preserving the targeting requirements of individual abilities.

## Redefining multibox Summoner gameplay

Multibox support represents an entirely new area of development for SMNBar.

The original addon was designed around a single Summoner. The v4.x series introduced two additional ways to play: coordinated Summoner gameplay and independent control of two characters from one game window.

### The first steps

Early multibox development explored using MultiSend to coordinate avatar summoning across clients.

This worked, but broadcasting commands introduced an important limitation: two Summoners aren't necessarily in the same state.

They may have different learned summons, different active pets or different abilities available to them.

Rather than treating every character as identical, SMNBar evolved toward sharing action requests that each receiving character could independently evaluate.

### Complementary Blood Pacts

Coordinating multiple Summoners doesn't always mean having them perform the same action.

Complementary Blood Pact pairings were introduced to allow Summoners to perform different abilities that work well together.

Garuda's Hastega and Aerial Armor, Titan's Earthen Ward and Earthen Armor, and Fenrir's Ecliptic Growl and Ecliptic Howl are examples of how two Summoners can complement one another through a single player input.

This transformed coordinated gameplay into something more useful than simple command mirroring.

### Independent remote hotbars

The next major development was bringing another Summoner's hotbar into the active game window.

Instead of switching between clients to manage individual abilities, players could access two independently controlled hotbars, each reflecting its own character's learned summons, active pet and ability availability.

This opened up a different way to multibox Summoners, allowing characters to specialize in different roles while remaining independently controlled.

### Moving beyond MultiSend

The transition to native VanaCore communication in v4.4.0.0 removed SMNBar's reliance on MultiSend.

Character discovery, state synchronization and remote action requests are now handled directly between SMNBar clients through VanaCore's native IPC functionality.

Each character continues to evaluate and execute its own actions independently.

This brings the entire multibox experience into SMNBar itself, without requiring a separate command-routing plugin.

## Reimagining the hotbar

While much of the development focused on what happens behind the scenes, the interface itself also underwent considerable refinement.

The v4.x series introduced:

- Dynamic summon visibility based on learned avatars and spirits.
- Visual indicators for deployed summons and ability availability.
- Compact, configurable hotbar layouts.
- Upward or downward ability expansion.
- Independent remote character hotbars.
- Improved keyboard input safeguards.
- In-game appearance settings.
- Character-specific preferences.
- Minimal, Compact and Standard layout presets.
- Contextual character headers, native pet HP and a persistent local-only SOLO configuration (v4.4.2.0).

The objective wasn't to reinvent the original graphical concept. It was to make that concept more flexible, informative and comfortable to use across different gameplay styles.

## How much has changed?

The following comparison measures the original v2.0.0 source against SMNBar v4.4.2.8. The original figures are retained from the earlier comparison; current figures count top-level Lua files and newline-delimited source lines, excluding tests.

| Source metric | Original v2.0.0 | v4.4.2.8 |
|---|---:|---:|
| Lua source modules | 8 | 15 |
| Lua source lines | 674 | 2,486 |
| Original modules retained | 8 | 8 |
| Original modules modified | — | 7 |
| Newly introduced modules | — | 7 |
| Original PNG assets | 127 | 127 |

The Lua codebase has grown to just over three times its original length, reflecting the introduction of new systems alongside extensive changes to existing ones.

All 127 original PNG assets remain unchanged.

These figures illustrate the scope of development rather than serving as a measure of software quality, performance or individual authorship.

### Evolution of the source modules

| Module | Development history |
|---|---|
| `smnbar.lua` | Modernized addon lifecycle, event handling and keyboard input management. |
| `actions.lua` | Substantially reimplemented around native game-state validation and action lifecycle management. |
| `ui.lua` | Extensively expanded to support adaptive hotbars, remote controls and configurable layouts. |
| `textures.lua` | Expanded texture management, resource caching and remote pet definitions. |
| `buttons.lua` | Retained original avatar ability definitions with updated targeting behavior. |
| `spirit_buttons.lua` | Retained original spirit definitions with updated targeting behavior. |
| `util.lua` | Reimplemented pet-state access using native game-state information. |
| `ja_buttons.lua` | Retained unchanged from the original implementation. |
| `duo.lua` | New in v4.x — remote Summoner hotbars and character state synchronization. |
| `msa_pairs.lua` | New in v4.x — complementary Blood Pact definitions. |
| `preferences.lua` | New in v4.x — appearance settings and character-specific preferences. |
| `ipc.lua` | New in v4.4.0.0 — native inter-client discovery, communication and action routing. |
| `headers.lua` | New in v4.4.2.0 — character-aware header formatting and pet HP validation. |
| `target_sync.lua` | New in v4.4.2.2 — optional VanaCore-native target mirroring. |

For a closer look at how these modules interact, see [DEVELOPMENT.md](DEVELOPMENT.md).

## A different experience, built on familiar foundations

| Capability | Original SMNBar | SMNBar v4.x |
|---|---|---|
| Avatar and spirit selection | Graphical summon palette | Adaptive palette with learned-summon filtering |
| Blood Pact controls | Contextual graphical hotbars | State-aware ability controls and recast information |
| Avatar switching | Fixed-delay Release and summon | State-confirmed switching with independent validation |
| Ability targeting | Definition-based targeting | Refined hostile and beneficial targeting |
| Keyboard controls | Modifier-based shortcuts | Expanded input safeguards and cancellation |
| Appearance | Movable hotbar | Fully customizable layouts and presets |
| Preferences | Basic position persistence | Character-specific appearance settings |
| Coordinated multibox gameplay | Not available | Native coordinated action management |
| Complementary Blood Pacts | Not available | Bidirectional ability pairings |
| Independent remote hotbars | Not available | Individual control of two Summoners |
| Inter-client communication | Not available | Native VanaCore IPC |

## Preserving the original work

Despite the extent of the modernization, SMNBar retains many of the original project's defining characteristics.

The original graphical hotbar concept, summon roster, ability definitions, automatic avatar switching, keyboard shortcuts and graphical assets remain recognizable throughout the v4.x implementation.

These are important contributions from the original author and are not presented as new inventions of the modernized addon.

SMNBar continues to use the Apache License 2.0 established by the upstream project, with original authorship and applicable attribution notices preserved.

The v4.x series is independently developed and maintained by **Lunez ([zhalls](https://github.com/zhalls))**. The original author is not responsible for supporting or maintaining this version.

## Continuing the journey

SMNBar will continue to evolve around the same objective that inspired its modernization: making Summoner gameplay more intuitive, flexible and enjoyable.

From a single-character graphical hotbar to native multibox control, the project has grown considerably while remaining true to its original purpose.

For more information about individual releases and development milestones, see [CHANGELOG.md](CHANGELOG.md).

For licensing and third-party attribution, see [NOTICE.md](NOTICE.md).
