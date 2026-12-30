-- SMNBar
-- Original author: Yarbles - Asura (ddumont), 2020.
-- Modified by Lunez (zhalls) for SMNBar v4.x, 2026.
-- This file has been modified from the original source.
-- SPDX-License-Identifier: Apache-2.0

addon.author = 'Lunez; Yarbles - Asura';
addon.name = 'smnbar';
addon.version = '4.4.2.3';
addon.desc = 'A modernized Summoner hotbar for Final Fantasy XI, powered by VanaCore.';
require 'common';
local ui = require 'ui';
local textures = require 'textures';
local actions = require 'actions';
local duo = require 'duo';
local prefs = require 'preferences';
local target_sync = require 'target_sync';
local ipc = require 'ipc';
local imgui = require 'imgui';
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
local function apply_multibox(enabled)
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
ashita.events.register('load','smnbar_load',function()
  target_sync:Reset(); actions:Start(); ui:Load(); multibox_active=nil; apply_multibox(false)
  prefs:Start(function(mode)
  local enabled = mode == 'local'
  if duo.enabled == enabled then return true end
  if not duo:Toggle() then return false end
  cancelArmed()
  return true
end,apply_multibox); prefs:Update(actions:State()) end)
ashita.events.register('d3d_present','smnbar_present',function()
  local ok, io, focused = context()
  if not ok then if next(armed) then armed = {} end; keyDown = nil end
  if not focused and next(held) then held = {} end
  local c,a,s,w = mods(io)
  local state = actions:State()
  prefs:Update(state)
  prefs:Draw(imgui, target_sync)
  target_sync:Update(prefs.values, state, prefs.values.targetsync and actions:Busy())
  if multibox_active then ipc:Update(); duo:Update() end
  if ui:MainBar(c,a,s,w,keyDown) then cancelArmed() end
  ui:PetBar(c,a,s,w,keyDown); ui:JaBar(c,a,s,w,keyDown)
  if multibox_active and duo.enabled then ui:RemoteBar(s) end
end)
ashita.events.register('key_data','smnbar_key_data',function(e)
  local k, down = e.key,e.down
  local ok, io, focused = context()
  if not focused then held = {}; cancelArmed(); return false end
  if k == 0x01 and down then actions:CancelSelection() end
  if not ok then cancelArmed() end
  local before = shiftHeld()
  local was = held[k]; held[k] = down and true or nil
  if before ~= shiftHeld() then cancelArmed() end
  local index = k == 0x29 and 1 or (k > 1 and k < 14 and k or nil)
  if not index then return false end
  local c,a,s,w = mods(io)
  if down then
    if not was and ok and not c and not a and not w then armed[k] = s and 'ja' or 'pet'; keyDown = index end
  else
    local mode = armed[k]; armed[k] = nil; keyDown = nil
    if was and ok and not c and not a and not w and mode == (s and 'ja' or 'pet') then
      local buttons = s and textures:JaButtons() or textures:PetButtons()
      local b = buttons and buttons[index]; if b and b.action then b.action() end
    end
  end
  return false
end)
ashita.events.register('unload','smnbar_unload',function() target_sync:Reset(); prefs:Stop(); ipc:Stop(); duo:Stop(); actions:Stop(); ui:Unload() end)
