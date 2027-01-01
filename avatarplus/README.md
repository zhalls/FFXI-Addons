# Avatar+

**Summoner Management & Coordination**

*Final Fantasy XI | Native VanaCore Addon*

**Version 5.0.0.1 · Apache License 2.0**

Developed and maintained by **Lunez (zhalls)**.

Avatar+ is a substantially redeveloped successor to SMNBar, originally created by Yarbles - Asura (ddumont). The project has evolved into a comprehensive native VanaCore addon for Summoner management, multibox coordination and avatar control.

Designed for both single-character and multibox gameplay, Avatar+ combines adaptive summon hotbars, intelligent ability targeting, native multibox coordination and extensive interface customization into one cohesive addon.

Whether you're managing a single Summoner or coordinating two Summoners from one game window, Avatar+ provides direct control over your avatars, Blood Pacts and job abilities.

## Features

### Summoner Management

- Adaptive hotbars displaying available avatars, spirits, Blood Pacts and job abilities.
- Intelligent avatar switching with automatic release of your existing summon when appropriate.
- Configurable visibility of unlearned avatars and spirits.
- Context-aware targeting for offensive and beneficial Blood Pacts.
- Avatar HP, ability recast timers and visual readiness indicators.

### Multibox Coordination

- Three play modes: **SOLO**, **SYNC** and **LOCAL / REMOTE**.
- Native communication between participating local VanaCore clients.
- Coordinated summoning, avatar switching and Blood Pact execution.
- Complementary Blood Pact pairing for efficient dual-Summoner gameplay.
- Dedicated remote hotbars for independent control of a secondary Summoner.
- Target Sync for coordinated combat targeting.
- No dependency on MultiSend or other external multibox plugins.

### Interface & Customization

- Compact, configurable hotbars with multiple layout presets.
- Nine distinctive interface themes, including two inspired by VanaCore's native interface designs.
- Eleven typography profiles with independent Bold, Italic and font scaling controls.
- Ten bundled open-source font families, requiring no additional font installation.
- Customizable gradients, borders, glow, rounding and opacity.
- Dedicated in-game settings interface accessible through `/avatar`.
- Independent per-character preferences.

### Performance & Reliability

- Native VanaCore runtime integration.
- Event-driven state management and cached rendering properties.
- Input safeguards to reduce unintended or conflicting actions.
- Ownership-aware resource management.
- Optional performance monitoring and diagnostic commands.
- Automatic job-based activation and suspension to minimize background processing.

## Requirements

- Final Fantasy XI
- VanaCore

Avatar+ runs natively within VanaCore and does not require MultiSend, external multibox plugins or additional font downloads.

Summoner (SMN) must be your active main job for gameplay functionality. Avatar+ can remain loaded while playing any other job and automatically resumes functionality when you return to Summoner.

Avatar+ is designed for the current native VanaCore runtime. See [DEPENDENCIES.md](DEPENDENCIES.md) for compatibility details.

## Installation

1. Download the latest complete Avatar+ ZIP from the GitHub Releases page.
2. Extract the `avatarplus` folder into your `addons/vanacore/` directory.
3. Load Avatar+ in-game using:

   ```
   /addon load avatarplus vanacore
   ```

4. Open the settings menu using:

   ```
   /avatar
   ```

Avatar+ automatically initializes using its default settings on first launch. All required artwork, fonts and supporting files are included in the release package.

## Updating

1. Unload Avatar+ on all participating clients.
2. Extract the latest release over your existing Avatar+ installation.
3. Allow existing addon files to be overwritten.
4. Reload Avatar+.

Your character-specific preferences are preserved during standard updates. Use matching versions on all participating clients. Avatar+ does not import legacy SMNBar settings or coordinate with legacy SMNBar peers.

## Unloading

To unload Avatar+, use:

```
/addon unload avatarplus
```

## Character Preferences

Avatar+ maintains independent preferences for each character, including layout, appearance, typography, hotbar positioning and multibox settings. Hotbar positioning is managed by the host ImGui layout; the selected SYNC or LOCAL / REMOTE mode is session-only.

