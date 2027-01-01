local C = require "ui_constants"
-- Avatar+
-- Original author: Yarbles - Asura (ddumont), 2020.
-- Modified by Lunez (zhalls) for SMNBar v4.x and Avatar+ v5.x, 2026.
-- This file has been modified from the original source.
-- SPDX-License-Identifier: Apache-2.0

local imgui = vana.imgui;
local textures = require 'textures';
local actions = require 'actions';
local duo = require 'duo';
local prefs = require 'preferences';
local ipc = require 'ipc';
local headers = require 'headers';
local typography = require 'typography';
local theme = require 'theme';
local effects = require 'theme_effects';

local FRAME_PADDING_W = 2;
local FRAME_PADDING_H = 2;
local ITEM_SPACING_W = 2;
local ITEM_SPACING_H = 2;

local DRAG_W = 15;
local BUTTON_W = 44;
local BUTTON_H = BUTTON_W;
local SHORTCUT_W = 18;
local SHORTCUT_H = 18;
local keys = { '`', '1', '2', '3' , '4', '5', '6', '7', '8', '9', '0', '-', '=' };

local FRAME_FLAGS = bit.bor(
  C.ImGuiWindowFlags_NoTitleBar,
  C.ImGuiWindowFlags_NoResize,
  C.ImGuiWindowFlags_NoScrollbar,
  C.ImGuiWindowFlags_NoScrollWithMouse,
  C.ImGuiWindowFlags_NoFocusOnAppearing,
  C.ImGuiWindowFlags_AlwaysAutoResize
);

local ui = {};
local X, Y;
local mini_x;
local stack_top, stack_bottom, main_bottom;
local last_revision, anchor, anchor_frames;
local BOTTOM_LEFT = { 0, 1 };
-- Immutable rendering arguments; positions remain per-call values.
local MAIN_SIZE = { BUTTON_W, BUTTON_H };
local PET_SIZE = { 32, 32 };
local CONTROL_SIZE = { 64, BUTTON_H };
local WINDOW_PADDING = { 2, 2 };
local GAP = 2;
local REMOTE_WAIT_PADDING = 8;
local bar_alpha, bar_color = 1, {0,0,0,1}
local normalized_names, normalized_count = {}, 0
local function normalized(name)
  name=name or ''
  local n=normalized_names[name]; if n then return n end
  if normalized_count>=128 then normalized_names={}; normalized_count=0 end
  n=name:lower():gsub('%s+', ''); normalized_names[name]=n; normalized_count=normalized_count+1; return n
end
local UV0, UV1 = { 0, 0 }, { 1, 1 };
local CLEAR, WHITE, DIM = { 0, 0, 0, 0 }, { 1, 1, 1, 1 }, { 0.45, 0.45, 0.45, 1 };
local MAIN_PADDING = { FRAME_PADDING_W, FRAME_PADDING_H };
local PET_PADDING = { FRAME_PADDING_H, FRAME_PADDING_H };
local ITEM_SPACING = { ITEM_SPACING_W, ITEM_SPACING_H };
local HIGHLIGHT = { 1, 1, 1, 0.5 };
local YELLOW, ORANGE = { 1.0, 1.0, 0.4, 1.0 }, { 1.0, 0.6, 0.4, 1.0 };
local OFFSET_PADDING, SHORTCUT_PADDING = { 0, 2 }, { 1, 2 };
local OFFSET_SIZE, SHORTCUT_SIZE = { SHORTCUT_W, 24 }, { SHORTCUT_W, SHORTCUT_H };
local SHORTCUT_BG = { 0.0, 0.0, 0.0, 0.65 };

local function refresh_layout()
  if last_revision == prefs.revision then return end
  local v = prefs.values
  local p=theme:Resolve(v,prefs.revision)
  bar_alpha=v.opacity/100*p.alpha; bar_color={p.bg[1],p.bg[2],p.bg[3],bar_alpha}
  HIGHLIGHT=p.highlight; YELLOW=p.timer; ORANGE=p.text; SHORTCUT_BG=p.overlay
  if X and Y and main_bottom then anchor = {X, v.up and main_bottom or Y}; anchor_frames = 3 end
  last_revision = prefs.revision
  local function scaled(n) return math.floor(n * v.scale / 100 + 0.5) end
  BUTTON_W = scaled(v.summon); BUTTON_H = BUTTON_W
  MAIN_SIZE = {BUTTON_W, BUTTON_H}; PET_SIZE = {scaled(v.ability), scaled(v.ability)}
  CONTROL_SIZE = {math.max(64, scaled(64)), BUTTON_H}; DRAG_W = scaled(15)
  FRAME_PADDING_W = scaled(v.frame); FRAME_PADDING_H = FRAME_PADDING_W
  MAIN_PADDING = {FRAME_PADDING_W, FRAME_PADDING_H}; PET_PADDING = MAIN_PADDING
  WINDOW_PADDING = {scaled(v.window), scaled(v.window)}
  ITEM_SPACING_W = scaled(v.hgap); ITEM_SPACING_H = scaled(v.vgap)
  ITEM_SPACING = {ITEM_SPACING_W, ITEM_SPACING_H}; GAP = ITEM_SPACING_H
  SHORTCUT_W = math.min(18, PET_SIZE[1]); SHORTCUT_H = math.min(18, PET_SIZE[2])
  OFFSET_SIZE = {SHORTCUT_W, math.max(SHORTCUT_H, PET_SIZE[2]-8)}; SHORTCUT_SIZE = {SHORTCUT_W, SHORTCUT_H}
