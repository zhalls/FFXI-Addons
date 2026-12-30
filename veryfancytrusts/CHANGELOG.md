## 0.4.8.0
- Default to Compact Mode on addon load and reopening; preserve saved visibility and preset selection.
- Add compact branding and version beside the right-aligned Expanded Mode button, with a subtitle below; remove the Preset label. Stack controls when space is insufficient.
- Remove the Skillchains How to use control and its expandable help text; retain brief view descriptions and evidence/status information.

## 0.4.7.5
- Compact summon buttons show MM:SS cooldowns in amber, active status in green, and concise restriction labels.
- Preserve existing action guards, tooltips, dimensions and expanded view.

## 0.4.7.4
- Put the Preset label and right-aligned Expanded Mode button on one row in Compact Mode, reclaiming vertical space.
- Synchronize release metadata and guard expanded-mode cursor coordinates against unavailable values.

## 0.4.7.3
- Added compact-mode summon button cooldown labels so active recast timers are visible directly on the button.
- Slightly widened compact-mode action columns for better cooldown readability.

## 0.4.7.2
- Moved the Compact Mode button to the upper-right of the Trusts page and increased its visual prominence.
- Improved compact preset dropdown contrast so it reads more clearly as a dropdown control.
- Added conditional Summon All alongside Release All in Compact Mode when a saved preset is selected.

## 0.4.7.1
- Dedicated Compact Mode with independent window identity, saved preset selection, guarded individual Summon/Release and Release All.
- Return to expanded Trusts page; retain row density as an independent setting.
- Trust Library scrolling table fills remaining height instead of a fixed 320-pixel fallback.
- Trust Pairing selector on left; side-by-side opener/closer names, roles and evidence-filtered known WS counts on right.
- Correct release version metadata and measure emphasized Trust names using their actual font.
- Update regression coverage, including relocated Discovery control.

## 0.4.7
- Pinned Trust library sortable headers while scrolling.
- Increased Trust-name emphasis and improved Release button contrast on the Trusts page.
- Strengthened Preset action button contrast with outlined action styling.
- Moved Skillchain Discovery toggle into Settings with explanatory tooltip.
- Swapped Trust Pairing summary/selection regions for a cleaner layout.

# v0.4.6 - GUI polish and contextual controls

- Flatten Trust Library name column; weapon skill details remain available via hover tooltip (computed only on hover), with no nested rows.
- Presets: selected-preset action rail on medium widths; wide master-detail view retains actions above details; narrow fallback places actions above details. Existing preflight, editing and delete confirmation remain intact.
- Skillchains: explicit search labels and scoped high-contrast input styling; responsive summary panels for library, pairing and party analysis. Pair choices and selected pairing summary share horizontal space where possible.
- Existing How to use content intentionally unchanged. Combat intelligence, observation data, saved settings schema and command logic unchanged.
- Added mock interaction and responsive panel tests; native rendering remains an in-game acceptance item.

# v0.4.5 - Responsive layout and semantic consistency

- Protect table column minimums and account for cell padding; reset old table layout IDs; use horizontal overflow in child containers on narrow windows.
- Condense Trusts toolbar and active roster; move Release all beside heading. Preserve capacity and status checks.
- Presets: show at least four rows in normal-height stacked view; master-detail split at 1050 px; preserve editing, ordering and status. Color composition by role.
- Skillchains: role, evidence and property/result colors, contextual help, structured party overview/composition/results, paired search fields at wider widths.
- No change to intelligence data, combat action logic, observer or migration. Offline tests passed; native GUI retest required.

# v0.4.4 - Presentation foundation and bundled observation intelligence

- Add Inter fonts, scoped midnight/amethyst theme, density setting, branded header, capacity gauges, expandable Trust details and timed success messages.
- Merge 16 bundled observations independently of personal settings; 163 unified rows, one new assignment (Sanguine Blade). Retain historical Circle Blade evidence. Add provenance tooltips.
- Existing management and passive learning retained. Offline QA passed; native GUI acceptance pending. Custom icon navigation and animated widgets deferred.

# VeryFancyTrusts changelog