Preference files are stored within the Avatar+ directory using the following naming convention:

```
preferences_<character ID>.cfg
```

Backup preference files are maintained automatically. These files and host ImGui layout settings should be retained when updating or transferring your installation.

## Automatic Job-Based Activation

Leave Avatar+ loaded regardless of which job you're playing.

Avatar+ automatically activates when Summoner is your main job and enters a dormant state when playing any other job.

| Functionality | SMN Main Job | Other Main Jobs |
|---|---|---|
| Hotbars | Visible | Hidden |
| Ability controls | Enabled | Suspended |
| Keyboard shortcuts | Enabled | Disabled |
| Multibox coordination | Available | Suspended |
| Target Sync | Available | Suspended |
| Gameplay processing | Active | Suspended |
| Settings menu | Available | Available |
| Character preferences | Retained | Retained |

Dormant operation minimizes background processing and eliminates unnecessary hotbar rendering, ability monitoring and multibox communication.

Returning to Summoner automatically restores functionality without requiring an addon reload or manual reconfiguration.

Having Summoner as your support job does not activate Avatar+.

## Play Modes

Avatar+ supports three play modes, allowing you to manage a single Summoner or coordinate two Summoners from one game window.

| Mode | Description |
|---|---|
| **SOLO** | Independent Summoner management with multibox communication disabled. |
| **SYNC** | Coordinate summoning, Blood Pacts and job abilities across two Summoners. |
| **LOCAL / REMOTE** | Independently control two Summoners from one game window. |

Switch between SYNC and LOCAL / REMOTE using the hotbar's mode button. Disable Multibox in settings to enter SOLO mode.

### SOLO — Keep it simple

Enjoy all of Avatar+'s Summoner management and customization features without multibox coordination.

SOLO mode disables native inter-client communication and removes remote hotbar functionality. Adaptive hotbars, intelligent summon switching, ability targeting, keyboard shortcuts and Target Sync remain available.

### Getting Connected

Getting your Summoners connected is simple:

1. Load matching versions of Avatar+ on both characters.
2. Enable Multibox in each character's settings.
3. Allow a few seconds for automatic discovery.
4. Select your preferred play mode.

Avatar+ communicates natively between participating local VanaCore clients. Other online party members are not automatically treated as controllable Summoners.

There's no separate plugin to configure, character pairing to set up or command routing to maintain.

If either character changes to a non-Summoner main job, their Avatar+ gameplay functionality and multibox participation are automatically suspended. Eligible clients automatically reconnect when the character returns to Summoner, preserving their previous play mode and preferences.

### SYNC — Better together

SYNC is designed for players who want their Summoners working together.

Select an avatar, execute a Blood Pact or use a supported job ability from your local hotbar, and Avatar+ coordinates the corresponding actions across your connected Summoners.

Each character remains responsible for its own actions. Differences in learned summons, active pets, ability availability and recasts are handled independently: For example, if you select Thunder Spirit but one of your Summoners hasn't learned it, that character won't release its current pet simply because another character is able to switch.

#### Complementary Blood Pacts

Why use two Summoners to apply the same buff when they could be applying two different ones?

Avatar+ includes complementary Blood Pact pairings that allow your Summoners to work together more effectively.

For example:

- Select Garuda's **Hastega**, and your remote Summoner uses **Aerial Armor**.
- Select Titan's **Earthen Ward**, and your remote Summoner uses **Earthen Armor**.
- Select Fenrir's **Ecliptic Growl**, and your remote Summoner uses **Ecliptic Howl**.

**One input, two complementary Blood Pacts.**

The pairings work in both directions. Your local Summoner attempts the ability you've selected, while your remote Summoner attempts its complementary counterpart, subject to individual availability.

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

Hover over a paired Blood Pact to view its complementary ability.

#### A Few Things to Know

- Pet-specific Blood Pacts require matching active pets.
- Release, Assault and Retreat can be coordinated across different pet types.
- Each Summoner's individual recasts and ability availability still apply.
- An action that succeeds on one character may be unavailable on another.
- SYNC does not require your characters to be in the same party or zone, although normal gameplay restrictions still apply.

