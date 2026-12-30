local n=0
local function check(x,msg) assert(x,msg);n=n+1 end
for _,f in ipairs({'veryfancytrusts','trust_identity','trust_metadata','trust_observer','skillchain_ui','trust_weaponskills','trust_behavior','skillchain_rules','skillchain_engine'}) do check(loadfile(f..'.lua'),f) end
local O=require('trust_observer')
local store={data={observations={}},save=function() return true end}
local self={id=11,index=1,name='Lunez',is_self=true}
local other={id=12,index=2,name='Market',is_self=true}
local halver={id=13,index=3,name='Halver',models={3087},trust_owner_index=1}
local entities={self,other,halver}
local members={{id=11,target_index=1,slot=0,active=true},{id=12,target_index=2,slot=1,active=true},{id=13,target_index=3,slot=2,active=true}}
local game={self=function() return 11,119,0,0,0,0,0 end,entity_by_id=function()return self end,party=function()return {members=members}end,entity=function(i)return entities[i]end,zoning=function()return false end}
local now=100;local rec=O.new(store,game,function()return now end)
local function msg(mode,text,inject)rec.receive({mode=mode,message=text,injected=inject})end
msg(25,'Halver uses New Move.');check(not store.data.observations[972],'no orphan execution')
msg(110,'Halver readies New Move.');msg(25,'Halver uses New Move.');check(store.data.observations[972][1]=='New Move','new observation')
msg(110,'Halver readies New Move.');msg(25,'Halver uses New Move.');check(#store.data.observations[972]==1,'dedupe')
msg(110,'Halver readies Bad.');msg(25,'Halver uses Bad.',true);check(#store.data.observations[972]==1,'injected rejected')
msg(110,'Halver readies Bad.');now=130;msg(25,'Halver uses Bad.');check(#store.data.observations[972]==1,'expiry')
msg(110,'Halver readies Bad.');rec.reset();msg(25,'Halver uses Bad.');check(#store.data.observations[972]==1,'reset')
halver.trust_owner_index=2;msg(110,'Halver readies Bad.');msg(25,'Halver uses Bad.');check(#store.data.observations[972]==1,'foreign trust rejected');halver.trust_owner_index=1
halver.models={999};msg(110,'Halver readies Bad.');msg(25,'Halver uses Bad.');check(#store.data.observations[972]==1,'unknown model rejected');halver.models={3087}
local inv=O.inventory(store,972);check(#inv==4,'merge unknown');check(inv[4].name=='New Move' and not inv[4].definition,'unknown no false ID')
check(#O.pair(store,1010,900)>0,'pair');check(#O.pair(store,1010,900,true) >0,'observed pair filter');check(#O.pair(store,900,900)==0,'same ID')
store.data.observations['900']={'Tachi: Kasha'};check(#O.pair(store,1010,900,true)>0,'live evidence merges into pairing')
local ui=setmetatable({BeginChild=function()return true end}, {__index=function()return function()end end})
local clicks={};local rows=0
local draw=require('skillchain_ui').new({ui=ui,button=function(s)return clicks[s]end,colors={blue={},gray={}},text=function()end,width=function()return 900 end,cell=function(s)check(type(s)=='string','cell text')end,table=function(k,h,w,render)render(function(fn)rows=rows+1;fn(function()end)end)end,meta=function()return {jobs='SAM'}end,family=function(s)return s.name end},store,rec)
local catalog={{id=900,name='Ayame'},{id=1010,name='Zeid II'},{id=972,name='Halver'}};local learned={[900]=true,[1010]=true,[972]=true}
draw(catalog,learned);check(rows>0,'library renders'); clicks['Trust Pairing##sc']=true; rows=0;draw(catalog,learned);check(rows>0,'pair renders');clicks={['Reverse order##pair']=true};draw(catalog,learned)
print(n..' integration assertions passed (mock runtime and GUI)')
-- Load actual addon entrypoint with mocked VanaCore API, including both
-- is_self flags true and the executing client deliberately in party slot 1.
addon={}; local handlers={};local configdata;local observationstore;local labels={};local sent={};local click=nil
local window_width=920; local child_stack,button_locations={},{}
local combo_pick,window_name,table_sizes,freeze_calls=nil,nil,{},0
local compact_header_offset

local native=setmetatable({GetCursorPosX=function() if window_name=='VeryFancyTrusts - Compact' and #child_stack==0 then return 12 end end,SameLine=function(offset) if window_name=='VeryFancyTrusts - Compact' and #child_stack==0 and labels[#labels]=='v0.4.8.0' then compact_header_offset=offset end end,Begin=function(name)window_name=name;return true end,Combo=function(_,index,choices)if combo_pick then index[1]=combo_pick;combo_pick=nil;return true end end,TableSetupScrollFreeze=function(a,b)if a==0 and b==1 then freeze_calls=freeze_calls+1 end end,BeginChild=function(id)child_stack[#child_stack+1]=id;return true end,EndChild=function()child_stack[#child_stack]=nil end,BeginTable=function(id,n,flags,size)table_sizes[id]=size;return true end,GetContentRegionAvail=function()return window_width end,CalcTextSize=function(s)return #s*6,12 end,TextUnformatted=function(s)labels[#labels+1]=s end,Button=function(s)button_locations[s]=child_stack[#child_stack] or "root";if click==s then click=nil;return true end return false end},{__index=function()return function()end end})
local db=require('trust_weaponskills');local spells={};for id,t in pairs(db.trusts)do spells[id]={id=id,name=t.name,type='trust'}end
spells[777]={id=777,name='BogusInternal',type='trust'}; spells[993]={id=993,name='AAEV',type='trust'}; local bytes={};for i=1,128 do bytes[i]=0 end;for _,id in ipairs({900,972,1010,910})do local i=math.floor(id/8)+1;bytes[i]=bytes[i]|(1<<(id%8)) end
local bits=string.char(table.unpack(bytes));bit={band=function(a,b)return a&b end,lshift=function(a,b)return a<<b end}
members[1].slot=1;members[2].slot=0;members[3].hpp=100;members[3].mpp=100;members[3].tp=0;members[3].main_job=7;members[3].sub_job=1
other.trust_owner_index=0; self.trust_owner_index=0
local preset={name='Saved',ids={972,910,900,1010}}
game.recasts=function()return {spells={}}end;game.spells=function()return bits end
vana={paths={install="mock"},fs={exists=function()return false end},imgui=native,game=game,gamedata={spells=spells},time={clock=function()return now end},chat={run=function(cmd)sent[#sent+1]=cmd end},settings={register=function(opt)local s={data=opt.defaults,save=function()return true end};if opt.name=='weapon_observations' then observationstore=s else configdata=s.data;configdata.max_trusts=4;configdata.presets={preset}end;return s end},on=function(event,fn,key)handlers[event]=handlers[event]or{};table.insert(handlers[event],fn)end}
local function fire(e,arg)for _,fn in ipairs(handlers[e]or{})do fn(arg)end end
local function frame()now=now+1;labels={};button_locations={};fire('present')end
local function seen(s)for _,x in ipairs(labels)do if x:find(s,1,true)then return true end end end
assert(loadfile('veryfancytrusts.lua'))();check(addon.version=='0.4.8.0','version');configdata.compact_mode=false;fire('load');frame();check(window_name=='VeryFancyTrusts - Compact','startup overrides stored expanded mode');check(seen('VeryFancyTrusts') and seen('v0.4.8.0') and seen('Compact Trust management'),'compact branding');click='Expanded Mode';frame();frame();check(seen('ACTIVE TRUSTS  1 / 4'),'primary self ID not slot or is_self');check(seen('Learned Trusts: 4'),'learned bitset')
click='Presets##tab';frame();check(seen('PRESET DETAILS | Saved | 4/4'),'existing preset displays');check(configdata.presets[1].ids[1]==972 and #configdata.presets[1].ids==4,'preset retained')
click='Skillchains##tab';frame();check(seen('matching rows'),'skillchain tab live');check(not button_locations['How to use##schelp'] and not seen('Advisory only: compatible'),'help removed');check(not button_locations['Discovery ON##wsdiscovery'],'no discovery toggle in skillchains');check(#sent==0,'read-only new tab');click='Learned only##scscope';frame();check(seen('163 matching rows'),'exact baseline full registry count');check(not seen('BogusInternal'),'out-of-snapshot entry excluded');check(seen('AAEV'),'legitimate Ark Angel retained');click='All Trusts##scscope';frame()
fire('text_in',{mode=110,message='Halver readies New Move.'});fire('text_in',{mode=25,message='Halver uses New Move.'});check(observationstore.data.observations[972][1]=='New Move','entrypoint recorder');click='Settings##tab';frame();click='Discovery ON##wsdiscoverysettings';frame();check(observationstore.data.enabled==false,'toggle');fire('text_in',{mode=110,message='Halver readies Other Move.'});fire('text_in',{mode=25,message='Halver uses Other Move.'});check(#observationstore.data.observations[972]==1,'disabled capture')
click='Trusts##tab';frame();check(seen('ACTIVE TRUSTS  1 / 4'),'return trust tab');click='Summon##trustlibrary910';frame();check(sent[1]=='/ma "Valaineral" <me>','baseline summon dispatch');check(#sent==1,'one command only');print(n..' total integration assertions passed including actual entrypoint smoke test')

check(addon.name=='veryfancytrusts','new addon name')
local function command(s) fire('command',{command=s}) end
command('/vft hide');check(configdata.shown==false,'new command hide');command('/veryfancytrusts show');check(configdata.shown==true,'long command show');command('/ftn hide');check(configdata.shown==false,'legacy alias');command('/fancytrusts show');check(configdata.shown==false,'original addon command not claimed');command('/vft show');check(configdata.shown==true,'new command show');frame();check(window_name=='VeryFancyTrusts - Compact','reopen defaults compact');click='Expanded Mode';frame();frame();print(n..' integration assertions including rebrand and command tests')

-- Responsive preset actions and flat Trust rows, using the actual entrypoint.
check(not button_locations['+ Ayame##detail900'],'no legacy nested name button')
click='Presets##tab';frame();check(button_locations['Summon preset']=='##presetactions','medium preset action rail');check(#child_stack==0,'medium child stack balanced')
window_width=1200;frame();check(button_locations['Summon preset']=='##presetdetailpane','wide detail action placement');check(#child_stack==0,'wide child stack balanced')
window_width=500;frame();check(button_locations['Summon preset']=='##presetdetailpane','narrow action fallback');check(#child_stack==0,'narrow child stack balanced')
click='Duplicate preset';frame();frame();check(seen('Preset name'),'duplicate opens editor');check(#configdata.presets==1,'duplicate does not save automatically');click='Cancel edit';frame();frame();check(seen('PRESET DETAILS'),'cancel returns to preset')
click='Delete preset';frame();frame();check(seen('Delete Saved?'),'delete requires confirmation');click='Cancel delete';frame();frame();check(#configdata.presets==1,'cancel preserves preset');check(#child_stack==0,'all child stacks balanced')
print(n..' integration assertions including v0.4.6 preset action placement')

click='Trusts##tab';frame();click='Compact Mode';frame();frame();check(configdata.compact_mode==true,'compact enabled');check(button_locations['Expanded Mode']~=nil and not button_locations['Skillchains##tab'],'compact only');check(button_locations['Release All Trusts##compact']~=nil,'release all visible');check(seen('Halver'),'active trust visible');check(window_name=='VeryFancyTrusts - Compact','independent compact window');check(compact_header_offset==12+window_width-132,'preset label shares right-aligned mode header');combo_pick=1;frame();check(configdata.compact_preset=='Saved','preset selection persists');check(#sent==1,'preset selection does not summon');click='Expanded Mode';frame();frame();check(configdata.compact_mode==false and button_locations['Compact Mode']~=nil,'return to Trusts');print(n..' integration assertions including compact mode')

check(window_name=='VeryFancyTrusts','expanded window restored');check(table_sizes['trustlibrary##v047'][2]==0,'library table uses remaining height');check(freeze_calls>0,'header freeze retained')
-- Clear the old outstanding summon through the normal zone event, then verify compact summon dispatch.
fire('zone_out');frame();click='Compact Mode';frame();frame();check(configdata.compact_preset=='Saved','preset remembered');click='Summon##compact2';frame();check(sent[#sent]=='/ma "Valaineral" <me>' and #sent==2,'compact summon uses guarded dispatch');click='Pending##compact3';frame();check(#sent==2,'pending action blocks next summon');fire('zone_out');frame();click='Release All Trusts##compact';frame();check(sent[#sent]=='/retr all' and #sent==3,'compact release all uses guarded dispatch');print(n..' integration assertions including mode switching, preset and action dispatch')
fire('zone_out');game.recasts=function()return {spells={[910]=207*60}}end;frame()
check(button_locations['03:27##compact2']~=nil,'compact recast shown in MM:SS')
check(button_locations['Active##compact1']~=nil,'compact active shown')
click='03:27##compact2';frame();check(#sent==3,'cooldown click blocked')
game.recasts=function()return {spells={[910]=9*60}}end;frame();check(button_locations['00:09##compact2']~=nil,'live countdown update')
game.recasts=function()return {spells={}}end;frame();check(button_locations['Summon##compact2']~=nil,'cooldown expires to ready')
print(n..' integration assertions including compact state rendering')
