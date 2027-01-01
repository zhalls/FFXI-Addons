> Historical SMNBar engineering evidence, retained for Avatar+. Current installation and commands are in README.md; historical instructions below are not current.

# VanaCore / Dear ImGui — GUI and Typography Diagnostic Learnings

**Technical handoff | 30 December 2026 | SMNBar GUI Overhaul v2.0**

## 1. Purpose and quick-start conclusions

This reference preserves the API Explorer experiments performed against SMNBar v4.4.2.5, prior to the planned adaptive typography release v4.4.2.6. It is intended to accelerate other VanaCore/Ashita-compatible addon projects. The results distinguish observed runtime behavior from proposed engineering decisions.

- API Explorer exposes ImGui through `vana.imgui`, not `require('imgui')` in its isolated environment.
- Dear ImGui 1.92.3 WIP supports `PushFont(font, size)` in the tested Lua binding. Register a face/weight once and select sizes dynamically; do not register every size separately.
- `PopFont()` restores the preceding face and size, including nested selections.
- `imgui.GetIO().Fonts` exposes a one-based enumerable font vector and selective `RemoveFont` support. Own your registrations; do not clear the shared atlas or borrow other addons' resources permanently.
- Use `CalcTextSize` under the selected face and size to calculate component dimensions. Rajdhani is materially narrower than Inter at equal nominal sizes.
- All 43 inspected draw-list methods were exposed. Availability is not proof of call signatures or successful visual rendering.
- Keep font scale, icon scale and host DPI separate. Do not alter shared global style or scaling to customize one addon.

## 2. Tested environment

| Property | Observed value |
|---|---|
| VanaCore | 0.9.107 |
| Dear ImGui | 1.92.3 WIP |
| SMNBar | 4.4.2.5 |
| Game/client/display/viewport | 3440 × 1440 |
| IO framebuffer scale | (1, 1) |
| Window and viewport DPI | 1 |
| Global/main/DPI font scales | 1 / 1 / 1 |
| Automatic DPI font/viewport scaling | false / false |
| Style.FontSizeBase | 22 |
| Active face | segoeui.ttf, FontId 120 |
| Active face LegacySize / baked Size | 18 / 22 px |
| Font loader | stb_truetype |
| Shared atlas | 123 registrations; 1024 × 1024 |
| RendererHasTextures / Locked | true / false (at inspection) |

The 14 px body text in v4.4.2.5 was nominally 36.4% smaller than the 22 px active host size. This provides a plausible explanation for the reported small text, not proof of the exact font used in the screenshot. The active face observed in Explorer was Segoe UI; its owning addon was not established.

## 3. Diagnostic ledger

| ID | Procedure | Outcome |
|---|---|---|
| FONT-01 | Require imgui | Failed: module not found in Explorer paths |
| FONT-01B | Inspect globals, loaded/preloaded modules | No imgui/ImGui/ashita/vanacore globals; vana table present |
| FONT-01C | Enumerate vana namespaces | 42 top-level entries; vana.imgui and vana.ui discovered |
| FONT-02 | Query runtime, IO, style and text metrics | 1.92.3 WIP; 22 px effective size; dynamic APIs exposed |
| FONT-03 | Inspect atlas, font and baked object | 18 px legacy face rendered at 22 px; registry empty |
| FONT-04 | Push same face at eight sizes | 8/8 exact sizes; original face and size restored |
| FONT-05A | Five passes over eight sizes | 40 samples, 8 baked IDs, zero identity mismatches |
| FONT-05B | Discover atlas and font methods | RemoveFont and vector length available; 123 fonts |
| FONT-05C | Enumerate all fonts and group by name/size | 123 readable, 54 names, 90 name-size pairs, 33 repeated entries |
| FONT-05D.1 | Register one diagnostic font | New ID 124; count 123 to 124; active state unchanged |
| FONT-05D.2 | Remove only that font | Count 124 to 123; no unexpected IDs added/removed |
| FONT-06 | Eight faces × five sizes × eight strings | 320 text measurements; no missing requested faces |
| FONT-07 | Four nested pushes and four pops | 8/8 checks; depth zero; metrics restored |
| GUI-01 | Inspect window/background/foreground draw lists | 43/43 methods exposed on window draw list |
| GUI-02 | Inspect native window and viewport scaling | 1:1 current environment; two anomalies documented |
| GUI-03A–D | Four shared-context rendering snapshots | Geometry variation <1%; font/window counts unchanged |