### LOCAL / REMOTE — Divide and conquer

Sometimes you want your Summoners doing entirely different things.

LOCAL / REMOTE mode brings a second, independently controlled Summoner hotbar into your active game window. Choose exactly which character performs each action without switching between game windows.

Use LOCAL / REMOTE mode to:

- Keep different avatars summoned on each character.
- Assign one Summoner to offensive Blood Pacts and another to healing or support.
- Apply different buffs without switching game windows.
- Switch summons on one character without affecting the other.
- Manage each Summoner's job abilities independently.

Local keyboard shortcuts continue to control your local Summoner, while the remote hotbar is controlled using your mouse.

Remote hotbars can be configured to expand upward or downward through the settings menu.

#### Targeting

Each Summoner uses its own current target when executing hostile abilities, allowing your characters to engage the same enemy or different enemies.

Area healing abilities such as Healing Ruby II and Whispering Wind automatically use self-targeting. Beneficial abilities use context-aware targeting where supported. Certain abilities requiring individual target selection may still require interaction on the remote client. 

#### A Few Things to Know

- LOCAL / REMOTE mode requires two connected Summoners in the same zone.
- Exactly one responding remote Summoner must be available.
- Remote controls reflect the secondary character's current state.
- Remote controls become unavailable if the connection is lost or its state becomes outdated.
- Switching between SYNC and LOCAL / REMOTE does not interrupt actions already accepted for execution.

## Target Sync

Target Sync allows your character to automatically mirror another party member's current target.

Unlike multibox coordination, Target Sync works independently of Avatar+'s native inter-client communication. It is available in SOLO, SYNC and LOCAL / REMOTE modes while Avatar+ is active.

### Configuration

On the character that should mirror another player's target:

1. Open `/avatar`.
2. Navigate to the **Target Sync** settings page.
3. Enable **Target Sync**.
4. Select the desired party member under **Party Leader**.

The selected player does not need to be the actual party leader. Any other member of your immediate six-person party is eligible.

Target Sync is disabled by default and configured independently for each character.

### Behavior

Target Sync mirrors valid hostile, friendly and NPC targets without automatically attacking, casting spells, executing abilities or following the selected player.

For example, when your selected party member changes from one enemy to another, your character automatically updates its target accordingly.

If the selected player has no valid target, your character retains its existing target.

### Synchronization Safeguards

Target Sync temporarily pauses during:

- Menu interaction.
- Interactive subtarget selection.
- Non-idle character states.
- Loading and zoning.
- Active Avatar+ action locks.

These safeguards prevent automatic target changes from interfering with ongoing actions and interface interactions.

Disable Target Sync to restore unrestricted manual targeting. Restoring addon defaults also disables Target Sync and clears the selected party member.

## Make It Your Own

Everyone has their own way of arranging their FFXI interface. Avatar+ gives you the flexibility to make your Summoner hotbars fit yours.

Whether you prefer a minimal interface, larger ability icons or a distinctive visual style, Avatar+ can be customized directly from within the game.

Open `/avatar` to access the settings interface.

| Settings page | Purpose |
|---|---|
| General | Visibility, interaction and character headers. |
| Layout | Layout presets, icon sizes, spacing and opacity. |
| Multibox | Multi-character coordination and remote hotbars. |
| Target Sync | Automatic target synchronization. |
| Appearance | Interface themes, typography and visual effects. |
| About | Version information and project attribution. |

### Layout Presets

Choose from three built-in layout presets as a starting point.

| Preset | Description | Summon icons | Ability icons |
|---|---|---:|---:|
| Minimal | Smaller icons and tighter spacing. | 36 px | 28 px |
| Compact (Default) | Balanced readability and screen space. | 44 px | 32 px |
| Standard | Larger icons with more breathing room. | 54 px | 41 px |

Each preset can be customized further to suit your preferences.

### Fine-Tune Your Hotbars

Adjust individual layout settings to suit your screen resolution and interface arrangement.

