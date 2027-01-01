-- Avatar+
-- Original author: Yarbles - Asura (ddumont), 2020.
-- Modified by Lunez (zhalls) for SMNBar v4.x and Avatar+ v5.x, 2026.
-- This file has been modified from the original source.
-- SPDX-License-Identifier: Apache-2.0

local actions = require 'actions';
local ffi = require 'ffi';
local textures = {};
local device
-- Same VanaCore-provided D3DX interface used by its native drawing module.
pcall(ffi.cdef, 'long __stdcall D3DXCreateTextureFromFileA(void* device, const char* file, void** texture);')

local buttons = require 'buttons';
local spirit_buttons = require 'spirit_buttons';
local ja_buttons = require 'ja_buttons';

local cache = {}
local last_revision = -1
local last_pet_name
local pet_buttons = nil; -- updated on pet change

local function load_texture(name, size)
  local path = string.format('%s/%s/%s.png', addon.path, size, name):gsub("[%?']", '_');
  if cache[path] ~= nil then return cache[path] and cache[path][0] or nil end
  if not device then
    local ok, value = pcall(function() return vana.ashita.object('device') end)
    if ok and value ~= nil and value ~= 0 then device = value end
  end
  if not device then return nil end
  local holder = ffi.new('void*[1]')
  local ok, hr = pcall(function()
    return ffi.C.D3DXCreateTextureFromFileA(ffi.cast('void*', device), path, holder)
  end)
  if not ok or hr ~= 0 or holder[0] == nil then
    print('[Avatar+] Texture load failed: '..path..' ('..tostring(hr)..')')
    cache[path] = false; return nil
  end
  cache[path] = holder
  return holder[0]
end

local loaded = false
function textures:Load()
  if loaded then return end
  loaded = true
  for _, textures in ipairs({ buttons, spirit_buttons, ja_buttons }) do
    for _, texture in ipairs(textures) do
      if (textures == ja_buttons) then
        texture.texture = load_texture(texture.command, 48);
        local action, ability, resource = actions:GetJaAction(texture.command, texture.target);
        texture.action = action;
        texture.ability = ability;
        texture.resource = resource;
      else
        texture.texture = load_texture(texture.name, 64);
        texture.action, texture.resource = actions:Get(texture.name);
      end
      if (texture.texture) then
        texture.ptr = tonumber(ffi.cast('uintptr_t', texture.texture));
      end

      for _, command in ipairs(texture.commands or {}) do
        if (command.command) then
          command.texture = load_texture(command.command, 48);
          if (command.texture ~= nil) then
            command.ptr = tonumber(ffi.cast('uintptr_t', command.texture));
          end
        end
      end
    end
  end
end

function textures:Unload()
  pet_buttons = nil; last_revision = -1; last_pet_name = nil
  for _, textures in ipairs({ buttons, spirit_buttons, ja_buttons }) do
    for _, texture in ipairs(textures) do
      texture.texture = nil;
      texture.ptr = nil;
      texture.action = nil;

      for _, command in ipairs(texture.commands or {}) do
        if (command.texture ~= nil) then
          command.texture = nil;
        end
        command.ptr = nil;
        command.action = nil;
      end
    end
  end
  -- Clear borrowers before releasing the single owned reference per path.
  for path, holder in pairs(cache) do
    if holder and holder[0] ~= nil then
      local ok, err = pcall(function()
        local vtable = ffi.cast('void***', holder[0])[0]
        ffi.cast('unsigned long (__stdcall *)(void*)', vtable[2])(holder[0])
      end)
      holder[0] = nil
      if not ok then print('[Avatar+] Texture release failed: '..path..' ('..tostring(err)..')') end
    end
  end
  cache = {}; device = nil; loaded = false
end

function textures:Buttons()
  return buttons;
end

function textures:SpiritButtons()
  return spirit_buttons;
end

function textures:JaButtons()
  return ja_buttons;
end

function textures:PetButtons()
  local state = actions:State();
  local pet = state and state.pet and state.pet.name;
  local lastpet = last_pet_name; last_pet_name = pet;
  if pet == nil then
    pet_buttons = nil;
    return pet_buttons;
  end
  if pet_buttons and pet == lastpet and last_revision == actions.revision then return pet_buttons end
  last_revision = actions.revision -- use the table we generated last time to save time

  -- assemble new table of actions for the current pet and save it off for next render
  pet_buttons = {};
  local commands = nil;
  local spirit = pet:lower():gsub('%s+', ''):match('(.+)spirit');
  if (spirit) then
    pet = spirit .. ' spirit' -- normalize the spirit name for matching
  end

  for _, button in ipairs(spirit == nil and buttons or spirit_buttons) do
    if (button.name == pet:lower()) then
      commands = button.commands;
      break;
    end
  end
  if (commands == nil) then
    for _, button in ipairs(spirit_buttons) do
      if (button.name == pet:lower()) then
        commands = button.commands;
        break;
      end
    end
  end

  commands = commands or {};
  for i, command in ipairs(commands) do
    local action, ability, resource = actions:GetPetAction(command.command, command.ranks, command.target);
    if (action ~= nil) then
      command.action = action;
      command.ability = ability;
      command.resource = resource;
      table.insert(pet_buttons, command);
    end
  end
  return pet_buttons
end

function textures:PetDefinitions(name)
  local normalized = (name or ''):lower():gsub('%s+', '')
  for _, list in ipairs({buttons, spirit_buttons}) do
    for _, b in ipairs(list) do
      if b.name:lower():gsub('%s+', '') == normalized then return b.commands or {} end
    end
  end
  return {}
end
return textures;
