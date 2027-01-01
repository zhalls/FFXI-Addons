-- Avatar+ v5.0.0.1 REN04 development test. Run from addon root with Lua 5.2+ or texlua.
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
      self.resource[kind][id]={recast_id=id,name=name,description="Native metadata for "..name}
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
    local c={id=id,pid=pid,name=name,zone=10,job=15,online=true,focused=true,chat=false,zoning=false,commands={},events={},modules={},pet=nil,abilities=string.rep(string.char(255),224),spells=string.rep(string.char(255),128),recasts={abilities={},spells={}}}
    self.clients[id]=c
    local env=setmetatable({}, {__index=_G}); env._G=env; c.env=env
    env.vana={time={clock=function() return w.time end},clients={list=function()
      local list={}; for _,x in pairs(w.clients) do if x.online then list[#list+1]={pid=x.pid,name=x.name,self=x.id==id,main=x.id==1} end end; return list
    end},game={self=function() return c.id,c.zone,c.job end,zoning=function() return c.zoning end,pet=function() return c.pet end,abilities=function() return c.abilities end,spells=function() return c.spells end,recasts=function() return c.recasts end,entity_by_id=function(i) local x=w.clients[i]; return x and x.online and {id=i,name=x.name} or nil end,target=function() return nil end},
    chat={input=function() return '',c.chat end,run=function(line,mode,from_addon) assert(mode==1 and from_addon==true,'native dispatch contract'); c.commands[#c.commands+1]=line end},system={focused=function() return c.focused end},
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
    env.require=function(name)
      assert(name ~= "common" and name ~= "sugar" and name ~= "switch" and name ~= "imgui", "unexpected compatibility utility import: "..name)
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
  check(click(a,'fenrir'),'SYNC local summon dispatch'); w:flush()
  check(command(a,1,'/ma "fenrir" <me>') and command(b,1,'/ma "fenrir" <me>'),'SYNC remote summon uses local controller')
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
  check(click(a,'thunder spirit'),'SYNC swap begins locally'); w:flush()
  check(command(a,1,'/pet "release" <me>') and #b.commands==0,'unlearned remote summon does not release current pet')
  check(a:counter('ack_declined')==1,'recipient validation decline acknowledged')
  a.pet=nil; a.recasts.abilities[w:res('abilities','release')]=60; w:advance(2.2)
  check(command(a,2,'/ma "thunder spirit" <me>') and #b.commands==0,'confirmed local release then summon; remote unchanged')
end
do
  local w,a,b=pair(); a.pet={id=501,name='carbuncle'}; b.pet={id=502,name='carbuncle'}; w:advance(0.2)
  local fn=a.actions:GetPetAction('shining ruby',1,'<me>'); check(fn(),'SYNC paired BP local dispatch'); w:flush()
  check(command(a,1,'/pet "shining ruby" <me>') and command(b,1,'/pet "glittering ruby" <me>'),'SYNC complementary BP preserved')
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
  check(command(a,1,'/pet "healing ruby" <stpc>') and #b.commands==0,'interactive SYNC waits for outgoing confirmation')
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
  local w,a,b=pair(); check(a.duo:Toggle(),'LOCAL / REMOTE mode toggle'); w:advance(1.3)
  check(a.duo:State() and a.duo:State().id==2,'LOCAL / REMOTE native snapshot selected')
  local main=a.duo:Buttons(false); local button
  for _,x in ipairs(main) do if x.name=='fenrir' then button=x end end
  check(button and a.duo:Click(button),'LOCAL / REMOTE remote click submitted'); w:flush()
  check(#a.commands==0 and command(b,1,'/ma "fenrir" <me>'),'LOCAL / REMOTE action executes only on peer')
  check(a:counter('ack_dispatched')==1,'LOCAL / REMOTE dispatch acknowledged')
  check(click(a,'carbuncle'),'LOCAL / REMOTE local summon dispatch'); w:flush()
  check(command(a,1,'/ma "carbuncle" <me>') and #b.commands==1,'LOCAL / REMOTE local action does not forward')
end
do
  local w,a,b=pair(); local c=w:add(3,103,'Third'); w:advance(5.5); a.duo:Toggle(); w:advance(1.3)
  check(a.ipc:Status().ready==2 and a.duo:State()==nil and a.duo.reason:find('Multiple'),'LOCAL / REMOTE multiple-peer guard')
  a.duo:Toggle(); check(click(a,'fenrir'),'SYNC multiple-ready-peer dispatch'); w:flush()
  check(#b.commands==1 and #c.commands==1 and a:counter('ack_dispatched')==2,'SYNC addressed per ready peer')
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
  w.queue[#w.queue+1]={to=2,raw='AVATARPLUS_NATIVE malformed'}; w:flush()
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
  check(click(a,'fenrir'),'local SYNC dispatch while peer chat active'); w:flush()
  check(#a.commands==1 and #b.commands==0 and a:counter('ack_declined')==1,'remote chat guard preserved')
end
do
  local w,a,b=pair(); a.duo:Toggle()
  for i=1,1024 do b.recasts.spells[i]=0 end
  b.recasts.spells[w:res('spells','fenrir')]=120
  w:advance(1.3)
  local state=a.duo:State()
  check(state and state.recasts.spells[w:res('spells','fenrir')]==120,'LOCAL / REMOTE nonzero recast preserved in compact snapshot')
  local n=0; for _ in pairs(state.recasts.spells) do n=n+1 end
  check(n==1,'LOCAL / REMOTE zero recasts omitted without oversizing state')
  b.zone=11; w:advance(1.5)
  check(a.duo:State()==nil,'LOCAL / REMOTE same-zone selection invalidated on peer zone change')
  w:advance(4)
  check(a.ipc:Ready(2) and b.ipc:Ready(1),'new zone session handshakes')
  check(a.duo:State()==nil,'LOCAL / REMOTE does not select different-zone peer')
end
do
  local w,a,b=pair(); a.duo:Toggle(); w:advance(1.3)
  local main=a.duo:Buttons(false); local button
  for _,x in ipairs(main) do if x.name=='fenrir' then button=x end end
  check(button and a.duo:Click(button),'LOCAL / REMOTE action with snapshot pet identity submitted')
  b.pet={id=701,name='carbuncle'}; w:advance(0.2)
  check(#b.commands==0 and a:counter('ack_declined')==1,'LOCAL / REMOTE changed pet prevents stale action')
end
do
  local w,a,b=pair(); local p=w:last('hello',1)
  local raw=w:encode(p); local wrong=clone(p); wrong.v=2; w:inject(2,wrong)
  check(b:counter('invalid_in')>=1,'incompatible protocol version rejected')
  b.ipc:Stop(); w:advance(15.5)
  check(a.ipc:Status().peers[1].state=='unresponsive','unresponsive peer state reported')
  check(click(a,'fenrir') and #a.commands==1 and #b.commands==0,'SYNC local action preserved when peer unresponsive')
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
  local labels, tips, logs = {}, {}, {}
  local selected, key_actions, writes = nil, 0, 0
  local backgrounds, alphas = {}, {}
  local title_colors, panel_heights, knobs = {}, {}, 0
  local rectangles=0
  local colors, styles, children, widths, windows, fonts = 0,0,0,0,0,0
  local C = env.require("ui_constants")
  env.addon={path='.'}
  env.ashita=nil
  local input_io = {}
  env.vana.imgui={GetIO=function() return input_io end}
  env.vana.fs={exists=function(path) return path:find("Inter",1,true)~=nil end}
  env.bit={bor=function(...) local r=0; for _,v in ipairs({...}) do local p=1; while v>0 do if v%2==1 and math.floor(r/p)%2==0 then r=r+p end; v=math.floor(v/2); p=p*2 end end; return r end, band=function(a,b) local r,p=0,1; a=a%4294967296; b=b%4294967296; while a>0 and b>0 do if a%2==1 and b%2==1 then r=r+p end; a=math.floor(a/2); b=math.floor(b/2); p=p*2 end; return r end, rshift=function(a,b) return math.floor((a%4294967296)/2^b) end}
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
  imgui.AddFontFromFileTTF=function(path) return path end
  imgui.PushFont=function() fonts=fonts+1 end
  imgui.PopFont=function() fonts=fonts-1; assert(fonts>=0) end
  imgui.PushStyleColor=function(k,v) colors=colors+1; if k==C.ImGuiCol_WindowBg then backgrounds[#backgrounds+1]=v end; if k==C.ImGuiCol_TitleBg or k==C.ImGuiCol_TitleBgActive or k==C.ImGuiCol_TitleBgCollapsed then title_colors[k]=v end end
  imgui.SetNextWindowBgAlpha=function(v) alphas[#alphas+1]=v end
  imgui.PopStyleColor=function(n) colors=colors-(n or 1); assert(colors>=0) end
  imgui.PushStyleVar=function() styles=styles+1 end
  imgui.PopStyleVar=function(n) styles=styles-(n or 1); assert(styles>=0) end
  local native_close=false
  imgui.Begin=function(name,open,flags)
    assert(type(open)=='table' and open[1]==true and type(flags)=='number')
    if name=='Avatar+ Settings' then
      assert(flags==64,'settings auto-fit flag')
      if native_close then open[1]=false end
    end
    windows=windows+1; return true
  end
  imgui.End=function() windows=windows-1; assert(windows>=0) end
  imgui.BeginChild=function(name,size,child_flags,window_flags) assert(child_flags==0 and window_flags==0); children=children+1; if name=="##avatarplus_settings_panel" then panel_heights[#panel_heights+1]=size[2] end; return true end
  imgui.GetWindowDrawList=function() return {AddCircleFilled=function() knobs=knobs+1 end,AddRectFilled=function() rectangles=rectangles+1 end} end
  imgui.GetItemRectMin=function() return 10,10 end
  imgui.GetItemRectMax=function() return 110,50 end
  imgui.EndChild=function() children=children-1; assert(children>=0) end
  imgui.PushItemWidth=function() widths=widths+1 end
  imgui.PopItemWidth=function() widths=widths-1; assert(widths>=0) end
  local drag_active, drag_finished, drag_value, slider_input, slider_format = false,false,nil,nil,nil
  imgui.IsItemActive=function() return drag_active end
  imgui.IsItemDeactivatedAfterEdit=function() return drag_finished end
  imgui.SliderInt=function(label, value, lo, hi, format)
    if label=='##fontscale' then
      slider_input=value[1]; slider_format=format
      if drag_value then value[1]=drag_value; return true end
    end
    if selected==label then value[1]=hi; return true end
    return false
  end
  env.vana.game.loading=function() return false end
  env.vana.game.party=function() return {members={{id=2,name='Market',active=true,slot=1,zone=10,hpp=100}}} end
  imgui.BeginCombo=function(label) return selected=='Market' or selected=='None' or selected=='Rajdhani' or selected=='Inter' or selected=='Arcane Glass' or selected=='Modern Tactical' or selected=='Aetheric Gold' or require('theme'):Valid(selected) end
  imgui.Selectable=function(label) return selected==label end
  imgui.Checkbox=function(label,value) labels[#labels+1]={label=label}; if selected==label then value[1]=not value[1]; return true end; return false end
  a.modules.d3d8={}; imgui.GetIO=function() return input_io end; env.vana.imgui=imgui
  local t=a.modules.textures
  t.Load=function() end; t.Unload=function() end
  t.Buttons=function() return {} end; t.SpiritButtons=function() return {} end
  t.JaButtons=function() return {} end; t.PetButtons=function() return {} end
  assert(loadfile('avatarplus.lua','t',env))(); a.events.load.avatarplus_load()
  local prefs=env.require('preferences'); prefs:Update(a.actions:State())
  local cmd=a.events.command.avatarplus_preferences
  local function command(line,blocked) return cmd({command=line,blocked=blocked}) end
  local function draw(click)
    labels={}; tips={}; backgrounds={}; alphas={}; selected=click; a.events.present.avatarplus_present(); selected=nil
    assert(colors==0 and styles==0 and children==0 and widths==0 and windows==0 and fonts==0,"unbalanced GUI stack")
  end
  local function label(name) for _,x in ipairs(labels) do if x.label==name then return x end end end
  local function tip(word) for _,x in ipairs(tips) do if x:find(word,1,true) then return true end end end
  check(env.addon.version=='5.0.0.1','entrypoint version updated')
  check(env.addon.name=='avatarplus' and env.addon.author=='Lunez (zhalls)','REN02 native identity and maintainer metadata')
  check(env.addon.desc=='A native VanaCore addon for Summoner management, multibox coordination and avatar control in Final Fantasy XI.','REN02 approved description')
  check(a.events.packet_out.avatarplus_v5_action and not a.events.packet_out.smnbar_v4_action,'REN02 action event namespace')
  check(type(cmd)=='function' and not a.events.command.smnbar_preferences,'REN03 sole command event key')
  local before_open=prefs.open
  local before_scale=prefs.values.scale
  for _,line in ipairs({'/smnbar','/SMNBAR settings','/avatarplus','/avatar+','/avp','/avatarx','/avatarx settings','/ma "Fenrir" <me>'}) do
    check(command(line)==nil and prefs.open==before_open and prefs.values.scale==before_scale,'unrelated or retired command ignored: '..line)
  end
  check(command('/avatar') and prefs.open,'bare command opens settings')
  check(command('/avatar') and prefs.open,'bare command is idempotent')
  check(command('/avatar settings') and not prefs.open,'settings command toggles closed')
  check(command('/avatar scale 50') and prefs.values.scale==50,'minimum scale command')
  check(command('/AVATAR SCALE 150  ') and prefs.values.scale==150,'maximum scale command and case/whitespace handling')
  for _,n in ipairs({'49','151','80.5'}) do
    check(command('/avatar scale '..n) and prefs.values.scale==150 and logs[#logs]:find('/avatar help',1,true),'invalid scale rejected: '..n)
  end
  check(command('/avatar unlock') and not prefs.values.locked,'unlock command')
  check(command('/avatar lock') and prefs.values.locked,'lock command')
  check(command('/avatar scale 80') and prefs.values.scale==80,'restore initial scale for scenario')
  check(command('/avatar help') and logs[#logs]:find('/avatar',1,true) and not logs[#logs]:find('/smnbar',1,true) and logs[#logs]:find('[Avatar+]',1,true),'help uses new command')
  check(command('/avatar perf') and logs[#logs]:find('/avatar perf start',1,true),'bare perf usage uses new command')
  local perf=env.require('performance')
  check(not perf.active,'profiler starts disabled')
  command('/avatar perf start',true); check(not perf.active,'blocked profiler command ignored')
  check(command('/avatar perf start') and perf.active,'profiler command starts locally')
  draw(); command('/avatar perf report')
  check(command('/avatar perf stop') and not perf.active,'profiler command stops')
  check(command('/avatar perf reset') and not perf.active,'profiler reset stays disabled')

  check(not a.duo.enabled and prefs.values.scale==80 and prefs.values.locked and prefs.values.mode==nil,'startup SYNC and legacy appearance preference loading')
  check(not prefs.values.targetsync and prefs.values.partyleader=='None','legacy preferences default Target Sync off')
  command('/avatar settings'); draw('Target Sync##nav'); draw('Off##targetsync'); check(prefs.values.targetsync,'settings Target Sync toggle on')
  draw('Market'); check(prefs.values.partyleader=='Market','Party Leader dropdown selection')
  draw('On##targetsync'); check(not prefs.values.targetsync and prefs.values.partyleader=='Market','toggle off retains leader')
  command('/avatar settings')
  check(prefs.values.headers and prefs.values.avatar and prefs.values.avatarhp and prefs.values.multibox,'new preferences default enabled')
  w:advance(0.5)
  draw(); check(label('SYNC') and not label('REMOTE') and tip('coordinated actions') and tip('Lunez + Market'),'SYNC label and header')
  check(label('SYNC').width>=64,'mode control minimum width')
  check(command('/avatar local') and a.duo.enabled and not b.duo.enabled,'LOCAL command is local only')
  b.pet={id=502,name='Fenrir',hpp=87}; a.pet={id=501,name='Garuda',hpp=63}; w:advance(1.3)
  draw(); check(label('LOCAL') and label('REMOTE') and tip('independent local / remote control'),'LOCAL and REMOTE labels and tooltip')
  check(tip('Lunez | Garuda | 63%') and tip('Market | Fenrir | 87%'),'independent headers display local and remote HP')
  command('/avatar settings'); draw('General##nav'); draw(); check(tip('v5.0.0.1  |  Character preferences') and not tip('v4.4.4.0') and not tip('/  Configuration') and label('Close'),'compact settings header uses current version and close button'); check(knobs>0,'settings switch draws native knob'); check(title_colors[C.ImGuiCol_TitleBg] and title_colors[C.ImGuiCol_TitleBgActive] and title_colors[C.ImGuiCol_TitleBgCollapsed],'all settings title states receive scoped theme colors'); draw('On##avatar')
  check(not prefs.values.avatar and prefs.values.avatarhp and tip('Lunez | 63%'),'settings avatar filter independent of HP')
  draw('On##headers'); check(not prefs.values.headers and not prefs.values.avatar and prefs.values.avatarhp,'header master preserves child preferences')
  draw('On##avatarhp'); check(prefs.values.avatarhp,'disabled child setting cannot change while headers hidden')
  draw('Off##headers'); draw('Off##avatar')
  draw('On##avatarhp'); check(not prefs.values.avatarhp and tip('Lunez | Garuda'),'settings HP filter independent of avatar name')
  draw('Off##avatarhp'); command('/avatar settings')

  command('/avatar settings'); draw('Layout##nav')
  check(label('Minimal##preset') and label('Compact##preset') and label('Standard##preset'),'Layout sidebar exposes all presets')
  draw('Standard##preset'); check(prefs.values.summon==54 and prefs.values.ability==41,'sidebar preset retains existing values')
  draw('##scale'); check(prefs.values.scale==150,'native slider applies preference')
  draw('Appearance##nav'); check(prefs.values.theme=='Arcane Glass','legacy theme defaults to Arcane Glass'); draw('Modern Tactical'); check(prefs.values.theme=='Modern Tactical','theme selector changes preference'); draw('Aetheric Gold'); check(prefs.values.theme=='Aetheric Gold','third theme selectable'); draw(); local gold=backgrounds[#backgrounds]; check(gold and gold[1]>gold[3],'gold hotbar receives warm theme background'); draw('Arcane Glass'); draw(); local glass=backgrounds[#backgrounds]; check(glass and glass[3]>glass[1] and alphas[1]==0.86,'glass hotbar receives navy and translucent background'); draw('Modern Tactical'); draw(); check(alphas[1]==0.94,'tactical theme opacity applied'); check(prefs.values.scale==150,'theme selection preserves icon scale'); draw('Aetheric Gold'); check(not prefs:Set('theme','invalid'),'invalid theme rejected'); draw('VanaCore'); check(prefs.values.theme=='VanaCore','VanaCore selectable'); local old_rect=rectangles; draw(); check(rectangles>old_rect,'VanaCore decorative navigation and slider draw'); check(tip('T Y P O G R A P H Y'),'VanaCore section heading'); check(prefs.values.scale==150,'VanaCore preserves layout scale'); draw('General##nav'); local old_knob=knobs; draw(); check(knobs>old_knob,'VanaCore native toggle knob'); draw('Appearance##nav'); for _,name in ipairs({'VanaCore Crystal','Obsidian','Classic XI','Crimson','Glacier'}) do draw(name); check(prefs.values.theme==name,name..' selectable'); draw(); check(prefs.values.scale==150,name..' preserves icon scale') end; draw('Aetheric Gold'); draw('Rajdhani'); check(prefs.values.fontprofile=='Rajdhani','font profile selection'); draw(); check(tip('Rajdhani-Regular: atlas unavailable'),'Appearance reports unavailable active font faces rather than silent fallback')
  draw('Bold##fontbold'); check(prefs.values.fontbold,'Bold checkbox changes preference')
  draw('Italic##fontitalic'); check(not prefs.values.fontitalic and tip('Italic (unavailable)'),'Rajdhani disables unsupported Italic')
  draw('Inter'); draw('Italic##fontitalic'); check(prefs.values.fontitalic and prefs.values.fontbold,'Inter supports independent Bold and Italic')
  draw('Rajdhani'); check(not prefs.values.fontitalic and prefs.values.fontbold,'unsupported style cleared on profile change')
  draw('Bold##fontbold'); check(not prefs.values.fontbold,'Bold checkbox can be turned off')
  draw('##fontscale'); check(prefs.values.fontscale==150 and prefs.values.scale==150,'font scaling independent of icon scaling')
  prefs:Set('fontscale',100)
  local revision=prefs.revision
  draw(); local nav_width=label('Appearance##nav').width; local stable_height=panel_heights[#panel_heights]
  drag_active=true; drag_value=126; draw()
  check(prefs.values.fontscale==100 and prefs.revision==revision and tip('125%') and not tip('Applied:') and slider_format=='','drag stages quantized draft without changing applied preferences')
  drag_value=141; draw()
  check(slider_input==125 and prefs.values.fontscale==100 and label('Appearance##nav').width==nav_width,'draft persists and settings geometry remains stable across drag frames'); check(panel_heights[#panel_heights]==stable_height,'refined panel height remains stable during drag')
  drag_value=nil; draw()
  check(slider_input==140 and prefs.revision==revision,'unchanged held frame retains draft without committing')
  drag_active=false; drag_finished=true; draw(); drag_finished=false
  check(prefs.values.fontscale==140 and prefs.revision==revision+1,'release commits exactly once')
  draw(); check(prefs.revision==revision+1,'idle frame does not repeat commit')
  draw('+##fontscale'); check(prefs.values.fontscale==145,'font increment applies five percent')
  draw('-##fontscale'); check(prefs.values.fontscale==140,'font decrement applies five percent')
  drag_active=true; drag_value=80; draw(); drag_active=false; drag_value=nil; draw()
  check(prefs.values.fontscale==140,'lost interaction without completed edit discards draft')
  drag_active=true; drag_value=90; draw(); drag_active=false; drag_value=nil; draw('Layout##nav'); draw('Appearance##nav')
  check(slider_input==140 and prefs.values.fontscale==140,'leaving Appearance discards pending drag')
  drag_active=true; drag_value=85; draw(); drag_active=false; drag_value=nil; draw('Close'); command('/avatar'); draw()
  check(slider_input==140 and prefs.values.fontscale==140,'closing settings discards pending drag')
  check(not prefs:Set('fontprofile','bad'),'invalid profile rejected')
  prefs:Set('fontscale',112); check(prefs.values.fontscale==110,'font scale quantized')
  draw('Reset typography'); check(prefs.values.fontprofile=='System' and prefs.values.fontscale==100,'typography reset independent'); check(prefs.values.theme=='Aetheric Gold','typography reset preserves theme')
  draw('Layout##nav'); draw('##opacity'); check(prefs.values.opacity==100,'opacity slider respects range')
  imgui.SliderInt=function() error('unsupported native slider') end
  draw('Appearance##nav'); draw('+##fontscale'); check(prefs.values.fontscale==105,'font slider failure retains increment controls'); draw('-##fontscale'); check(prefs.values.fontscale==100,'font slider failure retains decrement controls'); draw('Layout##nav')
  draw('+##hgap'); check(prefs.values.hgap==5,'slider failure uses existing increment fallback')
  draw('-##hgap'); check(prefs.values.hgap==4,'fallback decrement works')
  draw('About##nav'); check(tip('Avatar+ v5.0.0.1') and not label('On##targetsync'),'About page displays version without other controls'); check(tip('Lunez (zhalls)') and tip('Developed and maintained by'),'REN06 About developer attribution')
  draw('Restore defaults'); check(prefs.values.scale==100 and prefs.values.ability==32 and prefs.values.partyleader=='None','sidebar footer restores existing defaults'); check(prefs.values.theme=='Arcane Glass','restore defaults resets theme')
  draw('Close'); check(not prefs.open,'sidebar Close closes settings')
  command('/avatar settings'); native_close=true; draw(); native_close=false
  check(not prefs.open,'native window close updates settings state')
  check(colors==0 and styles==0 and children==0 and widths==0 and windows==0,'menu style and window stacks balanced')
  -- Restore the original test scenario after exercising the new menu controls.
  prefs:Set('avatarhp',true); prefs:Set('partyleader','Market')
  check(command('/avatar local') and a.duo.enabled,'LOCAL command idempotent')
  check(command('/AVATAR SYNC') and not a.duo.enabled,'SYNC command case-insensitive')
  check(command('/avatar sync') and not a.duo.enabled,'SYNC command idempotent')
  for _,old in ipairs({'dual','duo','msa','remote'}) do check(command('/avatar '..old) and not a.duo.enabled and logs[#logs]:find('Invalid command'),'removed or indicator command rejected: '..old) end
  check(command('/avatar local',true) and not a.duo.enabled,'blocked command does not change mode')
  check(command('/avatar help') and logs[#logs]:find('local') and logs[#logs]:find('sync') and not logs[#logs]:find('dual'),'help includes canonical commands only')
  draw('SYNC'); check(a.duo.enabled,'GUI SYNC button toggles to LOCAL')
  draw('LOCAL'); check(not a.duo.enabled,'GUI LOCAL button toggles to SYNC')
  local function key(e)
    local lp=e.key*65536+(e.down and 0 or 0x80000000)+(e.repeat_key and 0x40000000 or 0)+(e.extended and 0x01000000 or 0)
    return a.events.key.avatarplus_key(0,lp,e.blocked or false)
  end
  t.PetButtons=function() return {{action=function() key_actions=key_actions+1 end}} end
  key({key=0x29,down=true}); command('/avatar local'); key({key=0x29,down=false})
  check(key_actions==0,'slash mode change cancels armed shortcut')
  key({key=0x29,down=true}); key({key=0x29,down=false})
  check(key_actions==1,'new shortcut press works after mode change')
  check(a.events.key.avatarplus_key and a.events.present.avatarplus_present,'native input and render registered on load')
  check(key({key=0x29,down=true})==false and key({key=0x29,down=false})==false,'legacy non-consuming hotkey policy preserved')
  local before=key_actions
  key({key=0x29,down=true,repeat_key=true}); key({key=0x29,down=false})
  check(key_actions==before,'orphan repeat does not arm shortcut')
  key({key=0x29,down=true}); key({key=0x29,down=true,repeat_key=true}); key({key=0x29,down=false})
  check(key_actions==before+1,'held key executes exactly once on release')
  before=key_actions
  key({key=0x29,down=true,blocked=true}); key({key=0x29,down=false})
  key({key=0x29,down=true}); key({key=0x29,down=false,blocked=true})
  check(key_actions==before,'blocked press or release cannot execute')
  a.chat=true; key({key=0x29,down=true}); key({key=0x29,down=false}); a.chat=false
  check(key_actions==before,'chat input does not execute hotkey')
  input_io.WantCaptureKeyboard=true; key({key=0x29,down=true}); key({key=0x29,down=false}); input_io.WantCaptureKeyboard=false
  check(key_actions==before,'ImGui keyboard capture prevents shortcut')
  key({key=0x29,down=true}); a.focused=false; draw(); a.focused=true; key({key=0x29,down=false})
  check(key_actions==before,'focus loss cancels armed shortcut')
  key({key=0x29,down=true,extended=true}); key({key=0x29,down=false,extended=true})
  check(key_actions==before,'extended scan code does not alias hotbar')
  local ja=0; t.JaButtons=function() return {{action=function() ja=ja+1 end}} end
  for _,shift in ipairs({0x2A,0x36}) do
    key({key=shift,down=true}); key({key=0x29,down=true}); key({key=0x29,down=false}); key({key=shift,down=false})
  end
  check(ja==2 and key_actions==before,'left and right Shift select JA shortcuts')
  key({key=0x2A,down=true}); key({key=0x29,down=true}); key({key=0x2A,down=false}); key({key=0x29,down=false})
  check(ja==2 and key_actions==before,'modifier release cancels armed shortcut')
  t.JaButtons=function() return {} end

  t.PetButtons=function() return {} end
  a.pet=nil; w:advance(0.2)
  check(click(a,'fenrir') and a.actions:Busy(),'busy state established by actual action controller')
  check(command('/avatar sync') and a.duo.enabled and logs[#logs]:find('Wait for local action'),'busy slash mode switch refused')
  draw('LOCAL'); check(a.duo.enabled and tip('Wait for local action'),'busy GUI mode switch refused')
  check(command('/avatar solo') and not a.duo.enabled and not a.ipc:Supported() and a.actions:Busy(),'SOLO disables IPC without interrupting local action')
  draw('SOLO'); check(label('SOLO') and not label('REMOTE') and not a.duo.enabled and tip('Lunez | No Pet'),'SOLO indicator and no-pet header')
  check(command('/avatar local') and not a.duo.enabled and not prefs.values.multibox and not a.ipc:Supported() and logs[#logs]:find('Wait for local action'),'busy SOLO to LOCAL refused without enabling IPC')
  check(command('/avatar sync') and not prefs.values.multibox and not a.ipc:Supported() and logs[#logs]:find('Wait for local action'),'busy SOLO to SYNC refused without enabling IPC')
  check(command('/avatar ipc') and logs[#logs]:find('Multibox disabled'),'SOLO IPC status')
  check(not a.actions:ReceiveMSA({kind='summon',name='garuda',target_id=0},{id=2}),'SOLO rejects direct inbound action')
  check(command('/avatar reset') and not prefs.values.multibox,'appearance reset preserves Multibox')
  -- Finish the real pending summon before testing idle transitions.
  a.pet={id=501,name='Fenrir',hpp=100}; w:advance(4.5)
  check(not a.actions:Busy(),'local action finished before mode transitions')
  check(command('/avatar sync') and prefs.values.multibox and a.ipc:Supported() and not a.duo.enabled,'SOLO to SYNC enables Multibox')
  check(command('/avatar local') and prefs.values.multibox and a.ipc:Supported() and a.duo.enabled,'SYNC to LOCAL')
  check(command('/avatar sync') and prefs.values.multibox and a.ipc:Supported() and not a.duo.enabled,'LOCAL to SYNC')
  check(command('/avatar solo') and not prefs.values.multibox and not a.ipc:Supported() and not a.duo.enabled,'SYNC to SOLO')
  check(command('/avatar local',true) and not prefs.values.multibox and not a.ipc:Supported(),'blocked LOCAL cannot enable Multibox')
  check(command('/avatar local') and prefs.values.multibox and a.ipc:Supported() and a.duo.enabled,'SOLO to LOCAL enables Multibox')
  check(command('/avatar local') and prefs.values.multibox and a.duo.enabled,'LOCAL repeated is idempotent')
  check(command('/avatar solo') and not prefs.values.multibox and not a.ipc:Supported() and not a.duo.enabled,'LOCAL to SOLO')
  check(command('/avatar multibox on') and a.ipc:Supported() and not a.duo.enabled,'reenabling restores SYNC')
  check(command('/avatar sync') and prefs.values.multibox and not a.duo.enabled,'SYNC repeated is idempotent')
  w:advance(0.6); check(a.ipc:Ready(2) and b.ipc:Ready(1),'reenabling restores bidirectional peer discovery')
  command('/avatar settings'); draw('Multibox##nav'); draw('On##multibox'); check(not prefs.values.multibox and not a.ipc:Supported(),'settings Multibox toggle stops IPC')
  draw('Off##multibox'); check(prefs.values.multibox and a.ipc:Supported(),'settings Multibox toggle restarts IPC'); command('/avatar settings')
  check(command('/avatar multibox off') and not a.ipc:Supported(),'explicit multibox off')
  prefs:Set('partyleader','Market')
  check(not prefs:Set('partyleader','bad=entry'),'invalid leader preference rejected')
  prefs:Set('fontprofile','Inter'); prefs:Set('fontscale',125); prefs:Set('theme','Modern Tactical')
  a.events.unload.avatarplus_unload()
  check(not a.events.command.avatarplus_preferences and writes>0,'command listener removed; preferences saved')
  check(not a.events.key.avatarplus_key and not a.events.present.avatarplus_present,'native input and render removed on unload')
  a.events.load.avatarplus_load(); check(not a.duo.enabled and not a.ipc:Supported() and not prefs.values.multibox,'reload preserves SOLO preference'); check(prefs.values.partyleader=='Market' and not prefs.values.targetsync,'Target Sync preferences survive reload'); check(prefs.values.fontprofile=='Inter' and prefs.values.fontscale==125,'typography preferences survive reload'); check(prefs.values.theme=='Modern Tactical','theme with spaces survives reload'); a.events.unload.avatarplus_unload()
  -- JOB01: cold load on a non-SMN job, then switch without reloading.
  a.job=3
  local loads=0; t.Load=function() loads=loads+1 end
  local reads=0; local old_recasts=env.vana.game.recasts
  env.vana.game.recasts=function() reads=reads+1; return old_recasts() end
  local target_updates=0; local ts=env.require('target_sync'); local old_update=ts.Update
  ts.Update=function(self,...) target_updates=target_updates+1; return old_update(self,...) end
  a.events.load.avatarplus_load(); prefs.open=false
  check(loads==0 and not a.ipc:Supported() and not a.actions:State(),'JOB01 cold non-SMN load avoids controller and texture setup')
  check(not a.events.packet_in.avatarplus_v5_action and not a.events.packet_out.avatarplus_v5_action,'JOB01 dormant packet listeners absent')
  local reads_before=reads; draw(); draw()
  check(reads==reads_before and #labels==0 and target_updates==0,'JOB01 dormant frames skip state reads, Target Sync and hotbars')
  local before_keys=key_actions; t.PetButtons=function() return {{action=function() key_actions=key_actions+1 end}} end
  key({key=0x29,down=true}); key({key=0x29,down=false})
  check(key_actions==before_keys,'JOB01 dormant keyboard ignored')
  check(command('/avatar local') and logs[#logs]:find('dormant') and not prefs.values.multibox,'JOB01 dormant mode command cannot activate IPC')
  command('/avatar'); draw(); check(label('Close') and not a.ipc:Supported(),'JOB01 settings remain available while dormant'); prefs.open=false
  a.job=15; draw()
  check(loads==1 and a.actions:State() and not a.ipc:Supported(),'JOB01 activation on SMN preserves SOLO')
  check(prefs.values.fontprofile=='Inter' and prefs.values.fontscale==125 and prefs.values.theme=='Modern Tactical','JOB01 activation preserves typography and theme')
  check(command('/avatar local') and a.duo.enabled and a.ipc:Supported(),'JOB01 active LOCAL mode established')
  w:advance(0.6); check(a.ipc:Ready(2) and b.ipc:Ready(1),'JOB01 active peers discovered')
  key({key=0x29,down=true})
  a.job=3; a.events.job_change.avatarplus_job({job=3})
  check(not a.ipc:Supported() and not a.actions:State() and not a.duo.enabled,'JOB01 job event immediately stops action and IPC controllers')
  check(not a.events.ipc.avatarplus_v500_ipc and not a.events.packet_in.avatarplus_v5_action,'JOB01 event removes IPC and packet hooks')
  local dormant_reads=reads; local dormant_updates=target_updates; local dormant_commands=#a.commands
  w:advance(4); draw()
  check(reads==dormant_reads and target_updates==dormant_updates and #a.commands==dormant_commands,'JOB01 dormant updates issue no state reads, Target Sync or commands')
  check(not a.actions:ReceiveMSA({kind='summon',name='garuda',target_id=0},{id=2}),'JOB01 dormant inbound action refused')
  a.job=15; draw(); key({key=0x29,down=false})
  check(key_actions==before_keys,'JOB01 armed key cleared across job transition')
  check(loads==1 and a.duo.enabled and a.ipc:Supported(),'JOB01 resumes LOCAL and reuses cached textures')
  w:advance(0.6); check(a.ipc:Ready(2) and b.ipc:Ready(1),'JOB01 reactivation restores peer discovery')
  a.pet={id=501,name='Garuda',hpp=100}; w:advance(0.2)
  check(click(a,'fenrir') and a.actions:Busy() and a.commands[#a.commands]:find('release'),'JOB01 release-to-summon sequence pending before suspension')
  local queued_commands=#a.commands
  a.job=3; a.events.job_change.avatarplus_job({job=3}); a.pet=nil; w:advance(3)
  a.job=15; draw(); w:advance(3)
  check(not a.actions:Busy() and #a.commands==queued_commands,'JOB01 pending summon follow-up discarded across job transition')
  a.job=nil; draw(); check(not a.actions:State() and not a.ipc:Supported(),'JOB01 unknown job fails closed without event')
  a.job=15; draw(); check(a.duo.enabled and a.ipc:Supported(),'JOB01 resumes when job known again')
  a.job=5; draw(); check(not a.actions:State() and not a.ipc:Supported(),'JOB01 frame fallback detects non-SMN job')
  command('/avatar multibox off'); a.job=15; draw(); check(not a.ipc:Supported() and not a.duo.enabled,'JOB01 dormant Multibox preference changes honored on activation')
  a.events.unload.avatarplus_unload()
  check(not a.events.job_change.avatarplus_job and not a.events.logout.avatarplus_job and not a.events.zone_out.avatarplus_job,'JOB01 lifecycle listeners removed on unload')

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
-- REN04: namespace isolation using valid wire envelopes and actual legacy modules.
do
  local w,a,b=pair()
  check(type(a.events.ipc.avatarplus_v500_ipc)=='function' and not a.events.ipc.smnbar_v440_ipc,'new IPC registration key only')
  local all=true; for _,m in ipairs(w.sent) do all=all and m.p.tag=='AVATARPLUS_NATIVE' and m.p.v==1 end
  check(all and #w.sent>0,'outbound discovery uses Avatar+ tag and version 1')
  check(click(a,'fenrir'),'new namespace coordinated action'); w:flush()
  check(command(b,1,'/ma "fenrir" <me>') and a:counter('ack_dispatched')==1,'new namespace action and ACK')
  local action=w:last('action',1); action.tag='SMNBAR_NATIVE'; action.seq=action.seq+100; action.body.intent.name='carbuncle'
  local before=#w.sent; w:inject(2,action)
  check(#b.commands==1 and #w.sent==before,'legacy addressed action ignored without ACK')
  local hello=w:last('hello',1); hello.tag='SMNBAR_NATIVE'; hello.session=tostring(tonumber(hello.session)+1); w:inject(2,hello)
  check(#w.sent==before and b.ipc:Ready(1,action.session),'legacy discovery cannot replace current peer')
  local malformed=b:counter('decode_errors'); w.queue[#w.queue+1]={to=2,raw='SMNBAR_NATIVE malformed'}; w:flush()
  check(b:counter('decode_errors')==malformed,'legacy malformed traffic skipped before decoding')
  -- Even a legacy envelope containing the new tag in its body must not pass the decoded tag check.
  action.body.intent.note='AVATARPLUS_NATIVE'; w:inject(2,action)
  check(#b.commands==1 and #w.sent==before,'decoded legacy tag rejected even with new tag in payload')
  b.ipc:Stop(); check(not b.events.ipc.avatarplus_v500_ipc,'new IPC listener removed on stop')
end
-- Optional mixed-build isolation against an independently extracted legacy addon.
if arg and arg[1] then
  local w=world(); local a=w:add(1,101,'Lunez'); local b=w:add(2,102,'Market',{module_root=arg[1]})
  b.focused=false; w:advance(6)
  check(w:last('hello',1).tag=='AVATARPLUS_NATIVE' and w:last('hello',2).tag=='SMNBAR_NATIVE','both builds actually transmit distinct discovery tags')
  check(not a.ipc:Ready(2) and not b.ipc:Ready(1),'mixed builds never become ready peers')
  check(a.ipc:Status().ready==0 and b.ipc:Status().ready==0,'mixed peer counts remain zero')
  check(not a.ipc:Action(2,'msa',{kind='summon',name='fenrir',target_id=0}) and not b.ipc:Action(1,'msa',{kind='summon',name='fenrir',target_id=0}),'both directions refuse remote requests')
  check(click(a,'fenrir'),'Avatar+ local action still usable'); w:flush()
  check(#a.commands==1 and #b.commands==0,'Avatar+ summon never reaches legacy client')
  a.focused=false; b.focused=true; check(click(b,'carbuncle'),'legacy local action still usable'); w:flush()
  check(#a.commands==1 and #b.commands==1,'legacy summon never reaches Avatar+ client')
end
-- NAT-03: native identity and tooltip metadata share the same lookup.
do
  local w,a,b=pair()
  local id=w:res('abilities','eclipse bite')
  w.resource.abilities[id].name='Eclipse Bite'
  w.resource.abilities[id].description='Delivers a threefold attack.'
  a.pet={id=501,name='fenrir'}; w:advance(0.2)
  local fn,meta,r=a.actions:GetPetAction('eclipse bite',1,'<t>')
  check(type(fn)=='function' and meta.name=='Eclipse Bite' and meta.description=='Delivers a threefold attack.','native pet metadata and action resolved together')
  local state=a.actions:State()
  local rr,rm=a.actions:Resolve('pet','eclipse bite',1,state)
  check(rr==r and rm==meta,'remote and local use the same cached native metadata')
  check(r.name=='eclipse bite','native display name does not change command spelling')
  local jid=w:res('abilities','apogee'); w.resource.abilities[jid].description=nil
  local jf,jm,jr=a.actions:GetJaAction('apogee','<me>')
  check(type(jf)=='function' and jm.description=='' and jr.id==jid,'missing native description does not suppress valid JA')
  local original=a.env.vana.gamedata.find
  a.env.vana.gamedata.find=function(kind,name)
    if name=='unavailable metadata test' or name=='unavailable metadata test ii' then return nil end
    return original(kind,name)
  end
  check(a.actions:GetJaAction('unavailable metadata test','<me>')==nil,'missing native ability does not create a button')
  check(a.actions:Resolve('pet','unavailable metadata test',2,state)==nil,'missing native ranked abilities do not create a remote action')
  local rankid=w:res('abilities','native rank test')
  w.resource.abilities[rankid].name='Native Rank Test'
  a.env.vana.gamedata.find=function(kind,name)
    if name=='native rank test ii' then return nil end
    return original(kind,name)
  end
  local rf,rm2,rr2=a.actions:GetPetAction('native rank test',2,'<t>')
  check(type(rf)=='function' and rm2.name=='Native Rank Test' and rr2.id==rankid,'rank selection falls back to existing native record')
end
-- NAT-04: native dispatch failure clears single-flight state without replay.
do
  local w,a,b=pair()
  local run=a.env.vana.chat.run
  a.env.vana.chat.run=function() error('simulated native dispatch error') end
  check(not click(a,'fenrir'),'native dispatch error declines action')
  w:flush()
  check(#a.commands==0 and #b.commands==0,'failed native dispatch does not broadcast')
  a.env.vana.chat.run=run
  check(click(a,'fenrir'),'native dispatch failure clears pending state')
  w:flush()
  check(command(a,1,'/ma "fenrir" <me>') and command(b,1,'/ma "fenrir" <me>'),'native dispatch recovery preserves command and routing')
end
print('TOTAL '..checks..' checks passed')