end
local overlay_cache, overlay_count, overlay_generation, overlay_revision = {},0,nil,nil
local function overlay_layout(text,role)
  local gen=typography.CacheGeneration and typography:CacheGeneration(role)
  if overlay_generation~=gen or overlay_revision~=prefs.revision then
    overlay_cache={}; overlay_count=0; overlay_generation=gen; overlay_revision=prefs.revision
  end
  local key=role..':'..text
  local hit=gen~=nil and overlay_cache[key]
  if hit then
    SHORTCUT_W,SHORTCUT_H,SHORTCUT_SIZE,OFFSET_SIZE,OFFSET_PADDING=hit.w,hit.h,hit.shortcut,hit.offset,hit.padding
    return hit.size
  end
  local maxw,maxh=PET_SIZE[1],PET_SIZE[2]
  local size=math.min(typography:Size(role),math.max(1,maxh-4))
  local w,h=typography:Measure(role,text,size)
  while size>1 and (w+2>maxw or h+4>maxh) do
    size=size-1; w,h=typography:Measure(role,text,size)
  end
  SHORTCUT_W=math.min(maxw,math.max(1,w+2)); SHORTCUT_H=math.min(maxh,math.max(1,h+4))
  SHORTCUT_SIZE={SHORTCUT_W,SHORTCUT_H}
  OFFSET_SIZE={SHORTCUT_W,math.max(0, maxh-SHORTCUT_H)+SHORTCUT_H}
  OFFSET_PADDING={0,0}
  if gen~=nil then
    if overlay_count>=256 then overlay_cache={}; overlay_count=0 end
    overlay_cache[key]={w=SHORTCUT_W,h=SHORTCUT_H,shortcut=SHORTCUT_SIZE,offset=OFFSET_SIZE,padding=OFFSET_PADDING,size=size}
    overlay_count=overlay_count+1
  end
  return size
end
-- Draw only inside the last button's rectangle; no layout or input widgets.
-- Compatibility bindings may omit draw-list APIs, so keep the legacy overlay.
local function item_rect()
  local ok,x,y,r,b=pcall(function()
    local x,y=imgui.GetItemRectMin(); local r,b=imgui.GetItemRectMax()
    return x,y,r,b
  end)
  if ok and type(x)=='number' and type(y)=='number' and type(r)=='number' and type(b)=='number' and r>x and b>y then
    return {x,y,r,b}
  end
end
local packed = setmetatable({}, {__mode="k"})
local function u32(c)
  if packed[c] then return packed[c] end
  local function byte(n) return math.floor(math.max(0,math.min(1,n))*255+.5) end
  local n=byte(c[1])+byte(c[2])*256+byte(c[3])*65536+byte(c[4])*16777216
  packed[c]=n; return n
end
local function draw_rect(rect,color,outline)
  if not rect then return end
  pcall(function()
    local dl=imgui.GetWindowDrawList()
    if outline then dl:AddRect({rect[1],rect[2]},{rect[3],rect[4]},u32(color),2,0,1)
    else dl:AddRectFilled({rect[1],rect[2]},{rect[3],rect[4]},u32(color),1) end
  end)
end
local function direct_overlay(rect,text,role,fit)
  if not rect or text=='' then return text=='' end
  local pushed=typography:Push(role,fit)
  local ok=pcall(function()
    local dl=imgui.GetWindowDrawList()
    local font=imgui.GetFont(); local size=imgui.GetFontSize()
    local w,h=imgui.CalcTextSize(text)
    assert(dl and font and type(w)=='number' and type(h)=='number')
    local x=rect[3]-FRAME_PADDING_W-w-2
    local y=rect[4]-FRAME_PADDING_H-h-2
    if role=='recast' then
      x=rect[1]+(rect[3]-rect[1]-w)/2
      y=rect[2]+(rect[4]-rect[2]-h)/2
    end
    assert(x>=rect[1] and y>=rect[2] and x+w<=rect[3] and y+h<=rect[4])
    local p=theme:Resolve(prefs.values,prefs.revision)
    dl:AddRectFilled({math.max(rect[1],x-2),math.max(rect[2],y-1)},
      {math.min(rect[3],x+w+2),math.min(rect[4],y+h+1)},u32(p.overlay),2)
    dl:AddText(font,size,{x,y},u32(role=='recast' and p.timer or p.shortcut),text)
  end)
  typography:Pop(pushed)
  return ok
