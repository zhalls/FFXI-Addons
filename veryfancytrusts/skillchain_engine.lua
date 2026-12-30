-- Advisory engine derived from public CatsEyeXI battleutils.cpp FormSkillchain.
-- No game API calls, combat automation, or network operations.
local rules = require('skillchain_rules')
local db = require('trust_weaponskills')
local M = {}
local tiers = {Transfixion=1, Compression=1, Liquefaction=1, Scission=1,
    Reverberation=1, Detonation=1, Induration=1, Impaction=1, Gravitation=2,
    Distortion=2, Fusion=2, Fragmentation=2, Light=3, Darkness=3,
    ['Light II']=4, ['Darkness II']=4}
function M.form(opener, closer)
    -- Match source order, not highest tier: opening property outer loop.
    for _, a in ipairs(opener or {}) do
        for _, b in ipairs(closer or {}) do
            local result = rules[a] and rules[a][b]
            if result then return result, tiers[result], a, b end
        end
    end
end
function M.sequence(keys)
    if type(keys)~='table' or #keys<2 then return nil,'Need at least two skills' end
    local first=db.definitions[keys[1]]
    if not first or not first.enemy_target or #first.properties==0 then return nil,'Unknown or non-chain opener' end
    local resonance=first.properties
    local links={}
    for i=2,#keys do
        local d=db.definitions[keys[i]]
        if not d or not d.enemy_target then return nil,'Unknown or non-enemy skill at '..i end
        local result,tier,a,b=M.form(resonance,d.properties)
        if not result then return nil,'No chain at link '..(i-1) end
        links[#links+1]={result=result,tier=tier,opening_property=a,closing_property=b}
        resonance={result}
    end
    return links
end
function M.pair(open_id,close_id,observed_only)
    local a,b=db.trusts[open_id],db.trusts[close_id]
    local out={}
    if not a or not b or open_id==close_id then return out end
    for _, x in ipairs(a.skills) do
        local dx=db.definitions[x.key]
        if dx and dx.enemy_target and (not observed_only or x.observed) then
            for _, y in ipairs(b.skills) do
                local dy=db.definitions[y.key]
                if dy and dy.enemy_target and (not observed_only or y.observed) then
                    local result,tier,p,q=M.form(dx.properties,dy.properties)
                    if result then out[#out+1]={opener=x.key,closer=y.key,result=result,tier=tier,opening_property=p,closing_property=q,both_observed=x.observed and y.observed,property_conflict=dx.property_conflict or dy.property_conflict or false} end
                end
            end
        end
    end
    table.sort(out,function(x,y)
        if x.tier~=y.tier then return x.tier>y.tier end
        if x.both_observed~=y.both_observed then return x.both_observed end
        if x.opener~=y.opener then return x.opener<y.opener end
        return x.closer<y.closer
    end)
    return out
end
return M
