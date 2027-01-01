-- Avatar+ v5.x | Copyright 2026 Lunez (zhalls).
-- SPDX-License-Identifier: Apache-2.0
local H={}
local last_id,last_name,next_lookup
function H.ValidHP(v)
  if type(v)=='number' and v>=0 and v<=100 and v==math.floor(v) then return v end
end
function H.LocalName(s)
  if not s or s.zoning or not s.id or s.id==0 then return 'Local character' end
  if last_id~=s.id then last_id=s.id; last_name=nil; next_lookup=0 end
  local t=vana.time.clock()
  if not last_name and t>=next_lookup then
    next_lookup=t+2
    local ok,e=pcall(vana.game.entity_by_id,s.id)
    if ok and e and type(e.name)=='string' and e.name~='' then last_name=e.name end
  end
  return last_name or tostring(s.id)
end
function H.Format(name,s,v)
  local fields={name}
  if s and not s.zoning then
    local pet=s.pet
    if v.avatar then
      local n=pet and pet.name or 'No Pet'
      if type(n)=='string' then n=n:gsub('([a-z])Spirit$','%1 Spirit'); fields[#fields+1]=n end
    end
    local hp=pet and H.ValidHP(pet.hpp)
    if v.avatarhp and hp~=nil then fields[#fields+1]=string.format('%d%%',hp) end
  end
  return table.concat(fields,' | ')
end
function H.Coordinated(name,names)
  local fields={name}; for _,n in ipairs(names) do fields[#fields+1]=n end
  return table.concat(fields,' + ')
end
return H
