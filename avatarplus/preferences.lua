local C = require "ui_constants"
-- Avatar+ v5.x
-- Copyright 2026 Lunez (zhalls).
-- Developed for the SMNBar v4.x derivative.
-- SPDX-License-Identifier: Apache-2.0

-- Local-only preferences; plain data, never executable Lua.
local typography = require "typography"
local font_catalog = require "font_catalog"
local theme = require "theme"
local effects = require "theme_effects"
local P={open=false,revision=0}
local defaults={scale=100,summon=44,ability=32,hgap=2,vgap=2,window=2,frame=2,opacity=100,hide=true,dim=true,up=true,headers=true,avatar=true,avatarhp=true,multibox=true,locked=false,shortcuts=true,targetsync=false,partyleader='None',fontprofile='System',fontbold=false,fontitalic=false,fontscale=100,theme=theme.default,cornerround=-1,gradients="Theme",decorations="Theme",illumination="Theme"}
local limits={cornerround={-1,12,1},fontscale={75,150,5},scale={50,150,5},summon={24,64,2},ability={20,54,2},hgap={0,8,1},vgap={0,8,1},window={0,6,1},frame={0,6,1},opacity={0,100,5}}
local function copy(t) local r={} for k,v in pairs(t) do r[k]=v end return r end
P.values=copy(defaults)
local root
if debug and debug.getinfo then local s=debug.getinfo(1,'S').source; root=s and s:match('^@(.+[\\/])') end
if not root and addon and type(addon.path)=='string' then root=addon.path .. '/' end
local id,dirty,due,registered,select_mode,apply_multibox
local pending_fontscale
local function path() return root and id and (root..'preferences_'..string.format('%.0f',id)..'.cfg') end
local function clean(k,v)
  if k=='gradients' or k=='decorations' or k=='illumination' then return (v=='Theme' or v=='On' or v=='Off') and v or nil end
  if k=='theme' then return theme:Valid(v) and v or nil end
  if k=='fontprofile' then if v=='Hybrid' then return 'System' end; return font_catalog.Valid(v) and v or nil end
  if k=='fontscale' then local n=tonumber(v); if not n or n~=n or n==math.huge or n==-math.huge then return nil end; return math.max(75,math.min(150,math.floor(n/5+0.5)*5)) end
  if k=='partyleader' then if type(v)=='string' and #v<=32 and v:match('^[A-Za-z]+$') then return v end; return nil end
  if limits[k] then local n=tonumber(v); if not n or n~=n or n==math.huge or n==-math.huge then return nil end; return math.max(limits[k][1],math.min(limits[k][2],math.floor(n+0.5))) end
  if type(defaults[k])=='boolean' then if v==true or v=='true' then return true elseif v==false or v=='false' then return false end end
end
local function read(file)
  local f=io.open(file,'r'); if not f then return nil end
  local data=f:read(8193); f:close(); if not data or #data>8192 then return nil end
  local r=copy(defaults)
  for line in data:gmatch('[^\r\n]+') do local k,v=line:match('^(%w+)=(.+)$'); if k then local x=clean(k,v); if x~=nil then r[k]=x end end end
  if not font_catalog.SupportsItalic(r.fontprofile) then r.fontitalic=false end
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
  return self:UpdateIdentity(s and not s.zoning and s.id)
end
function P:UpdateIdentity(n)
  if type(n)=='number' and n>0 and n==math.floor(n) and n~=id then
    if dirty and id and not self:Save() then print('[Avatar+] Could not save previous character preferences.') end
    pending_fontscale=nil; id=n; local file=path(); self.values=(file and (read(file) or read(file..'.bak'))) or copy(defaults)
    dirty=false; self.revision=self.revision+1
    if apply_multibox then apply_multibox(self.values.multibox) end
  end
  if dirty and due and vana.time.clock()>=due then
    if not self:Save() then print('[Avatar+] Preferences save failed; retrying in 10s.'); due=vana.time.clock()+10 end
  end