## 4. API discovery and runtime inspection

Use the native namespace in Explorer:

```lua
local imgui = vana.imgui
local io = imgui.GetIO()
local atlas = io.Fonts
local font = imgui.GetFont()
return {
    version = imgui.GetVersion(),
    effective_size = imgui.GetFontSize(),
    legacy_size = font.LegacySize,
    baked_size = imgui.GetFontBaked().Size,
    face = font:GetDebugName(),
    font_id = font.FontId,
    count = #atlas.Fonts,
    locked = atlas.Locked,
    width = atlas.TexWidth,
    height = atlas.TexHeight,
}
```

In a normal addon, use the binding appropriate to that addon's framework. The Explorer namespace result does not imply that normal Ashita-compatible addons cannot use `require('imgui')`.

Confirmed top-level methods: AddFontFromFileTTF, PushFont, PopFont, GetFont, GetFontSize, GetFontBaked, GetFontTexUvWhitePixel, CalcTextSize, GetIO, GetStyle, GetVersion, GetWindowDpiScale, GetMainViewport, GetWindowDrawList, GetBackgroundDrawList, GetForegroundDrawList, SetWindowFontScale. GetDrawListSharedData and SetNextWindowFontScale were nil.

Atlas methods exposed: AddFont, AddFontDefault, AddFontFromFileTTF, AddFontFromMemoryTTF, RemoveFont, Clear, ClearFonts, ClearInputData, ClearTexData, CompactCache. Build, IsBuilt, GetFont and GetFontCount were nil on the atlas object. Use `#atlas.Fonts` instead of a count getter.

Font methods exposed: GetDebugName, GetFontBaked, IsLoaded, CalcTextSizeA, ClearOutputData, RenderText, RenderChar. FindGlyph was nil. ContainerAtlas was exposed; OwnerAtlas and baked OwnerFont were nil. Baked properties included Size, Ascent, Descent, Glyphs, IndexLookup, IndexAdvanceX, BakedId and LastUsedFrame. Atlas metadata included Flags=0, TexDesiredWidth=0, TexGlyphPadding=1, Sources and TexList; TexReady was nil.

`vana.ui.add_font`, `vana.ui.remove_font` and `vana.ui.fonts` are present. `vana.ui.fonts()` returned an empty table despite 123 ImGui registrations. Do not assume these APIs share the same resource model; their signatures and ownership behavior were not tested.

## 5. Dynamic sizing and stack isolation

FONT-04 used the existing Segoe UI face (ID 120) throughout. Every requested size matched GetFontSize and GetFontBaked().Size.

| Requested / actual / baked px | Width of SYNC px |
|---:|---:|
| 12 | 23 |
| 16 | 30 |
| 18 | 34 |
| 20 | 37 |
| 22 | 41 |
| 24 | 45 |
| 28 | 52 |
| 32 | 59 |

Original state restored: ID 120, size 22, width 41, height 22. Diagnostic time 0.56 ms. FONT-05A repeated those eight sizes five times: 40 samples, eight distinct BakedIds, zero mismatches, unchanged 1024 × 1024 texture dimensions and final original font state; 0.78 ms. This supports reuse within one execution, not indefinite cross-frame retention or a memory bound.

