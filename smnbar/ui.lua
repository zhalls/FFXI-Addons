-- SMNBar
-- Original author: Yarbles - Asura (ddumont), 2020.
-- Modified by Lunez (zhalls) for SMNBar v4.x, 2026.
-- This file has been modified from the original source.
-- SPDX-License-Identifier: Apache-2.0

require 'common';
require 'd3d8';
local imgui = require 'imgui';
local textures = require 'textures';
local actions = require 'actions';
local duo = require 'duo';
local prefs = require 'preferences';
local ipc = require 'ipc';
local headers = require 'headers';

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
  ImGuiWindowFlags_NoTitleBar,
  ImGuiWindowFlags_NoResize,
  ImGuiWindowFlags_NoScrollbar,
  ImGuiWindowFlags_NoScrollWithMouse,
  ImGuiWindowFlags_NoFocusOnAppearing,
  ImGuiWindowFlags_AlwaysAutoResize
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
local function normalized(name) return (name or ""):lower():gsub("%s+", "") end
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
local function begin_bar(name, flags)
  if imgui.SetNextWindowBgAlpha then
    imgui.SetNextWindowBgAlpha(prefs.values.opacity / 100); imgui.Begin(name, true, flags)
  else
    imgui.PushStyleColor(ImGuiCol_WindowBg, {0,0,0,prefs.values.opacity / 100}); imgui.Begin(name, true, flags); imgui.PopStyleColor()
  end
end
local function place(x, top, bottom)
  if prefs.values.up then imgui.SetNextWindowPos({x,top-GAP},ImGuiCond_Always,BOTTOM_LEFT)
  else imgui.SetNextWindowPos({x,bottom+GAP},ImGuiCond_Always,{0,0}) end
end
local function bounds()
  local _, y = imgui.GetWindowPos(); local _, h = imgui.GetWindowSize()
  return y, y+h
end
local function visible(b,s)
  return not prefs.values.hide or not s or type(s.spells)~='string' or actions:Learned(b.resource,s)
end

local function image_button(button, size, show_tooltip, remote, summon_state)
  local ready, seconds
  if remote then ready, seconds = duo:Status(button) else ready, seconds = actions:Status(button.resource) end
  local clicked
  local tint = ready and WHITE or DIM
  if summon_state then
    local deployed = summon_state.pet and normalized(summon_state.pet.name) == normalized(button.name)
    tint = (not actions:Learned(button.resource, summon_state) or (deployed and prefs.values.dim)) and DIM or WHITE
  end
  if button.ptr then
    clicked = imgui.ImageButton(button.ptr, size, UV0, UV1, CLEAR, tint)
  else
    clicked = imgui.Button(button.name or button.command or '?', size)
  end
  -- Keep the original compatibility renderer; use tooltip for cooldown text.
  if show_tooltip and imgui.IsItemHovered() then
    if summon_state or seconds > 0 then
      imgui.BeginTooltip()
      if summon_state then
        imgui.Text(button.name or '?')
        if summon_state.pet and normalized(summon_state.pet.name) == normalized(button.name) then
          imgui.Text('Deployed')
        end
        if not ready then imgui.Text('Currently unavailable') end
      end
      if seconds > 0 then imgui.Text('Recast: ' .. seconds .. 's') end
      imgui.EndTooltip()
    end
  end
  return clicked and ready, seconds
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
  imgui.PushStyleVar(ImGuiStyleVar_FramePadding, MAIN_PADDING);
  imgui.PushStyleVar(ImGuiStyleVar_ItemSpacing, ITEM_SPACING);
  imgui.PushStyleVar(ImGuiStyleVar_WindowPadding, WINDOW_PADDING);
  if anchor_frames and anchor_frames > 0 then
    imgui.SetNextWindowPos(anchor, ImGuiCond_Always, prefs.values.up and BOTTOM_LEFT or {0,0}); anchor_frames=anchor_frames-1
  end
  begin_bar('smnbar', prefs.values.locked and bit.bor(FRAME_FLAGS, ImGuiWindowFlags_NoMove) or FRAME_FLAGS);
  local v=prefs.values
  local mode=not v.multibox and 'SOLO' or (duo.enabled and 'LOCAL' or 'DUAL')
  local name=headers.LocalName(s)
  local header=mode=='DUAL' and headers.Coordinated(name,ipc:ReadyNames()) or headers.Format(name,s,v)
  if v.headers then imgui.Text(header) end
  imgui.Indent(DRAG_W);
  local changed = false;
  if imgui.Button(mode, CONTROL_SIZE) and v.multibox then changed = duo:Toggle() end
  if imgui.IsItemHovered() then
    imgui.BeginTooltip(); imgui.Text(header);
    imgui.Text(mode=='SOLO' and 'SOLO: local character only; Multibox disabled' or (actions:Busy() and 'Wait for local action to finish' or (mode=='LOCAL' and 'LOCAL: independent local / remote control; click for DUAL' or 'DUAL: coordinated actions; click for LOCAL'))); imgui.EndTooltip()
  end
  X, Y = imgui.GetWindowPos();
  mini_x = X + WINDOW_PADDING[1] + DRAG_W + CONTROL_SIZE[1] + FRAME_PADDING_W * 2 + ITEM_SPACING_W - WINDOW_PADDING[1];
  local first = true;
  for _, b in ipairs(buttons) do
    if visible(b,s) then
      imgui.SameLine();
      if first then local cx = imgui.GetCursorScreenPos(); mini_x = cx - WINDOW_PADDING[1]; first = false; end
      if image_button(b, MAIN_SIZE, true, false, s) and b.action then b.action() end
    end
  end
  imgui.Unindent(DRAG_W);
  stack_top, stack_bottom = bounds(); main_bottom=stack_bottom;
  imgui.End();
  imgui.PopStyleVar(3);
  return changed;
