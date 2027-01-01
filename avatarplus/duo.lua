-- Avatar+ v5.x
-- Copyright 2026 Lunez (zhalls).
-- Developed for the SMNBar v4.x derivative.
-- SPDX-License-Identifier: Apache-2.0

-- On-demand, one-second native IPC snapshots and addressed action intents.
local A = require 'actions'
local T = require 'textures'
local I = require 'ipc'
local H = require 'headers'
local D = { enabled = false }
local peers, clients, next_request, seq, sent_at, last_click = {}, {}, 0, 0, 0, 0
local cache, cache_state, selected = nil, nil, nil
local session
local peer_name, name_id = nil, nil
local encoded_abilities, encoded_spells, last_abilities, last_spells
local local_id, local_zone
local active = false
local function now() return vana.time.clock() end
local function hex(s) return (s:gsub('.',function(c) return string.format('%02x',c:byte()) end)) end
local function unhex(s,n)
  if type(s) ~= 'string' or #s ~= n*2 or s:find('[^0-9a-f]') then return nil end
  return (s:gsub('..',function(c) return string.char(tonumber(c,16)) end))
end
local function integer(n) return type(n)=='number' and n>=0 and n<9007199254740992 and n==math.floor(n) end
local function valid_session(s) return type(s)=='string' and #s<=24 and s:match('^%d+$')~=nil end
local function lookup(kind, resource_id, s)
  local lists
  if kind=='summon' then lists={T:Buttons(),T:SpiritButtons()}
  elseif kind=='pet' then lists={T:PetDefinitions(s.pet and s.pet.name)}
  elseif kind=='ja' then lists={T:JaButtons()}
  else return nil end
  for _,list in ipairs(lists) do
    for _,b in ipairs(list) do
      local name=kind=='summon' and b.name or b.command
      local r=A:Resolve(kind,name,b.ranks,s)
      if r and r.id==resource_id then return b,name end
    end
  end
end
-- Missing recast entries already mean zero in the controller. Compact zero
-- entries to preserve room for the new protocol envelope under the 8 KB cap.
local function compact_recasts(recasts)
  local out={abilities={},spells={}}
  for _,k in ipairs({'abilities','spells'}) do
    local tab=recasts[k]
    for i,v in pairs(tab) do
      local n=tonumber(i)
      if n and tab[n]~=nil then v=tab[n] end
      if v~=0 then out[k][tostring(i)]=v end
    end
  end
  return out
end
local function state_for(d)
  if not integer(d.id) or d.id==0 or not integer(d.zone) or type(d.busy)~='boolean' then return nil end
  local ab, sp = unhex(d.abilities,224), unhex(d.spells,128)
  if not ab or not sp or type(d.recasts)~='table' then return nil end
  local recasts={abilities={},spells={}}
  for _, k in ipairs({'abilities','spells'}) do
    if type(d.recasts[k])~='table' then return nil end
    for i,v in pairs(d.recasts[k]) do
      local n=tonumber(i)
      if not integer(n) or not integer(v) then return nil end
      recasts[k][n]=v
    end
  end
  local pet
  if d.pet~=false then
    if type(d.pet)~='table' or not integer(d.pet.id) or d.pet.id==0 or type(d.pet.name)~='string' then return nil end
    pet={id=d.pet.id,name=d.pet.name,hpp=H.ValidHP(d.pet.hpp)}
  end
  return {id=d.id,zone=d.zone,pet=pet,abilities=ab,spells=sp,recasts=recasts,busy=d.busy,received=now(),seq=d.seq}