| Setting | Available range |
|---|---|
| Overall scale | 50–150% |
| Summon icon size | 24–64 px |
| Ability icon size | 20–54 px |
| Horizontal spacing | 0–8 px |
| Vertical spacing | 0–8 px |
| Window padding | 0–6 px |
| Frame padding | 0–6 px |
| Hotbar opacity | 0–100% of theme base opacity |

### Interface Themes

Avatar+ includes nine handcrafted interface themes, each with its own color palette, control styling and visual identity.

| Theme | Description |
|---|---|
| **Arcane Glass (Default)** | Violet gradients and luminous magical accents. |
| **Modern Tactical** | Angular controls and precision HUD styling. |
| **Aetheric Gold** | Warm gradients and ornamental gold trim. |
| **VanaCore** | Native styling inspired by the `/vana` interface. |
| **VanaCore Crystal** | Luminous cyan glass styling inspired by `/vana2`. |
| **Obsidian** | Understated, minimalist monochrome surfaces. |
| **Classic XI** | Nostalgic blue gradients and silver frames. |
| **Crimson** | Dark burgundy with subtle red illumination. |
| **Glacier** | Cool slate gradients and crystalline highlights. |

Switch between themes at any time without changing your layout or typography preferences.

### Typography

Customize your interface typography independently of your selected theme.

Avatar+ includes eleven font profiles, featuring ten bundled open-source font families alongside the native system font.

| Font profile | Bold | Italic |
|---|:---:|:---:|
| System (Default) | ✓ | ✓ |
| Inter | ✓ | ✓ |
| Rajdhani | ✓ | — |
| Liberation Serif | ✓ | ✓ |
| Liberation Sans | ✓ | ✓ |
| Libre Baskerville | ✓ | ✓ |
| Roboto Condensed | ✓ | ✓ |
| Open Sans | ✓ | ✓ |
| IBM Plex Sans | ✓ | ✓ |
| IBM Plex Mono | ✓ | ✓ |
| Cinzel | ✓ | — |

- **Bold** — Enable a heavier font weight.
- **Italic** — Enable italic styling where supported.
- **Font scale** — Adjust text size from 75–150%.
- **Reset typography** — Restore System, regular styling and 100% font scale.

Bold and Italic can be enabled independently or combined where supported. Avatar+ uses genuine font variants rather than simulated styling.

System font variants depend on availability within the host environment.

All required custom fonts are included in the complete release. No additional font installation is necessary.

### Visual Effects

Each theme includes curated visual effects that complement its overall design. Customize these effects independently to create your preferred appearance.

| Setting | Available options |
|---|---|
| Gradients | Theme / On / Off |
| Decorative borders | Theme / On / Off |
| Selection illumination | Theme / On / Off |
| Corner rounding | Theme / 0–12 px |
| Hotbar opacity | 0–100% of theme base opacity |

Selecting **Theme** uses the current theme's default styling. Explicit overrides are retained when switching between themes.

Use **Restore theme effects** to return to the selected theme's curated defaults without resetting typography, other layout settings or gameplay preferences. This also restores hotbar opacity to 100% of the theme base opacity.

### More Than Just Appearances

Customize how your hotbars behave, not just how they look.

- **Hide unlearned summons** — Display only the avatars and spirits you've learned.
- **Dim deployed summon** — Easily distinguish your currently active summon.
- **Expand upward** — Choose whether ability hotbars expand above or below your summon bar.
- **Show character headers** — Identify the characters associated with each hotbar.
- **Show active avatar in headers** — Display the active summon or indicate when no pet is present in independent and solo headers.
- **Show avatar HP % in headers** — Display the active summon’s HP percentage when available.
- **Lock hotbar position** — Keep your hotbars in place.
- **Show keyboard shortcuts** — Toggle shortcut labels without hiding cooldown indicators.

Active avatar names and avatar HP indicators can be configured independently when character headers are enabled.

### Your Characters, Your Preferences

Avatar+ automatically saves preferences for each character, allowing your Summoners to use different layouts, themes, fonts and gameplay settings.

Your preferences remain available between sessions and are preserved during standard addon updates.

