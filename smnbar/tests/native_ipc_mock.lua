-- SMNBar v4.4.2.3 development test. Run from addon root with Lua 5.2+ or texlua.
-- Simulates host APIs; does not exercise VanaCore's native codec, renderer or game.
local function clone(v)
  if type(v)~='table' then return v end
  local x={}; for k,a in pairs(v) do x[k]=clone(a) end; return x
end
local function json(v)
  local t=type(v)
  if t=='string' then return '"'..v:gsub('[%z\1-\31\\"]',function(c) return string.format('\\u%04x',c:byte()) end)..'"' end
  if t=='number' or t=='boolean' then return tostring(v) end
  if t=='nil' then return 'null' end
  assert(t=='table','unsupported mock JSON type')
  local keys={}; for k in pairs(v) do keys[#keys+1]=k end
  table.sort(keys,function(a,b) return tostring(a)<tostring(b) end)
  local parts={}; for _,k in ipairs(keys) do parts[#parts+1]=json(tostring(k))..':'..json(v[k]) end
  return '{'..table.concat(parts,',')..'}'
end
local checks=0
local function check(condition,label)
  assert(condition,label); checks=checks+1; print('PASS '..label)
end
local function setbit(s,i,on)
  local idx=math.floor(i/8)+1; local mask=2^(i%8); local old=s:byte(idx)
  local present=math.floor(old/mask)%2==1
  if on~=present then old=old+(on and mask or -mask) end
  return s:sub(1,idx-1)..string.char(old)..s:sub(idx+1)
end
local function world()
  local w={time=1000,clients={},wire={},queue={},sent={},drop=nil,fail=nil,resource={abilities={},spells={}},names={abilities={},spells={}},next_id={abilities=0,spells=0}}
  function w:res(kind,name)
    local id=self.names[kind][name]
    if not id then
      self.next_id[kind]=self.next_id[kind]+1; id=self.next_id[kind]; self.names[kind][name]=id
      self.resource[kind][id]={recast_id=id}
    end
    return id
  end
  function w:encode(p)
    local raw=json(p); self.wire[raw]=clone(p); return raw
  end
  function w:flush()
    local n=0
    while #self.queue>0 do
      n=n+1; assert(n<10000,'handshake loop')
      local q=table.remove(self.queue,1)
      local c=self.clients[q.to]
      if c and c.online and c.events.ipc then
        for _,fn in pairs(c.events.ipc) do fn({message=q.raw}) end
      end
    end
  end
  function w:step(dt)
    self.time=self.time+dt
    for _,c in pairs(self.clients) do if c.online then c.ipc:Update(); c.actions:Update(); c.duo:Update() end end
    self:flush()
    for _,c in pairs(self.clients) do if c.online then c.duo:Update() end end
    self:flush()
  end
  function w:advance(seconds)
    for i=1,math.ceil(seconds/0.1) do self:step(0.1) end
  end
  function w:inject(to,p)
    self.queue[#self.queue+1]={to=to,raw=self:encode(p)}; self:flush()
  end
  function w:last(kind,from)
    for i=#self.sent,1,-1 do local p=self.sent[i].p; if p.kind==kind and p.id==from then return clone(p) end end
  end
  function w:add(id,pid,name,opts)
    opts=opts or {}
    local c={id=id,pid=pid,name=name,zone=10,online=true,focused=true,chat=false,zoning=false,commands={},events={},modules={},pet=nil,abilities=string.rep(string.char(255),224),spells=string.rep(string.char(255),128),recasts={abilities={},spells={}}}
    self.clients[id]=c
    local env=setmetatable({}, {__index=_G}); env._G=env; c.env=env
    env.vana={time={clock=function() return w.time end},clients={list=function()
      local list={}; for _,x in pairs(w.clients) do if x.online then list[#list+1]={pid=x.pid,name=x.name,self=x.id==id,main=x.id==1} end end; return list
    end},game={self=function() return c.id,c.zone end,zoning=function() return c.zoning end,pet=function() return c.pet end,abilities=function() return c.abilities end,spells=function() return c.spells end,recasts=function() return c.recasts end,entity_by_id=function(i) local x=w.clients[i]; return x and x.online and {id=i,name=x.name} or nil end,target=function() return nil end},
    chat={input=function() return '',c.chat end},system={focused=function() return c.focused end},
    gamedata={abilities=w.resource.abilities,spells=w.resource.spells,find=function(kind,n) return w:res(kind,n) end},
    json={encode=function(p) return w:encode(p) end,decode=function(raw) assert(w.wire[raw],'malformed mock JSON'); return clone(w.wire[raw]) end},
    ipc={send=function(raw)
      local p=assert(w.wire[raw]); w.sent[#w.sent+1]={p=clone(p),raw=raw}
      if w.fail and w.fail(p) then return false end
      if #raw>8000 then return false end
      for _,x in pairs(w.clients) do if x.online and x.id~=id and not (w.drop and w.drop(p,x)) then w.queue[#w.queue+1]={to=x.id,raw=raw} end end
      return true
    end}}
    env.vana.on=function(event,fn,key)
      if opts.no_ipc and event=='ipc' then return false end
      c.events[event]=c.events[event] or {}; c.events[event][key]=fn; return key
    end
    env.vana.off=function(event,key) local e=c.events[event]; if e and e[key] then e[key]=nil; return true end; return false end
    env.AshitaCore={GetResourceManager=function() return {GetAbilityByName=function(_,name) return {Name={name},Description={name}} end} end,
      GetChatManager=function() return {QueueCommand=function(_,_,line) c.commands[#c.commands+1]=line end} end}
    env.require=function(name)
      if c.modules[name] then return c.modules[name] end
      if name=='ffi' then return {} end
      if name=='textures' then
        local t={Buttons=function() return env.require('buttons') end,SpiritButtons=function() return env.require('spirit_buttons') end,JaButtons=function() return env.require('ja_buttons') end,
          PetDefinitions=function(_,name)
            for _,list in ipairs({env.require('buttons'),env.require('spirit_buttons')}) do for _,b in ipairs(list) do if b.name:lower()==(name or ''):lower() then return b.commands end end end; return {}
          end}
        c.modules[name]=t; return t
      end
      local f=assert(loadfile((opts.module_root or '.')..'/'..name..'.lua','t',env)); local m=f(); c.modules[name]=m; return m
    end
    c.ipc=env.require('ipc'); c.actions=env.require('actions'); c.duo=env.require('duo')
    c.actions:Start(); c.duo:Start(); c.ipc:Start({msa=function(d,p) return c.actions:ReceiveMSA(d,p) end,duo=function(d,p) return c.duo:ReceiveAction(d,p) end,data=function(d,p) return c.duo:ReceiveData(d,p) end})
    function c:learn(kind,name,on)
      local rid=w:res(kind,name); self[kind]=setbit(self[kind],rid+(kind=='abilities' and 512 or 0),on)
    end
    function c:counter(name) return self.ipc:Status().counters[name] or 0 end
    function c:stop() self.ipc:Stop(); self.duo:Stop(); self.actions:Stop(); self.online=false end
    return c
  end
  return w
end
local function pair()
  local w=world(); local a=w:add(1,101,'Lunez'); local b=w:add(2,102,'Market'); b.focused=false
  w:advance(0.5)
  assert(a.ipc:Ready(2) and b.ipc:Ready(1),'initial handshake')
  return w,a,b
end
local function click(c,name) local fn=c.actions:Get(name); return fn() end
local function command(c,n,s) return c.commands[n]==s end
-- Transport and actual controller integration.
do
  local w,a,b=pair()
  check(a.ipc:Status().ready==1 and b.ipc:Status().ready==1,'bidirectional handshake')
  check(click(a,'fenrir'),'MSA local summon dispatch'); w:flush()
  check(command(a,1,'/ma "fenrir" <me>') and command(b,1,'/ma "fenrir" <me>'),'MSA remote summon uses local controller')
  check(a:counter('ack_dispatched')==1 and a.ipc:Status().pending==0,'dispatch acknowledgment')
  local act=w:last('action',1); w:inject(2,act)
  check(#b.commands==1 and b:counter('duplicate_action')==1,'duplicate action suppressed')
  local bad=clone(act); bad.seq=bad.seq+100; bad.stamp=w.time-2.1; w:inject(2,bad)
  check(#b.commands==1 and b:counter('invalid_in')>=1,'stale action suppressed')
  local wrong=clone(act); wrong.seq=wrong.seq+100; wrong.target_session='1'; w:inject(2,wrong)
  check(#b.commands==1 and b:counter('wrong_session')>=1,'wrong recipient session suppressed')
end
do
  local w,a,b=pair(); a.pet={id=501,name='light spirit'}; b.pet={id=502,name='light spirit'}; b:learn('spells','thunder spirit',false)
  check(click(a,'thunder spirit'),'MSA swap begins locally'); w:flush()
  check(command(a,1,'/pet "release" <me>') and #b.commands==0,'unlearned remote summon does not release current pet')
  check(a:counter('ack_declined')==1,'recipient validation decline acknowledged')
  a.pet=nil; a.recasts.abilities[w:res('abilities','release')]=60; w:advance(2.2)
  check(command(a,2,'/ma "thunder spirit" <me>') and #b.commands==0,'confirmed local release then summon; remote unchanged')
end
do
  local w,a,b=pair(); a.pet={id=501,name='carbuncle'}; b.pet={id=502,name='carbuncle'}; w:advance(0.2)
  local fn=a.actions:GetPetAction('shining ruby',1,'<me>'); check(fn(),'MSA paired BP local dispatch'); w:flush()
  check(command(a,1,'/pet "shining ruby" <me>') and command(b,1,'/pet "glittering ruby" <me>'),'MSA complementary BP preserved')
  check(b:counter('action_sent')==0,'no receiver rebroadcast')
end
do
  local w,a,b=pair(); a.pet={id=501,name='carbuncle'}; b.pet={id=502,name='carbuncle'}; w:advance(0.2)
  local fn=a.actions:GetPetAction('healing ruby',2,'<stpc>'); check(fn(),'Healing Ruby II dispatch'); w:flush()
  check(command(a,1,'/pet "healing ruby ii" <me>') and command(b,1,'/pet "healing ruby ii" <me>'),'Healing Ruby II self target preserved')
end
do
  local w,a,b=pair(); a.pet={id=501,name='carbuncle'}; b.pet={id=502,name='carbuncle'}; a:learn('abilities','healing ruby ii',false); w:advance(0.2)
  local fn=a.actions:GetPetAction('healing ruby',2,'<stpc>'); check(fn(),'Healing Ruby I interactive local dispatch')
  check(command(a,1,'/pet "healing ruby" <stpc>') and #b.commands==0,'interactive MSA waits for outgoing confirmation')
  -- Minimal matching outgoing action packet (0x01A): target 2, category 9, resource ID.
  local bytes={}; for i=1,16 do bytes[i]=0 end
  bytes[5]=2; bytes[11]=9; local rid=w:res('abilities','healing ruby'); bytes[13]=rid%256; bytes[14]=math.floor(rid/256)
  local raw=string.char(table.unpack(bytes))
  for _,f in pairs(a.events.packet_out) do f({id=0x01A,data=raw,blocked=false}) end; w:flush()
  check(command(b,1,'/pet "healing ruby" Market'),'Healing Ruby I forwards resolved explicit target')
  for _,f in pairs(a.events.packet_out) do f({id=0x01A,data=raw,blocked=false}) end; w:flush()
  check(#b.commands==1,'interactive dispatch consumed once')
end
do
  local w,a,b=pair(); check(a.duo:Toggle(),'DUO mode toggle'); w:advance(1.3)
  check(a.duo:State() and a.duo:State().id==2,'DUO native snapshot selected')
  local main=a.duo:Buttons(false); local button
  for _,x in ipairs(main) do if x.name=='fenrir' then button=x end end
  check(button and a.duo:Click(button),'DUO remote click submitted'); w:flush()
  check(#a.commands==0 and command(b,1,'/ma "fenrir" <me>'),'DUO action executes only on peer')
  check(a:counter('ack_dispatched')==1,'DUO dispatch acknowledged')
  check(click(a,'carbuncle'),'DUO local summon dispatch'); w:flush()
  check(command(a,1,'/ma "carbuncle" <me>') and #b.commands==1,'DUO local action does not forward')
end
do
  local w,a,b=pair(); local c=w:add(3,103,'Third'); w:advance(5.5); a.duo:Toggle(); w:advance(1.3)
  check(a.ipc:Status().ready==2 and a.duo:State()==nil and a.duo.reason:find('Multiple'),'DUO multiple-peer guard')
  a.duo:Toggle(); check(click(a,'fenrir'),'MSA multiple-ready-peer dispatch'); w:flush()
  check(#b.commands==1 and #c.commands==1 and a:counter('ack_dispatched')==2,'MSA addressed per ready peer')
end
do
  local w,a,b=pair(); w.drop=function(p,x) return p.kind=='ack' and x.id==1 end
  check(a.ipc:Action(2,'msa',{kind='summon',name='fenrir',target_id=0}),'action accepted with lost ACK'); w:flush()
  check(a.ipc:Status().pending==1 and #b.commands==1,'transport accepted but ACK pending')
  local ack=w:last('ack',2); w:advance(1.2)
  check(a.ipc:Status().pending==0 and a:counter('ack_timeout')==1 and a:counter('unconfirmed')==1,'automatic timeout and cleanup')
  w:inject(1,ack)
  check(a:counter('unmatched_ack')==1 and #b.commands==1,'late ACK ignored; no automatic retry')
end
do
  local w,a,b=pair(); local old=w:last('hello',2)
  check(a.ipc:Action(2,'msa',{kind='summon',name='fenrir',target_id=0}),'pre-restart action accepted'); w:flush(); local action=w:last('action',1)
  b:stop(); w:advance(2.2)
  check(not a.ipc:Ready(2) and a.ipc:Status().pending==0,'offline peer removed')
  check(not a.ipc:Action(2,'msa',{kind='summon',name='fenrir',target_id=0}),'offline action withheld')
  local new=w:add(2,202,'Market'); w:advance(2.5)
  check(a.ipc:Ready(2) and new.ipc:Ready(1),'new process rediscovered and handshake restored')
  action.stamp=w.time; w:inject(2,action)
  check(#new.commands==0 and new:counter('wrong_session')==1,'old addressed action rejected by new session')
  check(a.ipc:Action(2,'msa',{kind='summon',name='fenrir',target_id=0}),'new session action accepted'); w:flush()
  check(#new.commands==1 and a:counter('ack_dispatched')==2,'new session action acknowledged')
end
do
  local w,a,b=pair(); local old=w:last('hello',2)
  b.ipc:Stop(); w:advance(15.5)
  check(not a.ipc:Ready(2),'listener liveness expires with process online')
  b.ipc:Start({msa=function(d,p) return b.actions:ReceiveMSA(d,p) end}); w:advance(5.5)
  check(a.ipc:Ready(2) and b.ipc:Ready(1),'same-PID listener restart recovers readiness')
  old.stamp=w.time; w:inject(1,old)
  check(a:counter('wrong_session')>=1,'retired session hello rejected')
end
do
  local w,a,b=pair()
  check(not a.ipc:Action(2,'msa',{kind='summon',name=string.rep('x',8000),target_id=0}),'oversized action rejected before send')
  check(a:counter('oversized_out')==1 and a.ipc:Status().pending==0,'oversized outbound cleanup')
  local p=w:last('hello',1); p.body={data=string.rep('x',8000)}; w:inject(2,p)
  check(b:counter('oversized_in')==1,'oversized inbound rejected before decode')
  w.queue[#w.queue+1]={to=2,raw='SMNBAR_NATIVE malformed'}; w:flush()
  check(b:counter('decode_errors')==1,'malformed JSON contained')
  w.fail=function(p) return p.kind=='action' end
  check(not a.ipc:Action(2,'msa',{kind='summon',name='fenrir',target_id=0}) and a:counter('transport_rejected')==1,'false native send handled')
  w.fail=nil
  check(a.ipc:Action(2,'msa',{kind='summon',name='fenrir',target_id=0}),'valid message after rejection'); w:flush()
  check(#b.commands==1 and a:counter('ack_dispatched')==1,'valid recovery acknowledged')
end
do
  local w=world(); local a=w:add(1,101,'Lunez',{no_ipc=true}); w:advance(0.5)
  check(not a.ipc:Supported(),'IPC registration failure exposed')
  check(click(a,'fenrir') and command(a,1,'/ma "fenrir" <me>'),'local action works without IPC')
end
do
  local w,a,b=pair(); b.chat=true
  check(click(a,'fenrir'),'local MSA dispatch while peer chat active'); w:flush()
  check(#a.commands==1 and #b.commands==0 and a:counter('ack_declined')==1,'remote chat guard preserved')
end
do
  local w,a,b=pair(); a.duo:Toggle()
  for i=1,1024 do b.recasts.spells[i]=0 end
  b.recasts.spells[w:res('spells','fenrir')]=120
  w:advance(1.3)
  local state=a.duo:State()
  check(state and state.recasts.spells[w:res('spells','fenrir')]==120,'DUO nonzero recast preserved in compact snapshot')
  local n=0; for _ in pairs(state.recasts.spells) do n=n+1 end
  check(n==1,'DUO zero recasts omitted without oversizing state')
  b.zone=11; w:advance(1.5)
  check(a.duo:State()==nil,'DUO same-zone selection invalidated on peer zone change')
  w:advance(4)
  check(a.ipc:Ready(2) and b.ipc:Ready(1),'new zone session handshakes')
  check(a.duo:State()==nil,'DUO does not select different-zone peer')
end
do
  local w,a,b=pair(); a.duo:Toggle(); w:advance(1.3)
  local main=a.duo:Buttons(false); local button
  for _,x in ipairs(main) do if x.name=='fenrir' then button=x end end
  check(button and a.duo:Click(button),'DUO action with snapshot pet identity submitted')
  b.pet={id=701,name='carbuncle'}; w:advance(0.2)
  check(#b.commands==0 and a:counter('ack_declined')==1,'DUO changed pet prevents stale action')
end
do
  local w,a,b=pair(); local p=w:last('hello',1)
  local raw=w:encode(p); local wrong=clone(p); wrong.v=2; w:inject(2,wrong)
  check(b:counter('invalid_in')>=1,'incompatible protocol version rejected')
  b.ipc:Stop(); w:advance(15.5)
  check(a.ipc:Status().peers[1].state=='unresponsive','unresponsive peer state reported')
  check(click(a,'fenrir') and #a.commands==1 and #b.commands==0,'MSA local action preserved when peer unresponsive')
  check(a:counter('no_ready_peer')==1,'no-ready-peer diagnostic counter')
end
do
  local w,a,b=pair(); w.drop=function(p) return p.kind=='ack' end
  for i=1,128 do assert(a.ipc:Action(2,'msa',{kind='summon',name='fenrir',target_id=0})) end
  check(a.ipc:Status().pending==128,'pending acknowledgment capacity bounded')
  check(not a.ipc:Action(2,'msa',{kind='summon',name='fenrir',target_id=0}) and a:counter('pending_full')==1,'pending overflow withheld')
  w:flush(); w:advance(1.3)
  check(a.ipc:Status().pending==0 and a:counter('ack_timeout')==128 and #b.commands==1,'bounded pending requests expire without retries')
end
-- Exercise the actual addon entrypoint, preferences command listener and UI
-- using mocked host rendering and texture APIs. No real GUI metrics implied.
do
  local w,a,b=pair(); local env=a.env
  a.ipc:Stop(); a.duo:Stop(); a.actions:Stop()
  local ashita_events, labels, tips, logs = {}, {}, {}, {}
  local selected, key_actions, writes = nil, 0, 0
  local colors, styles, children, widths, windows = 0,0,0,0,0
  for name in io.open("preferences.lua","r"):read("*a"):gmatch("ImGui[%w_]+") do env[name]=1 end
  env.addon={path='.'}
  env.ashita={events={register=function(event,key,fn) ashita_events[event]=fn end}}
  env.vana.imgui={GetIO=function() return {} end}
  env.bit={bor=function(...) return 0 end}
  env.print=function(s) logs[#logs+1]=s end
  local saved='scale=80\nlocked=true\nmode=duo\n'
  local files={}
  env.io={open=function(path,mode)
    if mode=='r' then return {read=function() return files[path] or saved end,close=function() return true end} end
    writes=writes+1; local buf=''; return {write=function(_,...) for _,v in ipairs({...}) do buf=buf..v end; return true end,close=function() files[path]=buf; return true end}
  end}
  env.os={remove=function(path) files[path]=nil; return true end,rename=function(a,b) files[b]=files[a]; files[a]=nil; return true end}
  local imgui=setmetatable({
    GetFontSize=function() return 12 end,GetWindowPos=function() return 0,0 end,GetWindowSize=function() return 100,48 end,
    GetCursorScreenPos=function() return 0,0 end,IsItemHovered=function() return true end,
    Text=function(s) tips[#tips+1]=s end,
    Button=function(label,size) labels[#labels+1]={label=label,width=size and size[1]}; return selected==label end
  },{__index=function() return function() end end})
  imgui.PushStyleColor=function() colors=colors+1 end
  imgui.PopStyleColor=function(n) colors=colors-(n or 1); assert(colors>=0) end
  imgui.PushStyleVar=function() styles=styles+1 end
  imgui.PopStyleVar=function(n) styles=styles-(n or 1); assert(styles>=0) end
  imgui.Begin=function() windows=windows+1; return true end
  imgui.End=function() windows=windows-1; assert(windows>=0) end
  imgui.BeginChild=function() children=children+1; return true end
  imgui.EndChild=function() children=children-1; assert(children>=0) end
  imgui.PushItemWidth=function() widths=widths+1 end
  imgui.PopItemWidth=function() widths=widths-1; assert(widths>=0) end
  imgui.SliderInt=function(label, value, lo, hi)
    if selected==label then value[1]=hi; return true end
    return false
  end
  env.vana.game.loading=function() return false end
  env.vana.game.party=function() return {members={{id=2,name='Market',active=true,slot=1,zone=10,hpp=100}}} end
  imgui.BeginCombo=function(label) return selected=='Market' or selected=='None' end
  imgui.Selectable=function(label) return selected==label end
  a.modules.common={}; a.modules.d3d8={}; a.modules.imgui=imgui
  local t=a.modules.textures
  t.Load=function() end; t.Unload=function() end
  t.Buttons=function() return {} end; t.SpiritButtons=function() return {} end
  t.JaButtons=function() return {} end; t.PetButtons=function() return {} end
  assert(loadfile('smnbar.lua','t',env))(); ashita_events.load()
  local prefs=env.require('preferences'); prefs:Update(a.actions:State())
  local cmd=a.events.command.smnbar_preferences
  local function command(line,blocked) return cmd({command=line,blocked=blocked}) end
  local function draw(click)
    labels={}; tips={}; selected=click; ashita_events.d3d_present(); selected=nil
    assert(colors==0 and styles==0 and children==0 and widths==0 and windows==0,"unbalanced GUI stack")
  end
  local function label(name) for _,x in ipairs(labels) do if x.label==name then return x end end end
  local function tip(word) for _,x in ipairs(tips) do if x:find(word,1,true) then return true end end end
  check(env.addon.version=='4.4.2.3','entrypoint version updated')
  check(not a.duo.enabled and prefs.values.scale==80 and prefs.values.locked and prefs.values.mode==nil,'startup DUAL and legacy appearance preference loading')
  check(not prefs.values.targetsync and prefs.values.partyleader=='None','legacy preferences default Target Sync off')
  command('/smnbar settings'); draw('Target Sync##nav'); draw('Off##targetsync'); check(prefs.values.targetsync,'settings Target Sync toggle on')
  draw('Market'); check(prefs.values.partyleader=='Market','Party Leader dropdown selection')
  draw('On##targetsync'); check(not prefs.values.targetsync and prefs.values.partyleader=='Market','toggle off retains leader')
  command('/smnbar settings')
  check(prefs.values.headers and prefs.values.avatar and prefs.values.avatarhp and prefs.values.multibox,'new preferences default enabled')
  w:advance(0.5)
  draw(); check(label('DUAL') and not label('REMOTE') and tip('coordinated actions') and tip('Lunez + Market'),'DUAL label and header')
  check(label('DUAL').width>=64,'mode control minimum width')
  check(command('/smnbar local') and a.duo.enabled and not b.duo.enabled,'LOCAL command is local only')
  b.pet={id=502,name='Fenrir',hpp=87}; a.pet={id=501,name='Garuda',hpp=63}; w:advance(1.3)
  draw(); check(label('LOCAL') and label('REMOTE') and tip('independent local / remote control'),'LOCAL and REMOTE labels and tooltip')
  check(tip('Lunez | Garuda | 63%') and tip('Market | Fenrir | 87%'),'independent headers display local and remote HP')
  command('/smnbar settings'); draw('General##nav'); draw('On##avatar')
  check(not prefs.values.avatar and prefs.values.avatarhp and tip('Lunez | 63%'),'settings avatar filter independent of HP')
  draw('On##headers'); check(not prefs.values.headers and not prefs.values.avatar and prefs.values.avatarhp,'header master preserves child preferences')
  draw('On##avatarhp'); check(prefs.values.avatarhp,'disabled child setting cannot change while headers hidden')
  draw('Off##headers'); draw('Off##avatar')
  draw('On##avatarhp'); check(not prefs.values.avatarhp and tip('Lunez | Garuda'),'settings HP filter independent of avatar name')
  draw('Off##avatarhp'); command('/smnbar settings')

  command('/smnbar settings'); draw('Layout##nav')
  check(label('Minimal##preset') and label('Compact##preset') and label('Standard##preset'),'Layout sidebar exposes all presets')
  draw('Standard##preset'); check(prefs.values.summon==54 and prefs.values.ability==41,'sidebar preset retains existing values')
  draw('##scale'); check(prefs.values.scale==150,'native slider applies preference')
  draw('##opacity'); check(prefs.values.opacity==100,'opacity slider respects range')
  imgui.SliderInt=function() error('unsupported native slider') end
  draw('+##hgap'); check(prefs.values.hgap==5,'slider failure uses existing increment fallback')
  draw('-##hgap'); check(prefs.values.hgap==4,'fallback decrement works')
  draw('About##nav'); check(tip('SMNBar v4.4.2.3') and not label('On##targetsync'),'About page displays version without other controls')
  draw('Restore defaults'); check(prefs.values.scale==100 and prefs.values.ability==32 and prefs.values.partyleader=='None','sidebar footer restores existing defaults')
  draw('Close'); check(not prefs.open,'sidebar Close closes settings')
  check(colors==0 and styles==0 and children==0 and widths==0 and windows==0,'menu style and window stacks balanced')
  -- Restore the original test scenario after exercising the new menu controls.
  prefs:Set('avatarhp',true); prefs:Set('partyleader','Market')
  check(command('/smnbar local') and a.duo.enabled,'LOCAL command idempotent')
  check(command('/SMNBAR DUAL') and not a.duo.enabled,'DUAL command case-insensitive')
  check(command('/smnbar dual') and not a.duo.enabled,'DUAL command idempotent')
  for _,old in ipairs({'sync','duo','msa','remote'}) do check(command('/smnbar '..old) and not a.duo.enabled and logs[#logs]:find('Invalid command'),'removed or indicator command rejected: '..old) end
  check(command('/smnbar local',true) and not a.duo.enabled,'blocked command does not change mode')
  check(command('/smnbar help') and logs[#logs]:find('local') and logs[#logs]:find('dual') and not logs[#logs]:find('sync'),'help includes canonical commands only')
  draw('DUAL'); check(a.duo.enabled,'GUI DUAL button toggles to LOCAL')
  draw('LOCAL'); check(not a.duo.enabled,'GUI LOCAL button toggles to DUAL')
  local key=ashita_events.key_data
  t.PetButtons=function() return {{action=function() key_actions=key_actions+1 end}} end
  key({key=0x29,down=true}); command('/smnbar local'); key({key=0x29,down=false})
  check(key_actions==0,'slash mode change cancels armed shortcut')
  key({key=0x29,down=true}); key({key=0x29,down=false})
  check(key_actions==1,'new shortcut press works after mode change')
  t.PetButtons=function() return {} end
  a.pet=nil; w:advance(0.2)
  check(click(a,'fenrir') and a.actions:Busy(),'busy state established by actual action controller')
  check(command('/smnbar dual') and a.duo.enabled and logs[#logs]:find('Wait for local action'),'busy slash mode switch refused')
  draw('LOCAL'); check(a.duo.enabled and tip('Wait for local action'),'busy GUI mode switch refused')
  check(command('/smnbar solo') and not a.duo.enabled and not a.ipc:Supported() and a.actions:Busy(),'SOLO disables IPC without interrupting local action')
  draw('SOLO'); check(label('SOLO') and not label('REMOTE') and not a.duo.enabled and tip('Lunez | No Pet'),'SOLO indicator and no-pet header')
  check(command('/smnbar local') and not a.duo.enabled and logs[#logs]:find('Multibox is disabled'),'LOCAL cannot override disabled Multibox')
  check(command('/smnbar dual') and not a.ipc:Supported(),'DUAL cannot override disabled Multibox')
  check(command('/smnbar ipc') and logs[#logs]:find('Multibox disabled'),'SOLO IPC status')
  check(not a.actions:ReceiveMSA({kind='summon',name='garuda',target_id=0},{id=2}),'SOLO rejects direct inbound action')
  check(command('/smnbar reset') and not prefs.values.multibox,'appearance reset preserves Multibox')
  check(command('/smnbar multibox on') and a.ipc:Supported() and not a.duo.enabled,'reenabling restores DUAL')
  w:advance(0.6); check(a.ipc:Ready(2) and b.ipc:Ready(1),'reenabling restores bidirectional peer discovery')
  command('/smnbar settings'); draw('Multibox##nav'); draw('On##multibox'); check(not prefs.values.multibox and not a.ipc:Supported(),'settings Multibox toggle stops IPC')
  draw('Off##multibox'); check(prefs.values.multibox and a.ipc:Supported(),'settings Multibox toggle restarts IPC'); command('/smnbar settings')
  check(command('/smnbar multibox off') and not a.ipc:Supported(),'explicit multibox off')
  prefs:Set('partyleader','Market')
  check(not prefs:Set('partyleader','bad=entry'),'invalid leader preference rejected')
  ashita_events.unload()
  check(not a.events.command.smnbar_preferences and writes>0,'command listener removed; preferences saved')
  ashita_events.load(); check(not a.duo.enabled and not a.ipc:Supported() and not prefs.values.multibox,'reload preserves SOLO preference'); check(prefs.values.partyleader=='Market' and not prefs.values.targetsync,'Target Sync preferences survive reload'); ashita_events.unload()
end
-- Header and remote snapshot edge cases.
do
  local w,a,b=pair(); local h=a.env.require('headers'); local v={avatar=true,avatarhp=true}
  check(h.Format('Lunez',{pet={name='LightSpirit',hpp=0}},v)=='Lunez | Light Spirit | 0%','spirit normalization and valid zero HP')
  check(h.Format('Lunez',{pet={name='Garuda',hpp=101}},v)=='Lunez | Garuda','invalid HP omitted')
  check(h.Format('Lunez',{pet={name='Garuda',hpp='87'}},v)=='Lunez | Garuda','nonnumeric HP omitted')
  check(h.Format('Lunez',{pet={name='Garuda',hpp=87}},{avatar=false,avatarhp=true})=='Lunez | 87%','HP independent of pet-name filter')
  check(h.Format('Lunez',{},v)=='Lunez | No Pet','no pet suppresses HP')
  check(h.Format('Lunez',nil,v)=='Lunez','unavailable state does not claim no pet')
  b.pet={id=502,name='Fenrir',hpp=87}; a.duo:Toggle(); w:advance(1.3)
  check(a.duo:State() and a.duo:State().pet.hpp==87,'remote snapshot carries HP')
  b.pet.hpp=0; w:advance(1.3); check(a.duo:State().pet.hpp==0,'remote HP refresh preserves zero')
  b.pet.hpp=nil; w:advance(1.3); check(a.duo:State().pet.hpp==nil,'missing remote HP supported')
  b.pet=nil; w:advance(1.3); check(a.duo:State().pet==nil,'remote release clears HP')
  b.pet={id=503,name='Garuda',hpp=100}; w:advance(1.3); check(a.duo:State().pet.hpp==100,'remote new pet HP')
  b.ipc:Stop(); w:advance(3.2); check(a.duo:State()==nil,'expired snapshot hidden')
end
do
  local w,a,b=pair(); a.actions:SetMultibox(false); a.ipc:Stop(); a.duo:Stop()
  local n=#w.sent; check(click(a,'fenrir') and command(a,1,'/ma "fenrir" <me>'),'SOLO local summon works')
  w:flush(); check(#b.commands==0 and #w.sent==n,'SOLO local action sends no IPC')

end
-- Optional interoperability check against an independently extracted baseline.
if arg and arg[1] then
  local w=world(); local a=w:add(1,101,'Lunez'); local b=w:add(2,102,'Market',{module_root=arg[1]})
  b.focused=false; w:advance(0.5)
  check(a.ipc:Ready(2) and b.ipc:Ready(1),'mixed current/baseline handshake')
  check(a.duo:Toggle(),'mixed-version LOCAL toggle'); w:advance(1.3)
  check(a.duo:State() and a.duo:State().id==2,'mixed-version snapshot')
  local main=a.duo:Buttons(false); local button
  for _,x in ipairs(main) do if x.name:lower()=='fenrir' then button=x end end
  check(button and a.duo:Click(button),'mixed-version remote action submitted'); w:flush()
  check(command(b,1,'/ma "fenrir" <me>') and a:counter('ack_dispatched')==1,'mixed-version remote action dispatched and acknowledged')
  local w2=world(); local x=w2:add(1,101,'Lunez',{module_root=arg[1]}); local y=w2:add(2,102,'Market'); y.focused=false; w2:advance(0.5)
  check(click(x,'fenrir'),'legacy-version coordinated action submitted'); w2:flush()
  check(command(y,1,'/ma "fenrir" <me>') and x:counter('ack_dispatched')==1,'legacy to new DUAL dispatch and ACK')
end
print('TOTAL '..checks..' checks passed')
