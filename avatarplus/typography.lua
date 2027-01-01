-- Avatar+ v5.x | SPDX-License-Identifier: Apache-2.0
-- Shared atlas: only remove registrations created by this module.
local imgui = vana.imgui
local T = {}
local roles = {body=20,heading=22,nav=20,header=22,mode=22,recast=20,shortcut=14,tooltip=20}
local catalog = require 'font_catalog'
local names, fallback = catalog.names, catalog.fallback
local profile, bold, italic = 'System', false, false
local function requested() return catalog.Key(profile,bold,italic) end
local owned, attempted, ready = {}, {}, {}
local frame_atlas, atlas_count, atlas_identity
local by_name = {}
local status = {}
local measured, measured_n = {}, 0
local generation = 0
local host, scale = nil,100
local function get_atlas()
  local ok,a=pcall(function() return imgui.GetIO().Fonts end)
  return ok and a or nil
end
local function exists(path)
  if vana and vana.fs and type(vana.fs.exists)=='function' then
    local ok,v=pcall(vana.fs.exists,path); if ok and v then return true end
  end
  local f=io.open(path,'rb'); if not f then return false end; f:close(); return true
end
-- Native addons resolve assets through vana.paths.addon. Keep the source and
-- compatibility roots as fallbacks, but do not let a stale root mask a file.
local function font_path(key)
  local roots={}
  if catalog.system[key] then
    roots[1]=((os and os.getenv and os.getenv('WINDIR')) or 'C:/Windows')..'/Fonts'
  else
    local function add(root)
      if type(root)=='string' and root~='' then roots[#roots+1]=root:gsub('[\\/]+$','')..'/fonts' end
    end
    add(vana.paths and vana.paths.addon)
    if debug and debug.getinfo then
      local source=debug.getinfo(1,'S').source
      add(source and source:match('^@(.+)[\\/][^\\/]+$'))
    end
    add(addon and addon.path)
  end
  local seen={}
  for _,root in ipairs(roots) do
    local path=root..'/'..names[key]
    -- The native reference addons use Windows paths; slash form also works
    -- in some compatibility hosts and in the offline tests.
    for _,candidate in ipairs({(path:gsub('/','\\')),(path:gsub('\\','/'))}) do
      if not seen[candidate] then
        seen[candidate]=true
        if exists(candidate) then return candidate end
      end
    end
  end
end
-- Resolve the live atlas objects by the exact debug names verified on 0.9.111.
-- A registration return value is not used as a PushFont reference.
local function debug_name(font)
  local ok,name=pcall(function() return font:GetDebugName() end)
  if ok and type(name)=='string' then return name end
end
local function identity(font)
  return font and tostring(font) or nil
end
local function scan(a)
  local found={}
  if a then
    for i=1,#a.Fonts do
      local f=a.Fonts[i]
      local name=debug_name(f)
      if name and not found[name] then
        found[name]={index=i,ref=identity(f)}
      end
    end
  end
  return found
end
local function load(key)
  if by_name[names[key]] or attempted[key] then return end
  local a=frame_atlas
  if not a or a.Locked then status[key]='atlas unavailable'; return end
  local path=font_path(key)
  if not path then attempted[key]=true; status[key]='file missing'; return end
  attempted[key]=true
  local before=#a.Fonts
  if type(imgui.AddFontFromFileTTF)=='function' then
    pcall(imgui.AddFontFromFileTTF,path,18)
  end
  if #a.Fonts==before and type(a.AddFontFromFileTTF)=='function' then
    pcall(function() return a:AddFontFromFileTTF(path,18) end)
  end
  -- Only claim ownership of a single, verified append. Never remove a
  -- pre-existing face or one whose registration ownership is uncertain.
  if #a.Fonts==before+1 then
    local f=a.Fonts[before+1]
    local ok,id=pcall(function() return f.FontId end)
    if debug_name(f)==names[key] and ok and id~=nil then
      owned[key]={id=id,ref=identity(f),atlas=identity(a)}
      status[key]='registered'; return
    end
  end
  status[key]=#a.Fonts==before and 'registration failed' or 'unresolved registration'
end
local function ensure(key,seen)
  seen=seen or {}; if seen[key] then return end; seen[key]=true
  if by_name[names[key]] then return true end
  load(key)
  if owned[key] then return true end
  for _,k in ipairs(fallback[key] or {}) do if ensure(k,seen) then return true end end
end
local function resolve(key,seen)
  seen=seen or {}; if seen[key] then return end; seen[key]=true
  local entry=ready[key]
  if entry and frame_atlas then
    local f=frame_atlas.Fonts[entry.index]
    if f and identity(f)==entry.ref and debug_name(f)==names[key] then return f,key end
  end
  for _,k in ipairs(fallback[key] or {}) do local f,resolved=resolve(k,seen); if f then return f,resolved end end
end
function T:Prepare(values)
  values=values or {}
  local oldprofile,oldscale,oldbold,olditalic=profile,scale,bold,italic
  profile=catalog.Valid(values.fontprofile) and values.fontprofile or 'System'
  bold=values.fontbold==true
  italic=values.fontitalic==true and catalog.SupportsItalic(profile)
  scale=math.max(75,math.min(150,tonumber(values.fontscale) or 100))
  local ok,f=pcall(function() return imgui.GetFont() end); host=ok and f or nil
  local style_changed=oldprofile~=profile or oldbold~=bold or olditalic~=italic
  local changed=style_changed or oldscale~=scale
  local a=get_atlas()
  frame_atlas=a
  local count=a and #a.Fonts or 0
  local aid=identity(a)
  local rescan=aid~=atlas_identity or count~=atlas_count or style_changed
  -- A different addon may replace a face without changing the atlas count.
  if not rescan and a then
    for key,entry in pairs(ready) do
      local f=a.Fonts[entry.index]
      if identity(f)~=entry.ref or debug_name(f)~=names[key] then rescan=true; break end
    end
  end
  if rescan then
    if aid~=atlas_identity then owned={}; attempted={}; status={} end
    by_name=scan(a); atlas_identity=aid; atlas_count=count
    local next_ready={}
    for key,name in pairs(names) do
      local entry=by_name[name]
      local previous=ready[key]
      if entry then next_ready[key]=entry end
      if (entry and entry.ref)~=(previous and previous.ref) then changed=true end
      if previous and not entry then attempted[key]=nil; owned[key]=nil; status[key]=nil end
    end
    ready=next_ready
  end
  if style_changed then
    for k,v in pairs(status) do
      if v=='file missing' or v=='registration failed' then attempted[k]=nil end
    end
  end
  if changed then measured={}; measured_n=0; generation=generation+1 end
  -- Fresh registrations are discovered through the atlas on the next frame.
  ensure(requested())
end
-- Compensate the actual selected face, not the requested profile or fallback.
local function face_for(role)
  return resolve(requested())
end
local function effective_size(role,key)
  local multiplier=key and catalog.rajdhani[key] and 1.15 or 1
  return math.floor((roles[role] or roles.body)*scale/100*multiplier+0.5)
end
function T:CacheGeneration(role)
  if face_for(role) then return generation end
end
function T:Size(role)
  local _,key=face_for(role)
  return effective_size(role,key)
end
function T:Push(role, maxsize)
  local font,key=face_for(role); font=font or host
  if not font or type(imgui.PushFont)~='function' or type(imgui.PopFont)~='function' then return false end
  local size=effective_size(role,key); if maxsize then size=math.max(1,math.min(size,maxsize)) end
  local ok=pcall(imgui.PushFont,font,size)
  return ok
end
-- The settings preview calls this while its selected font is on the stack.
-- Report an actual face mismatch or fallback instead of claiming that the
-- requested profile was rendered. This is not a per-hotbar-frame probe.
function T:PreviewStatus(role,pushed)
  local requested=requested()
  local font,key=face_for(role)
  local ok,active=pcall(function() return imgui.GetFont():GetDebugName() end)
  if font and pushed and ok and active==names[key] then
    if key==requested or (requested=='rr' and (key=='rm' or key=='rs')) then return nil end
    return names[requested]:gsub('%.ttf$','')..' -> '..names[key]:gsub('%.ttf$','')
  end
  if font and pushed and ok and active~=nil then return 'Selected face not applied' end
  if font and not pushed then return 'Font push failed' end
  if font then return 'Font selection not verified' end
  return names[requested]:gsub('%.ttf$','')..': '..(owned[requested] and 'pending' or status[requested] or 'pending')
end
function T:Pop(pushed) if pushed then imgui.PopFont() end end
function T:Measure(role,text,maxsize)
  local font,key=face_for(role)
  -- Cache resolved atlas faces only; host fallback can change externally.
  local size=effective_size(role,key)
  if maxsize then size=math.max(1,math.min(size,maxsize)) end
  local by_size, by_text
  if font then
    by_size=measured[key]
    by_text=by_size and by_size[size]
    local hit=by_text and by_text[text]
    if hit then return hit[1],hit[2] end
  end
  local p=self:Push(role,maxsize)
  local ok,w,h=pcall(imgui.CalcTextSize,text)
  local active_matches=false
  if font and p then
    local active_ok,active=pcall(imgui.GetFont)
    active_matches=active_ok and debug_name(active)==names[key]
  end
  self:Pop(p)
  if ok and type(w)=='number' and type(h)=='number' then
    if font and p and active_matches then
      if measured_n>=2048 then measured={}; measured_n=0; by_size=nil; by_text=nil end
      if not by_size then by_size={}; measured[key]=by_size end
      if not by_text then by_text={}; by_size[size]=by_text end
      by_text[text]={w,h}; measured_n=measured_n+1
    end
    return w,h
  end
  local size=math.min(self:Size(role),maxsize or math.huge)
  return #text*size*0.65,size
end
function T:Cleanup()
  measured={}; measured_n=0; generation=generation+1
  local a=get_atlas()
  if not next(owned) then return true end
  if not a or a.Locked or type(a.RemoveFont)~='function' then return false end
  local ok,active=pcall(function() return imgui.GetFont().FontId end)
  if not ok or active==nil then return false end
  local good=true
  for k,entry in pairs(owned) do
    local success,removed=pcall(function()
      if entry.atlas~=identity(a) or entry.id==active then return false end
      for i=1,#a.Fonts do
        local f=a.Fonts[i]
        if f.FontId==entry.id and identity(f)==entry.ref and debug_name(f)==names[k] then
          a:RemoveFont(f); return true
        end
      end
      return false
    end)
    if success and removed then owned[k]=nil; ready[k]=nil; attempted[k]=nil; status[k]=nil else good=false end
  end
  -- Force a fresh inventory on any subsequent preparation.
  atlas_count=nil; by_name={}
  return good
end
return T
