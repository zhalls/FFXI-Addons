-- Independent mocked runtime tests for SMNBar Target Sync. Run from addon root.
local S=require('target_sync')
local now,reads,sets=0,0,0
local self_id,self_zone=1,10
local loading,zoning,fail=false,false,false
local me={id=1,name='Market',hpp=100,status=0,index=101,valid_target=true}
local leader={id=2,name='Lunez',hpp=100,status=0,index=102,party_slot=1,valid_target=true,target_index=201}
local member={id=2,name='Lunez',active=true,slot=1,zone=10,hpp=100}
local entities={[201]={id=301,index=201,valid_target=true},[202]={id=302,index=202,valid_target=true},[101]=me,[102]=leader}
local target={index=0,id=0,active=false}
local function read(v) reads=reads+1; return v end
vana={time={clock=function() return read(now) end},game={
  self=function() reads=reads+1; return self_id,self_zone end,
  zoning=function() return read(zoning) end,loading=function() return read(loading) end,
  party=function() return read({members={{id=1,name='Market',slot=0,active=true},member,{id=3,name='Other',slot=6,active=true}}}) end,
  entity_by_id=function(id) return read(id==1 and me or id==2 and leader or nil) end,
  entity=function(idx) return read(entities[idx]) end,
  target=function() return read(target) end,
  set_target=function(idx) sets=sets+1; if fail then return false end; target={index=idx,id=entities[idx].id,active=true}; return true end,
}}
local v={targetsync=false,partyleader='Lunez'}
local s={id=1,zone=10,zoning=false}
local checks=0
local function check(c,label) assert(c,label); checks=checks+1; print('PASS '..label) end
local function tick(dt,busy) now=now+(dt or 0.02); S:Update(v,s,busy) end
local function clear() target={index=0,id=0,active=false} end
tick(); check(reads==0 and sets==0,'disabled performs no API reads')
v.targetsync=true; v.partyleader='None'; tick(); check(reads==0,'no selected leader performs no API reads')
v.partyleader='Lunez'; tick(); check(sets==1 and target.id==301,'initial target acquisition')
local old=reads; tick(0.001); check(sets==1 and reads==old+1,'frame throttle skips polling')
tick(); check(sets==1,'matched identity avoids redundant writes')
leader.target_index=202; tick(); check(sets==2 and target.id==302,'new hostile target')
leader.target_index=0; tick(); check(sets==2 and target.id==302,'cleared leader target preserves follower target')
leader.target_index=101; tick(); check(target.id==1,'leader targets follower')
leader.target_index=102; tick(); check(target.id==2,'leader targets self')
leader.index=103; leader.target_index=201; tick(); check(target.id==301,'leader index change resolved by server ID')
leader.target_index=202; local n=sets; target.menu_open=true; tick(); check(sets==n,'menu blocks retargeting'); target.menu_open=false
 target.sub_active=true; tick(); check(sets==n,'subtarget blocks retargeting'); target.sub_active=false
 tick(0.02,true); check(sets==n,'SMNBar action lock blocks retargeting')
 me.status=1; tick(); check(sets==n,'engaged follower blocked'); me.status=0
 me.hpp=0; tick(); check(sets==n,'dead follower blocked'); me.hpp=100
 leader.hpp=0; tick(); check(sets==n,'dead leader blocked'); leader.hpp=100
 entities[202].valid_target=false; tick(); check(sets==n,'invalid target blocked'); entities[202].valid_target=true
 fail=true; tick(); check(sets==n+1,'failed acquisition attempted'); tick(); check(sets==n+1,'same failed target suppressed')
 tick(3.1); check(sets==n+2,'failed target eligible after retry interval')
 leader.target_index=201; clear(); fail=false; tick(); check(sets==n+3 and target.id==301,'new target bypasses old retry timer')
 entities[201].id=303; tick(); check(target.id==303,'same index with different server ID reacquired')
 member.active=false; leader.target_index=202; n=sets; tick(0.6); check(sets==n,'party departure invalidates leader')
 member.active=true; member.zone=11; tick(0.6); check(sets==n,'different zone leader rejected')
 member.zone=10; tick(0.6); check(sets==n+1 and target.id==302,'party rejoin restores sync')
 leader.target_index=201; n=sets; zoning=true; tick(); check(sets==n,'zoning prevents acquisition'); zoning=false
 loading=true; tick(); check(sets==n,'loading prevents acquisition'); loading=false
 self_zone=11; tick(); check(sets==n,'stale zone state prevents acquisition'); self_zone=10
 tick(); check(sets==n+1,'zone recovery resumes synchronization')
 leader.party_slot=6; leader.target_index=202; n=sets; tick(); check(sets==n,'alliance member excluded'); leader.party_slot=1
 local choices=S:Choices(1); check(#choices==1 and choices[1]=='Lunez','dropdown excludes self and alliance')
 v.targetsync=false; old=reads; tick(); check(reads==old and sets==n,'disable stops API reads immediately')
 v.targetsync=true; tick(); check(sets==n+1,'reenable resumes')
 S:Reset(); clear(); tick(); check(target.id==302,'reset clears cached state')
 print('TOTAL '..checks..' Target Sync checks passed')
