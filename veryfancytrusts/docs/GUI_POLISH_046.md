# 0.4.6 GUI polish

Baseline: 0.4.5, with user in-game screenshots showing nested Trust names, unused upper-right areas and weak search affordance. Preserve Inter, midnight/amethyst palette and semantic colors.

- Trust Library: plain name cells, no expand state; existing metadata and known WS retained in a hover tooltip. Inventory is fetched only on hover. Full WS inventory remains on Skillchains.
- Presets: available width 620–1049 uses a top-left saved list and top-right selected-preset actions; 1050+ retains master-detail with actions above details. Below 620 actions appear above details in stacked view. Existing list scrolling and action safeguards retained. Medium top region is at least 250 pixels to fit controls; scroll if viewport is constrained.
- Skillchains: reusable summary panels at available budget >=600 (after 24px reserve), stacked below that. Library summary counts filtered WS rows, distinct Trusts with matching WS, and matching Trusts with no known WS using existing semantics. Pairing retains directional choice and reversal; selection summary shows both names, behavior and result count/highest tier. Party summary shows combinations, highest tier and evidence filter independently from roster coverage.
- Scoped input colors and border size applied to library/preset search and Skillchains searches; explicit labels on Skillchains. No new font or dependency.
- Existing help copy intentionally unchanged; revise in a separate user-approved pass. Existing narrow-table horizontal scrolling and multi-property first-color behavior remain.

Offline QA uses Lua 5.4, mocked native UI/game, actual 0.9.104 settings codec. Tests cover width branches, panel child balancing, input style balance, filtering, pairing reversal, empty party, action location, duplicate/cancel and delete/cancel. This is not a native renderer or pixel test. In-game check at screenshot widths, compact/comfortable, short windows, tooltip readability, disabled summon and scrolling is required.

No settings migration changes.