end
function P:Set(k,v)
  if k=='fontscale' then pending_fontscale=nil end
  if not id then return false end
  local x=clean(k,v); if k=='fontitalic' and not font_catalog.SupportsItalic(self.values.fontprofile) then x=false end; if x==nil or self.values[k]==x then return false end
  self.values[k]=x; if k=='fontprofile' and not font_catalog.SupportsItalic(x) then self.values.fontitalic=false end; self.revision=self.revision+1; dirty=true; due=vana.time.clock()+0.75; if k=='multibox' and apply_multibox then apply_multibox(x) end; return true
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
  local rest=line:lower():match('^/avatar%s+(.-)%s*$'); if line:lower()=='/avatar' then rest='' end
  if rest==nil then return end
  if e.blocked then return true end
  if rest=='' then P.open=true elseif rest=='settings' then P.open=not P.open; if not P.open then pending_fontscale=nil end
  elseif rest=='help' then print('[Avatar+] /avatar | settings | help | scale <50-150> | lock | unlock | reset | ipc | sync | local | solo | multibox on | multibox off | perf start/stop/report/reset')
  elseif rest=='perf' or rest:match('^perf%s+') then require('performance'):Command(rest:match('^perf%s+(.+)$'))
  elseif rest=='sync' or rest=='local' then
    if not id then print('[Avatar+] Waiting for character login.')
    else local ok,reason; if select_mode then ok,reason=select_mode(rest) end; if not ok then print('[Avatar+] '..(reason or 'Wait for local action to finish.')) end end
  elseif rest=='solo' or rest=='multibox off' or rest=='multibox on' then
    if not id then print('[Avatar+] Waiting for character login.') else P:Set('multibox',rest=='multibox on') end
  elseif rest=='ipc' then if P.dormant then print('[Avatar+] IPC: dormant (main job must be SMN)') elseif not P.values.multibox then print('[Avatar+] IPC: Multibox disabled') else require('ipc'):PrintStatus() end
  elseif rest=='lock' then P:Set('locked',true) elseif rest=='unlock' then P:Set('locked',false)
  elseif rest=='reset' then P:Reset()
  else local n=rest:match('^scale%s+(%d+)$'); if n and tonumber(n)>=50 and tonumber(n)<=150 then P:Set('scale',n) else print('[Avatar+] Invalid command. Use /avatar help.') end end
  return true
end
function P:Start(mode_handler,multibox_handler) select_mode=mode_handler; apply_multibox=multibox_handler; local ok=pcall(vana.on,'command',command,'avatarplus_preferences'); registered=ok; if not ok then print('[Avatar+] Settings command registration failed.') end end
function P:Stop() pending_fontscale=nil; if not self:Save() then print('[Avatar+] Preferences could not be saved.') end; if registered then pcall(vana.off,'command','avatarplus_preferences') end; registered=false; select_mode=nil; apply_multibox=nil; id=nil end
-- Settings-only presentation. All controls use the existing preference setters.
local page='General'
local pages={'General','Layout','Multibox','Target Sync','Appearance','About'}
local palette=theme:Get(theme.default)
local function push_color(imgui,key,value)
  if key~=nil and imgui.PushStyleColor then imgui.PushStyleColor(key,value); return 1 end
  return 0
end
local function pop_colors(imgui,n) for _=1,n do imgui.PopStyleColor() end end
local function text_color(imgui,color,text)
  local n=push_color(imgui,C.ImGuiCol_Text,color); imgui.Text(text); pop_colors(imgui,n)
end
local function button(imgui,label,size,color)
  local n=push_color(imgui,C.ImGuiCol_Button,color)
  local clicked=imgui.Button(label,size); pop_colors(imgui,n); return clicked
end
local function packed(c)
  local function byte(n) return math.floor(math.max(0,math.min(1,n))*255+.5) end
  return byte(c[1])+byte(c[2])*256+byte(c[3])*65536+byte(c[4])*16777216
end
-- Decorative draw-list work never owns input; native buttons/sliders remain authoritative.
local function nav_indicator(imgui)
  pcall(function()
    local x,y=imgui.GetItemRectMin(); local r,b=imgui.GetItemRectMax()
    if type(x)~='number' or type(y)~='number' or type(r)~='number' or type(b)~='number' or r-x<8 or b-y<12 then return end
    imgui.GetWindowDrawList():AddRectFilled({x+2,y+5},{x+5,b-5},packed(palette.selection),1)
  end)