end

function ui:PetBar(ctrlDown, altDown, shiftDown, winDown, key)
  if (shiftDown) then return end;

  local buttons = textures:PetButtons();
  if not buttons or #buttons == 0 then return end;

  imgui.PushStyleVar(ImGuiStyleVar_FramePadding, PET_PADDING);
  imgui.PushStyleVar(ImGuiStyleVar_WindowPadding, WINDOW_PADDING);
  place(mini_x,Y,main_bottom);
  begin_bar('petbar', bit.bor(FRAME_FLAGS, ImGuiWindowFlags_NoMove));
  imgui.PushStyleVar(ImGuiStyleVar_ItemSpacing, ITEM_SPACING);
  local bx, by = imgui.GetCursorScreenPos();
  for i, button in ipairs(buttons or {}) do
    if (i > 1) then
      imgui.SameLine();
      imgui.SetCursorScreenPos({bx, by});
    end
    if (not ctrlDown and not altDown and not shiftDown and not winDown and i == key) then
      imgui.PushStyleColor(ImGuiCol_Button, HIGHLIGHT);
    end
    local clicked, remaining = image_button(button, PET_SIZE);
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
      imgui.TextColored(YELLOW, button.ability.Name[1]);
      local paired = actions:Complement(button.command);
      if paired then
        imgui.Text('LOCAL: ' .. button.ability.Name[1]);
        imgui.Text('REMOTE: ' .. paired);
      end
      if remaining > 0 then imgui.Text("Recast: " .. remaining .. "s (key: " .. (keys[i] or "none") .. ")"); end
      imgui.Separator();
      imgui.TextColored(ORANGE, button.ability.Description[1]);
      imgui.PopTextWrapPos();
      imgui.EndTooltip();
    end
    imgui.SameLine();
    bx, by = imgui.GetCursorScreenPos();
    if prefs.values.shortcuts or remaining > 0 then
    imgui.SetCursorScreenPos({bx - SHORTCUT_W - FRAME_PADDING_W * 2, by});
    local text = prefs.values.shortcuts and (keys[i] or "") or ""
    if remaining > 0 then
      if remaining >= 3600 then text = math.ceil(remaining/3600) .. 'h'
      elseif remaining >= 60 then text = math.ceil(remaining/60) .. 'm'
      else text = tostring(remaining) end
    end
    imgui.PushStyleVar(ImGuiStyleVar_WindowPadding, OFFSET_PADDING);
    imgui.PushStyleColor(ImGuiCol_ChildBg, CLEAR);
    -- draw a clear frame to shift contents down...  setting y pos causes parent to grow strangely
      imgui.BeginChild('shortcut' .. i .. 'offset', OFFSET_SIZE, false);
      imgui.PushStyleVar(ImGuiStyleVar_WindowPadding, SHORTCUT_PADDING);
      imgui.PushStyleVar(ImGuiStyleVar_ChildRounding, 3);
      imgui.PushStyleColor(ImGuiCol_ChildBg, SHORTCUT_BG);
      imgui.BeginChild('shortcut' .. i, SHORTCUT_SIZE, false);
        imgui.TextColored(YELLOW, text);
      imgui.EndChild();
      imgui.PopStyleColor();
      imgui.PopStyleVar();
      imgui.PopStyleVar();
    imgui.EndChild();
    imgui.PopStyleColor();
    imgui.PopStyleVar();
    end
  end
  local top,bottom = bounds();
  stack_top = math.min(stack_top, top); stack_bottom=math.max(stack_bottom,bottom);
  imgui.PopStyleVar();
  imgui.End();
  imgui.PopStyleVar(2);