Native releases from v0.1.0 onward are retrospectively designated VeryFancyTrusts (VFT). Until v0.4.2 inclusive, they were originally distributed as FancyTrusts Native. Original FancyTrusts (Arielfy, Ashita, v0.3.1) is a separate upstream project; its version numbers are not the VFT version sequence. Historical archives are immutable; summaries below are based on their README/source and prior project records, not rewritten original artifacts.

## v0.4.3 — first officially branded release
- Renamed addon folder, entrypoint, addon.name, visible window, author/project description, observer event keys; `/vft` and `/veryfancytrusts`, with legacy `/ftn` alias. No `/fancytrusts` alias to avoid original-project collision.
- Non-destructive settings migration across global and character namespaces before registration; existing destinations win. Original files preserved. Recovery and failure cases tested with official VanaCore codec/store and mock filesystem.
- Consolidated historical changelog, source-review map, diagnostics methodology, evidence/defect ledger, migration and reproducibility instructions, historical native releases and upstream reference source bundle.
- Skillchains feature freeze. No new combat control or movement code. Healer backline research is the next priority.

## v0.4.2 — Trust Intelligence
- Source-scoped 120 Trust identities (19 live-validated); 139 conservative standard WS name mappings, including Sanguine Blade ID 47 (no public-source chain properties).
- Legitimate Ark Angel abbreviations retained; unknown-capability placeholders separated from assignment counts. 235-row observation reconciles as 162 bundled + 1 new assignment + 72 placeholders, subject to additional discoveries.
- Sortable/resizable WS Library, tooltips, readable behavior labels, compact pairing selection, active-party analysis. Structured actions, shared discoveries and recommendation engine deferred. Offline 909 assertions reported; live review not completed.

## v0.4.1 — Persistence Hotfix
- FT-012: VanaCore JSON decoder restores integer keys as numbers; normalize string/numeric IDs, dedupe case-insensitively, recover prior observations. Actual JSON fixture and official settings code used in offline tests. Live recovery and repeat reload passed; new-discovery persistence deferred. 746 offline assertions reported.

## v0.4.0 — Weapon Skill Intelligence
- Public-source registry, 120 profiles, 162 assignments (158 source, 6 observed, 2 overlap), 29 directional rules; 18 client/server property conflicts retained. Separate behavior profiles and extraction utilities.
- Skillchains tab replaces Combat; library, evidence/property filters, directional Trust pairing, same-family checks, passive ready/use observer with 19 verified identities. `vana.game.self()`-based ownership. 702 offline assertions reported. Live discovery/deduplication passed; reload recovery failed (FT-012).

## v0.3.3 — Management Refinement
- Independent sortable Trust/Job/Role columns; preset overview/editor, composition, capacity guard, opacity and experimental server cap rejection recognition. 97 offline assertions reported, positive visual feedback; full acceptance not completed.

## v0.3.2 — Management Stability
- Identity and metadata modules, ordered preset/capacity/collision safeguards, native table layout. Historical QA: 35/35 live acceptance reported; 71 mocked assertions reported. Retained rollback baseline.

## v0.3.1 — Reference Intelligence
- Trust jobs, roles, key abilities reference metadata and preset refinements. Reference metadata incomplete; live entity jobs preferred when confirmed.

## v0.3.0 — Preset Management
- Native ordered presets, preflight checks, sequential summon confirmation and interruption/cancellation safeguards. Architectural maturity milestone, not the origin of VFT.

## v0.2.2 — Variant Resolution
- Model fingerprints and ambiguity safeguards for runtime aliases / original-II variants.

## v0.2.1 — Identity Correction
- Runtime alias resolution and active Trust matching refinements.

## v0.2.0 — GUI Expansion
- Native tabbed interface, active roster and HP/MP/TP views; management refinements.

## v0.1.0 — Native Prototype (architectural origin)
- Independent native VanaCore entrypoint, settings, game data, spell bitset, events, ImGui, native chat dispatch and pending action logic. Original FancyTrusts concept acknowledged in contemporary README; no original addon or font dependency. Earliest available native package, not necessarily the first unpublished experiment.
