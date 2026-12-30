-- SMNBar v4.x
-- Copyright 2026 Lunez (zhalls).
-- Developed for the SMNBar v4.x derivative.
-- SPDX-License-Identifier: Apache-2.0

-- Local-only preferences; plain data, never executable Lua.
local P={open=false,revision=0}
local defaults={scale=100,summon=44,ability=32,hgap=2,vgap=2,window=2,frame=2,opacity=100,hide=true,dim=true,up=true,headers=true,avatar=true,avatarhp=true,multibox=true,locked=false,shortcuts=true,targetsync=false,partyleader='None'}
local limits={scale={50,150,5},summon={24,64,2},ability={20,54,2},hgap={0,8,1},vgap={0,8,1},window={0,6,1},frame={0,6,1},opacity={0,100,5}}
local function copy(t) local r={} for k,v in pairs(t) do r[k]=v end return r end
P.values=copy(defaults)
local root
if debug and debug.getinfo then local s=debug.getinfo(1,'S').source; root=s and s:match('^@(.+[\\/])') end
if not root and addon and type(addon.path)=='string' then root=addon.path .. '/' end
local id,dirty,due,registered,select_mode,apply_multibox
local function path() return root and id and (root..'preferences_'..string.format('%.0f',id)..'.cfg') end
local function clean(k,v)
  if k=='partyleader' then if type(v)=='string' and #v<=32 and v:match('^[A-Za-z]+$') then return v end; return nil end
  if limits[k] then local n=tonumber(v); if not n or n~=n or n==math.huge or n==-math.huge then return nil end; return math.max(limits[k][1],math.min(limits[k][2],math.floor(n+0.5))) end
  if type(defaults[k])=='boolean' then if v==true or v=='true' then return true elseif v==false or v=='false' then return false end end
end
local function read(file)
  local f=io.open(file,'r'); if not f then return nil end
  local data=f:read(8193); f:close(); if not data or #data>8192 then return nil end
  local r=copy(defaults)
  for line in data:gmatch('[^\r\n]+') do local k,v=line:match('^(%w+)=(%S+)$'); if k then local x=clean(k,v); if x~=nil then r[k]=x end end end
  return r
end
function P:Save()
  if not dirty then return true end
  local file=path(); if not file then return false end
  local f=io.open(file..'.tmp','w'); if not f then return false end
  local good=true
  for k,v in pairs(self.values) do if not f:write(k,'=',tostring(v),'\n') then good=false; break end end
  if not f:close() then good=false end
  if not good then os.remove(file..'.tmp'); return false end
  -- Windows rename cannot overwrite an existing destination.
  os.remove(file..'.bak'); os.rename(file,file..'.bak')
  if not os.rename(file..'.tmp',file) then os.rename(file..'.bak',file); return false end
  dirty=false; return true
end
function P:Update(s)
  local n=s and not s.zoning and s.id
  if type(n)=='number' and n>0 and n==math.floor(n) and n~=id then
    if dirty and id and not self:Save() then print('[SMNBar] Could not save previous character preferences.') end
    id=n; local file=path(); self.values=(file and (read(file) or read(file..'.bak'))) or copy(defaults)
    dirty=false; self.revision=self.revision+1
    if apply_multibox then apply_multibox(self.values.multibox) end
  end
  if dirty and due and vana.time.clock()>=due then
    if not self:Save() then print('[SMNBar] Preferences save failed; retrying in 10s.'); due=vana.time.clock()+10 end
  end
end
function P:Set(k,v)
  if not id then return false end
  local x=clean(k,v); if x==nil or self.values[k]==x then return false end
  self.values[k]=x; self.revision=self.revision+1; dirty=true; due=vana.time.clock()+0.75; if k=='multibox' and apply_multibox then apply_multibox(x) end; return true
end
function P:Reset() for k,v in pairs(defaults) do if k~='multibox' then self:Set(k,v) end end end
function P:Preset(name)
  local t=({minimal={36,28,1,1,1,1},compact={44,32,2,2,2,2},standard={54,41,4,4,2,2}})[name]
  if not t then return end
  self:Set('scale',100); for i,k in ipairs({'summon','ability','hgap','vgap','window','frame'}) do self:Set(k,t[i]) end