FONT-07 explicitly tested the following nested sequence: host Segoe UI 22 → Inter Regular 20 → Inter SemiBold 22 → Rajdhani Bold 22 → Rajdhani Bold 20 → reverse pops → host 22. All eight state checks passed, depth returned to zero, original text metrics restored, atlas count 123 throughout; 0.53 ms.

### Reusable measurement pattern

```lua
local function measure(imgui, font, size, text)
    imgui.PushFont(font, size)
    local ok, data = pcall(function()
        local w, h = imgui.CalcTextSize(text)
        return {width=w, height=h,
                actual=imgui.GetFontSize(),
                baked=imgui.GetFontBaked().Size}
    end)
    imgui.PopFont()
    if not ok then error(data) end
    return data
end
```

Invoke only in an appropriate valid ImGui context. This example balances a successful push even if the measurement fails; production rendering also needs balanced window/style/clip stacks and suitable error handling. Do not use global scaling as a substitute for local role selection.

## 6. Resource inventory, registration and cleanup

FONT-05C found one-based indexing and read all 123 entries using `atlas.Fonts[i]`. There were 54 distinct debug names, 90 name-size pairs and 33 registrations beyond the first of each pair (26.8%). This is not a leak diagnosis: configurations, glyph ranges and owners can differ.

| Face | Count | Legacy sizes |
|---|---:|---|
| Inter Regular / SemiBold / Bold | 4 each | 18 |
| Inter Black | 1 | 34 |
| Rajdhani SemiBold / Bold | 3 each | 24 |
| Rajdhani Medium | 0 | Not found |
| Segoe UI Regular | 13 | 13,17,18,20,22,28,36 |
| Segoe UI SemiBold | 12 | 13,17,18,20,22,26,28,36 |
| Segoe UI Bold | 3 | 18,20,21 |
| TeX Gyre Adventor Regular | 14 | 12,13,16,18,20,22,24,26,32,34,44 |

Other faces included Agave, Bahnschrift, Consolas, Arial, Calibri, Tahoma, Verdana, Noto Sans JP and several decorative families. Do not rely on their presence on other installations.

Read-only enumeration:

```lua
local atlas = vana.imgui.GetIO().Fonts
local out = {}
for i = 1, #atlas.Fonts do
    local f = atlas.Fonts[i]
    out[i] = {id=f.FontId, name=f:GetDebugName(), size=f.LegacySize}
end
return out
```

FONT-05D.1 used `imgui.AddFontFromFileTTF('C:\\Windows\\Fonts\\segoeui.ttf', 19)` after checking file existence and atlas unlocked state. Count increased 123→124; new ID 124; active ID 120 and size 22 unchanged; texture 1024² unchanged. Execution 0.63 ms. FONT-05D.2 checked same atlas, target ID/name/size, unlocked state and non-active target, then called `atlas:RemoveFont(target)`. Count returned to 123; no other IDs changed; active state unchanged; execution 0.47 ms. The registered test face was not drawn before removal.

Production guidance: retain owned references, register lazily once per face/weight, check for usable resources, and defer removal to a verified safe lifecycle point where no current or queued drawing or stack references depend on the face. Never dereference removed resources. Do not hard-code diagnostic IDs or atlas addresses. Do not clear/compact the shared atlas. An unlocked atlas and non-current face alone are not a universal guarantee of safe removal. Actual addon unload/reload, cross-frame rendering and cleanup of previously drawn faces remain unverified.

## 7. Comparative typography metrics

FONT-06 measured eight faces at 16, 20, 22, 26 and 30 px. Strings: SYNC, REMOTE, Lunez | Carbuncle | 100%, Predator Claws, 99, 9:59, Ctrl+1, Hide unlearned summons. All 320 measurements succeeded; 11.44 ms total; no new registrations or texture dimensional growth; host state restored. These are text advances, not visual glyph bounding boxes or a rendering benchmark.

Widths at 20 px (pixels):

