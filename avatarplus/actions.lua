-- Avatar+
-- Original author: Yarbles - Asura (ddumont), 2020.
-- Modified by Lunez (zhalls) for SMNBar v4.x and Avatar+ v5.x, 2026.
-- This file has been modified from the original source.
-- SPDX-License-Identifier: Apache-2.0

-- Native state and single-flight action controller. Rendering uses native VanaCore ImGui.
local ffi = require 'ffi'
local I = require 'ipc'
local perf = require 'performance'
local A = { revision = 0 }
local state, pending, dirty, next_read, lock = nil, nil, true, 0, 0
local active, registered = false, {}
local independent_mode = false
local multibox = true
local KEY = 'avatarplus_v5_action'
local resources = { abilities = {}, spells = {} }
local numerals = { '', ' ii', ' iii', ' iv', ' v', ' vi' }
local function now() return vana.time.clock() end
local function bitset(s, i)
  local b = type(s) == 'string' and s:byte(math.floor(i / 8) + 1)
  return b and math.floor(b / 2^(i % 8)) % 2 == 1 or false
end
local function resource(kind, name)
  local key = name:lower()
  local cache = resources[kind]
  if cache[key] == nil then
    local id = vana.gamedata.find(kind, name)
    local r = id and vana.gamedata[kind][id]
    if r then
      local entry = { id = id, recast = r.recast_id, name = name, kind = kind }
      if kind == 'abilities' then
        -- Use the same native record for action identity and tooltip metadata.
        -- Keep the configured command spelling for dispatch; missing tooltip
        -- fields must not disable a valid native ability.
        entry.metadata = {
          name = type(r.name) == 'string' and r.name ~= '' and r.name or name,
          description = type(r.description) == 'string' and r.description or '',
        }
      end
      cache[key] = entry
    else
      cache[key] = false
    end
  end
  return cache[key] or nil
end
local function refresh(force)
  if not active then return nil end
  local t = now()
  if not force and not dirty and t < next_read then return state end
  local old = state
  local ok, s = pcall(function()
    local id, zone = vana.game.self()
    return { id = id, zone = zone, pet = vana.game.pet(), abilities = vana.game.abilities(),
      spells = vana.game.spells(), recasts = vana.game.recasts(), zoning = vana.game.zoning() }
  end)
  state = ok and s or nil
  if not old or not state or old.abilities ~= state.abilities or
    (old.pet and old.pet.id) ~= (state.pet and state.pet.id) then A.revision = A.revision + 1 end
  dirty, next_read = false, t + 0.15
  return state
end
local function raw(s, r)
  if not s or not r or not s.recasts then return nil end
  local tab = s.recasts[r.kind]
  if type(tab) ~= 'table' then return nil end
  local index = r.kind == 'spells' and r.id or r.recast
  if index == nil then return nil end
  return tab[index] or tab[tostring(index)] or 0
end
local function available(s, r)
  if not s or not r then return false end
  return bitset(s[r.kind], r.id + (r.kind == 'abilities' and 512 or 0))
end
local function normalize(s) return (s or ''):lower():gsub('[^a-z0-9]', '') end
-- Static allowlists derived from the existing palettes; no remote state polling.
local summons, spirits, pet_defs, ja_defs = {}, {}, {}, {}
local pairs_by_pet = require('msa_pairs')
local universal = { assault = '<t>', retreat = '<me>', release = '<me>' }
for _, list in ipairs({require('buttons'), require('spirit_buttons')}) do
  for _, b in ipairs(list) do
    local pet = normalize(b.name)
    summons[pet] = b.name
    pet_defs[pet] = {}
    for _, c in ipairs(b.commands or {}) do pet_defs[pet][normalize(c.command)] = c end
  end
end
for _, b in ipairs(require('spirit_buttons')) do spirits[normalize(b.name)] = true end
for _, b in ipairs(require('ja_buttons')) do ja_defs[normalize(b.command)] = b end
local function is_spirit(s) return s and s.pet and spirits[normalize(s.pet.name)] end
local function actual_target(r, target)
  if r and (r.name:lower() == 'healing ruby ii' or r.name:lower() == 'whispering wind') then return '<me>' end
  return target