end
local function command(e)
  local line=e.command
  if type(line)~='string' then return end
  local rest=line:lower():match('^/smnbar%s+(.-)%s*$'); if line:lower()=='/smnbar' then rest='' end
  if rest==nil then return end
  if e.blocked then return true end
  if rest=='' then P.open=true elseif rest=='settings' then P.open=not P.open
  elseif rest=='help' then print('[SMNBar] /smnbar | settings | help | scale <50-150> | lock | unlock | reset | ipc | dual | local | solo | multibox on | multibox off')
  elseif rest=='dual' or rest=='local' then
    if not P.values.multibox then print('[SMNBar] Multibox is disabled. Use /smnbar multibox on.')
    elseif not select_mode or not select_mode(rest) then print('[SMNBar] Wait for local action to finish.') end
  elseif rest=='solo' or rest=='multibox off' or rest=='multibox on' then
    if not id then print('[SMNBar] Waiting for character login.') else P:Set('multibox',rest=='multibox on') end
  elseif rest=='ipc' then if not P.values.multibox then print('[SMNBar] IPC: Multibox disabled') else require('ipc'):PrintStatus() end
  elseif rest=='lock' then P:Set('locked',true) elseif rest=='unlock' then P:Set('locked',false)
  elseif rest=='reset' then P:Reset()
  else local n=rest:match('^scale%s+(%d+)$'); if n and tonumber(n)>=50 and tonumber(n)<=150 then P:Set('scale',n) else print('[SMNBar] Invalid command. Use /smnbar help.') end end
  return true
end
function P:Start(mode_handler,multibox_handler) select_mode=mode_handler; apply_multibox=multibox_handler; local ok=pcall(vana.on,'command',command,'smnbar_preferences'); registered=ok; if not ok then print('[SMNBar] Settings command registration failed.') end end
function P:Stop() if not self:Save() then print('[SMNBar] Preferences could not be saved.') end; if registered then pcall(vana.off,'command','smnbar_preferences') end; registered=false; select_mode=nil; apply_multibox=nil; id=nil end
-- Settings-only presentation. All controls use the existing preference setters.
local page='General'
local pages={'General','Layout','Multibox','Target Sync','About'}
local palette={bg={0.075,0.10,0.14,1},nav={0.09,0.13,0.18,1},panel={0.12,0.17,0.23,1},button={0.17,0.23,0.30,1},hover={0.22,0.34,0.43,1},active={0.25,0.42,0.51,1},accent={0.52,0.81,0.91,1},muted={0.62,0.69,0.77,1},on={0.16,0.43,0.35,1},off={0.25,0.30,0.37,1}}
local function push_color(imgui,key,value)
  if key~=nil and imgui.PushStyleColor then imgui.PushStyleColor(key,value); return 1 end
  return 0
end
local function pop_colors(imgui,n) for _=1,n do imgui.PopStyleColor() end end
local function text_color(imgui,color,text)
  local n=push_color(imgui,ImGuiCol_Text,color); imgui.Text(text); pop_colors(imgui,n)
end
local function button(imgui,label,size,color)
  local n=push_color(imgui,ImGuiCol_Button,color)
  local clicked=imgui.Button(label,size); pop_colors(imgui,n); return clicked
end
local function toggle(self,imgui,k,label,enabled)
  local v=self.values[k]
  if enabled==false then text_color(imgui,palette.muted,label..'  ('..(v and 'On' or 'Off')..')'); return end
  imgui.Text(label); imgui.SameLine(272)
  if button(imgui,(v and 'On' or 'Off')..'##'..k,{64,23},v and palette.on or palette.off) then self:Set(k,not v) end
end
local function heading(imgui,title,description)
  text_color(imgui,palette.accent,title)
  if description then text_color(imgui,palette.muted,description) end
  imgui.Separator()
end
local slider_available=true
local function numeric(self,imgui,k,label)
  local l=limits[k]; local v=self.values[k]
  imgui.Text(label); imgui.SameLine(190)
  -- Ashita's ImGui binding convention is a mutable one-element value table.
  -- Keep the existing +/- controls as a compatibility fallback.
  if slider_available and imgui.SliderInt and imgui.PushItemWidth and imgui.PopItemWidth then
    local value={v}; imgui.PushItemWidth(146)
    local ok,changed=pcall(imgui.SliderInt,'##'..k,value,l[1],l[2],'%d')
    imgui.PopItemWidth()
    if ok then if changed then self:Set(k,value[1]) end; return end
    slider_available=false
  end
  imgui.Text(tostring(v)); imgui.SameLine()
  if imgui.Button('-##'..k,{24,20}) then self:Set(k,v-l[3]) end
  imgui.SameLine(); if imgui.Button('+##'..k,{24,20}) then self:Set(k,v+l[3]) end
