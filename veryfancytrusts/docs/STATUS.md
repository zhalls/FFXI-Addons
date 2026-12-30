# Evidence ledger, outstanding defects and priorities

Historical status at v0.4.3 packaging, not the current release status. The evidence listed here is limited to recorded results; raw screenshots/transcripts are not included in this repository. A pass is limited to the tested case, not every Trust or character. Current offline results are recorded in `../QA.txt`. Historical QA logs and release archives are not part of this repository. A synthetic de-identified fixture reproduces the five actual saved observations; no live character settings are installed.

| Test / area | Evidence and status |
|---|---|
| 0.3.2 historical management acceptance | Reported 35/35 pass: capacity/release 7, identity/reload 7, GUI/filter 11, presets 10. Previous cumulative 116 reported, not independently reconstructed. |
| 0.3.3 | Positive visual review; full live acceptance not done. 97 offline checks reported. |
| 20–22C | Native resource enumeration, party ownership, self ID and entity coordinates validated in earlier API Explorer diagnostics; raw full outputs not bundled. Self ID stable across zone, entity index changes. Two ACE chars both `is_self=true`, local self() resolved correct owner; unrelated multiplayer deferred. |
| 23/23A–E | TP and action snapshots; last_action_id often zero; native candidate listeners only text_in delivered tested combat messages. Ready/use mode 110/25. Six paired samples demonstrated TP at ready may already be consumed; do not estimate activation threshold from it. Six initial WS assignments confirmed: Halver three, Semih Arching Arrow, Zeid II Ground Strike, Valaineral Circle Blade. |
| 24A–C | Live `!help`, `!help config`, `!help skills`, `!help wspoints`, `!config`: no Trust control exposed in listed commands/preferences. `!skills` custom system skills, `!wspoints` character weapon skill points. Does not prove there are no hidden supported interfaces. |
| 25 | Ayame live opener test deferred after source research. |
| 26 | Position API discovery done; coordinates available. Axis assumptions not fully validated. |
| 27–29 | Idle/combat movement / regroup tests deferred; owner/leader following no longer priority. |
| 30A | v0.4.0 GUI preliminary pass. |
| 30B | Passive discovery passed. Valaineral Sanguine Blade confirmed in chat (481 damage); Savage Blade (698), Circle Blade (21) logs; library source→Both for Savage/Uriel, Sanguine new Observed. Uriel log not independently supplied in excerpt; saved record and UI evidence. |
| 30C | Repeated Circle/Savage did not create extra rows; passed screenshot. |
| 30D | v0.4.0 reload lost displayed observations; failed. |
| 30D.1 | Actual JSON preserved Ayame Tachi: Kasha and Valaineral Circle Blade, Uriel Blade, Sanguine Blade, Savage Blade; no data loss in saved file. |
| 30D.2–3 | v0.4.1 recovered six Valaineral rows and repeat reload retained them; user screenshots. |
| 30D.4 | Fresh v0.4.1 discovery save/reload deferred to natural gameplay; do not make user farm WS. |
| 30E | Discovery toggle live persistence/capture suppression not performed (offline tested). |
| 31A.1–5 | All five passed: observed filter (4), property Fragmentation combined (2), Ground Strike search (1), learned/all counts 59/235, nonsense ZZZTEST zero. |
| 31B.1–6 | All six passed: Zeid II→Ayame 2 combos (Light/Ground Strike→Kasha, Distortion→Gekko); reverse 1 Light; observed-only 1; Kupipi→Ayame zero; same Ayame warning; Tenzen/Tenzen II conflict warning. These are UI/engine checks, not live chain execution. |
| 31C, 32 | Expanded identity/foreign ownership and full historical regression not completed live. |
| 0.4.2 | Built and 909 offline assertions reported; consolidated visual/live acceptance not recorded. Skillchains feature freeze requested after release. |
| 0.4.3 | Rebrand/migration tests offline; native load, actual filesystem migration, GUI and live behavior pending consolidated review. |

## Defect and research backlog

- FT-008/009/010/011: foreign-party ownership/ACE/local self resolver. Current implementation uses self() and index, mocks validate; unrelated player live validation deferred. Do not claim exhaustive ACE support.
- FT-012: numeric/string observation keys. Fixed v0.4.1; recovery and repeat reload passed live. Fresh observation persistence on fixed version deferred. v0.4.3 migration is separate from this fix.
- FT-013/014: suspected internal names and 235-row count. Source confirmed Ark Angel spell names AAEV/AAGK/AAHM/AAMR/AATT legitimate; 235 consistent with 162 base +1 Sanguine +72 placeholder rows. v0.4.2 source whitelist and separate placeholder count implemented, not live rechecked.
- FT-015/016: expanded discovery to 120 references (101 source-only) and conservative 139 standard name mappings in v0.4.2. Live validation and exact action IDs outstanding.
- FT-017/018: structured combat action observation, shared cross-character observations deferred. Current observations character-specific.
- MOV-005/006: owner/leader and distance analysis deferred; MOV-007: find supported mechanism to disable healer melee; MOV-008: find supported enemy-relative backline positioning setting. These are current development priorities; no owner-follow mode needed. Existing source supports server functions but no client setting identified. Propose server-side enhancement if no supported interface.
- VFT-001 (new naming series): verify native migration/command aliases and settings isolation on live VanaCore. Legacy IDs retained for traceability.
- Other deferred: previous target restoration on release, direct progression/capacity detection, full management regression, all source identity validations, player WS / strategic optimization (frozen). Do not make claims of manual WS/TP or movement control.