end
function D:ReceiveData(d, peer)
  if not active or d.id~=peer.id then return end
  local id,zone=vana.game.self()
  if not id or id==0 or vana.game.zoning() or d.id==id or d.zone~=peer.zone then return end
  if d.kind=='request' and integer(d.seq) and d.seq>0 and valid_session(d.session) and d.zone==zone then
    local s,busy=A:Snapshot()
    if not s then return end
    for k,c in pairs(clients) do if now()-c.time>=3 or not I:Ready(k,c.peer_session) then clients[k]=nil end end
    if last_abilities~=s.abilities then last_abilities=s.abilities; encoded_abilities=hex(s.abilities) end
    if last_spells~=s.spells then last_spells=s.spells; encoded_spells=hex(s.spells) end
    local old=clients[d.id]
    if old and (old.session~=d.session or old.peer_session~=peer.session) then old=nil end
    if old and d.seq<=old.seq then return end
    clients[d.id]={time=now(),seq=d.seq,previous=old and old.seq,used=old and old.used,zone=zone,session=d.session,peer_session=peer.session}
    I:SendData(d.id,{kind='state',id=s.id,to=d.id,zone=s.zone,seq=d.seq,session=d.session,busy=busy,
      pet=s.pet and {id=s.pet.id,name=s.pet.name,hpp=H.ValidHP(s.pet.hpp)} or false,
      abilities=encoded_abilities,spells=encoded_spells,recasts=compact_recasts(s.recasts)},peer.session)
  elseif d.kind=='state' and D.enabled and d.to==id and d.zone==zone and d.session==session and d.seq==seq and now()-sent_at<3 then
    local s=state_for(d)
    if s then s.peer_session=peer.session; s.peer_name=I:PeerName(peer.id); peers[s.id]=s end
  end
end
function D:ReceiveAction(d, peer)
  if not active or not integer(d.pet) or not integer(d.request) or not integer(d.resource_id) or not valid_session(d.session) then return false end
  local id,zone=vana.game.self()
  local c=clients[peer.id]
  if not c or c.peer_session~=peer.session or c.zone~=zone or d.zone~=zone or peer.zone~=zone or
     c.session~=d.session or now()-c.time>=3 or (d.request~=c.seq and d.request~=c.previous) then return false end
  local s=A:State()
  if c.used and d.request<=c.used then return false end
  if s and not s.zoning and (s.pet and s.pet.id or 0)==d.pet then
    local b,name=lookup(d.kind,d.resource_id,s)
    if b and A:RemoteExecute(d.kind,name,b.ranks,b.target,d.pet,id,zone,d.resource_id) then c.used=d.request; return true end
  end
  return false
end
function D:Start()
  active=true; self.enabled=false; self.reason=nil; A:SetIndependent(false); peers={}; clients={}; selected=nil; cache=nil; cache_state=nil
  peer_name=nil; name_id=nil; next_request=0; seq=0; last_click=-10
  encoded_abilities=nil; encoded_spells=nil; last_abilities=nil; last_spells=nil
  local_id=nil; local_zone=nil
  session=string.format('%.0f',math.floor(now()*1000000))
end
function D:Stop()
  active=false; self.enabled=false; A:SetIndependent(false)
  peers={}; clients={}; selected=nil; cache=nil; cache_state=nil; peer_name=nil; name_id=nil
  encoded_abilities=nil; encoded_spells=nil; last_abilities=nil; last_spells=nil
  local_id=nil; local_zone=nil
end
function D:Toggle()
  if not active or A:Busy() then return false end
  self.enabled=not self.enabled; A:SetIndependent(self.enabled)
  peers={}; selected=nil; cache=nil; cache_state=nil; next_request=0; last_click=-10
  peer_name=nil; name_id=nil; self.reason=nil; local_id=nil; local_zone=nil
  return true
