local total=0
local function check(v,label) assert(v,label); total=total+1; print('PASS '..label) end
local function setup(files,fail,options)
  options=options or {}
  local stack,loads={},{}
  local metrics={calls=0}
  local function face(id,path)
    return {FontId=id,name=path,GetDebugName=function(self) return self.name:match('[^/\\]+$') end}
  end
  local host=face(1,'host')
  local atlas={Fonts={host},Locked=false}
  local serial=1
  for _,name in ipairs(options.existing or {}) do serial=serial+1; atlas.Fonts[#atlas.Fonts+1]=face(serial,name) end
  function atlas:RemoveFont(f) for i,v in ipairs(self.Fonts) do if v==f then table.remove(self.Fonts,i); return end end; error('unknown font') end
  if fail=='atlas' then function atlas:AddFontFromFileTTF(path) serial=serial+1; local f=face(serial,path); self.Fonts[#self.Fonts+1]=f; return f end end
  local imgui={GetIO=function() return {Fonts=atlas} end,
    GetFont=function() return #stack>0 and stack[#stack][1] or host end,
    AddFontFromFileTTF=function(path) loads[#loads+1]=path; if fail=='load' or fail=='atlas' or options.fail_load then error('load') end; serial=serial+1; local f=face(serial,path); atlas.Fonts[#atlas.Fonts+1]=f; return options.wrong_return and host or f end,
    PushFont=function(font,size) if fail=='push' then error('push') end; stack[#stack+1]={options.wrong_face and host or font,size} end,
    PopFont=function() assert(#stack>0); table.remove(stack) end,
    CalcTextSize=function(text) metrics.calls=metrics.calls+1; local size=stack[#stack] and stack[#stack][2] or 22; return #text*size/2,size end}
  local env=setmetatable({addon={path='addon'},vana={imgui=imgui,paths=options.paths,fs={exists=function(p) return files[p] end}},require=function(name) assert(name=="font_catalog", "unexpected compatibility import"); return require(name) end},{__index=_G})
  return assert(loadfile('typography.lua','t',env))(),stack,loads,atlas,host,metrics
end
local dir='addon/fonts/'
local files={}
for _,n in ipairs({'Inter-Regular.ttf','Inter-SemiBold.ttf','Inter-Bold.ttf','Rajdhani-Regular.ttf','Rajdhani-SemiBold.ttf','Rajdhani-Bold.ttf'}) do files[dir..n]=true end
for _,n in ipairs({'segoeui.ttf','seguisb.ttf','segoeuib.ttf'}) do files['C:/Windows/Fonts/'..n]=true end
local t,stack,loads,atlas,host=setup(files)
t:Prepare(); local p=t:Push('body'); check(p and stack[1][1]==host,'new registrations deferred one frame'); t:Pop(p)
check(#loads==1,'System registers only selected variant')
t:Prepare(); p=t:Push('body'); check(p and stack[1][1].name:find('segoeui.ttf',1,true) and stack[1][2]==20,'System body')
local q=t:Push('mode'); check(q and stack[2][1]==stack[1][1] and stack[2][2]==22,'System mode uses chosen face')
t:Pop(q); t:Pop(p); check(#stack==0,'nested stack restored')
t:Prepare({fontscale=150}); p=t:Push('recast'); check(p and stack[1][2]==30 and #loads==1,'scale uses existing face'); t:Pop(p)
local w,h=t:Measure('recast','99',16); check(w==16 and h==16 and #stack==0,'measured fitting restores stack')
t:Prepare({fontprofile='Inter',fontbold=true}); t:Prepare({fontprofile='Inter',fontbold=true}); p=t:Push('mode'); check(p and stack[1][1].name==dir..'Inter-Bold.ttf' and #loads==2,'Inter bold lazy registration'); t:Pop(p)
t:Prepare({fontprofile='Rajdhani'}); t:Prepare({fontprofile='Rajdhani'}); p=t:Push('body'); check(p and stack[1][1].name==dir..'Rajdhani-Regular.ttf' and stack[1][2]==23 and #loads==3,'Rajdhani Regular with optical scaling'); t:Pop(p)
t:Prepare({fontprofile='System'}); t:Prepare({fontprofile='System'}); p=t:Push('heading'); check(p and stack[1][1].name:find('segoeui.ttf',1,true) and #loads==3,'System profile reuse')
check(not t:Cleanup(),'active owned font is not removed'); t:Pop(p); check(t:Cleanup() and #atlas.Fonts==1 and atlas.Fonts[1]==host,'selective cleanup retains host')
t:Prepare(); t:Prepare(); check(#atlas.Fonts==2,'reload registers owned faces again'); check(t:Cleanup(),'reload cleanup')
t,stack,loads,atlas,host=setup({}); t:Prepare(); p=t:Push('mode'); check(p and stack[1][1]==host and #loads==0,'missing files use host'); t:Pop(p)
t,stack,loads,atlas=setup(files); atlas.Locked=true; t:Prepare(); check(#loads==0,'locked atlas not modified'); atlas.Locked=false; t:Prepare(); t:Prepare(); check(#loads==1,'registration retries when unlocked'); atlas.Locked=true; check(not t:Cleanup() and #atlas.Fonts==2,'locked cleanup leaves atlas intact'); atlas.Locked=false; check(t:Cleanup(),'unlocked cleanup')
t,stack,loads,atlas,host=setup(files,'load'); t:Prepare(); t:Prepare(); p=t:Push('body'); check(p and stack[1][1]==host,'registration failure preserves host'); t:Pop(p)
t,stack=setup(files,'push'); t:Prepare(); t:Prepare(); p=t:Push('body'); t:Pop(p); check(not p and #stack==0,'push failure does not pop host')
t,stack,loads=setup(files); t:Prepare(); t:Prepare()
check(t:Size('header')==22 and t:Size('mode')==22 and t:Size('recast')==20,'System role sizes unchanged')
check(t:Size('body')==20 and t:Size('heading')==22 and t:Size('shortcut')==14 and t:Size('tooltip')==20 and t:Size('nav')==20,'System role sizes unchanged')
t:Prepare({fontscale=75}); check(t:Size('mode')==17 and t:Size('recast')==15,'minimum scale normalized before rounding')
t:Prepare({fontscale=150}); check(t:Size('mode')==33 and t:Size('recast')==30,'maximum scale normalized before rounding')
p=t:Push('mode',16); check(p and stack[1][2]==16,'normalized font respects size cap'); t:Pop(p)
t:Prepare({fontprofile='Inter'}); t:Prepare({fontprofile='Inter'}); check(t:Size('mode')==22 and t:Size('recast')==20,'Inter unchanged')
t:Prepare({fontprofile='System'}); t:Prepare({fontprofile='System'}); check(t:Size('mode')==22 and t:Size('body')==20,'System unchanged')
t:Prepare({fontprofile='Rajdhani'}); t:Prepare({fontprofile='Rajdhani'}); check(t:Size('body')==23 and t:Size('shortcut')==16 and t:Size('heading')==25,'Rajdhani profile normalized including Regular fallback')
local system_only={}; for k,v in pairs(files) do if k:find('Windows',1,true) then system_only[k]=v end end
t,stack=setup(system_only); t:Prepare(); t:Prepare(); p=t:Push('mode'); check(p and stack[1][2]==22 and t:Size('mode')==22,'Segoe fallback does not receive Rajdhani compensation'); t:Pop(p)
t,stack=setup({}); t:Prepare(); p=t:Push('mode'); check(p and stack[1][2]==22 and t:Size('mode')==22,'host fallback does not receive Rajdhani compensation'); t:Pop(p)
local metrics
 t,stack,loads,atlas,host,metrics=setup(files)
 t:Prepare(); t:Prepare()
 local g=t:CacheGeneration('mode')
 local w1,h1=t:Measure('mode','REMOTE'); local w2,h2=t:Measure('mode','REMOTE')
 check(w1==w2 and h1==h2 and metrics.calls==1,'owned measurement cache hit')
 t:Prepare(); t:Measure('mode','REMOTE'); check(metrics.calls==1 and g==t:CacheGeneration('mode'),'unchanged frame retains cache')
 t:Measure('mode','REMOTE',12); check(metrics.calls==2,'effective size separates entries')
 t:Prepare({fontscale=125}); local w3=t:Measure('mode','REMOTE'); check(w3~=w1 and metrics.calls==3 and g~=t:CacheGeneration('mode'),'scale invalidates measurements')
 t:Prepare({fontprofile='Inter'}); t:Prepare({fontprofile='Inter'}); t:Measure('mode','REMOTE'); check(metrics.calls==4,'profile change invalidates cache')
 for i=1,2048 do t:Measure('mode','label'..i) end
 t:Measure('mode','REMOTE'); check(metrics.calls==2053,'bounded cache evicts old entries')
 t,stack,loads,atlas,host,metrics=setup({}); t:Prepare(); t:Measure('mode','REMOTE'); t:Measure('mode','REMOTE'); check(metrics.calls==2 and t:CacheGeneration('mode')==nil,'host fallback remains uncached')
 t,stack,loads,atlas,host,metrics=setup(files,'push'); t:Prepare(); t:Prepare(); t:Measure('mode','REMOTE'); t:Measure('mode','REMOTE'); check(metrics.calls==2,'failed push is not cached')
t,stack,loads,atlas=setup(files,'atlas'); t:Prepare({fontprofile='Rajdhani'}); t:Prepare({fontprofile='Rajdhani'}); p=t:Push('body')
check(p and stack[1][1].name==dir..'Rajdhani-Regular.ttf','native atlas registration fallback resolves face'); t:Pop(p)
check(#atlas.Fonts==2 and t:Cleanup() and #atlas.Fonts==1,'lazy atlas faces are owned and selectively removed')
t,stack,loads,atlas=setup(files); t:Prepare({fontprofile='Inter'}); t:Prepare({fontprofile='Inter'}); p=t:Push('mode')
check(p and stack[1][1].name==dir..'Inter-Regular.ttf' and #loads==1,'native face registrations deferred to frame preparation'); t:Pop(p)
local native_files={['native\\fonts\\Inter-Regular.ttf']=true,['native\\fonts\\Inter-SemiBold.ttf']=true,['native\\fonts\\Inter-Bold.ttf']=true}
t,stack,loads=setup(native_files,nil,{paths={addon='native'}}); t:Prepare({fontprofile='Inter'}); t:Prepare({fontprofile='Inter'}); p=t:Push('body')
check(p and stack[1][1].name=='native\\fonts\\Inter-Regular.ttf' and #loads==1,'native path uses Windows separators and precedes compatibility root')
check(t:PreviewStatus('body',p)==nil,'preview verifies actual selected face'); t:Pop(p)
t,stack=setup(files,nil,{paths={addon='stale'}}); t:Prepare({fontprofile='Inter'}); t:Prepare({fontprofile='Inter'}); p=t:Push('body')
check(p and stack[1][1].name==dir..'Inter-Regular.ttf','stale native path falls back to actual compatibility asset'); t:Pop(p)
local opts={fail_load=true}
t,stack,loads=setup(files,nil,opts); t:Prepare({fontprofile='Inter'}); t:Prepare({fontprofile='Inter'}); local failed_loads=#loads
check(failed_loads>0,'transient registration failure exercised'); t:Prepare({fontprofile='Inter'}); check(#loads==failed_loads,'failed registration not retried every frame')
p=t:Push('body'); check(t:PreviewStatus('body',p):find('registration failed',1,true)~=nil,'registration failure visible in preview'); t:Pop(p)
opts.fail_load=false; t:Prepare({fontprofile='Rajdhani'}); t:Prepare({fontprofile='Inter'}); t:Prepare({fontprofile='Inter'}); p=t:Push('body')
check(p and t:PreviewStatus('body',p)==nil and stack[1][1].name==dir..'Inter-Regular.ttf','profile switch recovers transient registration failure'); t:Pop(p)
t,stack=setup({},nil); t:Prepare({fontprofile='Inter'}); p=t:Push('body'); check(t:PreviewStatus('body',p):find('file missing',1,true)~=nil,'missing assets visible in preview'); t:Pop(p)
t,stack=setup(files,nil,{wrong_face=true}); t:Prepare({fontprofile='Inter'}); t:Prepare({fontprofile='Inter'}); p=t:Push('body'); check(t:PreviewStatus('body',p)=='Selected face not applied','preview detects silent native font mismatch'); t:Pop(p)

-- Native atlas lookup uses the same object/name contract observed on 0.9.111.
t,stack,loads,atlas,host=setup({},nil,{existing={'Inter-Regular.ttf','Inter-SemiBold.ttf','Inter-Bold.ttf','Rajdhani-SemiBold.ttf','Rajdhani-Bold.ttf','Inter-Regular.ttf'}})
t:Prepare({fontprofile='Inter'}); p=t:Push('body')
check(p and stack[1][1]==atlas.Fonts[2] and #loads==0,'existing atlas face selected directly without files or new registration')
check(t:PreviewStatus('body',p)==nil,'borrowed face verified by debug name'); t:Pop(p)
t:Prepare({fontprofile='Rajdhani'}); p=t:Push('header'); check(p and stack[1][1]==atlas.Fonts[5] and stack[1][2]==25,'profile switch uses actual Rajdhani atlas object'); t:Pop(p)
p=t:Push('body'); check(p and stack[1][1]==atlas.Fonts[5] and stack[1][2]==23,'Rajdhani SemiBold fallback when Medium and Regular absent'); t:Pop(p)
check(t:Cleanup() and #atlas.Fonts==7,'borrowed duplicates never removed')
t:Prepare({fontprofile='Inter'}); table.remove(atlas.Fonts,2); t:Prepare({fontprofile='Inter'}); p=t:Push('body')
check(p and stack[1][1].name=='Inter-Regular.ttf' and stack[1][1]==atlas.Fonts[6],'atlas reindex resolves remaining duplicate'); t:Pop(p)
t,stack,loads,atlas=setup(files,nil,{wrong_return=true}); t:Prepare({fontprofile='Inter'}); t:Prepare({fontprofile='Inter'}); p=t:Push('body')
check(p and stack[1][1].name==dir..'Inter-Regular.ttf','registration return value ignored in favor of actual atlas entry'); t:Pop(p)
check(t:Cleanup() and #atlas.Fonts==1,'only verified appended registrations removed')
t,stack,loads,atlas=setup({},nil,{existing={'Inter-Regular.ttf','Inter-SemiBold.ttf','Inter-Bold.ttf'}})
t:Prepare({fontprofile='Inter'}); local old=atlas.Fonts[2]; local g=t:CacheGeneration('body')
local replacement={name='Inter-Regular.ttf',GetDebugName=old.GetDebugName}
atlas.Fonts[2]=replacement; t:Prepare({fontprofile='Inter'}); p=t:Push('body')
check(p and stack[1][1]==replacement and t:CacheGeneration('body')~=g,'same-count atlas replacement refreshes reference and cache')
check(t:PreviewStatus('body',p)==nil,'borrowed face does not require FontId to render'); t:Pop(p)
check(t:Cleanup() and #atlas.Fonts==4,'borrowed face without FontId never removed')
local C=require('font_catalog')
check(#C.profiles==11 and not C.Valid('Hybrid'),'eleven profiles; Hybrid removed')
local allfiles={}
for key,name in pairs(C.names) do allfiles[(C.system[key] and 'C:/Windows/Fonts/' or dir)..name]=true end
for _,family in ipairs(C.profiles) do
  for _,b in ipairs({false,true}) do
    for _,i in ipairs({false,true}) do
      t,stack,loads,atlas=setup(allfiles)
      local v={fontprofile=family,fontbold=b,fontitalic=i}
      t:Prepare(v); t:Prepare(v); p=t:Push('body')
      local key=C.Key(family,b,i and C.SupportsItalic(family))
      check(p and stack[1][1]:GetDebugName()==C.names[key] and #loads==1 and t:PreviewStatus('body',p)==nil, family..' bold='..tostring(b)..' italic='..tostring(i)..' selects genuine available face')
      t:Pop(p); check(t:Cleanup() and #atlas.Fonts==1,'style cleanup retains host')
    end
  end
end
t,stack,loads,atlas,host,metrics=setup(allfiles)
t:Prepare({fontprofile='Inter'}); t:Prepare({fontprofile='Inter'}); t:Measure('body','TEST'); local prior=t:CacheGeneration('body')
t:Prepare({fontprofile='Inter',fontbold=true,fontitalic=true}); t:Prepare({fontprofile='Inter',fontbold=true,fontitalic=true}); t:Measure('body','TEST')
check(t:CacheGeneration('body')~=prior and metrics.calls==2 and #loads==2,'style change invalidates cache and loads only new style')
t:Prepare({fontprofile='Hybrid'}); t:Prepare({fontprofile='Hybrid'}); p=t:Push('body'); check(p and stack[1][1]:GetDebugName()=='segoeui.ttf','legacy Hybrid resolves to System'); t:Pop(p)
print('TOTAL '..total..' typography checks passed')
