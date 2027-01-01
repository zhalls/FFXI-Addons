> Historical SMNBar engineering evidence, retained for Avatar+. Current installation and commands are in README.md; historical instructions below are not current.

# NAT-08 — Native migration completed

Accepted baseline: NAT-07.6, VanaCore 0.9.111, 45/45 maintainer-reported live acceptance checks (all eight categories, including typography). GUI-01–14 closed. NAT-08 RC1 passed all 10 native-folder acceptance checks on both clients. Stable v4.4.4.0 is promoted from that accepted candidate without behavioral changes.

## Source audit and decision

Production Lua imports only sibling modules and LuaJIT FFI. No direct imports of common, sugar, switch, compatibility imgui, d3d8, Ashita resource/chat managers, or Ashita events remain. `bit` is a LuaJIT runtime facility. The sole direct `vana.ashita` call is `textures.lua` device acquisition. The existing COM ownership, cache and release behavior are preserved.

Evidence: supplied VanaCore 0.9.100 archive, `docs/addons/01-getting-started.md` documents native `addon.path`, metadata, module resolution and `/addon load <name> vanacore`; `08-settings-and-files.md` documents `vana.paths.addon`; `13-ashita-and-windower.md` documents loader classification and shared native API. The archive's `addons/vanacore/vana/draw.lua` lines 255–298 uses `vana.ashita.object('device')`, D3DX file loading and explicit COM Release for ImGui textures. `15-api-reference.md` documents `vana.ui.add_image` as a file importer, not an ImGui texture handle. Existing TEX-01 evidence on 0.9.109 concurs. No verified replacement for the device bridge was identified in the supplied evidence; newer API additions cannot be ruled out.

Native packaging does not require replacing `addon.path`: it is documented in the native loader. No gameplay, texture ownership, hotbar, typography or preference storage logic was changed. Metadata comment and About text updated; historical comments clarified. This is an accepted VanaCore native-loader release, not a claim that all internal compatibility code or D3DX has been eliminated.

## Native installation acceptance

1. Unload SMNBar on both clients. Back up NAT-07.6 outside addon search paths, including preferences, backups, optional font files and any relevant ImGui layout settings.
2. Extract the `smnbar` folder to `<VanaCore>/addons/vanacore/`. Restore local preferences and fonts. Do not leave a second active copy in `addons/ashita/`.
3. Load `/addon load smnbar vanacore` on each client. Verify successful native load and visible icons, settings, preserved preferences, positions and font profiles.
4. Verify summon/swap, Rage, Ward, JA, shortcuts and chat bypass; SOLO, SYNC, LOCAL/REMOTE and Target Sync on both clients.
5. Reload and unload; check no missing artwork, duplicate windows or runtime errors. Confirm preferences persist.

Native folder execution and real device/texture behavior cannot be validated by offline mocks alone; the maintainer confirmed all listed native installation checks on two clients. If a future installation fails, unload the release, remove its folder and restore the backed-up accepted installation. No standalone API Explorer tests required.
