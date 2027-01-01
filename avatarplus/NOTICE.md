# Avatar+ — Licensing and attribution

The complete v5.0.0.1 distribution includes all 36 verified static TTF files and original upstream license notices; the source-only packaging input omits binaries. Typography passed 22/22 maintainer live acceptance checks with the complete distribution. Manual font installation instructions are for source-only or repair scenarios.

**Developed and maintained by Lunez (zhalls).**

Avatar+ is a substantially redeveloped successor to SMNBar, originally created by Yarbles - Asura (ddumont). The project has evolved into a comprehensive native VanaCore addon for Summoner management, multibox coordination and avatar control.

## Original project lineage

SMNBar v2.0.0 (2020)

- Original author: Yarbles - Asura ([ddumont](https://github.com/ddumont))
- Upstream repository: [ddumont/smnbar](https://github.com/ddumont/smnbar)

## v4.x development

Development and maintenance: Lunez ([zhalls](https://github.com/zhalls))

Copyright 2026 Lunez (zhalls) for new v4.x contributions.

SMNBar v4.x is an independently maintained derivative of the original SMNBar project. Original authorship and applicable licensing notices have been preserved.

## Avatar+ contributions

Copyright 2026 Lunez (zhalls) for new Avatar+ contributions. Original attribution and modification notices are retained in applicable inherited files.

## Software license

Avatar+ is distributed under the Apache License, Version 2.0, continuing the licensing established by the original project.

See [LICENSE](LICENSE) for the complete license terms.

## Artwork

The 127 toolbar icons are inherited unchanged from the original SMNBar project. All 127 files were verified byte-for-byte against the corresponding files in the documented upstream baseline, [ddumont/smnbar commit `2ab42b0`](https://github.com/ddumont/smnbar/commit/2ab42b0fa8389d06b3e1fbd403ae7ef615d79096).

The existing attribution records that the original author identified the icons as Square Enix artwork from the official [FFXIV Fan Kit icon compilation](https://na.finalfantasyxiv.com/lodestone/special/fankit/icon/). In a check on 2026-12-29, comparison against all six icon archives currently linked from that page found byte-identical matches for three files: `48/assault.png` (`attacker_stance.png`), `48/release.png` (`withdraw.png`), and `48/retreat.png` (`follow.png`). No byte-identical match was found for the other 124 icons. This comparison does not rule out resized, re-encoded, or historical source files, and the original source evidence for those files was not available to verify.

The Fan Kit page links to Square Enix's [FFXIV Software License Agreement](https://support.na.square-enix.com/rule.php?id=5382&la=1&tag=software_en). This review does not determine whether that agreement authorizes redistribution of the artwork in this addon. The icons remain Square Enix property; the repository's Apache-2.0 license covers the addon code, not the artwork.

## Third-party software

Avatar+ relies on VanaCore and technologies provided by its runtime environment. These projects remain subject to their respective licensing and distribution terms.

For additional information, see [DEPENDENCIES.md](DEPENDENCIES.md).

For the original project history and an overview of v4.x contributions, see [UPSTREAM.md](UPSTREAM.md).

## Optional typography

Inter is copyright the Inter Project Authors and licensed under SIL OFL 1.1; see [fonts/LICENSE-Inter.txt](fonts/LICENSE-Inter.txt). Rajdhani is licensed under SIL OFL 1.1; see [fonts/LICENSE-Rajdhani.txt](fonts/LICENSE-Rajdhani.txt). Font binaries are omitted from the source-only input and included in the complete release. Segoe UI, if available, is loaded from the operating system and is not redistributed.

TYPO01 adds support for Liberation Serif and Liberation Sans (Google/Red Hat), Libre Baskerville (Libre Baskerville Project Authors), Roboto Condensed, Open Sans (Open Sans Project Authors), IBM Plex Sans and IBM Plex Mono (IBM Corp.), and Cinzel (Cinzel Project Authors). These fonts are bundled custom assets; font binaries are included in the complete release under upstream licenses. See [fonts/README.md](fonts/README.md) for official sources, applicable upstream license references, and installation requirements. Preserve the actual copyright and license notices from each selected upstream release. The software license remains Apache 2.0.

### Verified upstream font notices (TYPO01.1)

The original license documents from all nine supplied packages are retained verbatim in [fonts/licenses/](fonts/licenses/). See [fonts/INVENTORY.md](fonts/INVENTORY.md) for the exact archive members and notices. These notices govern the optional fonts, not the Apache-licensed addon. Font binaries are included in the locally assembled complete release under their upstream licenses.

## VanaCore theme reference (THEME01-A)

The optional VanaCore theme uses color values from the supplied VanaCore 0.9.115 `/vana` interface (`addons/vanacore/vana/draw.lua`, `M.P`) and screenshot references. Avatar+ implements its own scoped presentation and does not bundle VanaCore source or brand artwork for this theme.

THEME01-B: VanaCore Crystal color references: VanaCore 0.9.115, addons/vanacore/vana/vana2.lua, palette G. Flat Avatar+ adaptation; no VanaCore artwork or backdrop implementation copied.

THEME02: Additional Avatar+ visual decorations are original adaptations of the previously documented palettes. No VanaCore backdrop implementation or additional artwork copied. Existing font licenses and artwork notices remain unchanged.