end
local function interactive(target) return target == '<stpc>' end
local function remote_route(route) return route == 'remote' or route == 'msa_remote' end
local function quiet(route) return route == 'msa_remote' end
local function valid(s, r)
  return s and s.id and s.id ~= 0 and not s.zoning and available(s, r) and raw(s, r) == 0
end
local function submit(r, prefix, target, pet_required, follow, route, dispatch)
  route = route or "local"
  local s = refresh(true)
  if not active or pending or now() < lock or not valid(s, r) or (pet_required and not s.pet) then return false end
  target = actual_target(r, target)
  local t = now()
  pending = { dispatch = dispatch, r = r, time = t, pet = s.pet and s.pet.id, player = s.id, zone = s.zone,
    target = target, follow = follow, route = route, release = r.name:lower() == 'release',
    summon = prefix == '/ma', bp = r.recast == 173 or r.recast == 174,
    deadline = t + (interactive(target) and 30 or 10) }
  local ok, err = pcall(function()
    -- All game commands are now local to the executing controller.
    vana.chat.run(prefix .. ' "' .. r.name .. '" ' .. target, 1, true)
  end)
  if not ok then pending = nil; if not quiet(route) then print('[Avatar+] Command failed: ' .. tostring(err)) end; return false end
  return true
end
local function finish(delay)
  pending = nil; lock = math.max(lock, now() + (delay or 1.1)); dirty = true
end
local function summon(r, route)
  local s = refresh(true)
  if not active or pending or now() < lock or not valid(s, r) then return false end
  if s.pet then
    if normalize(s.pet.name) == normalize(r.name) then return false end
    local release = resource('abilities', 'release')
    return submit(release, '/pet', '<me>', true, r, route)
  end
  return submit(r, '/ma', r.name:lower() == 'atomos' and '<t>' or '<me>', false, nil, route)
end
-- One structured intent per ready peer; the local action never depends on IPC.
local function share(s, kind, name, pet, target_id)
  if not multibox then return false end
  local ok, count = pcall(function()
    return I:BroadcastAction('msa', {kind=kind,name=normalize(name),pet=pet,target_id=target_id or 0})
  end)
  return ok and count > 0
end
local function shared_summon(r)
  if independent_mode or not multibox then return summon(r) end
  local s = refresh(true)
  local _, chat = vana.chat.input()
  if not active or pending or now() < lock or chat or not vana.system.focused() or not valid(s,r) then return false end
  if s.pet and normalize(s.pet.name) == normalize(r.name) then
    -- Already correct locally: permit an explicit resync of the peer without
    -- releasing the local pet. Preserve normal local readiness gating.
    lock = now() + 1.1
  elseif not summon(r, 'local') then return false end
  share(s, 'summon', r.name)
  return true
end
local function input_safe()
  local _, chat = vana.chat.input()
  return not chat and vana.system.focused()
end
local function shared_pet(r, target, expected_pet, name)
  local s = refresh(true)
  if not s or not s.pet or s.pet.id ~= expected_pet then return false end
  target = actual_target(r, target)
  if independent_mode or not multibox then return submit(r, '/pet', target, true) end
  if not input_safe() then return false end
  local pet = normalize(s.pet.name)
  local key = normalize(name)
  local definitions = pet_defs[pet]
  if not definitions or not definitions[key] then return false end
  local mapped = (pairs_by_pet[pet] or {})[key] or key
  -- Healing Ruby I and II have different targeting semantics. Never substitute
  -- one for the other across clients; other ranked buttons resolve independently.
  if key == 'healingruby' then mapped = normalize(r.name) end
  local dispatch = { sender = s.id, pet = pet, name = mapped }
  if interactive(target) then
    return submit(r, '/pet', target, true, nil, 'local', dispatch)
  end
  if not submit(r, '/pet', target, true) then return false end
  share(s, 'pet', mapped, pet, 0)
  return true
end
local function ja_allowed(s, name)
  if name == 'elementalsiphon' then return is_spirit(s) end
  if name == 'manacede' then return s and s.pet ~= nil end
  return true
end
local function shared_ja(r, target)
  if not r then return false end
  if independent_mode or not multibox then return submit(r, '/ja', target, false) end
  local s = refresh(true)
  if not s or not input_safe() or not ja_allowed(s, normalize(r.name)) then return false end
  if not submit(r, '/ja', target, false) then return false end
  share(s, 'ja', r.name)
  return true
