-- Run with VANACORE_SETTINGS pointing to official 0.9.104 settings.lua.
-- Native filesystem and character calls are mocked; actual codec/store is used.
local n=0
local function check(v,m) assert(v,m); n=n+1 end
local path=assert(os.getenv('VANACORE_SETTINGS'))
local fixture=assert(os.getenv('OBSERVATIONS_FIXTURE'))
local f=assert(io.open(fixture,'rb')); local original=f:read('*a'); f:close()
local files={}; local char='Tester'; local hooks={after=function()end,protect=function(_,fn,...)return fn(...)end}
local base='mock\\settings\\addons\\veryfancytrusts\\Tester\\weapon_observations.json'
files[base]=original
local open=io.open
io.open=function(p,mode) if files[p] then return {read=function()return files[p]end,close=function()end} end return nil end
vana={paths={install='mock'},game={character=function()return char,11 end},fs={create_dir=function()return true end,write=function(p,t)files[p]=t;return true end},time={clock=function()return 100 end},log=function(m)error(m)end}
local function loadstore()
    assert(loadfile(path))(hooks,'veryfancytrusts')
    return vana.settings.register({name='weapon_observations',scope='character',defaults={observations={},enabled=true}})
end
local O=require('trust_observer')
local function row(s,id,name)
    local result,count=nil,0
    for _,r in ipairs(O.inventory(s,id))do if r.name:lower()==name:lower() then result=r;count=count+1 end end
    check(count==1,'unique '..name);return result
end
local function recovered(s)
    check(s.data.enabled==true,'enabled retained')
    check(row(s,900,'Tachi: Kasha').observed,'Ayame recovered')
    for _,name in ipairs({'Savage Blade','Uriel Blade'}) do local r=row(s,910,name);check(r.observed and r.source_defined,'both '..name)end
    local r=row(s,910,'Sanguine Blade');check(r.observed and not r.source_defined and r.definition and r.key=='ws:47' and #r.properties==0,'mapped no-chain recovered')
    check(row(s,910,'Circle Blade').observed,'Circle Blade retained')
    check(#O.inventory(s,910)==6,'six records')
end
local s=loadstore();check(type(s.data.observations[910])=='table','real decoder numeric keys');check(not s.data.observations['910'],'no string key');recovered(s)
check(s:save(),'save');s=loadstore();recovered(s)
s.data.observations['910']={'sanguine blade','New Move'}
check(#O.inventory(s,910)==7,'mixed keys merged');check(row(s,910,'Sanguine Blade').observed,'case dedupe')
local me={id=11,index=1,name='Tester'};local trust={id=12,index=2,name='Valaineral',models={3014},trust_owner_index=1}
local g={self=function()return 11,100 end,entity_by_id=function()return me end,entity=function(i)return i==1 and me or trust end,party=function()return {members={{id=11,target_index=1,active=true,slot=0},{id=12,target_index=2,active=true,slot=1}}}end,zoning=function()return false end}
local rec=O.new(s,g,function()return 100 end)
local function observe(name) rec.receive({mode=110,message='Valaineral readies '..name..'.'});rec.receive({mode=25,message='Valaineral uses '..name..'.'})end
observe('Sanguine Blade');check(#O.inventory(s,910)==7,'repeat no duplicate')
observe('Red Lotus Blade');check(not s.data.observations['910'],'canonicalized on new capture');check(#s.data.observations[910]==6,'merged prior observations plus new')
s=loadstore();check(row(s,910,'Red Lotus Blade').observed,'new capture persisted');check(row(s,910,'New Move').observed,'legacy retained');check(row(s,910,'Sanguine Blade').observed,'original retained');check(#O.inventory(s,910)==7,'reload no duplicate')
char='Other';check(vana.settings.character()=='Other','switch');check(#O.inventory(s,910)==6,'character isolation');char='Tester';check(vana.settings.character()=='Tester','switch back');check(#O.inventory(s,910)==7,'switch restores')
io.open=open
print(n..' persistence assertions passed (official VanaCore settings.lua, supplied JSON, mocked filesystem and game)')