end
-- A content-sized header tab is drawn in the background channel of the
-- existing window, preserving its drag target and stack/anchor calculations.
-- Always supply a real one-element p_open table to native Begin.  The
-- rejected NAT-07 build supplied nil; the live window flags did not take
-- effect.  NoTitleBar prevents a close button, and we intentionally clear
-- stale collapse state left by NAT-07 without resetting window positions.
local bar_open = {true}
local function begin_window(name, flags)
  bar_open[1] = true
  imgui.SetNextWindowCollapsed(false, C.ImGuiCond_Always)
  return imgui.Begin(name, bar_open, flags)
end
local begin_bar
local tab_support={} -- false is a session-local, sticky compatibility fallback
local function tab_capable(dl)
  return dl and type(dl.ChannelsSplit)=='function' and type(dl.ChannelsSetCurrent)=='function'
    and type(dl.ChannelsMerge)=='function' and type(dl.AddRectFilled)=='function'
    and type(dl.PushClipRect)=='function' and type(dl.PopClipRect)=='function'
end
local function begin_tab(name,flags,header_enabled)
  local custom=header_enabled and tab_support[name]==true and C.ImGuiWindowFlags_NoBackground~=nil
  if custom then
    begin_window(name, bit.bor(flags,C.ImGuiWindowFlags_NoBackground))
  else
    begin_bar(name,flags)
  end
  if not header_enabled or tab_support[name]==false then return nil end
  local ok,dl,capable=pcall(function()
    local list=imgui.GetWindowDrawList()
    return list,tab_capable(list)
  end)
  tab_support[name]=(ok and capable) and true or false
  if not custom or not tab_support[name] then return nil end
  local split=pcall(function() dl:ChannelsSplit(2) end)
  if not split then tab_support[name]=false; return nil end
  local selected=pcall(function() dl:ChannelsSetCurrent(1) end)
  if not selected then pcall(function() dl:ChannelsMerge() end); tab_support[name]=false; return nil end
  local pos_ok,x,y=pcall(imgui.GetWindowPos)
  if not pos_ok or type(x)~='number' or type(y)~='number' then
    pcall(function() dl:ChannelsMerge() end); tab_support[name]=false; return nil
  end
  return {dl=dl,name=name,x=x,y=y,right=x,bottom=y}
end
local function extend_tab(tab,r)
  if tab then
    if r then tab.right=math.max(tab.right,r[3]); tab.bottom=math.max(tab.bottom,r[4])
    else tab.invalid_bounds=true end
  end
end
local function draw_header(header,tab)
  local p=theme:Resolve(prefs.values,prefs.revision)
  local f=typography:Push('header')
  local inset=math.max(6,WINDOW_PADDING[1]+3)
  imgui.Indent(inset)
  local first=true
  local right,bottom
  for part in (header..' | '):gmatch('(.-) | ') do
    if not first then
      imgui.SameLine(0,5); imgui.TextColored(p.muted,'·'); imgui.SameLine(0,5)
    end
    local hp=part:match('^(%d+)%%$')
    local color=first and p.text or (hp and (tonumber(hp)<=25 and (p.danger or {1,.45,.4,1}) or tonumber(hp)<=60 and p.timer or (p.success or {.55,.86,.67,1})) or p.muted)
    imgui.TextColored(color,part)
    local r=item_rect()
    if r then right=math.max(right or r[3],r[3]); bottom=math.max(bottom or r[4],r[4]) end
    first=false
  end
  imgui.Unindent(inset)
  typography:Pop(f)
  if tab then
    tab.header_content_right=right
    tab.header_right=right and right+inset
    tab.header_bottom=bottom
    local _,y=imgui.GetCursorScreenPos(); tab.body_y=y
    if not right or not bottom or type(y)~="number" then tab.invalid_bounds=true end
  end
