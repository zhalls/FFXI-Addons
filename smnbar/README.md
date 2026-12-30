# SMNBar

**A modernized Summoner hotbar for CatsEyeXI, powered by VanaCore.**

SMNBar provides an interactive, state-aware graphical interface for managing avatars, spirits, Blood Pacts and Summoner job abilities.

Play a single Summoner, synchronize actions across multiple characters, or independently control two Summoners without ever leaving your active game window — all without MultiSend or other external command-routing plugins.

### Under the hood

SMNBar goes beyond traditional command-driven hotbars. By leveraging VanaCore's native APIs and inter-client communication, it understands each Summoner's individual state, validates actions before execution and coordinates multiple characters without relying on external command routing.

## One addon. Three ways to play.

### SOLO — Play your way

Disable Multibox in settings or use `/smnbar solo` to use a local-only configuration with no IPC discovery or remote actions. A customizable Summoner hotbar that puts your avatars, spirits, Blood Pacts and job abilities at your fingertips.

Your hotbar adapts to the summons you've learned, the pet you have active and the abilities available to you. Switch between avatars, manage your abilities and enjoy a more intuitive Summoner experience without constantly navigating menus or juggling macros.

### DUAL — Play together

Bring your Summoners together under a single hotbar. Summon avatars, synchronize Blood Pacts and coordinate job abilities across multiple characters.

DUAL goes beyond simply mirroring actions. Complementary Blood Pact pairings allow your Summoners to perform different, complementary abilities from a single input, while each character independently evaluates its own state, learned summons, available abilities and recasts.

Your Summoners don't need identical capabilities to work together.

### LOCAL / REMOTE — Play independently

**Two Summoners. Two independent hotbars. One game window.**

Take individual control of two Summoners without constantly switching between game clients. Each character has their own dynamic hotbar, reflecting their active summon, learned abilities and current availability.

Keep Garuda on one character and Fenrir on another. Have one Summoner focus on offensive Blood Pacts while the other provides healing and support. How you play them is entirely up to you.

Both DUAL and LOCAL are built directly into SMNBar using VanaCore's native inter-client communication. No MultiSend or external command-routing plugins required.

## Features

- **Adaptive hotbars** — See the avatars and spirits you've learned, with a Blood Pact hotbar that changes to match your active pet. Your job abilities are always within reach.
- **Intelligent avatar switching** — Select a different summon and let SMNBar manage the Release and summoning sequence, checking that your character is ready before proceeding.
- **Smarter ability targeting** — Offensive abilities use your current target, while supported area healing Blood Pacts use self-targeting to avoid unnecessary target selection. Individual beneficial abilities retain target selection where needed.
- **Action awareness** — Keep track of cooldowns and ability availability at a glance. Built-in safeguards help prevent conflicting or unavailable actions.
- **Keyboard and mouse controls** — Click your abilities or use keyboard shortcuts, with safeguards against accidental actions while chatting or switching game windows.
- **Appearance and personalization** — Choose a layout preset or fine-tune your hotbar's size, spacing, opacity and behavior. Each character can have their own look.

## Multiboxing

Multiboxing Summoners doesn't have to mean constantly switching windows, maintaining multiple sets of macros or broadcasting commands to every character.

SMNBar brings multibox control directly into the hotbar, allowing you to play your Summoners together or independently. Both approaches are built around native VanaCore communication, with no additional command-routing plugins required.

### Getting connected

Getting your Summoners connected is simple. Enable Multibox and load matching versions of SMNBar on each character and allow a few seconds for the addons to discover one another.

There's no separate plugin to configure, character pairing to set up or command routing to maintain.

Once connected, choose how you want to play.

### DUAL — Better together

DUAL is designed for players who want their Summoners working together.

Select an avatar, execute a Blood Pact or use a supported job ability from your local hotbar, and SMNBar coordinates the corresponding actions across your connected Summoners.

Each character remains responsible for its own actions. Differences in learned summons, active pets, ability availability and recasts are handled independently.

For example, if you select Thunder Spirit but one of your Summoners hasn't learned it, that character won't release its current pet simply because another character is able to switch.

DUAL brings your Summoners together without treating them as identical characters.

#### Complementary Blood Pacts

Why use two Summoners to apply the same buff when they could be applying two different ones?

