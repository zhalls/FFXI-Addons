# Avatar+ optional typography assets

The complete v5.0.0.1 distribution includes all 36 verified static TTF files and original upstream license notices; the source-only packaging input omits binaries. Typography passed 22/22 maintainer live acceptance checks with the complete distribution. Manual font installation instructions are for source-only or repair scenarios.

TYPO01.1 supports System (default) and ten open-source font families. Font binaries are included in the locally assembled complete release. System uses the user's installed Segoe UI variants from `%WINDIR%/Fonts`, with the active host face as a final fallback. No additional fonts are needed for the default profile.

## Manual installation (source-only or repair)

Download genuine static TrueType (`.ttf`) faces from the official sources below. Extract the individual files into this `fonts/` directory, not a nested directory. Preserve the exact filenames listed below (filename prefixes and suffixes are case-sensitive in the native atlas lookup). Keep each upstream release's copyright and license notice with its assets. Reload Avatar+ after adding files, then select a profile in `/avatar` > Appearance. The existing Inter and Rajdhani local files may be retained.

For a family with italics, install the four files `<Prefix>-Regular.ttf`, `<Prefix>-Bold.ttf`, `<Prefix>-Italic.ttf` and `<Prefix>-BoldItalic.ttf`. For Rajdhani and Cinzel install only Regular and Bold; genuine Italic is not supported. Existing Rajdhani Medium and SemiBold are accepted as regular-face fallbacks when Regular is missing. If an upstream download contains only variable fonts, use an official static release or generate static instances locally using the upstream project's documented tools (weight 400/700, normal width; use the genuine italic source for italic). Do not simply rename a variable font to represent a different weight. Do not redistribute modified font files under a reserved name contrary to the applicable license.

| Profile | Filename prefix | Official source | License reference |
|---|---|---|---|
| Inter | `Inter` | [Inter releases](https://github.com/rsms/inter/releases) | [OFL](https://github.com/google/fonts/blob/main/ofl/inter/OFL.txt); existing local notice |
| Rajdhani | `Rajdhani` | [Google Fonts Rajdhani](https://fonts.google.com/specimen/Rajdhani) | [OFL](https://github.com/google/fonts/blob/main/ofl/rajdhani/OFL.txt); existing local notice |
| Liberation Serif | `LiberationSerif` | [Liberation releases](https://github.com/liberationfonts/liberation-fonts/releases) | [OFL](https://github.com/liberationfonts/liberation-fonts/blob/main/LICENSE) |
| Liberation Sans | `LiberationSans` | [Liberation releases](https://github.com/liberationfonts/liberation-fonts/releases) | [OFL](https://github.com/liberationfonts/liberation-fonts/blob/main/LICENSE) |
| Libre Baskerville | `LibreBaskerville` | [Google Fonts](https://fonts.google.com/specimen/Libre+Baskerville) | [OFL](https://github.com/google/fonts/blob/main/ofl/librebaskerville/OFL.txt) |
| Roboto Condensed | `RobotoCondensed` | [Google Fonts](https://fonts.google.com/specimen/Roboto+Condensed) | [OFL](https://github.com/google/fonts/blob/main/ofl/robotocondensed/OFL.txt) |
| Open Sans | `OpenSans` | [Google Fonts](https://fonts.google.com/specimen/Open+Sans) | [OFL](https://github.com/google/fonts/blob/main/ofl/opensans/OFL.txt) |
| IBM Plex Sans | `IBMPlexSans` | [IBM Plex releases](https://github.com/IBM/plex/releases) | [OFL](https://github.com/IBM/plex/blob/master/LICENSE.txt) |
| IBM Plex Mono | `IBMPlexMono` | [IBM Plex releases](https://github.com/IBM/plex/releases) | [OFL](https://github.com/IBM/plex/blob/master/LICENSE.txt) |
| Cinzel | `Cinzel` | [Google Fonts](https://fonts.google.com/specimen/Cinzel) | [OFL](https://github.com/google/fonts/blob/main/ofl/cinzel/OFL.txt) |

All nine supplied upstream archives have been inspected. The exact 36 static filenames match the runtime catalog. See [INVENTORY.md](INVENTORY.md) for exact archive members and SHA-256 hashes; original license notices are copied verbatim into [licenses/](licenses/). The fonts remain optional dependencies, separate from the Apache 2.0 addon software. All 36 static font binaries are bundled in the complete release; native VanaCore rendering was accepted in TYPO01.1-complete.

If you already have the nine downloaded archives, no additional downloads are required. Extract the 36 files listed in INVENTORY.md into this folder (not the ZIP archives themselves). The inventory identifies the correct static files, avoiding variable fonts and condensed alternatives. Existing Rajdhani Medium and SemiBold may remain installed.

## Behavior

- Select a family, Bold and Italic independently, and font scale (75–150% in 5% increments). Bold/Italic off means regular throughout the interface. Italic is unavailable for Rajdhani and Cinzel, and switching to either clears the italic preference.
- System is the default and fallback. A missing selected style falls back to the corresponding available Segoe UI style, then regular or host; the preview reports missing files or actual fallback. Family-level style support is not a guarantee that a user's files are installed.
- The retired Hybrid profile resolves to System when loaded. Existing Inter and Rajdhani preferences retain their family; new style toggles default off. Reset typography restores System, regular, 100%.
- Only the requested face (or needed fallback) is registered in frame preparation; existing atlas faces are reused by verified debug name. Newly registered faces become available on a later frame. No fake bold or italic. Rajdhani retains 1.15x optical compensation only when its actual face is used.
- The selected profile and style apply to hotbar labels, headers, timers, shortcuts, tooltips and settings. Role-specific sizes remain. The scale slider retains commit-on-release to avoid resizing during a drag. The plus/minus controls retain their existing behavior.
- The measurement cache is invalidated on family, style, size or atlas changes. Only confirmed owned registrations are removed on unload; shared atlas faces are retained.