| Face | SYNC | REMOTE | Header | Ability | 99 | 9:59 | Ctrl+1 | Setting |
|---|---:|---:|---:|---:|---:|---:|---:|---:|
| Inter Regular | 47 | 69 | 202 | 120 | 21 | 36 | 46 | 200 |
| Inter SemiBold | 48 | 70 | 206 | 123 | 22 | 37 | 48 | 204 |
| Inter Bold | 48 | 71 | 207 | 124 | 22 | 38 | 48 | 207 |
| Rajdhani SemiBold | 35 | 51 | 157 | 98 | 17 | 28 | 37 | 164 |
| Rajdhani Bold | 35 | 51 | 158 | 99 | 17 | 28 | 38 | 165 |
| Segoe UI Regular | 37 | 57 | 166 | 100 | 17 | 28 | 42 | 171 |
| Segoe UI SemiBold | 38 | 59 | 169 | 103 | 17 | 29 | 41 | 176 |
| Segoe UI Bold | 39 | 61 | 178 | 107 | 18 | 31 | 45 | 181 |

Header width by size (16 / 20 / 22 / 26 / 30 px):

| Face | 16 | 20 | 22 | 26 | 30 |
|---|---:|---:|---:|---:|---:|
| Inter Regular | 162 | 202 | 222 | 262 | 303 |
| Inter SemiBold | 165 | 206 | 226 | 267 | 308 |
| Inter Bold | 166 | 207 | 228 | 270 | 311 |
| Rajdhani SemiBold | 126 | 157 | 173 | 204 | 235 |
| Rajdhani Bold | 127 | 158 | 174 | 205 | 237 |
| Segoe UI Regular | 133 | 166 | 183 | 216 | 249 |
| Segoe UI SemiBold | 135 | 169 | 186 | 220 | 253 |
| Segoe UI Bold | 142 | 178 | 195 | 231 | 266 |

At 20 px Rajdhani SemiBold is 23.8% narrower than Inter SemiBold on the header; Rajdhani Bold is 28.2% narrower than Inter Bold on REMOTE. At 26 px Rajdhani SemiBold's header is 204 px, nearly identical to Inter SemiBold at 20 px (206 px). Vertical metrics differ: at 20 px Inter/Segoe ascent/descent 17/-4; Rajdhani 15/-6. Account for baseline, line height, padding and clipping, not merely width.

## 8. Draw-list capabilities

GUI-01 successfully retrieved window, background and foreground draw lists. All 43 candidates on the window list were functions:

- Basic: AddLine, AddRect, AddRectFilled, AddRectFilledMultiColor, AddQuad, AddQuadFilled, AddTriangle, AddTriangleFilled.
- Circular: AddCircle, AddCircleFilled, AddNgon, AddNgonFilled, AddEllipse, AddEllipseFilled.
- Text/images: AddText, AddImage, AddImageQuad, AddImageRounded.
- Advanced: AddPolyline, AddConvexPolyFilled, AddConcavePolyFilled, AddBezierCubic, AddBezierQuadratic.
- Paths: PathClear, PathLineTo, PathArcTo, PathArcToFast, PathRect, PathStroke, PathFillConvex, PathFillConcave.
- Clipping/textures: PushClipRect, PushClipRectFullScreen, PopClipRect, GetClipRectMin, GetClipRectMax, PushTexture, PopTexture, PushTextureID, PopTextureID.
- Channels: ChannelsSplit, ChannelsMerge, ChannelsSetCurrent.

Use the window draw list for local overlays, normal clipping and layering. Potential applications: recast text, keyboard labels, rounded frames, accent lines, gradients and progress indicators. Background/foreground lists have different layering. No draw commands were submitted in GUI-01, so overload signatures, texture compatibility, clipping, hit testing and actual rendering need tests. AddRectFilledMultiColor does not by itself establish rounded gradient support. Draw-list primitives do not automatically provide interactive widgets; retain hit targets and input behavior separately.