end
local function section(imgui,title)
  if palette.vanacore then title=title:upper():gsub('(.)','%1 '):gsub(' $','') end
  text_color(imgui,palette.section or palette.accent,title)
end
local layout_factor=1
local function unit(n) return math.ceil(n*layout_factor) end
-- Native button retains mouse/keyboard navigation, label and stable ID.
-- The compact switch treatment is scoped to this one widget.
local function toggle(self,imgui,k,label,enabled)
  local v=self.values[k]
  if enabled==false then text_color(imgui,palette.muted,label..'  ('..(v and 'On' or 'Off')..')'); return end
  imgui.Text(label); imgui.SameLine(unit(272))
  local width,height=unit(64),unit(22)
  local ok,dl,capable=pcall(function()
    local list=imgui.GetWindowDrawList()
    return list,list and type(list.AddCircleFilled)=='function'
  end)
  local angular=palette.control=='angular' or palette.control=='bevel' or palette.control=='minimal'
  local switch=not angular and ok and capable and C.ImGuiStyleVar_ButtonTextAlign~=nil
  local styles=0
  if C.ImGuiStyleVar_FrameRounding~=nil then imgui.PushStyleVar(C.ImGuiStyleVar_FrameRounding,angular and (palette.frame_round or 0) or height/2); styles=styles+1 end
  if switch then imgui.PushStyleVar(C.ImGuiStyleVar_ButtonTextAlign,{v and .1 or .9,.5}); styles=styles+1 end
  local clicked=button(imgui,(v and 'On' or 'Off')..'##'..k,{width,height},v and palette.on or palette.off)
  if styles>0 then imgui.PopStyleVar(styles) end
  if switch then
    pcall(function()
      local x,y=imgui.GetItemRectMin(); local r,b=imgui.GetItemRectMax()
      if type(x)~='number' or type(y)~='number' or type(r)~='number' or type(b)~='number' or r<=x or b<=y then return end
      local radius=math.min((b-y)/2-4,(r-x)/5)
      if radius<=0 then return end
      local c=palette.knob or (v and palette.accent or palette.muted)
      local function byte(n) return math.floor(math.max(0,math.min(1,n))*255+.5) end
      local col=byte(c[1])+byte(c[2])*256+byte(c[3])*65536+byte(c[4])*16777216
      dl:AddCircleFilled({v and r-radius-5 or x+radius+5,(y+b)/2},radius,col)
    end)
  end
  if clicked then self:Set(k,not v) end
end
local function heading(imgui,title,description)
  local f=typography:Push("heading"); text_color(imgui,palette.vanacore and palette.text or palette.accent,palette.vanacore and title:upper() or title); typography:Pop(f)
  if description then text_color(imgui,palette.muted,description) end
  imgui.Separator()
end
-- Draw a source-inspired thin track and round knob for the font slider only.
-- Its native item is still responsible for editing, keyboard input and commit timing.
local function font_slider_paint(imgui,value)
  if not palette.vanacore and palette.control~='angular' and palette.control~='round' then return end
  pcall(function()
    local io=imgui.GetIO and imgui.GetIO()
    if io and (io.WantTextInput or io.KeyCtrl) then return end
    local dl=imgui.GetWindowDrawList()
    if not dl or type(dl.AddRectFilled)~='function' or type(dl.AddCircleFilled)~='function' then return end
    local x,y=imgui.GetItemRectMin(); local r,b=imgui.GetItemRectMax()
    if type(x)~='number' or type(y)~='number' or type(r)~='number' or type(b)~='number' or r-x<24 or b-y<12 then return end
    local radius=math.min(6*layout_factor,(b-y)/2-2); local cy=(y+b)/2
    local left,right=x+radius+2,r-radius-2
    local cx=left+(right-left)*math.max(0,math.min(1,(value-75)/75))
    dl:AddRectFilled({x,y},{r,b},packed(palette.panel),2)
    dl:AddRectFilled({left,cy-2},{right,cy+2},packed(palette.track or palette.button),2)
    if cx>left and palette.control~='angular' then dl:AddRectFilled({left,cy-2},{cx,cy+2},packed(palette.accent),2) end
    if palette.control=='angular' then
      local step=(right-left)/15
      for i=0,14 do
        dl:AddRectFilled({left+i*step,cy-3},{left+(i+1)*step-1,cy+3},packed(left+(i+.5)*step<=cx and palette.accent or palette.button),0)
      end
      dl:AddRectFilled({cx-2,cy-6},{cx+2,cy+6},packed(palette.text),0)
    else dl:AddCircleFilled({cx,cy},radius,packed(palette.knob or palette.text)) end
  end)
