-- Avatar+ v5.x
-- Copyright 2026 Lunez (zhalls).
-- SPDX-License-Identifier: Apache-2.0
-- Native, local-machine IPC. Logical addressing is not authentication.
local I = { MAX_BYTES=8000, ACK_TIMEOUT=1, FRESHNESS=2, DISCOVERY=2, HEARTBEAT=5, LIVENESS=15 }
local KEY, TAG, VERSION = 'avatarplus_v500_ipc', 'AVATARPLUS_NATIVE', 1
local active, registered, local_peer
local registry, peers, pending, challenges, retired = {}, {}, {}, {}, {}
local next_scan, next_hello, next_update, sequence, last_epoch, handlers, stats
local function now() return vana.time.clock() end
local function uint(n) return type(n)=='number' and n>=0 and n<=4294967295 and n==math.floor(n) end
local function positive(n) return uint(n) and n>0 end
local function finite(n) return type(n)=='number' and n==n and n>-math.huge and n<math.huge end
local function token(s) return type(s)=='string' and #s<=24 and s:match('^%d+$')~=nil end
local function count(t) local n=0; for _ in pairs(t) do n=n+1 end; return n end
local function bump(k) stats[k]=(stats[k] or 0)+1 end
local function fresh(t,stamp,limit) return finite(stamp) and stamp<=t+0.25 and t-stamp<=limit end
local function cancel_for(id)
  for n,p in pairs(pending) do
    if id==nil or p.id==id then pending[n]=nil; bump('unconfirmed') end
  end
end
local function drop(id)
  local p=peers[id]
  if p then
    -- Preserve the most recent retired session for this character and PID.
    retired[id]={pid=p.pid,name=p.name,session=p.session}
    peers[id]=nil; cancel_for(id); bump('peer_lost')
  end
end
local function clear_context()
  cancel_for(nil); local_peer=nil; peers={}; challenges={}; retired={}; next_hello=0
end
local function scan(t)
  next_scan=t+I.DISCOVERY
  local ok,list=pcall(function() return vana.clients.list() end)
  if not ok or type(list)~='table' then
    bump('discovery_errors'); registry={}; clear_context(); return
  end
  local new={}; local changed=false
  for _,c in pairs(list) do
    if type(c)=='table' and positive(c.pid) and type(c.name)=='string' and #c.name>0 and #c.name<=64 then
      new[c.pid]={name=c.name:lower(),display=c.name,self=c.self==true}
      local old=registry[c.pid]
      if not old or old.name~=new[c.pid].name then changed=true end
    end
  end
  for pid in pairs(registry) do if not new[pid] then changed=true end end
  registry=new
  for id,p in pairs(peers) do
    local c=registry[p.pid]
    if not c or c.self or c.name~=p.name then drop(id) end
  end
  for id,p in pairs(retired) do
    if not registry[p.pid] or registry[p.pid].name~=p.name then retired[id]=nil end
  end
  if changed then next_hello=0 end
end
local function sync(t)
  if not active or not registered then return false end
  if t>=next_scan then scan(t) end
  local ok,id,zone,zoning=pcall(function()
    local i,z=vana.game.self(); return i,z,vana.game.zoning()
  end)
  local pid,entry
  for k,c in pairs(registry) do if c.self then pid,entry=k,c; break end end
  if not ok or not positive(id) or not uint(zone) or zoning or not entry then
    if local_peer then clear_context() end
    return false
  end
  if not local_peer or local_peer.id~=id or local_peer.zone~=zone or local_peer.pid~=pid or local_peer.name~=entry.name then
    clear_context()
    local epoch=math.max(math.floor(t*1000000),last_epoch+1)
    last_epoch=epoch; sequence=0
    local_peer={id=id,zone=zone,pid=pid,name=entry.name,session=string.format('%.0f',epoch)}
    next_hello=0
  end
  return true
end
local function next_seq()
  sequence=sequence+1
  return sequence
end
local function send(kind,peer,body,seq)
  if not local_peer then return false end
  local p=local_peer
  local msg={tag=TAG,v=VERSION,kind=kind,id=p.id,pid=p.pid,name=p.name,zone=p.zone,session=p.session,
    to=peer and peer.id or 0,target_session=peer and peer.session or '',seq=seq or next_seq(),stamp=now(),body=body or {}}
  local ok,raw=pcall(function() return vana.json.encode(msg,true) end)
  if not ok or type(raw)~='string' then bump('encode_errors'); return false end
  if #raw>I.MAX_BYTES then bump('oversized_out'); return false end
  local sent,accepted=pcall(function() return vana.ipc.send(raw) end)
  if not sent then bump('transport_errors'); return false end
  if accepted~=true then bump('transport_rejected'); return false end
  bump('sent'); return true
end
local function hello(peer,t)
  local seq=next_seq()
  challenges[seq]={time=t,id=peer and peer.id or 0,session=peer and peer.session or nil}
  if not send('hello',peer,{},seq) then challenges[seq]=nil end