end
local function explicit_target(id)
  if not id or id <= 0 or id > 0xFFFFFFFF then return nil end
  local ok, entity = pcall(vana.game.entity_by_id, id)
  if not ok or not entity or entity.id ~= id or type(entity.name) ~= 'string' then return nil end
  -- Only ordinary character names are allowed in the generated game command.
  if not entity.name:match('^[A-Za-z][A-Za-z]+$') or #entity.name > 32 then return nil end
  return entity.name
end
function A:ReceiveMSA(intent, peer)
  local sender = peer.id
  local kind, name, pet, target_id = intent.kind, intent.name, intent.pet, intent.target_id
  if not active or not multibox or type(name) ~= 'string' or #name > 64 or not name:match('^[a-z0-9]+$') then return false end
  if type(target_id) ~= 'number' or target_id < 0 or target_id > 0xFFFFFFFF or target_id ~= math.floor(target_id) then return false end
  local s = refresh(true)
  local _, chat = vana.chat.input()
  if not s or not s.id or s.id == 0 or s.id == sender or s.zoning or chat then return false end
  if kind == 'summon' and summons[name] and target_id == 0 then
    return summon(resource('spells', summons[name]), 'msa_remote')
  elseif kind == 'ja' and ja_defs[name] and ja_allowed(s, name) and target_id == 0 then
    local b = ja_defs[name]
    return submit(resource('abilities', b.command), '/ja', b.target, false, nil, 'msa_remote')
  elseif kind == 'pet' and s.pet and type(pet) == 'string' and pet_defs[pet] then
    if universal[name] then
      if target_id == 0 then return submit(resource('abilities', name), '/pet', universal[name], true, nil, 'msa_remote') end
      return false
    end
    if normalize(s.pet.name) ~= pet then return false end
    local defs = pet_defs[pet]
    local b = defs and defs[name == 'healingrubyii' and 'healingruby' or name]
    if not b then return false end
    local r
    if name == 'healingruby' or name == 'healingrubyii' then
      r = resource('abilities', name == 'healingrubyii' and 'healing ruby ii' or 'healing ruby')
    else
      r = A:Resolve('pet', b.command, b.ranks, s)
    end
    if not r then return false end
    local target = actual_target(r, b.target)
    if interactive(target) then
      target = explicit_target(target_id)
      if not target then return false end
    elseif target_id ~= 0 then return false end
    return submit(r, '/pet', target, true, nil, 'msa_remote')
  end
  return false
end
local function readbits(data, start, count)
  if type(data) ~= 'string' or #data * 8 < start + count then return nil end
  if count == 0 then return 0 end
  -- Assemble only the covering bytes, little-endian. The largest
  -- field is 32 bits (at most five bytes, exactly representable in Lua).
  local first = math.floor(start / 8) + 1
  local last = math.floor((start + count - 1) / 8) + 1
  local n = 0
  for i = last, first, -1 do
    n = n * 256 + data:byte(i)
  end
  return math.floor(n / 2^(start % 8)) % 2^count
end
local function packet_data(e)
  if type(e.data) == 'string' then return e.data end
  if e.data_raw ~= nil and type(e.size) == 'number' and e.size > 0 then
    local ok, data = pcall(ffi.string, e.data_raw, math.min(e.size, 96))
    if ok then return data end
  end
end
local function outgoing(e)
  local p = pending
  if not active or not p or e.id ~= 0x01A or e.blocked then return end
  local d = packet_data(e)
  local param = readbits(d, 96, 16)
  if param == p.r.id then
    local selecting = interactive(p.target)
    if selecting and (p.sent or readbits(d,80,16) ~= 9) then return end
    local target_id = readbits(d,32,32)
    if selecting and (not target_id or target_id == 0) then return end
    p.sent = now()
    p.sent_target = target_id
    p.deadline = p.sent + 10
    local dispatch = p.dispatch
    p.dispatch = nil -- consume BEFORE sending; never rebroadcast incoming intents
    if dispatch and multibox and not independent_mode and target_id then
      local id, zone = vana.game.self()
      if id == p.player and zone == p.zone and not vana.game.zoning() then
        share({id = dispatch.sender}, 'pet', dispatch.name, dispatch.pet, target_id)
      end
    end
  end