end
local function finish_tab(tab)
  if not tab then return end
  local dl=tab.dl; local p=theme:Resolve(prefs.values,prefs.revision)
  local clipped=false
  local ok=pcall(function()
    dl:ChannelsSetCurrent(0)
    local w,h=imgui.GetWindowSize()
    assert(type(w)=='number' and type(h)=='number' and w>0 and h>0)
    local col=u32(bar_color)
    dl:PushClipRect({tab.x,tab.y},{tab.x+w,tab.y+h},false); clipped=true
    -- If item measurements are not exposed, draw the old silhouette and
    -- keep native window backgrounds for subsequent frames.
    if tab.invalid_bounds then
      dl:AddRectFilled({tab.x,tab.y},{tab.x+w,tab.y+h},col,p.round)
      tab_support[tab.name]=false
      return
    end
    local right=math.max(tab.right+WINDOW_PADDING[1],tab.header_right or 0,tab.x+1)
    local bottom=math.max(tab.bottom+WINDOW_PADDING[2],tab.y+1)
    local body=tab.body_y or tab.y
    -- Clamp to current window bounds (auto-resize catches up next frame).
    right=math.min(right,tab.x+w); bottom=math.min(bottom,tab.y+h)
    body=math.max(tab.y,math.min(body,bottom))
    assert(right>tab.x and bottom>tab.y)
    if tab.remote_waiting then
      -- One silhouette: no interior corner or seam. Match the native
      -- auto-fit width, which includes the waiting-only window padding.
      right=math.min(tab.x+w,math.max(tab.right,tab.header_content_right or tab.x)+WINDOW_PADDING[1]+REMOTE_WAIT_PADDING)
      dl:AddRectFilled({tab.x,tab.y},{right,bottom},col,p.round,240)
      effects.Paint(dl,p,tab.x,tab.y,right,bottom,bar_alpha)
      return
    end
    local hr=math.min(right,tab.header_right or right)
    local round=math.min(p.round,math.max(0,(body-tab.y)/2),math.max(0,(hr-tab.x)/2))
    -- Non-overlapping fills avoid double alpha at the integrated seam.
    if body>tab.y and hr>tab.x then
      dl:AddRectFilled({tab.x,tab.y},{hr,body},col,round,ImDrawFlags_RoundCornersTop or 48)
      effects.Paint(dl,p,tab.x,tab.y,hr,body,bar_alpha,false)
    end
    if bottom>body then
      -- Keep the join square on the left; round the outer body corners.
      dl:AddRectFilled({tab.x,body},{right,bottom},col,p.round,224)
      effects.Paint(dl,p,tab.x,body,right,bottom,bar_alpha)
    end
  end)
  local restored=true
  if clipped then restored=pcall(function() dl:PopClipRect() end) end
  local merged=pcall(function() dl:ChannelsMerge() end)
  if not ok or not restored or not merged then tab_support[tab.name]=false end
end
local MODE_GUTTER=10
local mode_widths={}
local mode_generation,mode_revision
local mode_labels={'REMOTE','LOCAL','SYNC','SOLO'}
local function mode_button(label)
  local w=mode_widths[label] or typography:Measure('mode',label)
  local slack=math.max(1,CONTROL_SIZE[1]-2*FRAME_PADDING_W-w)
  local f=typography:Push('mode')
  local p=theme:Resolve(prefs.values,prefs.revision)
  imgui.PushStyleColor(C.ImGuiCol_Button,p.vanacore and p.mode or p.panel)
  if p.vanacore then imgui.PushStyleColor(C.ImGuiCol_Text,p.selection) end
  local aligned=C.ImGuiStyleVar_ButtonTextAlign~=nil
  if aligned then imgui.PushStyleVar(C.ImGuiStyleVar_ButtonTextAlign,{math.min(1,.5+MODE_GUTTER/(2*slack)),.5}) end
  local clicked=imgui.Button(label,CONTROL_SIZE)
  if aligned then imgui.PopStyleVar() end
  local r=item_rect()
  if r and r[4]-r[2]>12 then
    draw_rect({r[1]+3,r[2]+6,r[1]+5,r[4]-6},p.selection or p.accent,false)
  end
  if p.vanacore then imgui.PopStyleColor() end
  imgui.PopStyleColor(); typography:Pop(f)
  return clicked,r
end
begin_bar=function(name, flags)
  if imgui.SetNextWindowBgAlpha then
    imgui.SetNextWindowBgAlpha(bar_alpha); begin_window(name, flags)
  else
    imgui.PushStyleColor(C.ImGuiCol_WindowBg, bar_color); begin_window(name, flags); imgui.PopStyleColor()
  end
  effects.Window(imgui,theme:Resolve(prefs.values,prefs.revision),bar_alpha)
end
local function place(x, top, bottom)
  if prefs.values.up then imgui.SetNextWindowPos({x,top-GAP},C.ImGuiCond_Always,BOTTOM_LEFT)
  else imgui.SetNextWindowPos({x,bottom+GAP},C.ImGuiCond_Always,{0,0}) end
end
local function bounds()
  local _, y = imgui.GetWindowPos(); local _, h = imgui.GetWindowSize()
  return y, y+h
end
local function visible(b,s)
  return not prefs.values.hide or not s or type(s.spells)~='string' or actions:Learned(b.resource,s)
end