end

function ui:JaBar(ctrlDown, altDown, shiftDown, winDown, key)
  if (not shiftDown) then return end;

  local buttons = textures:JaButtons();
  if not buttons or #buttons == 0 then return end;

  imgui.PushStyleVar(ImGuiStyleVar_FramePadding, PET_PADDING);
  imgui.PushStyleVar(ImGuiStyleVar_WindowPadding, WINDOW_PADDING);
  place(mini_x,Y,main_bottom);
  begin_bar('jabar', bit.bor(FRAME_FLAGS, ImGuiWindowFlags_NoMove));
  imgui.PushStyleVar(ImGuiStyleVar_ItemSpacing, ITEM_SPACING);
  local bx, by = imgui.GetCursorScreenPos();
  for i, button in ipairs(buttons or {}) do
    if (i > 1) then
      imgui.SameLine();
      imgui.SetCursorScreenPos({bx, by});
    end
    if (not ctrlDown and not altDown and shiftDown and not winDown and i == key) then
      imgui.PushStyleColor(ImGuiCol_Button, HIGHLIGHT);
    end
    local clicked, remaining = image_button(button, PET_SIZE);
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
      imgui.TextColored(YELLOW, button.ability.Name[1]);
      if remaining > 0 then imgui.Text("Recast: " .. remaining .. "s (key: " .. (keys[i] or "none") .. ")"); end
      imgui.Separator();
      imgui.TextColored(ORANGE, button.ability.Description[1]);
      imgui.PopTextWrapPos();
      imgui.EndTooltip();
    end
    imgui.SameLine();
    bx, by = imgui.GetCursorScreenPos();
    if prefs.values.shortcuts or remaining > 0 then
    imgui.SetCursorScreenPos({bx - SHORTCUT_W - FRAME_PADDING_W * 2, by});
    local text = prefs.values.shortcuts and (keys[i] or "") or ""
    if remaining > 0 then
      if remaining >= 3600 then text = math.ceil(remaining/3600) .. 'h'
      elseif remaining >= 60 then text = math.ceil(remaining/60) .. 'm'
      else text = tostring(remaining) end
    end
    imgui.PushStyleVar(ImGuiStyleVar_WindowPadding, OFFSET_PADDING);
    imgui.PushStyleColor(ImGuiCol_ChildBg, CLEAR);
    -- draw a clear frame to shift contents down...  setting y pos causes parent to grow strangely
      imgui.BeginChild('shortcut' .. i .. 'offset', OFFSET_SIZE, false);
      imgui.PushStyleVar(ImGuiStyleVar_WindowPadding, SHORTCUT_PADDING);
      imgui.PushStyleVar(ImGuiStyleVar_ChildRounding, 3);
      imgui.PushStyleColor(ImGuiCol_ChildBg, SHORTCUT_BG);
      imgui.BeginChild('shortcut' .. i, SHORTCUT_SIZE, false);
        imgui.TextColored(YELLOW, text);
      imgui.EndChild();
      imgui.PopStyleColor();
      imgui.PopStyleVar();
      imgui.PopStyleVar();
    imgui.EndChild();
    imgui.PopStyleColor();
    imgui.PopStyleVar();
    end
  end
  local top,bottom = bounds();
  stack_top = math.min(stack_top, top); stack_bottom=math.max(stack_bottom,bottom);
  imgui.PopStyleVar();
  imgui.End();
  imgui.PopStyleVar(2);
end

