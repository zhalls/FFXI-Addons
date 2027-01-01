-- Avatar+ v5.x
-- Copyright 2026 Lunez (zhalls).
-- SPDX-License-Identifier: Apache-2.0
-- Target selection only. No commands, packet hooks or IPC.
local S = {}
local INTERVAL, ROSTER_INTERVAL, RETRY = 1/60, 0.5, 3
local next_poll, next_roster, leader_id, owner, zone, name, failed

function S:Reset()
  next_poll, next_roster = 0, 0
  leader_id, owner, zone, name, failed = nil, nil, nil, nil, nil
end
S:Reset()

local function positive(n) return type(n)=='number' and n>0 and n==math.floor(n) end
local function party_member(m, self_id)
  return type(m)=='table' and m.active==true and positive(m.id) and m.id~=self_id
    and type(m.slot)=='number' and m.slot>=1 and m.slot<=5
    and type(m.name)=='string' and m.name:match('^[A-Za-z]+$')
end

-- Roster is needed only for settings display and periodic membership validation.
function S:Choices(self_id)
  local choices = {}
  local p = vana.game.party()
  for _,m in ipairs(p and p.members or {}) do
    if party_member(m,self_id) then choices[#choices+1] = m.name end
  end
  return choices
end

function S:Update(values, s, busy)
  if not values.targetsync or values.partyleader=='None' or not s or not positive(s.id) or s.zoning then
    if owner then self:Reset() end
    return
  end
  if owner~=s.id or zone~=s.zone or name~=values.partyleader then
    self:Reset(); owner,zone,name=s.id,s.zone,values.partyleader
  end
  local now = vana.time.clock()
  if now<next_poll then return end
  next_poll=now+INTERVAL
  if vana.game.zoning() or vana.game.loading() then self:Reset(); return end
  local current_id,current_zone=vana.game.self()
  if current_id~=owner or current_zone~=zone then self:Reset(); return end
  -- Do not retarget while Avatar+ is completing an action or selecting a subtarget.
  if busy then return end
  local t = vana.game.target()
  if not t or t.menu_open or t.sub_active or t.is_sub_target then return end
  local me = vana.game.entity_by_id(owner)
  if not me or me.hpp==0 or me.status~=0 then return end
  if now>=next_roster then
    next_roster=now+ROSTER_INTERVAL
    local previous=leader_id
    leader_id=nil
    local p=vana.game.party()
    for _,m in ipairs(p and p.members or {}) do
      if party_member(m,owner) and m.name==name and m.zone==zone and m.hpp~=0 then
        leader_id=m.id; break
      end
    end
    if previous~=leader_id then failed=nil end
  end
  if not leader_id then return end
  local l=vana.game.entity_by_id(leader_id)
  if not l or l.id~=leader_id or l.name~=name or l.hpp==0 or l.status==3
    or type(l.party_slot)~='number' or l.party_slot<1 or l.party_slot>5 or not l.valid_target then
    failed=nil; return
  end
  local idx=l.target_index
  if not positive(idx) then failed=nil; return end
  local e=vana.game.entity(idx)
  if not e or e.index~=idx or not positive(e.id) or not e.valid_target then failed=nil; return end
  if t.active and t.index==idx and t.id==e.id then failed=nil; return end
  if failed and failed.index==idx and failed.id==e.id and now-failed.at<RETRY then return end
  local ok,result=pcall(vana.game.set_target,idx)
  local after=vana.game.target()
  if ok and result==true and after and after.active and after.index==idx and after.id==e.id then
    failed=nil
  else
    failed={index=idx,id=e.id,at=now}
  end
end
return S