end
local slider_available=true
local function numeric(self,imgui,k,label)
  local l=limits[k]; local v=self.values[k]
  imgui.Text(label); imgui.SameLine(unit(190))
  -- Native ImGui binding uses a mutable one-element value table.
  -- Keep the existing +/- controls as a compatibility fallback.
  if slider_available and imgui.SliderInt and imgui.PushItemWidth and imgui.PopItemWidth then
    local value={v}; imgui.PushItemWidth(unit(146))
    local ok,changed=pcall(imgui.SliderInt,'##'..k,value,l[1],l[2],k=='fontscale' and '%d%%' or '%d')
    imgui.PopItemWidth()
    if ok then if changed then self:Set(k,value[1]) end; return end
    slider_available=false
  end
  imgui.Text(tostring(v)); imgui.SameLine()
  if imgui.Button('-##'..k,{unit(24),unit(20)}) then self:Set(k,v-l[3]) end
  imgui.SameLine(); if imgui.Button('+##'..k,{unit(24),unit(20)}) then self:Set(k,v+l[3]) end
end
-- Keep the applied font and all geometry stable for the entire drag.
-- The draft lives across frames; only the final value reaches P:Set.
local font_slider_available=true
local function font_scale_control(self,imgui)
  local applied=self.values.fontscale
  local draft=pending_fontscale or applied
  local commit
  imgui.Text('Font scale')
  if font_slider_available and imgui.SliderInt and imgui.IsItemActive
      and imgui.IsItemDeactivatedAfterEdit and imgui.PushItemWidth and imgui.PopItemWidth then
    local value={draft}
    imgui.PushItemWidth(unit(220))
    local ok,changed,active,finished=pcall(function()
      local changed=imgui.SliderInt('##fontscale',value,75,150,'')
      -- Query immediately: subsequent widgets replace the last-item state.
      return changed,imgui.IsItemActive(),imgui.IsItemDeactivatedAfterEdit()
    end)
    imgui.PopItemWidth()
    if ok and type(active)=='boolean' and type(finished)=='boolean' then
      if changed then draft=clean('fontscale',value[1]) or draft end
      font_slider_paint(imgui,draft)
      if finished or (changed and not active) then
        commit=draft; pending_fontscale=nil
      elseif active then
        pending_fontscale=draft
      else
        -- Lost focus/cancel without a completed edit: discard the draft.
        pending_fontscale=nil; draft=applied
      end
    else
      font_slider_available=false; pending_fontscale=nil; draft=applied
    end
  else
    pending_fontscale=nil
  end
  -- Always available, including on hosts without item lifecycle support.
  if imgui.Button('-##fontscale',{unit(32),unit(24)}) then
    commit=clean('fontscale',applied-5); pending_fontscale=nil
  end
  imgui.SameLine()
  if imgui.Button('+##fontscale',{unit(32),unit(24)}) then
    commit=clean('fontscale',applied+5); pending_fontscale=nil
  end
  imgui.SameLine(); imgui.Text(tostring(commit or draft)..'%')
  return commit