SMNBar includes complementary Blood Pact pairings that allow your Summoners to work together more effectively.

For example:

- Select Garuda's **Hastega**, and your remote Summoner uses **Aerial Armor**.
- Select Titan's **Earthen Ward**, and your remote Summoner uses **Earthen Armor**.
- Select Fenrir's **Ecliptic Growl**, and your remote Summoner uses **Ecliptic Howl**.

One input, two complementary Blood Pacts.

The pairings work in both directions. Your local Summoner always attempts the ability you've selected, while connected Summoners attempt its complementary counterpart, subject to their individual availability.

Blood Pacts without a complementary pairing are mirrored normally.

| Avatar | Complementary Blood Pacts |
|---|---|
| Carbuncle | Shining Ruby ↔ Glittering Ruby |
| Ifrit | Crimson Howl ↔ Inferno Howl |
| Shiva | Frost Armor ↔ Crystal Blessing |
| Garuda | Aerial Armor ↔ Hastega |
| Titan | Earthen Ward ↔ Earthen Armor |
| Ramuh | Rolling Thunder ↔ Lightning Armor |
| Leviathan | Slowga ↔ Tidal Roar |
| Fenrir | Lunar Cry ↔ Lunar Roar |
| Fenrir | Ecliptic Growl ↔ Ecliptic Howl |
| Diabolos | Somnolence ↔ Ultimate Terror |
| Diabolos | Noctoshield ↔ Dream Shroud |
| Siren | Lunatic Voice ↔ Bitter Elegy |
| Siren | Katabatic Blades ↔ Chinook |

Hover over a paired Blood Pact to see its complementary ability.

#### A few things to know

- Pet-specific Blood Pacts require matching active pets.
- Release, Assault and Retreat can be coordinated across different pet types.
- Each Summoner's individual recasts and ability availability still apply.
- An action that succeeds on one character may be unavailable on another.
- DUAL does not require your characters to be in the same party or zone, although normal gameplay restrictions still apply.

### LOCAL / REMOTE — Divide and conquer

Sometimes you want your Summoners doing entirely different things.

LOCAL brings a second, independently controlled Summoner hotbar into your active game window. Rather than broadcasting actions, you choose exactly which character performs each action.

Your remote hotbar reflects that character's own learned summons, active pet, Blood Pacts, job abilities and recast availability.

Use LOCAL to:

- Keep different avatars summoned on each character.
- Assign one Summoner to offensive Blood Pacts and another to healing or support.
- Apply different buffs without switching game windows.
- Switch summons on one character without affecting the other.
- Manage each Summoner's job abilities independently.

Local keyboard shortcuts continue to control your local Summoner, while the remote hotbar is controlled with your mouse.

#### Targeting

Each Summoner uses its own current target when executing hostile abilities, allowing your characters to engage the same enemy or different enemies.

Area healing abilities such as Healing Ruby II and Whispering Wind are handled automatically through self-targeting. Certain beneficial abilities that require individual target selection may still require interaction on the remote client.

#### A few things to know

- LOCAL requires two connected Summoners in the same zone.
- Exactly one responding remote Summoner must be available.
- Remote controls reflect the other character's state and become unavailable if the connection is lost or its information becomes outdated.
- Switching between DUAL and LOCAL does not interrupt actions already accepted for execution.

### Staying connected

SMNBar manages inter-client communication automatically. If your characters aren't connecting as expected, run `/smnbar ipc` to check their connection status.

Your local hotbar remains functional even when another character is unavailable. Missed remote actions aren't automatically retried or queued for later execution.

For more information about connectivity and compatibility, see [DEPENDENCIES.md](DEPENDENCIES.md) and [DEVELOPMENT.md](DEVELOPMENT.md).

**Your Summoners, working together or independently. All from one addon.**

## Make it your own

Everyone has their own way of arranging their FFXI interface. SMNBar gives you the flexibility to make your Summoner hotbar fit yours.

Whether you prefer a minimal interface that takes up as little screen space as possible or larger, more visible ability icons, you can customize SMNBar directly from within the game.

Open the settings menu using `/smnbar`. The sidebar groups existing options into **General** (visibility, interaction and headers), **Layout** (presets and size/spacing/opacity adjustments), **Multibox**, **Target Sync**, and **About**. Numeric sliders display integer values; the existing +/- controls are available as a fallback if the native slider binding is unsupported. Restore defaults remains in the footer. The hotbar renderer itself is unchanged.