end
local function known(p,t)
  local c=registry[p.pid]
  if not c and t>=next_scan-1.75 then scan(t); c=registry[p.pid] end
  return c and not c.self and c.name==p.name
end
local function remember(p,t)
  local old=peers[p.id]
  local dead=retired[p.id]
  if dead and dead.pid==p.pid and tonumber(p.session)<=tonumber(dead.session) then return nil end
  if old and old.pid==p.pid and tonumber(p.session)<tonumber(old.session) then return nil end
  if old and old.pid==p.pid and old.session==p.session then
    if old.name~=p.name or old.zone~=p.zone then return nil end
    old.last=t; return old,false
  end
  if old then drop(p.id) end
  local peer={id=p.id,pid=p.pid,name=p.name,zone=p.zone,session=p.session,last=t,ready=false,action_seq=0}
  peers[p.id]=peer
  return peer,true
end
local function ready(id,session,t)
  local p=peers[id]
  return p and p.ready and t-p.last<I.LIVENESS and (not session or p.session==session) and p or nil
end
local function handle(e)
  if not active or not registered or e.blocked or type(e.message)~='string' then return end
  local raw=e.message
  if not raw:find(TAG,1,true) then return end
  if #raw>I.MAX_BYTES then bump('oversized_in'); return end
  local ok,p=pcall(vana.json.decode,raw)
  if not ok or type(p)~='table' then bump('decode_errors'); return end
  if p.tag~=TAG then return end
  local t=now()
  if not sync(t) then return end
  if p.v~=VERSION or not positive(p.id) or p.id==local_peer.id or not positive(p.pid) or
     type(p.name)~='string' or not uint(p.zone) or not token(p.session) or not positive(p.seq) or
     not uint(p.to) or type(p.body)~='table' or not fresh(t,p.stamp,p.kind=='action' and I.FRESHNESS or 5) then
    bump('invalid_in'); return
  end
  -- Only discovery hello may be broadcast. All other traffic is session-addressed.
  if p.to~=local_peer.id and not (p.kind=='hello' and p.to==0) then return end
  if p.to~=0 and p.target_session~=local_peer.session then bump('wrong_session'); return end
  if not known(p,t) or not local_peer then bump('unknown_peer'); return end
  if p.kind=='hello' then
    local peer,new=remember(p,t)
    if not peer then bump('wrong_session'); return end
    send('welcome',peer,{ref=p.seq})
    if new then hello(peer,t) end
    return
  elseif p.kind=='welcome' then
    local c=challenges[p.body.ref]
    if not c or t-c.time>5 or (c.id~=0 and (c.id~=p.id or c.session~=p.session)) then return end
    local peer=remember(p,t)
    if not peer then bump('wrong_session'); return end
    if not peer.ready then bump('peer_ready') end
    peer.ready=true; peer.ever_ready=true
    return
  end
  local peer=ready(p.id,p.session,t)
  if not peer or peer.pid~=p.pid or peer.name~=p.name or peer.zone~=p.zone then bump('unknown_peer'); return end
  peer.last=t
  if p.kind=='ack' then
    local ref=p.body.ref
    local request=positive(ref) and pending[ref]
    if not request or request.id~=p.id or request.session~=p.session then bump('unmatched_ack'); return end
    if t>=request.deadline then pending[ref]=nil; bump('ack_timeout'); bump('unconfirmed'); return end
    if type(p.body.ok)~='boolean' then bump('invalid_in'); return end
    pending[ref]=nil
    if p.body.ok then bump('ack_dispatched') else bump('ack_declined') end
  elseif p.kind=='action' then
    if p.seq<=peer.action_seq then bump('duplicate_action'); return end
    peer.action_seq=p.seq -- consume before invoking game controller, even if declined
    local fn=handlers[p.body.route]
    local accepted=false
    if (p.body.route=='msa' or p.body.route=='duo') and type(fn)=='function' and type(p.body.intent)=='table' then
      local called,result=pcall(fn,p.body.intent,peer)
      if not called then bump('handler_errors') else accepted=result==true end
    else bump('invalid_in') end
    bump(accepted and 'action_dispatched' or 'action_declined')
    send('ack',peer,{ref=p.seq,ok=accepted})
  elseif p.kind=='data' and p.body.route=='duo' and type(p.body.data)=='table' then
    local fn=handlers.data
    if fn then local called=pcall(fn,p.body.data,peer); if not called then bump('handler_errors') end end
  else bump('invalid_in') end
end
local function receive(e)
  local ok=pcall(handle,e)
  if not ok then bump('handler_errors') end
end
function I:Start(callbacks)
  active=true; registered=false; local_peer=nil; registry={}; peers={}; pending={}; challenges={}; retired={}
  next_scan=0; next_hello=0; next_update=0; sequence=0; last_epoch=last_epoch or 0; handlers=callbacks or {}; stats={}
  local ok,result=pcall(function()
    if type(vana.ipc.send)~='function' or type(vana.json.encode)~='function' or type(vana.json.decode)~='function' or type(vana.clients.list)~='function' then return false end
    return vana.on('ipc',receive,KEY)
  end)
  registered=ok and (result==KEY or result==true)
  if not registered then
    pcall(function() vana.off('ipc',KEY) end)
    print('[Avatar+] Native IPC unavailable; local actions remain usable.')
  end