local function image_button(button, size, show_tooltip, remote, summon_state, slot, spirit_row)
  local ready, seconds
  if remote then ready, seconds = duo:Status(button) else ready, seconds = actions:Status(button.resource) end
  local clicked, deployed
  local tint = ready and WHITE or DIM
  if summon_state then
    deployed = summon_state.pet and normalized(summon_state.pet.name) == normalized(button.name)
    tint = (not actions:Learned(button.resource, summon_state) or (deployed and prefs.values.dim)) and DIM or WHITE
  end
  if button.ptr then
    -- Native ID-first overload: id, texture, size, uv0, uv1, bg, tint.
    -- The texture-first overload has an extra frame-padding argument.
    -- Scope each stable slot/resource ID to its existing ImGui window.
    local id = '##avatarplus_icon_' .. tostring(slot) .. '_' .. tostring(button.resource or button.name or button.ptr)
    -- White backing for avatar artwork; retain themed spirits and transparent abilities.
    local bg = summon_state and (spirit_row and theme:Resolve(prefs.values,prefs.revision).button or WHITE) or CLEAR
    -- Deployed dimming applies to the opaque backing as well as the artwork.
    -- Keep alpha and the independently drawn selection outline unchanged.
    if deployed and prefs.values.dim then
      bg = spirit_row and {bg[1]*DIM[1], bg[2]*DIM[2], bg[3]*DIM[3], bg[4]} or DIM
    end
    clicked = imgui.ImageButton(id, button.ptr, size, UV0, UV1, bg, tint)
  else
    clicked = imgui.Button(button.name or button.command or '?', size)
  end
  local rect=item_rect()
  if deployed then
    effects.Selection(imgui,theme:Resolve(prefs.values,prefs.revision),rect)
    draw_rect(rect,theme:Resolve(prefs.values,prefs.revision).accent,true)
  end
  -- Keep the original icon renderer; use tooltip for cooldown text.
  if show_tooltip and imgui.IsItemHovered() then
    if summon_state or seconds > 0 then
      imgui.BeginTooltip()
      if summon_state then
        imgui.Text(button.name or '?')
        if deployed then
          imgui.Text('Deployed')
        end
        if not ready then imgui.Text('Currently unavailable') end
      end
      if seconds > 0 then imgui.Text('Recast: ' .. seconds .. 's') end
      imgui.EndTooltip()
    end
  end
  return clicked and ready, seconds, rect
end

function ui:MainBar(ctrlDown, altDown, shiftDown, winDown, key)
  refresh_layout()
  local buttons;
  if (shiftDown) then
    buttons = textures:SpiritButtons();
  else
    buttons = textures:Buttons();
  end
  local s = actions:State();
  imgui.PushStyleVar(C.ImGuiStyleVar_FramePadding, MAIN_PADDING);
  imgui.PushStyleVar(C.ImGuiStyleVar_ItemSpacing, ITEM_SPACING);
  imgui.PushStyleVar(C.ImGuiStyleVar_WindowPadding, WINDOW_PADDING);
  if anchor_frames and anchor_frames > 0 then
    imgui.SetNextWindowPos(anchor, C.ImGuiCond_Always, prefs.values.up and BOTTOM_LEFT or {0,0}); anchor_frames=anchor_frames-1
  end
  local tab=begin_tab('avatarplus', prefs.values.locked and bit.bor(FRAME_FLAGS, C.ImGuiWindowFlags_NoMove) or FRAME_FLAGS,prefs.values.headers)
  local font = typography:Push('tooltip')
  local v=prefs.values
  local mode=not v.multibox and 'SOLO' or (duo.enabled and 'LOCAL' or 'SYNC')
  local name=headers.LocalName(s)
  local header=mode=='SYNC' and headers.Coordinated(name,ipc:ReadyNames()) or headers.Format(name,s,v)
  if v.headers then draw_header(header,tab) end
  imgui.Indent(DRAG_W);
  local changed = false;
  local gen=typography.CacheGeneration and typography:CacheGeneration('mode')
  if gen==nil or mode_generation~=gen or mode_revision~=prefs.revision then
    local mode_width,mode_height=0,0
    for _,label in ipairs(mode_labels) do
      local w,h=typography:Measure('mode',label); mode_widths[label]=w; mode_width=math.max(mode_width,w); mode_height=math.max(mode_height,h)
    end
    local cw,ch=math.max(64,math.floor(64*v.scale/100+0.5),mode_width+MODE_GUTTER+2*FRAME_PADDING_W+6),math.max(BUTTON_H,mode_height+2)
    if CONTROL_SIZE[1]~=cw or CONTROL_SIZE[2]~=ch then CONTROL_SIZE={cw,ch} end
    mode_generation,mode_revision=gen,prefs.revision
  end
  local clicked,rect=mode_button(mode)
  extend_tab(tab,rect)
  if clicked and v.multibox then changed=duo:Toggle() end
  if imgui.IsItemHovered() then
    imgui.BeginTooltip(); imgui.Text(header);
    imgui.Text(mode=='SOLO' and 'SOLO: local character only; Multibox disabled' or (actions:Busy() and 'Wait for local action to finish' or (mode=='LOCAL' and 'LOCAL: independent local / remote control; click for SYNC' or 'SYNC: coordinated actions; click for LOCAL'))); imgui.EndTooltip()
  end
  X, Y = imgui.GetWindowPos();
  mini_x = X + WINDOW_PADDING[1] + DRAG_W + CONTROL_SIZE[1] + FRAME_PADDING_W * 2 + ITEM_SPACING_W - WINDOW_PADDING[1];
  local first = true;
  for i, b in ipairs(buttons) do
    if visible(b,s) then
      imgui.SameLine();
      if first then local cx = imgui.GetCursorScreenPos(); mini_x = cx - WINDOW_PADDING[1]; first = false; end
      local pressed,_,r=image_button(b, MAIN_SIZE, true, false, s, i, shiftDown)
      extend_tab(tab,r)
      if pressed and b.action then b.action() end
    end
  end
  imgui.Unindent(DRAG_W);
  finish_tab(tab)
  stack_top, stack_bottom = bounds(); main_bottom=stack_bottom;
  typography:Pop(font)
  imgui.End();
  imgui.PopStyleVar(3);
  return changed;