## 9. Display and host styling

GUI-02 established a single 3440×1440 monitor and matching client/viewport dimensions, position (0,0), viewport work size 3440×1440 and monitor work area 3440×1392. `vana.ui.screen()` returned four values 3440,1440,3440,1440; their individual semantic labels were not independently verified. `vana.window.info()` returned native window and monitor details. `vana.window.monitor()` without argument failed (number required). Viewport.FramebufferScale reported (0,0) while IO.DisplayFramebufferScale was (1,1); prefer the verified IO value in this configuration, and investigate before applying it elsewhere.

Host style: WindowPadding (0,0), FramePadding (14,11), ItemSpacing (11,6), WindowRounding 8, FrameRounding 7, WindowBorderSize 0, FrameBorderSize 0. Explicitly scope addon styles with balanced push/pop rather than relying on inherited values. No non-unit DPI or multi-monitor testing was performed.

## 10. Preliminary performance baseline

All measurements describe the shared ImGui context on one client, not SMNBar in isolation. Each scenario is a single snapshot, not sustained sampling. Other addons were intended to remain unchanged.

| Metric | Collapsed idle | Expanded idle | Active recasts | Settings open |
|---|---:|---:|---:|---:|
| FPS (IO estimate) | 60.2364 | 58.6035 | 56.4523 | 58.8457 |
| DeltaTime ms | 14.6991 | 21.9368 | 17.1187 | 14.2425 |
| Vertices | 18512 | 18584 | 18676 | 18648 |
| Indices | 49818 | 50016 | 50154 | 49932 |
| Render windows | 39 | 39 | 39 | 39 |
| Active windows | 40 | 40 | 40 | 40 |
| Active allocations (reported) | 0 | 0 | 0 | 0 |
| Atlas font count | 123 | 123 | 123 | 123 |

All snapshots reported active font ID 120, size 22 and atlas 1024². Vertex changes were +72 expanded vs collapsed, +92 recasts vs expanded, +64 settings vs expanded. Total vertex spread 164 (0.89% of collapsed). Index changes +198, +138 and -84 respectively. The lack of reported window changes does not prove the overlay implementation creates no child windows; the sampling point or shared context may not capture them. Zero reported allocations is not evidence of zero memory consumption. FPS is averaged by ImGui while DeltaTime represents a frame interval; they are not reciprocal measurements of the same period.

Reusable snapshot:

```lua
local i = vana.imgui
local io = i.GetIO()
return {fps=io.Framerate, frame_ms=io.DeltaTime*1000,
    frame=i.GetFrameCount(), vertices=io.MetricsRenderVertices,
    indices=io.MetricsRenderIndices, windows=io.MetricsRenderWindows,
    active=io.MetricsActiveWindows, allocations=io.MetricsActiveAllocations,
    fonts=#io.Fonts.Fonts, width=io.Fonts.TexWidth, height=io.Fonts.TexHeight}
```

Future benchmark: capture matched scenes over many distinct frames, compare median/p95/p99 timings, use addon-specific instrumentation and on/off controls, and repeat under the same FPS cap, resolution and addon set. Do not infer a performance regression or gain from these four samples.

## 11. Proposed implementation: adaptive typography

For SMNBar v4.4.2.6, preserve gameplay, IPC, Target Sync, icon artwork and existing overlay architecture. Introduce semantic font roles resolved by profile and scale. The following design is proposed, not shipped or runtime-validated as a complete addon.

| Role | Hybrid | Inter profile | Rajdhani profile | System (Segoe UI) | Base px |
|---|---|---|---|---|---:|
| Body | Inter Regular | Regular | Medium | Regular | 20 |
| Headings | Inter SemiBold | SemiBold | Bold | SemiBold | 22 |
| Navigation | Inter SemiBold | SemiBold | SemiBold | SemiBold | 20 |
| Character header | Rajdhani SemiBold | SemiBold | SemiBold | SemiBold | 22 |
| Mode label | Rajdhani Bold | Bold | Bold | Bold | 22 |
| Recast | Rajdhani Bold | Bold | Bold | Bold | 20 |
| Shortcut | Inter SemiBold | SemiBold | SemiBold | SemiBold | 14 |
| Tooltip | Inter Regular | Regular | Medium | Regular | 20 |