end
local settings_open = {true}
function P:Draw(imgui, target_sync)
  if not self.open then pending_fontscale=nil; return end
  local scale_commit
  palette=theme:Resolve(self.values,self.revision)
  local label_width=typography:Measure("body","Show active avatar in headers")
  layout_factor=math.max(1,typography:Size("body")/14,(label_width+12)/272)
  local colors,styles=0,0
  local function color(k,v) colors=colors+push_color(imgui,k,v) end
  local function style(k,v) if k~=nil and imgui.PushStyleVar then imgui.PushStyleVar(k,v); styles=styles+1 end end
  color(C.ImGuiCol_Text,palette.text); color(C.ImGuiCol_Border,palette.border)
  color(C.ImGuiCol_PopupBg,palette.panel); color(C.ImGuiCol_Separator,palette.line or palette.border)
  color(C.ImGuiCol_Header,palette.button); color(C.ImGuiCol_HeaderHovered,palette.hover); color(C.ImGuiCol_HeaderActive,palette.active)
  color(C.ImGuiCol_WindowBg,palette.bg); color(C.ImGuiCol_Button,palette.button)
  color(C.ImGuiCol_TitleBg,palette.nav); color(C.ImGuiCol_TitleBgActive,palette.panel); color(C.ImGuiCol_TitleBgCollapsed,palette.nav)
  color(C.ImGuiCol_ButtonHovered,palette.hover); color(C.ImGuiCol_ButtonActive,palette.active)
  color(C.ImGuiCol_FrameBg,palette.button); color(C.ImGuiCol_FrameBgHovered,palette.hover)
  color(C.ImGuiCol_FrameBgActive,palette.active); color(C.ImGuiCol_SliderGrab,palette.accent); color(C.ImGuiCol_SliderGrabActive,palette.accent)
  style(C.ImGuiStyleVar_WindowPadding,{10,10}); style(C.ImGuiStyleVar_FramePadding,{7,4})
  style(C.ImGuiStyleVar_ItemSpacing,{8,5}); style(C.ImGuiStyleVar_FrameRounding,palette.frame_round or math.max(2,palette.round-3))
  style(C.ImGuiStyleVar_ChildRounding,palette.round); style(C.ImGuiStyleVar_WindowRounding,palette.round)
  style(C.ImGuiStyleVar_WindowBorderSize,1)
  if palette.vanacore then
    color(C.ImGuiCol_Border,palette.well_edge)
    color(C.ImGuiCol_CheckMark,palette.accent)
    color(C.ImGuiCol_TextDisabled,palette.muted)
    style(C.ImGuiStyleVar_FrameBorderSize,1)
  end
  settings_open[1] = true
  local visible=imgui.Begin('Avatar+ Settings', settings_open,C.ImGuiWindowFlags_AlwaysAutoResize)
  local font = typography:Push('body')
  if not settings_open[1] then self.open=false end
  if visible~=false and self.open then
    effects.Window(imgui,palette,1)
    if imgui.AlignTextToFramePadding then imgui.AlignTextToFramePadding() end
    text_color(imgui,palette.muted,'v'..tostring(addon.version)..'  |  Character preferences')
    imgui.SameLine(18+unit(126)+unit(365)-unit(64))
    if imgui.Button('Close',{unit(64),unit(23)}) then self.open=false end
    imgui.Separator()
    -- Page-dependent height, based only on the applied typography scale.
    -- Never use the slider draft or current mouse position for layout.
    local panel_height=unit(({General=300,Layout=310,Multibox=205,['Target Sync']=225,Appearance=550,About=205})[page] or 310)
    local n=push_color(imgui,C.ImGuiCol_ChildBg,palette.nav)
    local nav_visible=imgui.BeginChild('##avatarplus_settings_nav',{unit(126),panel_height}, 0, 0)
    if nav_visible~=false then
      effects.Window(imgui,palette,1,false)
      local navfont=typography:Push("nav")
      imgui.Indent(unit(5))
      for _,name in ipairs(pages) do
        local selected=page==name
        local tc=push_color(imgui,C.ImGuiCol_Text,selected and (palette.selection or palette.text) or palette.muted)
        local clicked=button(imgui,name..'##nav',{unit(116),unit(27)},selected and palette.active or palette.nav)
        if selected and palette.vanacore then nav_indicator(imgui) end
        pop_colors(imgui,tc)
        if clicked then if page~=name then pending_fontscale=nil end; page=name end
      end
      imgui.Unindent(unit(5))
      typography:Pop(navfont)
    end
    imgui.EndChild(); pop_colors(imgui,n); imgui.SameLine()
    n=push_color(imgui,C.ImGuiCol_ChildBg,palette.panel)
    local panel_visible=imgui.BeginChild('##avatarplus_settings_panel',{unit(365),panel_height}, 0, 0)
    if panel_visible~=false then
      effects.Window(imgui,palette,1,false)
      local panel_font=typography:Push("body")
      imgui.Indent(unit(5))
      if not id then heading(imgui,'Waiting for character login')
      elseif page=='General' then
        heading(imgui,'General','Display and interaction')
        toggle(self,imgui,'hide','Hide unlearned summons')
        toggle(self,imgui,'dim','Dim deployed summon')
        toggle(self,imgui,'up','Expand upward')
        toggle(self,imgui,'locked','Lock hotbar position')
        toggle(self,imgui,'shortcuts','Show keyboard shortcuts')
        imgui.Separator(); section(imgui,'Character headers')
        toggle(self,imgui,'headers','Show character headers')
        toggle(self,imgui,'avatar','Show active avatar in headers',self.values.headers)
        toggle(self,imgui,'avatarhp','Show avatar HP % in headers',self.values.headers)
      elseif page=='Layout' then
        heading(imgui,'Layout','Base sizes; scale applies once.')
        for i,name in ipairs({'minimal','compact','standard'}) do
          if i>1 then imgui.SameLine() end
          if imgui.Button(name:sub(1,1):upper()..name:sub(2)..'##preset',{unit(100),unit(23)}) then self:Preset(name) end
        end
        imgui.Separator()
        for _,row in ipairs({{'scale','Overall scale %'},{'summon','Summon icon px'},{'ability','Ability icon px'},{'hgap','Horizontal spacing'},{'vgap','Vertical spacing'},{'window','Window padding'},{'frame','Frame padding'},{'opacity','Background opacity %'}}) do numeric(self,imgui,row[1],row[2]) end
      elseif page=='Multibox' then
        heading(imgui,'Multibox','Coordinate multiple Summoners.')
        toggle(self,imgui,'multibox','Enable Multibox')
        text_color(imgui,palette.muted,self.dormant and 'Dormant: main job must be SMN.' or (self.values.multibox and 'SYNC and LOCAL / REMOTE available.' or 'SOLO mode; native IPC disabled.'))
      elseif page=='Target Sync' then
        heading(imgui,'Target Sync','Mirror a selected party member.')
        toggle(self,imgui,'targetsync','Enable Target Sync')
        if self.values.targetsync then
          imgui.Separator(); imgui.Text('Party Leader')
          if imgui.PushItemWidth and imgui.PopItemWidth then imgui.PushItemWidth(unit(320)) end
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
      elseif page=='Appearance' then
        heading(imgui,'Appearance','Theme and typography; icon scale is independent.')
        section(imgui,'Interface theme')
        imgui.PushItemWidth(unit(220))
        if imgui.BeginCombo('##theme',self.values.theme) then
          for _,name in ipairs(theme.names) do
            if imgui.Selectable(name,self.values.theme==name) then self:Set('theme',name) end
          end
          imgui.EndCombo()
        end
        imgui.PopItemWidth()
        imgui.Separator(); section(imgui,'Visual effects')
        for _,entry in ipairs({{'gradients','Gradients'},{'decorations','Decorative borders'},{'illumination','Selection illumination'}}) do
          imgui.Text(entry[2]); imgui.SameLine(unit(190)); imgui.PushItemWidth(unit(146))
          if imgui.BeginCombo('##'..entry[1],self.values[entry[1]]) then
            for _,choice in ipairs({'Theme','On','Off'}) do
              if imgui.Selectable(choice,self.values[entry[1]]==choice) then self:Set(entry[1],choice) end
            end
            imgui.EndCombo()
          end
          imgui.PopItemWidth()
        end
        imgui.Text('Corner rounding'); imgui.SameLine(unit(190)); imgui.PushItemWidth(unit(146))
        local rounding=self.values.cornerround
        if imgui.BeginCombo('##cornerround',rounding<0 and 'Theme' or tostring(rounding)..' px') then
          for i=-1,12 do if imgui.Selectable(i<0 and 'Theme' or tostring(i)..' px',rounding==i) then self:Set('cornerround',i) end end
          imgui.EndCombo()
        end
        imgui.PopItemWidth()
        numeric(self,imgui,'opacity','Hotbar opacity %')
        if imgui.Button('Restore theme effects',{unit(180),unit(23)}) then
          for _,k in ipairs({'gradients','decorations','illumination','cornerround','opacity'}) do self:Set(k,defaults[k]) end
        end
        imgui.Separator(); section(imgui,'Typography'); imgui.Text('Font profile')
        imgui.PushItemWidth(unit(220))
        if imgui.BeginCombo('##fontprofile',self.values.fontprofile) then
          for _,name in ipairs(font_catalog.profiles) do
            if imgui.Selectable(name,self.values.fontprofile==name) then pending_fontscale=nil; self:Set('fontprofile',name) end
          end
          imgui.EndCombo()
        end
        imgui.PopItemWidth()
        local function style_checkbox(key,label,enabled)
          if not enabled then text_color(imgui,palette.muted,label..' (unavailable)'); return end
          if type(imgui.Checkbox)=='function' then
            local value={self.values[key]}
            local ok,changed=pcall(imgui.Checkbox,label..'##'..key,value)
            if ok then if changed and type(value[1])=='boolean' then self:Set(key,value[1]) end; return end
          end
          if imgui.Button((self.values[key] and '[x] ' or '[ ] ')..label..'##'..key) then self:Set(key,not self.values[key]) end
        end
        style_checkbox('fontbold','Bold',true); imgui.SameLine()
        style_checkbox('fontitalic','Italic',font_catalog.SupportsItalic(self.values.fontprofile))
        scale_commit=font_scale_control(self,imgui)
        imgui.Separator()
        text_color(imgui,palette.muted,'Preview')
        local body_status=typography:PreviewStatus('body',panel_font)
        local h=typography:Push('header'); text_color(imgui,palette.text,'Lunez'); imgui.SameLine(0,5); text_color(imgui,palette.muted,'· Carbuncle'); imgui.SameLine(0,5); text_color(imgui,palette.success or {.55,.86,.67,1},'100%'); typography:Pop(h)
        local m=typography:Push('mode'); text_color(imgui,palette.accent,'SYNC'); local mode_status=typography:PreviewStatus('mode',m); typography:Pop(m); imgui.SameLine()
        local r=typography:Push('recast'); text_color(imgui,palette.timer,'24s'); typography:Pop(r)
        imgui.Text('Predator Claws')
        if body_status then text_color(imgui,palette.muted,body_status) end
        if mode_status and mode_status~=body_status then text_color(imgui,palette.muted,mode_status) end
        if imgui.Button('Reset typography',{unit(150),unit(25)}) then scale_commit=nil; self:Set('fontprofile','System'); self:Set('fontbold',false); self:Set('fontitalic',false); self:Set('fontscale',100) end
      else
        heading(imgui,'About','Summoner control interface')
        imgui.Text('Avatar+ v'..tostring(addon.version)); imgui.Text('VanaCore')
        imgui.Text('Developed and maintained by'); imgui.Text('Lunez (zhalls)')
        imgui.Separator(); imgui.Text('Character-specific preferences.')
        imgui.Text('Native Summoner management.')
      end
      imgui.Unindent(unit(5))
      typography:Pop(panel_font)
    end
    if panel_visible==false then pending_fontscale=nil end
    imgui.EndChild(); pop_colors(imgui,n)
    imgui.Separator()
    text_color(imgui,palette.muted,dirty and 'Saving preferences...' or 'Preferences are character-specific.')
    imgui.SameLine(unit(360))
    if id and imgui.Button('Restore defaults',{unit(138),unit(23)}) then scale_commit=nil; self:Reset() end
  else
    pending_fontscale=nil
  end
  typography:Pop(font)
  imgui.End(); pop_colors(imgui,colors)
  if styles>0 then imgui.PopStyleVar(styles) end
  if self.open and page=='Appearance' then
    if scale_commit then self:Set('fontscale',scale_commit) end
  else pending_fontscale=nil end
end
return P
