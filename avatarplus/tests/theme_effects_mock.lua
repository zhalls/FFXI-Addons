-- THEME02: resolved defaults, optional draw primitives, bounded geometry.
local T=require('theme'); local E=require('theme_effects')
local count=0
local function check(ok,label) assert(ok,label); count=count+1; print('PASS '..label) end
local calls={}
local function record(name,...) calls[#calls+1]={name,...} end
local dl={AddRect=function(_,...) record('rect',...) end,AddLine=function(_,...) record('line',...) end,AddRectFilledMultiColor=function(_,...) record('gradient',...) end}
local function n(name) local k=0; for _,c in ipairs(calls) do if c[1]==name then k=k+1 end end; return k end
local expected={['Arcane Glass']={9,true,'edge',true},['Modern Tactical']={0,true,'corners',false},['Aetheric Gold']={4,true,'double',false},['VanaCore']={4,false,'none',false},['VanaCore Crystal']={8,true,'edge',true},['Obsidian']={3,false,'none',false},['Classic XI']={5,true,'double',false},['Crimson']={4,true,'edge',true},['Glacier']={7,true,'edge',true}}
for _,name in ipairs(T.names) do
  local v={theme=name,opacity=100}; local base=T:Get(name); local p=T:Resolve(v,1); local e=expected[name]
  check(p.round==e[1] and p.gradient==e[2] and p.decoration==e[3] and p.glow==e[4],name..' curated defaults')
  check(p==T:Resolve(v,1) and p.bg==base.bg and base.gradient==nil,name..' cached palette preserves source tokens')
  calls={}; E.Paint(dl,p,0,0,160,80,1); E.Selection({GetWindowDrawList=function() return dl end},p,{20,20,60,60})
  local rects=(e[3]=='none' and 0 or e[3]=='double' and 2 or 1)+(e[4] and 1 or 0)
  check(n('gradient')==(e[2] and 1 or 0) and n('rect')==rects and n('line')==((e[3]=='double' or e[3]=='corners') and 8 or 0),name..' exact optional primitive counts')
  v.gradients='Off'; v.decorations='Off'; v.illumination='Off'; v.cornerround=12
  local off=T:Resolve(v,2); calls={}; E.Paint(dl,off,0,0,160,80,1); E.Selection({GetWindowDrawList=function() return dl end},off,{20,20,60,60})
  check(#calls==0 and off.round==12 and off~=p,name..' disable and override invalidate cache')
end
local v={theme='VanaCore',gradients='On',decorations='On',illumination='On',cornerround=0}; local p=T:Resolve(v,1)
check(p.gradient and p.decoration=='edge' and p.glow and p.round==0,'VanaCore explicit opt-in works')
calls={}; E.Paint(dl,p,0,0,160,80,0); check(#calls==0,'zero opacity skips backdrop effects')
calls={}; E.Paint(dl,p,0,0,4,4,1); check(#calls==0,'tiny window safely skipped')
check(pcall(E.Paint,{},p,0,0,160,80,1),'missing native primitives safe')
check(pcall(E.Paint,{AddRect=function() error('unsupported') end,AddRectFilledMultiColor=function() error('unsupported') end},p,0,0,160,80,1),'unsupported native signatures contained')
local fallback=T:Resolve({theme='unknown'},1); check(fallback.gradient and fallback.round==9,'invalid theme resolves to default')
print('TOTAL '..count..' theme effects checks passed')