end

function ui:PetBar(ctrlDown, altDown, shiftDown, winDown, key)
  if (shiftDown) then return end;

  local buttons = textures:PetButtons();
  if not buttons or #buttons == 0 then return end;

  imgui.PushStyleVar(C.ImGuiStyleVar_FramePadding, PET_PADDING);
  imgui.PushStyleVar(C.ImGuiStyleVar_WindowPadding, WINDOW_PADDING);
  place(mini_x,Y,main_bottom);
  begin_bar('avatarplus_petbar', bit.bor(FRAME_FLAGS, C.ImGuiWindowFlags_NoMove));
  local font = typography:Push('tooltip')
  imgui.PushStyleVar(C.ImGuiStyleVar_ItemSpacing, ITEM_SPACING);
  local bx, by = imgui.GetCursorScreenPos();
  for i, button in ipairs(buttons or {}) do
    if (i > 1) then
      imgui.SameLine();
      imgui.SetCursorScreenPos({bx, by});
    end
    if (not ctrlDown and not altDown and not shiftDown and not winDown and i == key) then
      imgui.PushStyleColor(C.ImGuiCol_Button, HIGHLIGHT);
    end
    local clicked, remaining, rect = image_button(button, PET_SIZE, false, false, nil, i);
    if clicked then
      button.action();
      local _; _, remaining = actions:Status(button.resource);
    end
    if (not ctrlDown and not altDown and not shiftDown and not winDown and i == key) then
      imgui.PopStyleColor();
    end
    if (imgui.IsItemHovered() and button.ability) then
      imgui.BeginTooltip();
      imgui.PushTextWrapPos(imgui.GetFontSize() * 25);
      imgui.TextColored(YELLOW, button.ability.name);
      local paired = actions:Complement(button.command);
      if paired then
        imgui.Text('LOCAL: ' .. button.ability.name);
        imgui.Text('REMOTE: ' .. paired);
      end
      if remaining > 0 then imgui.Text("Recast: " .. remaining .. "s (key: " .. (keys[i] or "none") .. ")"); end
      imgui.Separator();
      imgui.TextColored(ORANGE, button.ability.description);
      imgui.PopTextWrapPos();
      imgui.EndTooltip();
    end
    imgui.SameLine();
    bx, by = imgui.GetCursorScreenPos();
    if prefs.values.shortcuts or remaining > 0 then
    local text = prefs.values.shortcuts and (keys[i] or "") or ""
    if remaining > 0 then
      if remaining >= 3600 then text = math.ceil(remaining/3600) .. 'h'
      elseif remaining >= 60 then text = math.ceil(remaining/60) .. 'm'
      else text = tostring(remaining) end
    end
    local role = remaining > 0 and "recast" or "shortcut"
    local fit = overlay_layout(text,role)
    if not direct_overlay(rect,text,role,fit) then
    imgui.SetCursorScreenPos({bx - SHORTCUT_W - FRAME_PADDING_W * 2, by});
    imgui.PushStyleVar(C.ImGuiStyleVar_WindowPadding, OFFSET_PADDING);
    imgui.PushStyleColor(C.ImGuiCol_ChildBg, CLEAR);
    -- draw a clear frame to shift contents down...  setting y pos causes parent to grow strangely
      imgui.BeginChild('shortcut' .. i .. 'offset', OFFSET_SIZE, 0, 0);
      imgui.SetCursorPosY(math.max(0,PET_SIZE[2]-SHORTCUT_H));
      imgui.PushStyleVar(C.ImGuiStyleVar_WindowPadding, SHORTCUT_PADDING);
      imgui.PushStyleVar(C.ImGuiStyleVar_ChildRounding, 3);
      imgui.PushStyleColor(C.ImGuiCol_ChildBg, SHORTCUT_BG);
      imgui.BeginChild('shortcut' .. i, SHORTCUT_SIZE, 0, 0);
        local timer_font = typography:Push(role, fit)
        imgui.TextColored(YELLOW, text); typography:Pop(timer_font);
      imgui.EndChild();
      imgui.PopStyleColor();
      imgui.PopStyleVar();
      imgui.PopStyleVar();
    imgui.EndChild();
    imgui.PopStyleColor();
    imgui.PopStyleVar();
    end -- legacy overlay
    end
  end
  local top,bottom = bounds();
  stack_top = math.min(stack_top, top); stack_bottom=math.max(stack_bottom,bottom);
  imgui.PopStyleVar();
  typography:Pop(font)
  imgui.End();
  imgui.PopStyleVar(2);
end