function ui:RemoteBar(shiftDown)
  local s = duo:State()
  local main, sub = duo:Buttons(shiftDown)
  imgui.PushStyleVar(ImGuiStyleVar_FramePadding, MAIN_PADDING)
  imgui.PushStyleVar(ImGuiStyleVar_ItemSpacing, ITEM_SPACING)
  imgui.PushStyleVar(ImGuiStyleVar_WindowPadding, WINDOW_PADDING)
  place(X,stack_top,stack_bottom)
  begin_bar('smnbar_remote', bit.bor(FRAME_FLAGS, ImGuiWindowFlags_NoMove))
  local header=s and headers.Format(duo:Name(),s,prefs.values) or (duo.reason or 'Waiting for remote SMNBar')
  if prefs.values.headers then imgui.Text(header) end
  imgui.Indent(DRAG_W)
  imgui.Button('REMOTE', CONTROL_SIZE)
  if imgui.IsItemHovered() then
    imgui.BeginTooltip()
    if s and main then
      imgui.Text(header)
    else
      imgui.Text(duo.reason or 'Waiting for remote SMNBar')
    end
    imgui.EndTooltip()
  end
  local remote_mini_x = mini_x
  if not s or not main then
    imgui.SameLine(); imgui.Text(duo.reason or 'Waiting for remote SMNBar')
  else
    local first = true
    for _,b in ipairs(main) do
      if visible(b,s) then
        imgui.SameLine()
        if first then local cx = imgui.GetCursorScreenPos(); remote_mini_x = cx - WINDOW_PADDING[1]; first = false end
        if image_button(b, MAIN_SIZE, true, true, s) then duo:Click(b) end
      end
    end
  end
  imgui.Unindent(DRAG_W)
  local remote_top,remote_bottom = bounds()
  imgui.End(); imgui.PopStyleVar(3)
  if not s or not sub or #sub == 0 then return end
  imgui.PushStyleVar(ImGuiStyleVar_FramePadding, PET_PADDING)
  imgui.PushStyleVar(ImGuiStyleVar_ItemSpacing, ITEM_SPACING)
  imgui.PushStyleVar(ImGuiStyleVar_WindowPadding, WINDOW_PADDING)
  place(remote_mini_x,remote_top,remote_bottom)
  begin_bar('smnbar_remote_abilities', bit.bor(FRAME_FLAGS, ImGuiWindowFlags_NoMove))
      local bx,by=imgui.GetCursorScreenPos()
      for i,b in ipairs(sub) do
        if i>1 then imgui.SameLine(); imgui.SetCursorScreenPos({bx,by}) end
        local clicked,remaining=image_button(b,PET_SIZE,false,true)
        if clicked then duo:Click(b) end
        if imgui.IsItemHovered() and b.ability then
          imgui.BeginTooltip(); imgui.PushTextWrapPos(imgui.GetFontSize()*25)
          imgui.TextColored(YELLOW,b.ability.Name[1])
          if remaining>0 then imgui.Text('Recast: '..remaining..'s') end
          imgui.Text('Remote mouse action (native IPC)')
          imgui.Separator(); imgui.TextColored(ORANGE,b.ability.Description[1])
          imgui.PopTextWrapPos(); imgui.EndTooltip()
        end
        imgui.SameLine(); bx,by=imgui.GetCursorScreenPos(); if remaining>0 then
        imgui.SetCursorScreenPos({bx-SHORTCUT_W-FRAME_PADDING_W*2,by})
        local text=''
        if remaining>=3600 then text=math.ceil(remaining/3600)..'h'
        elseif remaining>=60 then text=math.ceil(remaining/60)..'m'
        elseif remaining>0 then text=tostring(remaining) end
        imgui.PushStyleVar(ImGuiStyleVar_WindowPadding,OFFSET_PADDING)
        imgui.PushStyleColor(ImGuiCol_ChildBg,CLEAR)
        imgui.BeginChild('remote_offset'..i,OFFSET_SIZE,false)
        imgui.PushStyleVar(ImGuiStyleVar_WindowPadding,SHORTCUT_PADDING)
        imgui.PushStyleVar(ImGuiStyleVar_ChildRounding,3)
        imgui.PushStyleColor(ImGuiCol_ChildBg,SHORTCUT_BG)
        imgui.BeginChild('remote_timer'..i,SHORTCUT_SIZE,false)
        imgui.TextColored(YELLOW,text)
        imgui.EndChild(); imgui.PopStyleColor(); imgui.PopStyleVar(2)
        imgui.EndChild(); imgui.PopStyleColor(); imgui.PopStyleVar()
        end
      end
  imgui.End(); imgui.PopStyleVar(3)
end

function ui:Load()
  textures:Load();
end
function ui:Unload()
  textures:Unload();
end

return ui;