end
function I:Stop()
  active=false
  if registered then pcall(function() vana.off('ipc',KEY) end) end
  registered=false; clear_context(); registry={}; handlers={}
end
function I:PeerName(id)
  local p=peers and peers[id]; local c=p and registry[p.pid]
  return c and c.display or nil
end
function I:ReadyNames()
  local names={}
  if self:Supported() then
    for id,p in pairs(peers) do if self:Ready(id,p.session) then names[#names+1]=self:PeerName(id) or p.name end end
  end
  table.sort(names); return names
end
function I:Supported() return active and registered end
function I:Ready(id,session)
  return active and registered and local_peer~=nil and ready(id,session,now())~=nil or false
end
function I:Update()
  if not self:Supported() then return end
  local ok=pcall(function()
    local t=now()
    if t<next_update then return end
    next_update=t+0.1 -- periodic maintenance only; incoming ACKs enforce their exact deadline
    if not sync(t) then return end
    for n,p in pairs(pending) do
      if t>=p.deadline then pending[n]=nil; bump('ack_timeout'); bump('unconfirmed') end
    end
    -- Expiration is liveness loss, not retirement of the session. A later
    -- handshake from the same running process can make it ready again.
    for id,p in pairs(peers) do
      if t-p.last>=I.LIVENESS and p.ready then p.ready=false; cancel_for(id); bump('peer_lost') end
    end
    for n,c in pairs(challenges) do if t-c.time>5 then challenges[n]=nil end end
    if t>=next_hello then next_hello=t+I.HEARTBEAT; hello(nil,t) end
  end)
  if not ok then bump('handler_errors') end
end
function I:Action(id,route,intent,session)
  if not self:Supported() then return false end
  local ok,result=pcall(function()
    local t=now()
    if not sync(t) then return false end
    local p=ready(id,session,t)
    if not p then bump('peer_unavailable'); return false end
    if count(pending)>=128 then bump('pending_full'); return false end
    if route~='msa' and route~='duo' then return false end
    local seq=next_seq()
    pending[seq]={id=id,session=p.session,deadline=t+I.ACK_TIMEOUT}
    if not send('action',p,{route=route,intent=intent},seq) then pending[seq]=nil; return false end
    bump('action_sent'); return true
  end)
  if not ok then bump('handler_errors') end
  return ok and result==true
end
function I:BroadcastAction(route,intent)
  if not self:Supported() then return 0 end
  local targets={}
  for id,p in pairs(peers) do if self:Ready(id,p.session) then targets[#targets+1]={id=id,session=p.session} end end
  if #targets==0 then bump('no_ready_peer') end
  local n=0
  for _,p in ipairs(targets) do if self:Action(p.id,route,intent,p.session) then n=n+1 end end
  return n
end
function I:SendData(id,data,session)
  if not self:Supported() then return false end
  local ok,result=pcall(function()
    local t=now(); if not sync(t) then return false end
    local p=ready(id,session,t)
    return p and send('data',p,{route='duo',data=data}) or false
  end)
  if not ok then bump('handler_errors') end
  return ok and result==true
end
function I:BroadcastData(data)
  if not self:Supported() then return 0 end
  local targets={}
  for id,p in pairs(peers) do if self:Ready(id,p.session) then targets[#targets+1]={id=id,session=p.session} end end
  local n=0
  for _,p in ipairs(targets) do if self:SendData(p.id,data,p.session) then n=n+1 end end
  return n
end
function I:Status()
  local out={supported=self:Supported(),pending=pending and count(pending) or 0,ready=0,counters={},peers={}}
  if stats then for k,v in pairs(stats) do out.counters[k]=v end end
  if registry and peers then
    for pid,c in pairs(registry) do
      if not c.self then
        local entry={name=c.name,pid=pid,state='unverified'}
        for id,p in pairs(peers) do
          if p.pid==pid then
            entry.id=id
            if self:Ready(id,p.session) then entry.state='ready'; out.ready=out.ready+1
            elseif p.ever_ready then entry.state='unresponsive' end
            break
          end
        end
        out.peers[#out.peers+1]=entry
      end
    end
    table.sort(out.peers,function(a,b) return a.pid<b.pid end)
  end
  return out
end
function I:PrintStatus()
  local s=self:Status()
  print(string.format('[Avatar+] IPC: %s | ready peers=%d | pending=%d',s.supported and 'available' or 'unavailable',s.ready,s.pending))
  for _,p in ipairs(s.peers) do print(string.format('[Avatar+] Peer: %s (PID %d) %s',p.name,p.pid,p.state)) end
  local fields={}; for k,v in pairs(s.counters) do fields[#fields+1]=k..'='..v end; table.sort(fields)
  if #fields>0 then print('[Avatar+] '..table.concat(fields,' | ')) end
end
return I