function ui:JaBar(ctrlDown, altDown, shiftDown, winDown, key)
  if (not shiftDown) then return end;

  local buttons = textures:JaButtons();
  if not buttons or #buttons == 0 then return end;

  imgui.PushStyleVar(C.ImGuiStyleVar_FramePadding, PET_PADDING);
  imgui.PushStyleVar(C.ImGuiStyleVar_WindowPadding, WINDOW_PADDING);
  place(mini_x,Y,main_bottom);
  begin_bar('avatarplus_jabar', bit.bor(FRAME_FLAGS, C.ImGuiWindowFlags_NoMove));
  local font = typography:Push('tooltip')
  imgui.PushStyleVar(C.ImGuiStyleVar_ItemSpacing, ITEM_SPACING);
  local bx, by = imgui.GetCursorScreenPos();
  for i, button in ipairs(buttons or {}) do
    if (i > 1) then
      imgui.SameLine();
      imgui.SetCursorScreenPos({bx, by});
    end
    if (not ctrlDown and not altDown and shiftDown and not winDown and i == key) then
      imgui.PushStyleColor(C.ImGuiCol_Button, HIGHLIGHT);
    end
    local clicked, remaining, rect = image_button(button, PET_SIZE, false, false, nil, i);
    if clicked then
      button.action();
      local _; _, remaining = actions:Status(button.resource);
    end
    if (not ctrlDown and not altDown and shiftDown and not winDown and i == key) then
      imgui.PopStyleColor();
    end
    if (imgui.IsItemHovered() and button.ability) then
      imgui.BeginTooltip();
      imgui.PushTextWrapPos(imgui.GetFontSize() * 25);
      imgui.TextColored(YELLOW, button.ability.name);
      if remaining > 0 then imgui.Text("Recast: " .. remaining .. "s (key: " .. (keys[i] or "none") .. ")"); end
      imgui.Separator();
      imgui.TextColored(ORANGE, button.ability.description);
      imgui.PopTextWrapPos();
      imgui.EndTooltip();
    end
    imgui.SameLine();
    bx, by = imgui.GetCursorScreenPos();
    if prefs.values.shortcuts or remaining > 0 then
    local text = prefs.values.shortcuts and (keys[i] or "") or ""
    if remaining > 0 then
      if remaining >= 3600 then text = math.ceil(remaining/3600) .. 'h'
      elseif remaining >= 60 then text = math.ceil(remaining/60) .. 'm'
      else text = tostring(remaining) end
    end
    local role = remaining > 0 and "recast" or "shortcut"
    local fit = overlay_layout(text,role)
    if not direct_overlay(rect,text,role,fit) then
    imgui.SetCursorScreenPos({bx - SHORTCUT_W - FRAME_PADDING_W * 2, by});
    imgui.PushStyleVar(C.ImGuiStyleVar_WindowPadding, OFFSET_PADDING);
    imgui.PushStyleColor(C.ImGuiCol_ChildBg, CLEAR);
    -- draw a clear frame to shift contents down...  setting y pos causes parent to grow strangely
      imgui.BeginChild('shortcut' .. i .. 'offset', OFFSET_SIZE, 0, 0);
      imgui.SetCursorPosY(math.max(0,PET_SIZE[2]-SHORTCUT_H));
      imgui.PushStyleVar(C.ImGuiStyleVar_WindowPadding, SHORTCUT_PADDING);
      imgui.PushStyleVar(C.ImGuiStyleVar_ChildRounding, 3);
      imgui.PushStyleColor(C.ImGuiCol_ChildBg, SHORTCUT_BG);
      imgui.BeginChild('shortcut' .. i, SHORTCUT_SIZE, 0, 0);
        local timer_font = typography:Push(role, fit)
        imgui.TextColored(YELLOW, text); typography:Pop(timer_font);
      imgui.EndChild();
      imgui.PopStyleColor();
      imgui.PopStyleVar();
      imgui.PopStyleVar();
    imgui.EndChild();
    imgui.PopStyleColor();
    imgui.PopStyleVar();
    end -- legacy overlay
    end
  end
  local top,bottom = bounds();
  stack_top = math.min(stack_top, top); stack_bottom=math.max(stack_bottom,bottom);
  imgui.PopStyleVar();
  typography:Pop(font)
  imgui.End();
  imgui.PopStyleVar(2);
end