end
function P:Draw(imgui, target_sync)
  if not self.open then return end
  local colors,styles=0,0
  local function color(k,v) colors=colors+push_color(imgui,k,v) end
  local function style(k,v) if k~=nil and imgui.PushStyleVar then imgui.PushStyleVar(k,v); styles=styles+1 end end
  color(ImGuiCol_WindowBg,palette.bg); color(ImGuiCol_Button,palette.button)
  color(ImGuiCol_ButtonHovered,palette.hover); color(ImGuiCol_ButtonActive,palette.active)
  color(ImGuiCol_FrameBg,palette.button); color(ImGuiCol_FrameBgHovered,palette.hover)
  color(ImGuiCol_FrameBgActive,palette.active); color(ImGuiCol_SliderGrab,palette.accent)
  style(ImGuiStyleVar_WindowPadding,{10,10}); style(ImGuiStyleVar_FramePadding,{7,4})
  style(ImGuiStyleVar_ItemSpacing,{7,6}); style(ImGuiStyleVar_FrameRounding,4)
  style(ImGuiStyleVar_ChildRounding,5); style(ImGuiStyleVar_WindowRounding,6)
  local visible=imgui.Begin('SMNBar Settings',true,ImGuiWindowFlags_AlwaysAutoResize)
  if visible~=false then
    text_color(imgui,palette.accent,'SMNBar  /  Configuration'); imgui.SameLine(408)
    if imgui.Button('Close',{64,23}) then self.open=false end
    text_color(imgui,palette.muted,'v4.4.2.3  |  Character preferences')
    imgui.Separator()
    local n=push_color(imgui,ImGuiCol_ChildBg,palette.nav)
    local nav_visible=imgui.BeginChild('##smnbar_settings_nav',{126,340},false)
    if nav_visible~=false then
      for _,name in ipairs(pages) do
        if button(imgui,name..'##nav',{116,30},page==name and palette.active or palette.nav) then page=name end
      end
    end
    imgui.EndChild(); pop_colors(imgui,n); imgui.SameLine()
    n=push_color(imgui,ImGuiCol_ChildBg,palette.panel)
    local panel_visible=imgui.BeginChild('##smnbar_settings_panel',{365,340},false)
    if panel_visible~=false then
      if not id then heading(imgui,'Waiting for character login')
      elseif page=='General' then
        heading(imgui,'General','Display and interaction')
        toggle(self,imgui,'hide','Hide unlearned summons')
        toggle(self,imgui,'dim','Dim deployed summon')
        toggle(self,imgui,'up','Expand upward')
        toggle(self,imgui,'locked','Lock hotbar position')
        toggle(self,imgui,'shortcuts','Show keyboard shortcuts')
        imgui.Separator(); text_color(imgui,palette.accent,'Character headers')
        toggle(self,imgui,'headers','Show character headers')
        toggle(self,imgui,'avatar','Show active avatar in headers',self.values.headers)
        toggle(self,imgui,'avatarhp','Show avatar HP % in headers',self.values.headers)
      elseif page=='Layout' then
        heading(imgui,'Layout','Base sizes; scale applies once.')
        for i,name in ipairs({'minimal','compact','standard'}) do
          if i>1 then imgui.SameLine() end
          if imgui.Button(name:sub(1,1):upper()..name:sub(2)..'##preset',{100,23}) then self:Preset(name) end
        end
        imgui.Separator()
        for _,row in ipairs({{'scale','Overall scale %'},{'summon','Summon icon px'},{'ability','Ability icon px'},{'hgap','Horizontal spacing'},{'vgap','Vertical spacing'},{'window','Window padding'},{'frame','Frame padding'},{'opacity','Background opacity %'}}) do numeric(self,imgui,row[1],row[2]) end
      elseif page=='Multibox' then
        heading(imgui,'Multibox','Coordinate multiple Summoners.')
        toggle(self,imgui,'multibox','Enable Multibox')
        text_color(imgui,palette.muted,self.values.multibox and 'DUAL and LOCAL / REMOTE available.' or 'SOLO mode; native IPC disabled.')
      elseif page=='Target Sync' then
        heading(imgui,'Target Sync','Mirror a selected party member.')
        toggle(self,imgui,'targetsync','Enable Target Sync')
        if self.values.targetsync then
          imgui.Separator(); imgui.Text('Party Leader')
          if imgui.PushItemWidth and imgui.PopItemWidth then imgui.PushItemWidth(320) end
          if imgui.BeginCombo('##partyleader',self.values.partyleader) then
            if imgui.Selectable('None',self.values.partyleader=='None') then self:Set('partyleader','None') end
            for _,name in ipairs(target_sync:Choices(id)) do
              if imgui.Selectable(name,self.values.partyleader==name) then self:Set('partyleader',name) end
            end
            imgui.EndCombo()
          end
          if imgui.PushItemWidth and imgui.PopItemWidth then imgui.PopItemWidth() end
          text_color(imgui,palette.muted,self.values.partyleader=='None' and 'No leader selected.' or 'Selected leader: '..self.values.partyleader)
        else text_color(imgui,palette.muted,'Manual targeting.') end
      else
        heading(imgui,'About','Summoner control interface')
        imgui.Text('SMNBar v4.4.2.3'); imgui.Text('VanaCore / Ashita')
        imgui.Separator(); imgui.Text('Character-specific preferences.')
        imgui.Text('Hotbar and gameplay logic unchanged.')
      end
    end
    imgui.EndChild(); pop_colors(imgui,n)
    imgui.Separator()
    text_color(imgui,palette.muted,dirty and 'Saving preferences...' or 'Preferences are character-specific.')
    imgui.SameLine(360)
    if id and imgui.Button('Restore defaults',{138,23}) then self:Reset() end
  end
  imgui.End(); pop_colors(imgui,colors)
  if styles>0 then imgui.PopStyleVar(styles) end
end
return P
