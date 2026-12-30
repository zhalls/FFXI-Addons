-- View-only row construction. Never infer a release target from a name.
local M={}
function M.rows(catalog,ids,owned)
 local rows,by_id,seen={}, {}, {}
 local spells={};for _,s in ipairs(catalog) do spells[s.id]=s end
 local function add(id)
  if not seen[id] then
   seen[id]=true;local s=spells[id];local ref=require('trust_weaponskills').trusts[id]
   local r={name=s and s.name or ref and ref.name or ('Spell '..tostring(id)),spell=s}
   rows[#rows+1]=r;by_id[id]=r
  end
 end
 if ids then for _,id in ipairs(ids) do add(id) end else for _,s in ipairs(catalog) do add(s.id) end end
 for _,t in ipairs(owned) do
  local id=t.resolved and t.resolved.id
  local r=id and by_id[id]
  if r and not r.entity then r.entity=t else rows[#rows+1]={name=t.resolved and t.resolved.name or t.name,entity=t} end
 end
 return rows
end
-- Presentation only: the caller retains the authoritative summon guard.
function M.summon_state(reason,owned)
 if owned or reason=='Active' or reason=='Active (unverified)' then return 'Active','green' end
 if not reason then return 'Summon','blue' end
 local seconds=reason:match('^Cooldown (%d+)s$')
 if seconds then
  seconds=tonumber(seconds)
  return ('%02d:%02d'):format(math.floor(seconds/60),seconds%60),'amber'
 end
 local labels={['Party Full']='Party Full',['Max Trusts']='Party Full',['Request pending']='Pending',['Not idle']='Not Idle',['Conflicting variant']='Conflict',['Possible conflict']='Conflict',['Party data incomplete']='Unavailable',['Not learned / unidentified']='Not Learned',['Offline']='Offline'}
 return labels[reason] or 'Unavailable','gray'
end
return M