function ui:RemoteBar(shiftDown)
  local s = duo:State()
  local main, sub = duo:Buttons(shiftDown)
  local waiting = not s or not main
  imgui.PushStyleVar(C.ImGuiStyleVar_FramePadding, MAIN_PADDING)
  imgui.PushStyleVar(C.ImGuiStyleVar_ItemSpacing, ITEM_SPACING)
  imgui.PushStyleVar(C.ImGuiStyleVar_WindowPadding, waiting and {WINDOW_PADDING[1]+REMOTE_WAIT_PADDING,WINDOW_PADDING[2]} or WINDOW_PADDING)
  place(X,stack_top,stack_bottom)
  local tab=begin_tab('avatarplus_remote',bit.bor(FRAME_FLAGS, C.ImGuiWindowFlags_NoMove),prefs.values.headers)
  if tab then tab.remote_waiting=waiting end
  local font = typography:Push('tooltip')
  local header=s and main and headers.Format(duo:Name(),s,prefs.values) or (duo.reason or 'Waiting for remote Avatar+')
  if prefs.values.headers then draw_header(header,tab) end
  imgui.Indent(DRAG_W)
  local _,rect=mode_button('REMOTE'); extend_tab(tab,rect)
  if imgui.IsItemHovered() then
    imgui.BeginTooltip()
    if s and main then
      imgui.Text(header)
    else
      imgui.Text(duo.reason or 'Waiting for remote Avatar+')
    end
    imgui.EndTooltip()
  end
  local remote_mini_x = mini_x
  if not s or not main then
    if not prefs.values.headers then
      imgui.SameLine(); imgui.Text(header); extend_tab(tab,item_rect())
    end
  else
    local first = true
    for i,b in ipairs(main) do
      if visible(b,s) then
        imgui.SameLine()
        if first then local cx = imgui.GetCursorScreenPos(); remote_mini_x = cx - WINDOW_PADDING[1]; first = false end
        local pressed,_,r=image_button(b, MAIN_SIZE, true, true, s, i, shiftDown); extend_tab(tab,r)
        if pressed then duo:Click(b) end
      end
    end
  end
  imgui.Unindent(DRAG_W)
  finish_tab(tab)
  local remote_top,remote_bottom = bounds()
  typography:Pop(font)
  imgui.End(); imgui.PopStyleVar(3)
  if not s or not sub or #sub == 0 then return end
  imgui.PushStyleVar(C.ImGuiStyleVar_FramePadding, PET_PADDING)
  imgui.PushStyleVar(C.ImGuiStyleVar_ItemSpacing, ITEM_SPACING)
  imgui.PushStyleVar(C.ImGuiStyleVar_WindowPadding, WINDOW_PADDING)
  place(remote_mini_x,remote_top,remote_bottom)
  begin_bar('avatarplus_remote_abilities', bit.bor(FRAME_FLAGS, C.ImGuiWindowFlags_NoMove))
  font = typography:Push('tooltip')
      local bx,by=imgui.GetCursorScreenPos()
      for i,b in ipairs(sub) do
        if i>1 then imgui.SameLine(); imgui.SetCursorScreenPos({bx,by}) end
        local clicked,remaining,rect=image_button(b,PET_SIZE,false,true,nil,i)
        if clicked then duo:Click(b) end
        if imgui.IsItemHovered() and b.ability then
          imgui.BeginTooltip(); imgui.PushTextWrapPos(imgui.GetFontSize()*25)
          imgui.TextColored(YELLOW,b.ability.name)
          if remaining>0 then imgui.Text('Recast: '..remaining..'s') end
          imgui.Text('Remote mouse action (native IPC)')
          imgui.Separator(); imgui.TextColored(ORANGE,b.ability.description)
          imgui.PopTextWrapPos(); imgui.EndTooltip()
        end
        imgui.SameLine(); bx,by=imgui.GetCursorScreenPos(); if remaining>0 then
        local text=''
        if remaining>=3600 then text=math.ceil(remaining/3600)..'h'
        elseif remaining>=60 then text=math.ceil(remaining/60)..'m'
        elseif remaining>0 then text=tostring(remaining) end
        local fit = overlay_layout(text,"recast")
        if not direct_overlay(rect,text,"recast",fit) then
        imgui.SetCursorScreenPos({bx-SHORTCUT_W-FRAME_PADDING_W*2,by})
        imgui.PushStyleVar(C.ImGuiStyleVar_WindowPadding,OFFSET_PADDING)
        imgui.PushStyleColor(C.ImGuiCol_ChildBg,CLEAR)
        imgui.BeginChild('remote_offset'..i,OFFSET_SIZE, 0, 0)
        imgui.SetCursorPosY(math.max(0,PET_SIZE[2]-SHORTCUT_H))
        imgui.PushStyleVar(C.ImGuiStyleVar_WindowPadding,SHORTCUT_PADDING)
        imgui.PushStyleVar(C.ImGuiStyleVar_ChildRounding,3)
        imgui.PushStyleColor(C.ImGuiCol_ChildBg,SHORTCUT_BG)
        imgui.BeginChild('remote_timer'..i,SHORTCUT_SIZE, 0, 0)
        local timer_font = typography:Push("recast", fit)
        imgui.TextColored(YELLOW,text); typography:Pop(timer_font)
        imgui.EndChild(); imgui.PopStyleColor(); imgui.PopStyleVar(2)
        imgui.EndChild(); imgui.PopStyleColor(); imgui.PopStyleVar()
        end -- legacy overlay
        end
      end
  typography:Pop(font)
  imgui.End(); imgui.PopStyleVar(3)
end

function ui:Load()
  textures:Load();
end
function ui:Unload()
  textures:Unload();
end

return ui;
