-- Avatar+
-- Original author: Yarbles - Asura (ddumont), 2020.
-- Modified by Lunez (zhalls) for SMNBar v4.x and Avatar+ v5.x, 2026.
-- This file has been modified from the original source.
-- SPDX-License-Identifier: Apache-2.0

addon.author = 'Lunez (zhalls)';
addon.name = 'avatarplus';
addon.version = '5.0.0.1'; -- Stable release.
addon.desc = 'A native VanaCore addon for Summoner management, multibox coordination and avatar control in Final Fantasy XI.';
local ui = require 'ui';
local textures = require 'textures';
local actions = require 'actions';
local duo = require 'duo';
local prefs = require 'preferences';
local target_sync = require 'target_sync';
local ipc = require 'ipc';
local imgui = vana.imgui;
local typography = require 'typography';
local theme = require 'theme';
local perf = require 'performance';
local held, armed = {}, {}
local keyDown
local function context()
  local _, chat = vana.chat.input()
  local io = vana.imgui.GetIO()
  local focused = vana.system.focused()
  return focused and not chat and not io.WantCaptureKeyboard and not io.WantTextInput, io, focused
end
local function shiftHeld()
  return held[0x2A] or held[0x36] or false
end
local function mods(io)
  return io.KeyCtrl, io.KeyAlt, shiftHeld(), io.KeySuper or held[0xDB] or held[0xDC] or false
end
local function cancelArmed()
  armed = {}; keyDown = nil
end
local multibox_active
local active, owner, resume_local, loaded_ui = false, nil, false, false
local function identity()
  local ok, id, zone, job = pcall(vana.game.self)
  if ok then return id, zone, job end
end
local function apply_multibox(enabled)
  if not active then return end
  if multibox_active == enabled then return end
  multibox_active = enabled
  cancelArmed()
  actions:SetMultibox(enabled)
  ipc:Stop(); duo:Stop()
  if enabled then
    duo:Start()
    ipc:Start({msa=function(d,p) return actions:ReceiveMSA(d,p) end, duo=function(d,p) return duo:ReceiveAction(d,p) end, data=function(d,p) duo:ReceiveData(d,p) end})
  end
end
local function suspend()
  if not active then return end
  resume_local = duo.enabled == true
  active = false; prefs.dormant=true
  held = {}; cancelArmed()
  target_sync:Reset(); ipc:Stop(); duo:Stop(); actions:Stop()
  multibox_active=nil
  prefs:Save()
end
local function reconcile()
  local id, zone, job = identity()
  local valid = type(id)=='number' and id>0 and not vana.game.zoning()
  if active and (not valid or job~=15 or owner~=id) then suspend() end
  if valid then
    if owner~=id then owner=id; resume_local=false end
    local mark = perf:Begin()
    prefs:UpdateIdentity(id)
    perf:Finish("preferences", mark)
    if job==15 and not active then
      if not loaded_ui then ui:Load(); loaded_ui=true end
      actions:Start(true); active=true; prefs.dormant=false; multibox_active=nil
      apply_multibox(prefs.values.multibox)
      if resume_local and multibox_active then duo:Toggle() end
      resume_local=false
    end
  end
  return active
end
local function load()
  active=false; prefs.dormant=true; owner=nil; resume_local=false; loaded_ui=false
  held = {}; cancelArmed()
  target_sync:Reset(); multibox_active=nil
  prefs:Start(function(mode)
    if not reconcile() then return false, 'Avatar+ is dormant (main job must be SMN).' end
    local enabled = mode == 'local'
    if not prefs.values.multibox then
      if actions:Busy() then return false end
      prefs:Set('multibox',true)
    end
    if duo.enabled == enabled then return true end
    if not duo:Toggle() then return false end
    cancelArmed()
    return true
  end, function(enabled)
    if not enabled then resume_local=false end
    apply_multibox(enabled)
  end)
  reconcile()