## Controls & Commands

Avatar+ is designed to work comfortably with both mouse and keyboard controls. Click your way through abilities, use keyboard shortcuts, or combine the two to suit your playstyle.

### Mouse Controls

| Control | Action |
|---|---|
| Click a summon | Summon or switch to the selected avatar or spirit. |
| Click an ability | Execute the selected Blood Pact or job ability. |
| Hover over an icon | View ability details, availability, cooldowns and complementary Blood Pacts where applicable. |
| Drag the hotbar | Reposition the interface using its left-hand drag region. |
| Click the mode button | Switch between SYNC and LOCAL / REMOTE when Multibox is enabled; SOLO cannot expand. |
| Hover over REMOTE | View remote character information and connection status. |

Your Blood Pact hotbar automatically adapts to your active summon. Hold either Shift key to reveal the elemental spirit palette and Summoner job abilities.

### Keyboard Shortcuts

Quickly access your abilities without moving your mouse away from the game.

| Key | Action |
|---|---|
| Backtick (`` ` ``), 1–9, 0, -, = | Blood Pact and pet ability slots 1–13. |
| Shift | Display elemental spirits and job abilities. |
| Shift + shortcut key | Execute the corresponding job ability. |
| Escape | Cancel a pending interactive Avatar+ selection before it is sent. |

#### Summoner Job Ability Shortcuts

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

#### Play Without Accidental Inputs

Avatar+ includes keyboard safeguards to help prevent unintended actions while typing, switching game windows or interacting with other interface elements.

Abilities execute when you release a valid shortcut key rather than when you first press it. Changing modifiers, losing window focus or opening chat input cancels pending shortcut execution.

Ctrl, Alt and Windows/Super modifiers suppress Avatar+ shortcuts.


### Slash Commands

#### General

| Command | Behavior |
|---|---|
| `/avatar` | Open settings. |
| `/avatar settings` | Toggle settings. |
| `/avatar help` | Show command help. |
| `/avatar scale 80` | Set scale (integer 50–150). |
| `/avatar lock` | Lock hotbars. |
| `/avatar unlock` | Unlock hotbars. |
| `/avatar reset` | Restore defaults; preserve Multibox preference. |

#### Play Modes & Multibox

| Command | Action |
|---|---|
| `/avatar sync` | Enable Multibox if needed and select coordinated mode. |
| `/avatar local` | Enable Multibox if needed and select independent mode. |
| `/avatar solo` | Disable Multibox. |
| `/avatar multibox on` | Enable Multibox. |
| `/avatar multibox off` | Disable Multibox. |
| `/avatar ipc` | Report IPC status. |

#### Performance & Diagnostics

| Command | Action |
|---|---|
| `/avatar perf` | Show profiler usage. |
| `/avatar perf start` | Start sampling. |
| `/avatar perf stop` | Stop sampling. |
| `/avatar perf report` | Report measurements. |
| `/avatar perf reset` | Clear measurements and stop. |

Performance monitoring is optional and is not required for normal gameplay.

## Troubleshooting

### Avatar+ Does Not Appear

Avatar+ intentionally hides its hotbars when Summoner is not your active main job. This is normal behavior and does not indicate an installation problem.

If your hotbars are missing while playing Summoner:

- Verify that Avatar+ is installed in the correct `addons/vanacore/avatarplus/` directory.
- Ensure Avatar+ is loaded.
- Confirm that Summoner is your active main job.
- Open `/avatar` to check your settings.

The settings menu remains accessible even when Avatar+ is dormant.

### My Summoners Are Not Connecting

- Confirm that both clients are running matching versions of Avatar+.
- Ensure Multibox is enabled on both characters.
- Allow a few seconds for automatic discovery.
- Use `/avatar ipc` to inspect the connection status.

### Remote Hotbars Are Unavailable

LOCAL / REMOTE requires exactly one responding remote Summoner in the same zone.

Verify that both characters are connected, that the remote character is on Summoner and that their state information is current.

### An Avatar or Blood Pact Is Missing

Avatar+ adapts its hotbars to your learned summons and currently active pet.

Check whether the summon has been learned, whether **Hide unlearned summons** is enabled and whether the appropriate avatar is currently summoned.

Ability availability may vary depending on server rules and character progression.

### Keyboard Shortcuts Are Not Responding

Ensure that the local game window has focus, chat input is closed and no conflicting modifier keys are held.

Avatar+'s keyboard safeguards intentionally suppress shortcuts during certain interactions to prevent accidental actions.

### My Selected Font Is Not Displaying

All supported custom fonts are included in the complete release.

Verify that the original `fonts/` directory is present and that you installed the complete release package.

If a requested font variant is unavailable, Avatar+ falls back to an available system or host font.

Use **Reset typography** to restore the default font configuration.

### Target Sync Is Not Updating

Verify that Target Sync is enabled, Summoner is your main job and the selected player is a member of your immediate party.

Target synchronization temporarily pauses during menus, subtarget selection, non-idle states, zoning and active Avatar+ action locks.

If the selected player has no valid target, your character retains its existing target.

### Restoring Defaults

Use `/avatar reset` or the **Restore defaults** option in the settings menu to restore the default configuration while preserving your Multibox preference.

Individual typography and visual effect reset options are also available in the Appearance menu.

## Documentation

Additional documentation is included for users interested in Avatar+'s development, architecture and project history.

| Document | Description |
|---|---|
| [CHANGELOG.md](CHANGELOG.md) | Release history and notable changes. |
| [DEPENDENCIES.md](DEPENDENCIES.md) | Runtime requirements and compatibility details. |
| [DEVELOPMENT.md](DEVELOPMENT.md) | Architecture, engineering decisions and development practices. |
| [TEST.md](TEST.md) | Validation history and regression testing. |
| [tests/TESTING.md](tests/TESTING.md) | Automated testing instructions. |
| [UPSTREAM.md](UPSTREAM.md) | Project lineage and original contributions. |
| [RENAME.md](RENAME.md) | Transition from SMNBar to Avatar+. |
| [NATIVE_MIGRATION.md](NATIVE_MIGRATION.md) | Migration to the native VanaCore runtime. |
| [GUI_DIAGNOSTICS.md](GUI_DIAGNOSTICS.md) | Historical GUI and native API research. |
| [fonts/README.md](fonts/README.md) | Font sources, supported variants and installation details. |
| [NOTICE.md](NOTICE.md) | Third-party acknowledgments and attribution. |
| [LICENSE](LICENSE) | Apache License 2.0. |

## Credits & Acknowledgments

### Development

**Lunez (zhalls)** — Avatar+ developer and maintainer.

**Yarbles - Asura (ddumont)** — Original creator of SMNBar, the foundation from which Avatar+ evolved.

Original contributions and applicable modification notices are preserved.

### VanaCore

Acknowledgment to the VanaCore development team for providing the native runtime and APIs that support Avatar+'s functionality.

The VanaCore and VanaCore Crystal themes are inspired by the native `/vana` and `/vana2` interface designs.

### Artwork

Avatar and ability artwork is attributed to Square Enix.

Third-party artwork is not covered by Avatar+'s software license and remains subject to its respective ownership and applicable usage terms. See [NOTICE.md](NOTICE.md) for additional attribution and provenance information.

### Typography

Avatar+ includes the following open-source font families:

- Inter
- Rajdhani
- Liberation Serif
- Liberation Sans
- Libre Baskerville
- Roboto Condensed
- Open Sans
- IBM Plex Sans
- IBM Plex Mono
- Cinzel

These fonts are distributed under the SIL Open Font License 1.1 and retain their respective upstream copyright notices and license terms.

Original font license documents are included in the `fonts/licenses/` directory.

## License

Avatar+ software is distributed under the **Apache License 2.0**.

Bundled fonts and third-party artwork retain their respective license terms and ownership.

See [LICENSE](LICENSE) and [NOTICE.md](NOTICE.md) for further information.

Avatar+ is an independent, community-developed addon and is not affiliated with or endorsed by Square Enix.
