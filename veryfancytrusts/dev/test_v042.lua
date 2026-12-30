local n=0;local function check(x,m)assert(x,m);n=n+1 end
local O=require('trust_observer');local I=require('trust_identity');local S=require('trust_source_identity');local D=require('trust_weaponskills')
local count,unique,verified=0,0,0
local baseline={data={observations={}}};local assignment_count,empty_count=0,0
for id in pairs(D.trusts)do local inv=O.inventory(baseline,id);assignment_count=assignment_count+#inv;if #inv==0 then empty_count=empty_count+1 end end
check(assignment_count==163,'base assignments');check(empty_count==72,'unknown placeholders explain 235 with one new WS');check(D.trusts[992] and D.trusts[993] and D.trusts[994] and D.trusts[995] and D.trusts[996],'Ark Angels legitimate')
for id,fp in pairs(S) do
    count=count+1; check(D.trusts[id]~=nil,'source catalog ID');local f=I.fingerprints[id] or fp
    local resolved=O.identify(I.normalize(f.name),f.model)
    if resolved==id then unique=unique+1 end
    if I.fingerprints[id] then check(resolved==id,'live fingerprint retained');verified=verified+1 end
end
check(count==120,'catalog size');check(verified==19,'verified count');check(unique>=100,'expanded identity coverage');check(not O.identify('halver',999),'wrong model rejected');check(O.identify('volker',3007)==903,'new source fingerprint');check(O.identify('tenzen',3012)==908 and O.identify('tenzen',3097)==1014,'variants distinct')
local store={data={observations={[910]={'Sanguine Blade','Death Blossom','Unknown Move'}}},save=function()return true end}
local found={};for _,r in ipairs(O.inventory(store,910))do found[r.name]=r end
check(found['Sanguine Blade'].key=='ws:47' and #found['Sanguine Blade'].properties==0,'Sanguine no-chain mapped');check(found['Death Blossom'].inferred and found['Death Blossom'].definition,'unique standard mapped');check(not found['Unknown Move'].definition,'unknown remains unknown')
local me={id=11,index=1,name='Tester'};local t={id=12,index=2,name='Volker',models={3007},trust_owner_index=1};local game={self=function()return 11,100 end,entity_by_id=function()return me end,entity=function(i)return i==1 and me or t end,party=function()return {members={{id=11,target_index=1,active=true,slot=0},{id=12,target_index=2,active=true,slot=1}}}end,zoning=function()return false end}
local rec=O.new(store,game,function()return 100 end);local function observe(name)rec.receive({mode=110,message='Volker readies '..name..'.'});rec.receive({mode=25,message='Volker uses '..name..'.'})end
observe('Death Blossom');check(store.data.observations[903][1]=='Death Blossom','new identity capture');store.data.enabled=false;observe('New Move');check(#store.data.observations[903]==1,'disabled');store.data.enabled=true;t.trust_owner_index=99;observe('New Move');check(#store.data.observations[903]==1,'foreign denied')
local labels,rows,clicks,cells={},0,{},{};local ui=setmetatable({BeginChild=function()return true end},{__index=function()return function()end end})
local draw=require('skillchain_ui').new({ui=ui,button=function(s)return clicks[s]end,colors={blue={},gray={}},text=function(s)labels[#labels+1]=s end,width=function()return 900 end,cell=function(s)cells[#cells+1]=s end,table=function(k,h,w,render)render(function(fn)rows=rows+1;fn(function()end)end)end,meta=function()return {jobs='SAM'}end,family=I.family},store,rec)
local catalog={{id=900,name='Ayame'},{id=1010,name='Zeid II'},{id=896,name='Shantotto'},{id=777,name='AAEV'}};local learned={[900]=true,[1010]=true,[896]=true,[777]=true}
local function seen(str)for _,x in ipairs(labels)do if x:find(str,1,true)then return true end end end
local expected=#O.inventory(store,900)+#O.inventory(store,1010);draw(catalog,learned);check(rows==expected,'no placeholder or internal ID rows');check(seen('1 Trusts with no known WS'),'coverage separate');check(cells[1]=='Ayame','default alphabetical sorting');clicks={['Ascending##wsdesc']=true};cells={};rows=0;draw(catalog,learned);check(cells[1]=='Zeid II','descending sorting');clicks={['Party Analysis##sc']=true};rows=0;draw(catalog,learned,{{name='Ayame',model=3004},{name='Zeid',model=3086},{name='Unknown',model=0}});check(seen('Identified: 2 | Unresolved: 1'),'party identity count');check(rows==2+#O.pair(store,900,1010)+#O.pair(store,1010,900),'party pairs both directions');print(n..' v0.4.2 assertions passed; '..unique..'/120 unique source/observed name-model identities; '..verified..' previously live-validated')
