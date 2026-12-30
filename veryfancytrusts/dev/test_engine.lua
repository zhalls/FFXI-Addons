local db=require('trust_weaponskills')
local behavior=require('trust_behavior')
local rules=require('skillchain_rules')
local engine=require('skillchain_engine')
local n=0
local function check(x,msg) assert(x,msg); n=n+1 end
local trusts,assignments,observed,populated=0,0,0,0
for id,t in pairs(db.trusts) do
    trusts=trusts+1
    check(t.pool_id==id+5000 and t.pool_found,'pool '..id)
    check(behavior[id] and behavior[id].script_found,'script '..id)
    if t.source_count>0 then populated=populated+1 end
    local count=0
    for _,s in ipairs(t.skills) do
        check(db.definitions[s.key]~=nil,'definition '..s.key)
        if s.source_defined then count=count+1 end
        if s.observed then observed=observed+1 end
    end
    check(count==t.source_count,'assignment count '..id)
    assignments=assignments+count
end
check(trusts==120,'trust count');check(assignments==158,'assignment count');check(populated==47,'populated');check(observed==6,'observed')
local nr=0
for op,closers in pairs(rules) do for cl,res in pairs(closers) do nr=nr+1;check(engine.form({op},{cl})==res,op..' '..cl) end end
check(nr==29,'rules')
check(engine.form({'Transfixion'},{'Scission'})=='Distortion','direction')
check(engine.form({'Scission'},{'Transfixion'})==nil,'reverse invalid')
check(engine.form({'Fragmentation','Distortion'},{'Fusion','Gravitation'})=='Light','priority')
check(engine.form({'Light'},{'Light'})=='Light II','level 4')
check(engine.form({'Darkness'},{'Darkness'})=='Darkness II','level 4 dark')
check(engine.form({}, {'Fusion'})==nil,'empty')
check(engine.form({'Light II'},{'Light'})==nil,'terminal')
check(engine.sequence({'ws:56','ws:152','npc:3542'})[2].result=='Light II','multi step')
check(engine.sequence({'ws:163','ws:152'})==nil,'self target')
check(#engine.pair(1010,900)>0,'pair')
check(#engine.pair(1010,900,true)==0,'observed-only')
check(#engine.pair(1010,1010)==0,'same trust')
check(#engine.pair(99999,900)==0,'unknown')
check(db.trusts[972].source_count==0 and #db.trusts[972].skills==3,'halver observed only')
check(db.definitions['npc:3492'].property_conflict,'conflict')
check(db.definitions['npc:3492'].properties[1]=='Gravitation','server priority')
check(behavior[900].tp_settings[1].selection=='SPECIAL_AYAME','ayame')
check(behavior[898].movement_settings[1]=='NO_MOVE','kupipi')
print(n..' checks passed')
for _,p in ipairs(engine.pair(1010,900)) do print('Zeid II / Ayame: '..db.definitions[p.opener].name..' -> '..db.definitions[p.closer].name..' = '..p.result) end