### Layout presets

Choose from three built-in layout presets as a starting point.

| Preset | Description | Summon icons | Ability icons |
|---|---|---|---|
| Minimal | Maximum screen space with smaller icons and tighter spacing. | 36 px | 28 px |
| Compact (Default) | A balance between readability and screen space. | 44 px | 32 px |
| Standard | Larger icons with more breathing room between abilities. | 54 px | 41 px |

Each preset can be customized further to suit your preferences.

### Fine-tune your hotbar

Adjust individual appearance settings to find what works best for your screen resolution and interface layout.

| Setting | Customization |
|---|---|
| Overall scale | 50–150% |
| Summon icon size | 24–64 px |
| Ability icon size | 20–54 px |
| Horizontal spacing | 0–8 px |
| Vertical spacing | 0–8 px |
| Window padding | 0–6 px |
| Frame padding | 0–6 px |
| Background opacity | 0–100% |

### More than just appearances

Customize how your hotbar behaves, not just how it looks.

- **Hide unlearned summons** — Keep your hotbar focused on the avatars and spirits you've actually learned.
- **Dim deployed summon** — Easily distinguish your currently active summon.
- **Expand upward** — Choose whether your ability hotbars expand above or below your summon bar.
- **Show character headers** — Display character names. DUAL lists the local character and ready peers; LOCAL, REMOTE and SOLO identify their respective character.
- **Show active avatar in headers** — Include the active pet name or `No Pet` in independent and solo headers.
- **Show avatar HP % in headers** — Include the native pet HP percentage, independently of the avatar-name filter. No HP is shown when no pet or valid HP is available.
- **Multibox** — Enable DUAL and LOCAL / REMOTE; disable for non-expandable SOLO and stop native IPC. These four options default to On for new preferences; existing header visibility is preserved.
- **Lock hotbar position** — Keep your hotbar in place once you've found the perfect spot.
- **Show keyboard shortcuts** — Display or hide keyboard shortcut labels for a cleaner interface. Cooldown indicators remain visible.

### Target Sync

On the character that should mirror another player, open `/smnbar settings`, enable **Target Sync**, and select that player under **Party Leader**. For example, enable it on Market and select Lunez to mirror Lunez's target. The setting is off by default and saved per character; the selected leader need not be the actual party leader. Only members of the same six-person party are eligible, excluding yourself.

Target Sync mirrors valid hostile, friendly and NPC targets without attacking, casting, following or sending IPC. It works independently of DUAL, LOCAL / REMOTE and SOLO. If the leader has no valid target, the follower keeps its existing target. Synchronization pauses during menus, subtarget selection, non-idle local status, loading/zoning and SMNBar action locks. Turn it off to restore unrestricted manual targeting. Restore defaults disables Target Sync and clears its leader.

### Your characters, your preferences

Appearance, Multibox and Target Sync settings are automatically saved for each character, allowing you to maintain different layouts across your Summoners without reconfiguring the addon every time you log in.

Experiment with different layouts, adjust individual settings or return to the original configuration using **Restore defaults** (the Multibox preference is preserved).

With all header filters enabled, examples are `Lunez + Market` (DUAL), `Lunez | Garuda | 100%` (LOCAL or SOLO) and `Market | Fenrir | 87%` (REMOTE). No manual configuration file editing required.

## Requirements and installation

Getting started with SMNBar is straightforward. Whether you're playing a single Summoner or setting up multiple characters, there are no additional plugins to configure.

### Requirements

