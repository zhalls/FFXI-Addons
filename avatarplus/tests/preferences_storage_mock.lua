-- Avatar+ REN05.1: standalone preference storage; no legacy imports.
local count=0
local function check(ok,label) assert(ok,label); count=count+1; print('PASS '..label) end
local root='C:/VanaCore/addons/vanacore/avatarplus/'
local primary=root..'preferences_1.cfg'
local legacy='C:/VanaCore/addons/vanacore/smnbar/preferences_1.cfg'
local ashita='C:/VanaCore/addons/ashita/smnbar/preferences_1.cfg'
local function setup(files, fallback)
  local accesses={}
  local function record(path) accesses[#accesses+1]=path end
  local env=setmetatable({addon={path=root:sub(1,-2)}, debug=fallback and {} or {getinfo=function() return {source='@'..root..'preferences.lua'} end},
    vana={time={clock=function() return 0 end}},print=function() end,
    io={open=function(path,mode)
      record(path)
      if mode=='r' then
        if files[path]==nil then return nil,'missing',2 end
        return {read=function(_,n) return files[path]:sub(1,n) end,close=function() return true end}
      end
      local data=''
      return {write=function(_,...) for _,v in ipairs({...}) do data=data..v end; return true end,close=function() files[path]=data; return true end}
    end},os={remove=function(path) record(path); files[path]=nil; return true end,rename=function(a,b)
      record(a); record(b); if files[a]==nil or files[b]~=nil then return nil end
      files[b]=files[a]; files[a]=nil; return true end}}, {__index=_G})
  env.require=function(name) if name=='typography' then return {} end; return require(name) end
  local p=assert(loadfile('preferences.lua','t',env))(); p:Update({id=1})
  return p,accesses
end
local files={[legacy]='scale=125\n',[ashita]='scale=75\n'}
local p,accesses=setup(files)
check(p.values.scale==100 and p.values.fontprofile=='System','fresh install uses defaults despite legacy files')
check(#accesses==2 and accesses[1]==primary and accesses[2]==primary..'.bak','reads only Avatar+ primary and backup')
check(files[primary]==nil,'no preference file created before a change')
check(p:Set('scale',120) and p:Save(),'first preference change saves successfully')
check(files[primary] and files[primary]:find('scale=120',1,true),'saved in Avatar+ directory')
check(files[legacy]=='scale=125\n' and files[ashita]=='scale=75\n','legacy data untouched')
p=setup(files); check(p.values.scale==120,'existing Avatar+ settings persist on reload')
check(p:Set('scale',130) and p:Save(),'subsequent preference change saves')
check(files[primary..'.bak'] and files[primary..'.bak']:find('scale=120',1,true),'own previous settings backed up')
files[primary]=nil; p=setup(files); check(p.values.scale==120,'own backup recovery when primary missing')
files[primary]='scale=999\nfontprofile=unknown\nunknown=bad\n'; p=setup(files)
check(p.values.scale==150 and p.values.fontprofile=='System' and p.values.unknown==nil,'validation and unknown-key filtering retained')
p:Update({id=2,zoning=true}); check(p.values.scale==150,'zoning does not change active character')
p:Update({id=2}); check(p.values.scale==100,'second character initializes independently')
check(p:Set('scale',80) and p:Save() and files[root..'preferences_2.cfg']~=nil,'second character saves to its own file')
p:Update({id=1}); check(p.values.scale==150,'returning character loads own settings')
local fallback,fallback_accesses=setup(files,true)
check(fallback.values.scale==150 and fallback_accesses[1]==primary,'native addon.path fallback resolves Avatar+ directory')
local isolated=true; for _,path in ipairs(accesses) do if path:sub(1,#root)~=root then isolated=false end end
check(isolated,'all first-install reads and writes confined to Avatar+ directory')
files[primary]='fontprofile=Hybrid\n'; p=setup(files); check(p.values.fontprofile=='System','Hybrid preference resolves to System')
check(p:Set('fontprofile','IBM Plex Mono') and p:Set('fontbold',true) and p:Set('fontitalic',true) and p:Save(),'new font and styles save')
p=setup(files); check(p.values.fontprofile=='IBM Plex Mono' and p.values.fontbold and p.values.fontitalic,'new typography values reload')
check(p:Set('fontprofile','Cinzel') and not p.values.fontitalic and not p:Set('fontitalic',true),'unsupported italics cleared and rejected')
p:Reset(); check(p.values.fontprofile=='System' and not p.values.fontbold and not p.values.fontitalic,'default typography reset')
check(p:Set('theme','VanaCore') and p:Save(),'VanaCore theme saves')
p=setup(files); check(p.values.theme=='VanaCore' and p.values.fontprofile=='System','VanaCore reload independent of typography')
for _,name in ipairs({'VanaCore Crystal','Obsidian','Classic XI','Crimson','Glacier'}) do
  check(p:Set('theme',name) and p:Save(),name..' saves')
  p=setup(files); check(p.values.theme==name and p.values.fontprofile=='System',name..' reload independent of typography')
end
check(not p:Set('theme','Verdant'),'excluded Verdant rejected')
p:Reset(); check(p.values.theme=='Arcane Glass','default theme unchanged')
check(p.values.cornerround==-1 and p.values.gradients=='Theme' and p.values.decorations=='Theme' and p.values.illumination=='Theme','new effects default to curated theme')
check(p:Set('cornerround',20) and p.values.cornerround==12,'rounding clamped')
check(p:Set('gradients','Off') and p:Set('decorations','On') and p:Set('illumination','Off'),'three effects set independently')
check(not p:Set('gradients','invalid') and not p:Set('cornerround','nan'),'invalid overrides rejected')
check(p:Save(),'effects saved'); p=setup(files)
check(p.values.cornerround==12 and p.values.gradients=='Off' and p.values.decorations=='On' and p.values.illumination=='Off','effects survive reload')
check(p:Set('theme','VanaCore') and p.values.gradients=='Off' and p.values.cornerround==12,'theme change preserves explicit overrides')
p:Reset(); check(p.values.cornerround==-1 and p.values.gradients=='Theme' and p.values.decorations=='Theme' and p.values.illumination=='Theme','restore defaults resets overrides')
print('TOTAL '..count..' checks passed')
