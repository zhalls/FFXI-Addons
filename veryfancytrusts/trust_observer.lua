-- Passive, bounded chat-based capability discovery. No game commands.
local db=require('trust_weaponskills')
local identity=require('trust_identity')
local M={}
local bundled=require('trust_verified_observations')
local resource_map=require("trust_resource_map")
local source_identity=require("trust_source_identity")
function M.identify(actor,model)
    local match,count=nil,0
    for sid,fp in pairs(source_identity) do
        fp=identity.fingerprints[sid] or fp
        if fp.model==model and identity.normalize(fp.name)==actor then match=sid; count=count+1 end
    end
    if count==1 then return match end
end
local function norm(s) return tostring(s or ''):lower():gsub('%s+','') end
local function keyname(s) return tostring(s or ''):lower() end
-- VanaCore decodes JSON integer object keys as Lua numbers. Read both
-- legacy string keys and numeric keys, without mutating data during rendering.
local function saved_list(data,id)
    local out,seen={},{}
    local obs=data.observations
    if type(obs)~='table' then return out end
    local function append(list)
        if type(list)~='table' then return end
        for _,name in ipairs(list) do
            if type(name)=='string' and not seen[keyname(name)] then
                seen[keyname(name)]=true; out[#out+1]=name
            end
        end
    end
    append(obs[id]); append(obs[tostring(id)])
    return out
end
function M.parse(e)
    if type(e)~='table' or e.injected or e.blocked or type(e.message)~='string' then return end
    if e.mode~=110 and e.mode~=25 then return end
    local text=e.message:gsub('[^ -~]',' '):gsub('%s+',' ')
    local verb=e.mode==110 and 'readies' or 'uses'
    local actor,skill=text:match('^(.-) '..verb..' ([^.]+)%.')
    if actor and #actor>0 and #skill>0 and #skill<=100 then return norm(actor),skill,verb end
end
function M.new(store,game,clock)
    local pending={}
    local o={}
    function o.reset() pending={} end
    function o.receive(e)
        local actor,skill,verb=M.parse(e)
        if not actor or store.data.enabled==false or store.ready==false or game.zoning() then return end
        local id,zone=game.self()
        if not id or id==0 then return end
        local me=game.entity_by_id(id)
        if not me or me.id~=id then return end
        local party=game.party()
        if not party or not party.members then return end
        local found,member,count=nil,nil,0
        -- Ambiguous chat actor names are rejected even if only one is owned.
        for _,m in pairs(party.members) do
            if m.active then
                local ent=game.entity(m.target_index)
                if not ent or ent.id~=m.id then return end
                if norm(ent.name)==actor then found,member,count=ent,m,count+1 end
            end
        end
        if count~=1 or not found or found.trust_owner_index~=me.index or not member.slot or member.slot<0 or member.slot>=6 then return end
        local trustid=M.identify(actor,found.models and found.models[1])
        if not trustid or not db.trusts[trustid] then return end
        local token=tostring(id)..':'..tostring(zone)..':'..tostring(found.id)..':'..tostring(found.index)
        local now=clock()
        for k,p in pairs(pending) do if now-p.time>20 or now<p.time then pending[k]=nil end end
        if verb=='readies' then pending[token]={skill=keyname(skill),time=now}; return end
        local p=pending[token]
        if not p or p.skill~=keyname(skill) then return end
        pending[token]=nil
        local data=store.data
        if type(data.observations)~='table' then data.observations={} end
        local list=saved_list(data,trustid)
        if #list>=200 then return end
        for _,v in ipairs(list) do if keyname(v)==keyname(skill) then return end end
        list[#list+1]=skill
        -- Canonicalize only the affected Trust on a successful new observation.
        data.observations[trustid]=list
        data.observations[tostring(trustid)]=nil
        local ok,saved,why=pcall(store.save,store)
        o.notice=ok and saved and ('Observed: '..db.trusts[trustid].name..' / '..skill) or ('Observation retained in memory; save failed: '..tostring(ok and why or saved))
    end
    return o
end
-- Merge observations without inventing numeric action IDs. Unique assigned
-- names retain source properties; unassigned names are display-only.
function M.inventory(store,id)
    local t=db.trusts[id]; local rows,byname={},{}
    if not t then return rows end
    for _,a in ipairs(t.skills) do
        local d=db.definitions[a.key]
        if d then
            local r={key=a.key,name=d.name,properties=d.properties,observed=a.observed,historical_observed=a.observed==true,source_defined=a.source_defined,definition=d}
            rows[#rows+1]=r
            local n=keyname(d.name); if byname[n]==nil then byname[n]=r else byname[n]=false end
        end
    end
    local function merge(list,origin)
        for _,name in ipairs(list or {}) do
            local n=keyname(name)
            local r=byname[n]
            if r==false then
                -- Ambiguous source IDs: retain name-only evidence without assigning an ID.
                for _,x in ipairs(rows) do if not x.key and keyname(x.name)==n then r=x;break end end
                if not r then r={name=name,properties={},source_defined=false};rows[#rows+1]=r end
            elseif not r then
                local key=resource_map[n];local d=key and db.definitions[key]
                r={name=d and d.name or name,key=key,properties=d and d.properties or {},definition=d,source_defined=false,inferred=d~=nil}
                rows[#rows+1]=r;byname[n]=r
            end
            r.observed=true;r[origin]=true
        end
    end
    merge(bundled[id],'bundled_observed')
    merge(saved_list(store.data,id),'personal_observed')
    return rows
end
function M.pair(store,a,b,observed_only)
    if a==b then return {} end
    local engine=require('skillchain_engine'); local out={}
    for _,x in ipairs(M.inventory(store,a)) do
        for _,y in ipairs(M.inventory(store,b)) do
            if x.definition and y.definition and x.definition.enemy_target and y.definition.enemy_target and (not observed_only or (x.observed and y.observed)) then
                local r,t,p,q=engine.form(x.properties,y.properties)
                if r then out[#out+1]={open=x,close=y,result=r,tier=t,opening_property=p,closing_property=q} end
            end
        end
    end
    table.sort(out,function(x,y) if x.tier~=y.tier then return x.tier>y.tier end if x.open.name~=y.open.name then return x.open.name<y.open.name end return x.close.name<y.close.name end)
    return out
end
return M