- **[VanaCore](https://github.com/CatsAndBoats/VanaCore) 0.9.101 or newer**, with its Ashita-compatible addon environment.
- **Final Fantasy XI** — developed and tested on [CatsEyeXI](https://catseyexi.com/).
- **Matching SMNBar versions** across participating characters when multiboxing.

MultiSend is no longer required. All multibox communication is handled natively through VanaCore.

### Installation

1. Download and extract the latest SMNBar release.
2. Place the `smnbar` folder in your active Ashita-compatible addon directory.
3. Load SMNBar using `/addon load smnbar`.
4. Open `/smnbar` to explore the settings and customize your hotbar.

You're ready to play!

**Installation note:** Install SMNBar in your Ashita-compatible addon directory, not the native `addons/vanacore` directory. Avoid keeping multiple active copies of the addon.

### Updating SMNBar

Already using SMNBar? Updating is just as simple.

1. Unload SMNBar using `/addon unload smnbar`.
2. Back up your existing `smnbar` folder outside the addon search paths, including your character preference files (`preferences_<id>.cfg`) and their backups.
3. Replace the existing addon folder with the new release.
4. Restore your character preference files.
5. Reload SMNBar using `/addon load smnbar`.

Your saved appearance preferences can be carried forward, so you won't need to recreate your favorite layout every time you update.

### Setting up multiple Summoners

Install and load the same version of SMNBar on each of your participating characters.

Give the addons a few seconds to discover one another, then select your preferred multibox mode. SMNBar handles the connection automatically.

If your characters aren't connecting, use `/smnbar ipc` to check their connection status.

**Upgrading from v4.3.x?** The newer native communication system is not compatible with older SMNBar versions. Make sure all participating clients have been updated.

### Compatibility

SMNBar was built for the CatsEyeXI community and developed around VanaCore's capabilities.

| Environment | Compatibility |
|---|---|
| CatsEyeXI | Primary development and testing environment |
| VanaCore 0.9.101 | Tested with SMNBar v4.4.0.0 |
| Newer VanaCore versions | Intended compatibility; not individually verified |
| Other FFXI servers | Not tested |
| Standalone Ashita | Not currently supported |
| Windower | Not supported |

v4.4.2.3 updates only the settings menu. The maintainer reported successful live operation of v4.4.2.2 Target Sync; individual scenarios were not itemized. The new menu passed mocked regression checks and awaits live rendering verification. v4.4.2.2 is the immediate rollback baseline. See [TEST.md](TEST.md) for the scope and limits of validation.

For more information about runtime requirements and third-party dependencies, see [DEPENDENCIES.md](DEPENDENCIES.md).

## Controls and commands

SMNBar is designed to work comfortably with both mouse and keyboard controls. Click your way through abilities, use keyboard shortcuts, or combine the two to suit your playstyle.

### Mouse controls

| Control | Action |
|---|---|
| Click a summon | Summon or switch to the selected avatar or spirit. |
| Click an ability | Execute the selected Blood Pact or job ability. |
| Hover over an icon | View ability details, availability, cooldowns and complementary Blood Pacts where applicable. |
| Drag the hotbar | Reposition the interface using its left-hand drag region. |
| Click the mode button | Switch between DUAL and LOCAL / REMOTE when Multibox is enabled; SOLO cannot expand. |
| Hover over REMOTE | View remote character information and connection status. |

Your Blood Pact hotbar automatically adapts to your active summon. Hold either Shift key to reveal the elemental spirit palette and Summoner job abilities.

### Keyboard shortcuts

Quickly access your abilities without moving your mouse away from the game.

| Key | Action |
|---|---|
| Backtick (`` ` ``), 1–9, 0, -, = | Blood Pact and pet ability slots 1–13. |
| Shift | Display elemental spirits and job abilities. |
| Shift + shortcut key | Execute the corresponding job ability. |
| Escape | Cancel a pending interactive SMNBar selection before it is sent. |

#### Summoner job ability shortcuts

| Shortcut | Job ability |
|---|---|
| Shift + `` ` `` | Apogee |
| Shift + 1 | Avatar's Favor |
| Shift + 2 | Elemental Siphon |
| Shift + 3 | Convert |
| Shift + 4 | Mana Cede |
| Shift + 5 | Astral Flow |
| Shift + 6 | Astral Conduit |

Keyboard shortcuts apply to your local Summoner. When playing in LOCAL, the remote Summoner's hotbar is controlled independently with your mouse.

#### Play without accidental inputs

SMNBar includes keyboard safeguards to help prevent unintended actions while typing, switching game windows or interacting with other interface elements.

Abilities execute when you release a valid shortcut key rather than when you first press it. Changing modifiers, losing window focus or opening chat input cancels pending shortcut execution.

Ctrl, Alt and Windows/Super modifiers suppress SMNBar shortcuts.

### Addon commands

All SMNBar settings and commands apply to your local client.

#### General commands

| Command | Description |
|---|---|
| `/smnbar` | Open the settings menu. |
| `/smnbar settings` | Toggle the settings menu. |
| `/smnbar help` | Display the available commands. |

#### Appearance commands

| Command | Description |
|---|---|
| `/smnbar scale 80` | Set the overall hotbar scale to 80%. Accepts whole numbers from 50 to 150. |
| `/smnbar lock` | Lock the hotbar position. |
| `/smnbar unlock` | Unlock the hotbar for repositioning. |
| `/smnbar reset` | Restore default settings (including Target Sync) without resetting the hotbar position or Multibox preference. |

All appearance settings can also be adjusted through the in-game settings menu.

#### Multibox commands

| Command | Description |
|---|---|
| `/smnbar dual` | Enable coordinated Summoner control. |
| `/smnbar local` | Enable independent LOCAL / REMOTE control. |
| `/smnbar solo` | Disable Multibox and enter SOLO. |
| `/smnbar multibox on` | Enable Multibox; restore DUAL if previously disabled. |
| `/smnbar multibox off` | Disable Multibox and enter SOLO. |
| `/smnbar ipc` | View inter-client connection status and diagnostics. |

You can also switch multibox modes directly from the hotbar when no local action is pending.

**Migration:** `/smnbar dual` now selects coordinated control; use `/smnbar local` for independent control. The former `sync`, `msa` and `duo` commands have been removed. DUAL and LOCAL cannot override disabled Multibox.

### Understanding your hotbar

- Your currently deployed summon is dimmed by default, making it easier to identify at a glance.
- Cooldown indicators help you keep track of ability availability.
- Hovering over summon icons displays their recast information.
- Complementary Blood Pact tooltips identify which ability your remote Summoners will attempt when playing in DUAL.
- The REMOTE indicator provides remote character and connection information; it is not a separate gameplay mode.

Prefer a cleaner hotbar? Keyboard shortcut labels can be hidden through the settings menu without removing cooldown indicators.

## Want to know more?

Whether you're interested in SMNBar's development history, curious about how it works under the hood or looking to contribute, additional documentation is included with the addon.

| Document | Description |
|---|---|
| [CHANGELOG.md](CHANGELOG.md) | What's new, what's changed and how SMNBar has evolved. |
| [DEVELOPMENT.md](DEVELOPMENT.md) | A deeper look at SMNBar's architecture, internal systems and development practices. |
| [UPSTREAM.md](UPSTREAM.md) | Where SMNBar started and how the v4.x series builds upon the original addon. |
| [DEPENDENCIES.md](DEPENDENCIES.md) | Runtime requirements, third-party dependencies and compatibility. |
| [TEST.md](TEST.md) | Regression procedures and current validation status. |
| [tests/TESTING.md](tests/TESTING.md) | Detailed testing evidence and historical diagnostics. |
| [NOTICE.md](NOTICE.md) | Software licensing and third-party attribution. |

### Feedback and contributions

Have an idea, found a bug or spotted something that could work better? Feedback and contributions are welcome through the SMNBar GitHub repository.

## Credits and acknowledgments

SMNBar began with the original Summoner hotbar created by **Yarbles - Asura ([ddumont](https://github.com/ddumont))** in 2020. His work laid the foundation for everything SMNBar has become today.

The v4.x series has been extensively rebuilt, modernized and expanded by **Lunez ([zhalls](https://github.com/zhalls))**, bringing the original concept into the VanaCore environment and opening up new ways to experience Summoner.

Special thanks to:

- **[CatsAndBoats](https://github.com/CatsAndBoats)** — for developing VanaCore and providing the tools that make much of SMNBar's functionality possible.
- **[CatsEyeXI](https://catseyexi.com/)** — for providing the world in which SMNBar was developed, tested and brought to life.
- **Square Enix** — for Final Fantasy XI and the original ability artwork.

As someone who enjoys playing Summoner, I wanted to build something that made the job even more enjoyable, whether playing a single character or managing multiple Summoners together.

I hope you enjoy using SMNBar as much as I've enjoyed developing it.

— Lunez

## License

SMNBar is open-source software distributed under the [Apache License 2.0](LICENSE), continuing the licensing established by the original project.

You're welcome to explore, modify and contribute to SMNBar under the terms of this license.

The original ability artwork remains the property of Square Enix. See [NOTICE.md](NOTICE.md) for additional licensing and attribution information.