end
local function incoming(e)
  if not active then return end
  if e.id == 0x068 or e.id == 0x0AC then dirty = true end
  if e.id ~= 0x028 and e.id ~= 0x029 then return end
  local p = pending
  if e.id == 0x029 and (not p or not p.sent or p.ack or p.complete) then return end
  local d = packet_data(e)
  if not d then return end
  if e.id == 0x028 then
    local actor = readbits(d,40,32)
    if state and (actor == state.id or (state.pet and actor == state.pet.id)) then dirty = true end
    if not p or (actor ~= p.player and (not p.bp or actor ~= p.pet)) then return end
    local cat, param = readbits(d,82,4), readbits(d,86,16)
    if actor == p.player and param == p.r.id and ((not p.summon and cat == 6) or (p.summon and cat == 4)) then p.ack = now() end
    if p.bp and actor == p.pet and cat == 13 and param == p.r.id then p.complete = now() end
  elseif e.id == 0x029 then
    -- Only the tested cooldown rejection, addressed to the local player.
    local actor, target, message = readbits(d,32,32), readbits(d,64,32), readbits(d,192,16)
    if p and p.sent and now() - p.sent < 2 and actor == p.player and (target == p.player or target == p.sent_target) and message and (message % 32768 == 88 or message % 32768 == 202) then
      if not p.ack and not p.complete then p.rejected = true end
    end
  end
end
function A:Update()
  if not active then return end
  local s = refresh(false)
  local p = pending
  if not p then return end
  local t = now()
  if not s or s.zoning or s.id ~= p.player or s.zone ~= p.zone then pending = nil; lock = t + 1.1; return end
  if p.rejected then if not quiet(p.route) then print("[Avatar+] Action rejected: " .. p.r.name) end; finish(1.1); return end
  if not p.sent and interactive(p.target) then
    local target = vana.game.target()
    if target and (target.sub_active or target.is_sub_target) then
      p.select_seen = true
      p.selection_closed = nil
      p.deadline = t + 10
    elseif p.select_seen then
      p.selection_closed = p.selection_closed or t
      if t - p.selection_closed >= 0.15 and not p.ack then pending = nil; dirty = true; return end
    end
  end
  if t >= p.deadline then
    if interactive(p.target) and not p.sent then pending = nil; dirty = true; return end
    if not quiet(p.route) then print('[Avatar+] Action timed out: ' .. p.r.name .. ' (no retry)') end
    finish(1.1); return
  end
  if p.release then
    if s.pet and s.pet.id ~= p.pet then finish(1.1); return end
    if not s.pet then
      if p.follow then
        -- Keep original minimum release delay; require confirmed removal and revalidate.
        if t - (p.sent or p.time) >= 2 then
          local r = p.follow; pending = nil
          local _, chat = vana.chat.input()
          if (p.ack or (raw(s,p.r) or 0) > 0) and (remote_route(p.route) or vana.system.focused()) and not chat then summon(r, p.route)
          else lock = t + 1.1 end
        end
      else finish(1.1) end
    end
  elseif p.summon then
    if s.pet then finish(3.1)
    elseif p.r.name:lower() == 'atomos' and p.ack then finish(3.1) end
  elseif p.bp then
    if not s.pet or s.pet.id ~= p.pet then finish(1.1)
    elseif p.complete then finish(1.1)
    elseif raw(s,p.r) and raw(s,p.r) > 0 then
      p.recast_seen = p.recast_seen or t
      if t - p.recast_seen >= 2.5 then finish(1.1) end
    end
  elseif p.ack or (raw(s,p.r) or 0) > 0 then finish(1.1) end