end
local function present()
  local total = perf:Begin()
  if not reconcile() then
    if prefs.open then
      typography:Prepare(prefs.values)
      prefs:Draw(imgui, target_sync)
    end
    perf:Finish("present", total)
    return
  end
  local mark = perf:Begin()
  actions:Update()
  perf:Finish("actions_update", mark)
  mark = perf:Begin()
  local ok, io, focused = context()
  if not ok then if next(armed) then armed = {} end; keyDown = nil end
  if not focused and next(held) then held = {} end
  local c,a,s,w = mods(io)
  local state = actions:State()
  perf:Finish("context_state", mark)
  mark = perf:Begin()
  typography:Prepare(prefs.values)
  perf:Finish("typography", mark)
  mark = perf:Begin()
  prefs:Draw(imgui, target_sync)
  perf:Finish("settings", mark)
  mark = perf:Begin()
  target_sync:Update(prefs.values, state, prefs.values.targetsync and actions:Busy())
  perf:Finish("target_sync", mark)
  if multibox_active then
    mark = perf:Begin(); ipc:Update(); duo:Update(); perf:Finish("ipc_duo", mark)
  end
  mark = perf:Begin()
  local theme_colors, theme_styles = theme:PushHotbars(imgui,prefs.values.theme,prefs.values,prefs.revision)
  perf:Finish("theme", mark)
  mark = perf:Begin()
  if ui:MainBar(c,a,s,w,keyDown) then cancelArmed() end
  perf:Finish("main_bar", mark)
  mark = perf:Begin(); ui:PetBar(c,a,s,w,keyDown); perf:Finish("pet_bar", mark)
  mark = perf:Begin(); ui:JaBar(c,a,s,w,keyDown); perf:Finish("ja_bar", mark)
  if multibox_active and duo.enabled then
    mark = perf:Begin(); ui:RemoteBar(s); perf:Finish("remote_bar", mark)
  end
  mark = perf:Begin()
  theme:PopHotbars(imgui,theme_colors,theme_styles)
  perf:Finish("theme", mark)
  perf:Finish("present", total)
end
-- Windows key messages: translate scan code to the existing physical hotbar
-- indices. Extended keys are distinct from the number row and modifiers.
local function key(wparam, lparam, blocked)
  if not active then return false end
  local down = bit.band(lparam, 0x80000000) == 0
  local repeated = down and bit.band(lparam, 0x40000000) ~= 0
  local k = bit.band(bit.rshift(lparam, 16), 0xFF)
  if bit.band(lparam, 0x01000000) ~= 0 then k = k + 0x80 end
  local ok, io, focused = context()
  if not focused then held = {}; cancelArmed(); return false end
  if k == 0x01 and down and not blocked then actions:CancelSelection() end
  if not ok or blocked then cancelArmed() end
  local before = shiftHeld()
  local was = held[k]; held[k] = down and true or nil
  if before ~= shiftHeld() then cancelArmed() end
  if down and (k == 0x1D or k == 0x9D or k == 0x38 or k == 0xB8 or k == 0xDB or k == 0xDC) then cancelArmed() end
  local index = k == 0x29 and 1 or (k > 1 and k < 14 and k or nil)
  if not index then return false end
  local c,a,s,w = mods(io)
  if down then
    if not was and not repeated and ok and not blocked and not c and not a and not w then armed[k] = s and 'ja' or 'pet'; keyDown = index end
  else
    local mode = armed[k]; armed[k] = nil; keyDown = nil
    if was and ok and not blocked and not c and not a and not w and mode == (s and 'ja' or 'pet') then
      local buttons = s and textures:JaButtons() or textures:PetButtons()
      local b = buttons and buttons[index]; if b and b.action then b.action() end
    end
  end
  -- Preserve NAT04 behavior: hotkeys observe input, never consume it.
  return false
end
vana.on('load', function()
  load()
  -- Job transitions are handled before controller processing and rendering.
  vana.on('present', present, 'avatarplus_present')
  vana.on('key', key, 'avatarplus_key')
  vana.on('job_change', function(e) if not e or e.job~=15 then suspend() end end, 'avatarplus_job')
  vana.on('logout', suspend, 'avatarplus_job')
  vana.on('zone_out', suspend, 'avatarplus_job')
end, 'avatarplus_load')
vana.on('unload', function()
  vana.off('key', 'avatarplus_key')
  for _,event in ipairs({'job_change','logout','zone_out'}) do vana.off(event,'avatarplus_job') end
  suspend()
  vana.off('present', 'avatarplus_present')
  held = {}; cancelArmed(); perf.active=false
  target_sync:Reset(); prefs:Stop(); ipc:Stop(); duo:Stop(); actions:Stop(); if loaded_ui then ui:Unload(); loaded_ui=false end
  if not typography:Cleanup() then print("[Avatar+] Font cleanup deferred to host; atlas unavailable or unsafe.") end
end, 'avatarplus_unload')