Use a persistent character-specific profile selector (Hybrid default, Inter, Rajdhani, System), global font scale 75–150% in 5% increments (100% default), reset controls and independent icon sizing. Calculate effective size from role base × scale / 100; verify fractional sizes or choose a consistent rounding policy. Resolve missing faces through documented fallback (Segoe UI, then host; Rajdhani Medium was not available in inventory). Do not depend on other addons' registrations. Keep licensing notices and font installation instructions appropriate to the chosen assets.

Layout should measure current role text, account for padding and longest labels, wrap settings text where useful, and adapt overlay text to fixed icon bounds (or explicitly document limits). Maximum scale is not yet verified to fit every hotbar. Apply settings changes at safe frame boundaries; do not rebuild or register fonts for each slider event. Profile changes may register missing owned faces once; avoid per-frame loading. Validate runtime feature support and provide a deliberate compatibility fallback for older bindings.

The future theme engine remains separate: Arcane Glass (navy/periwinkle), Modern Tactical (charcoal/teal), Aetheric Gold (warm charcoal/gold). Themes control surfaces, borders and colors, not font profile or font scale. Direct draw-list overlays are a future visual option, not a demonstrated performance necessity.

## 12. Remaining validation and handoff checklist

- Confirm custom face file availability and licensing, particularly Rajdhani Medium; verify fallback labels reflect actual face used.
- Exercise all profiles at 75%, 100%, 150% and intermediate scales with narrow/long labels, timers, shortcuts and settings controls; verify click targets and icon dimensions.
- Test font switching while rendering real windows, not merely measuring text in Explorer.
- Test repeated addon unload/reload, registration counts, ownership, safe cleanup and cross-frame glyph caching; inspect memory/texture behavior over time.
- Verify other addons' fonts and styles remain unchanged, including error paths and nested windows.
- Test non-unit DPI, alternate resolutions and multiple monitors; verify host scaling is not multiplied twice.
- Validate draw-list overloads and rendered appearance before adopting them; preserve clipping, layering and input behavior.
- Capture sustained addon-specific performance baselines and compare against the existing version.
- Record runtime version with every diagnostic; do not generalize the 1.92.3 WIP results to older Ashita/ImGui bindings without a capability check.

## Source and evidence notes

Source: SMNBar GUI Overhaul v2.0 conversation, API Explorer outputs FONT-01 through FONT-07 and GUI-01 through GUI-03D, collected on 30 December 2026, approximately 02:41–02:56 local time. Numeric resource IDs are session-specific. The document consolidates the observed results and proposed decisions; example snippets are condensed reusable probes rather than a verbatim transcript of every diagnostic. No SMNBar code was changed during this diagnostic series.

## Follow-up: FONT-08A and FONT-08B (v4.4.2.6)

On VanaCore 0.9.107, the maintainer initially reported visually identical profiles, then confirmed live profile switching worked after checking installed fonts. The original cause was not established. FONT-08A (0.47 ms) enumerated 132 registrations versus the earlier 123, including three additional Inter faces and three additional Rajdhani faces at 18 px registration size. This inventory is consistent with the new addon registrations but does not by itself prove ownership. FONT-08B (1.15 ms) selected eight resources using native `vana.imgui.PushFont(font, 22)` and measured `REMOTE`:

| Face | Session font ID | Width (px) |
|---|---:|---:|
| Inter Regular | 134 | 76 |
| Inter Bold | 135 | 78 |
| Inter SemiBold | 136 | 77 |
| Rajdhani Bold | 137 | 56 |
| Rajdhani SemiBold | 138 | 56 |
| Rajdhani Regular | 139 | 55 |
| Segoe UI Regular | 140 | 63 |
| Segoe UI Bold | 141 | 67 |

