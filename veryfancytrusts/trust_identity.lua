-- Runtime observations from Test 09 and Test 10-13, CatsEyeXI / VanaCore 0.9.103.
-- Model IDs are corroborating evidence, not globally unique identifiers.
local M={}
local f={}
local function add(id,name,model,main,sub) f[id]={name=name,model=model,main=main,sub=sub} end
add(897,'Naji',3001,1,0)
add(898,'Kupipi',3002,3,0)
add(899,'Excenmille',3003,7,0)
add(900,'Ayame',3004,12,0)
add(902,'Curilla',3006,7,0)
add(908,'Tenzen',3012,12,0)
add(909,'MihliAliapoh',3013,3,0)
add(910,'Valaineral',3014,7,1)
add(911,'Joachim',3015,10,3)
add(916,'Cherukiki',3020,3,0)
add(940,'SemihLafihna',3044,11,1)
add(952,'Koru-Moru',3057,5,0)
add(968,'Adelheid',3077,20,4)
add(972,'Halver',3087,7,1)
add(1009,'Lion',3081,6,13)
add(1010,'Zeid',3086,8,1)
add(1011,'Prishe',3082,3,2)
add(1012,'Nashmeira',3083,3,18)
add(1014,'Tenzen',3097,12,11)
M.fingerprints=f
local jobs={[0]='','WAR','MNK','WHM','BLM','RDM','THF','PLD','DRK','BST','BRD','RNG','SAM','NIN','DRG','SMN','BLU','COR','PUP','DNC','SCH','GEO','RUN'}
function M.jobs(main,sub)
    local a=jobs[main] or '?'; if a=='' then a='?' end
    local b=jobs[sub]; if b and b~='' then return a..'/'..b end
    return a
end
function M.normalize(name) return tostring(name or ''):lower():gsub('%s+','') end
-- II groups plus candidate campaign/UC families. Keep exact normalized keys distinct.
function M.family(spell)
    local n=spell.name:lower():gsub('%s+iii$',''):gsub('%s+ii$',''):gsub('%s+%[s%]$',''):gsub('%s+%(uc%)$','')
    if n=='naja' then n='naja salaheem' end
    if n=='d. shantotto' then n='shantotto' end
    return M.normalize(n)
end
function M.matches_entity(spell,name)
    local key=M.normalize(name)
    if key=='' then return false end
    local fp=f[spell.id]
    return M.normalize(spell.name)==key or M.family(spell)==M.family({name=name}) or (fp and M.normalize(fp.name)==key) or false
end
function M.resolve(t,learned,prior)
    t.resolved,t.confidence=nil,nil
    local models,eligible={},{}
    for _,spell in ipairs(t.candidates) do
        if learned[spell.id] then
            eligible[#eligible+1]=spell
            local fp=f[spell.id]
            if fp and fp.model==t.model and M.normalize(fp.name)==M.normalize(t.name) then models[#models+1]=spell end
        end
    end
    if #models==1 then t.resolved,t.confidence=models[1],'model'; return end
    if #models>1 then return end
    if prior and prior.index==t.index and prior.name==t.name and prior.model==t.model then
        for _,spell in ipairs(eligible) do
            if spell.id==prior.spell_id then t.resolved,t.confidence=spell,'request'; return end
        end
    end
    -- Never confirm a base variant by name alone if the full catalog contains alternatives.
    -- A contradicted observed fingerprint also remains provisional.
    if #t.candidates==1 and #eligible==1 and not f[eligible[1].id] and M.normalize(eligible[1].name)==M.normalize(t.name) then
        t.resolved,t.confidence=eligible[1],'name'
    end
end
return M