end
function D:Update()
  if not self.enabled then return end
  if not I:Supported() then self.reason='IPC interface unavailable'; peers={}; selected=nil; return end
  local t=now()
  local local_state=A:State()
  local id,zone=local_state and local_state.id,local_state and local_state.zone
  if id~=local_id or zone~=local_zone then
    local_id,local_zone=id,zone; peers={}; selected=nil; next_request=0
  end
  if not id or id==0 or local_state.zoning then
    peers={}; selected=nil; next_request=0; self.reason='Waiting for local game state'; return
  end
  if t>=next_request then
    next_request=t+1
    seq=seq+1; sent_at=t
    I:BroadcastData{kind='request',id=id,zone=zone,seq=seq,session=session}
  end
  local count, candidate=0,nil
  for k,s in pairs(peers) do
    if t-s.received>=3 or s.zone~=zone or k==id or not I:Ready(k,s.peer_session) then peers[k]=nil
    else count=count+1; candidate=s end
  end
  selected=count==1 and candidate or nil
  if selected and name_id~=selected.id then
    name_id=selected.id; peer_name=nil
    local ok, entity=pcall(vana.game.entity_by_id,name_id)
    if ok and entity then peer_name=entity.name end
  elseif not selected then name_id=nil; peer_name=nil end
  self.reason=count>1 and 'Multiple peers - remote disabled' or 'Waiting for remote Avatar+'
end
function D:State()
  if selected and now()-selected.received<3 and I:Ready(selected.id,selected.peer_session) then return selected end
end
function D:Name() return selected and (peer_name or selected.peer_name or tostring(selected.id)) or "" end
function D:Status(b)
  if not self.enabled or not selected or now()-selected.received>=3 or not I:Ready(selected.id,selected.peer_session) then return false,0 end
  local ready,sec=A:RemoteStatus(selected,b.resource)
  -- Timers are extrapolated only for display; readiness uses the last
  -- authoritative snapshot and is independently revalidated on the peer.
  local r=b.resource
  if r then
    local tab=selected.recasts[r.kind]
    local raw=tab and tab[r.kind=='spells' and r.id or r.recast]
    if raw then sec=math.max(0,math.ceil(raw/60-(now()-selected.received))) end
  end
  return ready and now()-last_click>=1.1,sec
end
function D:Click(b)
  if not self:Status(b) then return false end
  local s=selected
  local id,zone=vana.game.self()
  if not id or zone~=s.zone or vana.game.zoning() then return false end
  local _,chat=vana.chat.input()
  if chat or not vana.system.focused() then return false end
  local ok=I:Action(s.id,'duo',{zone=zone,pet=s.pet and s.pet.id or 0,request=s.seq,
    session=session,kind=b.kind,resource_id=b.resource.id},s.peer_session)
  if ok then last_click=now(); return true end
  print('[Avatar+] Remote dispatch unavailable or rejected.'); return false
end
local function copy(b,kind,s)
  local name=kind=='summon' and b.name or b.command
  local r,ability=A:Resolve(kind,name,b.ranks,s)
  if kind=='pet' and not r then return nil end
  return {name=name,ptr=b.ptr,resource=r,ability=ability,kind=kind}
end
function D:Buttons(shift)
  local s=selected
  if not s then return nil,nil end
  local old=cache_state
  if not old or old.id~=s.id or old.zone~=s.zone or
     (old.pet and old.pet.id)~=(s.pet and s.pet.id) or
     (old.pet and old.pet.name)~=(s.pet and s.pet.name) or
     old.abilities~=s.abilities or old.spells~=s.spells then
    cache={avatars={},spirits={},ja={},pet={}}; cache_state=s
    for _,b in ipairs(T:Buttons()) do cache.avatars[#cache.avatars+1]=copy(b,'summon',s) end
    for _,b in ipairs(T:SpiritButtons()) do cache.spirits[#cache.spirits+1]=copy(b,'summon',s) end
    for _,b in ipairs(T:JaButtons()) do cache.ja[#cache.ja+1]=copy(b,'ja',s) end
    for _,b in ipairs(T:PetDefinitions(s.pet and s.pet.name)) do
      local item=copy(b,'pet',s); if item then cache.pet[#cache.pet+1]=item end
    end
  end
  return shift and cache.spirits or cache.avatars, shift and cache.ja or cache.pet
end
return D