end
function A:Start(managed_present)
  active = true; dirty = true; pending = nil; lock = 0; independent_mode = false; multibox = true
  for name, fn in pairs({packet_in = incoming, packet_out = outgoing, present = function()
    if not perf.active then A:Update(); return end
    local mark = perf:Begin(); A:Update(); perf:Finish("actions_update", mark)
  end}) do
    if name ~= 'present' or not managed_present then
      vana.on(name, fn, KEY); registered[#registered+1] = name
    end
  end
end
function A:Stop()
  active = false; pending = nil; state = nil; dirty = true; lock = 0; A.revision = A.revision + 1
  for _, name in ipairs(registered) do pcall(vana.off, name, KEY) end
  registered = {}
end
function A:State() if active then return refresh(false) end end
-- Presentation-only ownership query; never uses action readiness as ownership.
function A:Learned(r, s)
  return available(s, r)
end
function A:Status(r)
  local s = refresh(false)
  local v = raw(s,r)
  local ready = active and valid(s,r) and not pending and now() >= lock
  if r and r.kind == 'spells' and s and s.pet then
    if normalize(s.pet.name) == normalize(r.name) then
      if independent_mode or not multibox then ready = false end
    elseif not valid(s, resource('abilities','release')) then ready = false end
  end
  return ready and true or false, v and math.ceil(v/60) or 0
end
function A:Get(name)
  local r = resource('spells', name)
  return function() return shared_summon(r) end, r
end
function A:GetPetAction(name, ranks, target)
  local s = refresh(false)
  for rank = ranks, 1, -1 do
    local n = name .. numerals[rank]
    local r = resource('abilities',n)
    local ability = r and r.metadata
    if ability and available(s,r) then
      local pet = s.pet and s.pet.id
      return function()
        return shared_pet(r, target, pet, name)
      end, ability, r
    end
  end
end
function A:GetJaAction(name,target)
  local r = resource('abilities',name)
  local ability = r and r.metadata
  if ability then return function() return shared_ja(r,target) end, ability, r end
end
-- DUO reuses the local controller on the receiving client. Routing is pinned
-- through release/summon chains; an IPC status snapshot never submits actions.
-- Existing keyboard hook calls this for ESC only; mouse cancellation uses the
-- existing pending-selection update. No new polling loop or event subscription.
function A:CancelSelection()
  local p = pending
  if not p or p.sent or not interactive(p.target) then return false end
  pending = nil; dirty = true; return true
end
function A:Complement(name)
  if independent_mode or not multibox then return nil end
  local s = refresh(false)
  local pet = s and s.pet and normalize(s.pet.name)
  local key = pet and (pairs_by_pet[pet] or {})[normalize(name)]
  local b = key and pet_defs[pet][key]
  return b and b.command or nil
end
function A:SetIndependent(enabled) independent_mode = enabled and true or false end
function A:SetMultibox(enabled)
  multibox = enabled == true
  if not multibox and pending then pending.dispatch = nil end
end
function A:Busy() return pending ~= nil or now() < lock end
function A:Snapshot()
  local s = refresh(true)
  if not active or not s or s.zoning or not s.id or s.id == 0 or
     type(s.abilities) ~= 'string' or type(s.spells) ~= 'string' or
     type(s.recasts) ~= 'table' or type(s.recasts.abilities) ~= 'table' or
     type(s.recasts.spells) ~= 'table' then return nil end
  return s, self:Busy()
end
function A:Resolve(kind, name, ranks, s)
  if kind == 'summon' then return resource('spells', name) end
  for rank = ranks or 1, 1, -1 do
    local n = name .. numerals[rank]
    local r = resource('abilities', n)
    local ability = r and r.metadata
    if r and ability and (kind == 'ja' or available(s,r)) then return r, ability end
  end
end
function A:RemoteStatus(s, r)
  local v = raw(s,r)
  local ready = valid(s,r) and not s.busy
  if r and r.kind == 'spells' and s and s.pet then
    if normalize(s.pet.name) == normalize(r.name) or not valid(s,resource('abilities','release')) then ready = false end
  end
  return ready and true or false, v and math.ceil(v/60) or 0
end
function A:RemoteExecute(kind, name, ranks, target, expected_pet, expected_id, expected_zone, expected_resource)
  if not multibox then return false end
  local s = refresh(true)
  local _, chat = vana.chat.input()
  if not s or s.id ~= expected_id or s.zone ~= expected_zone or chat or
     (s.pet and s.pet.id or 0) ~= expected_pet then return false end
  local r = self:Resolve(kind,name,ranks,s)
  if not r or r.id ~= expected_resource then return false end
  if kind == 'summon' then return summon(r,'remote') end
  return submit(r, kind == 'pet' and '/pet' or '/ja', target, kind == 'pet', nil, 'remote')
end
return A