All eight pushes, requested identities/sizes and pops passed; original font ID 120, 22 px and width 63 px restored. IDs are session-specific. This verifies native selection of these resources, not equivalence of every compatibility binding.

## Follow-up: adaptive slider interaction

The maintainer reported flickering and erratic values when dragging the v4.4.2.6 font scale slider. Source inspection identified a plausible feedback loop: each changed value is committed immediately, changing the font-dependent layout of an auto-resizing settings window. This was not instrumented live. v4.4.2.7 separates pending and applied scale, queries item lifecycle immediately after the slider, and commits after the drawing scopes end. Discrete +/- controls remain available. Mock coverage confirms state staging and commit behavior; the maintainer subsequently confirmed slider and +/- controls work in-game. API discovery alone does not validate continuous widget interaction.

### Optical size refinement (v4.4.2.8)

The maintainer perceived Rajdhani and Hybrid hotbar text as smaller than Inter and System at equal nominal sizes. FONT-06 supports differences in glyph proportions and widths, but does not establish perceptual equivalence. Apply an initial 1.15 multiplier to resolved Rajdhani faces only, round to nearest whole pixel after user scaling, and retain fit caps. The maintainer subsequently accepted the typography at v4.4.2.8.


## Follow-up: integrated tab and settings widgets (v4.4.3.1)

GUI-01 established draw-list method availability; v4.4.3.0 screenshots showed readable centered timers and consistent theme palettes but did not independently identify which rendering path executed. v4.4.3.1 adds a capability-gated channel-split background inside the existing window. Non-overlapping fills avoid applying the theme alpha twice at the tab/body join. Text and button item rectangles determine geometry; the native full-width background is retained if compatibility rendering fails. Native method signatures, rasterization, clipping, and frame timing are not validated by mock checks. The mode accent has an explicitly reserved gutter and measured control width. Settings use page-specific applied-scale dimensions and native input widgets; slider commit deferral remains unchanged. No new API Explorer diagnostic was performed for this build.


## NAT-07.6 — Live atlas typeface selection

NAT-07.6 addresses GUI-11 after NAT-07.5 did not restore the hotbar typeface. Live VanaCore 0.9.111 diagnostics NAT-07F-01 and NAT-07F-02 found 110 atlas entries, three registrations of each of the five Inter/Rajdhani variants, and successful direct native PushFont(atlas.Fonts[index], 22) with matching active debug names for Inter Regular, Rajdhani SemiBold and Rajdhani Bold (3/3). These tests verify the native selection contract, not SMNBar live glyph rendering. Resolve exact font debug names from the live atlas, reuse the first matching registered face, and retrieve the actual indexed font object for each push instead of retaining the registration return value. Register only missing faces with available local files; discover new registrations next frame. Refresh the inventory on profile/atlas changes, including selected-face replacement at unchanged count; invalidate measurements when the selected reference changes. Rajdhani body/tooltip can use SemiBold if Medium and Regular are absent. Preview verification compares the active debug name, and measurement caching requires the requested active face. Cleanup only removes registrations verified as created by SMNBar, not borrowed or duplicate pre-existing fonts. Existing icon colors, dimming, geometry, preferences and gameplay are unchanged. Offline: 398 checks (203 integration, 34 Target Sync, 62 typography, 72 hotbar, 16 performance, 11 texture) and 25 Lua syntax checks passed. Eleven new assertions cover direct atlas selection, reuse, fallback, ownership, reindexing, same-count replacement, registration-return mismatch and missing FontId. Subsequent maintainer acceptance on 0.9.111 passed all 45 live cases, including all four font profiles and gameplay. NAT-07.6 is the accepted baseline.
