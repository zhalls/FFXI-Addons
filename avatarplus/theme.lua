local C = require "ui_constants"
-- Avatar+ v5.x | SPDX-License-Identifier: Apache-2.0
-- Shared presentation tokens. No gameplay state or host-wide style mutation.
local T={}
local function rgba(hex,a)
  return {tonumber(hex:sub(1,2),16)/255,tonumber(hex:sub(3,4),16)/255,tonumber(hex:sub(5,6),16)/255,a or 1}
end
local function make(bg,nav,panel,button,hover,active,accent,text,muted,border,round,alpha)
  return {bg=rgba(bg),nav=rgba(nav),panel=rgba(panel),button=rgba(button),hover=rgba(hover),active=rgba(active),accent=rgba(accent),text=rgba(text),muted=rgba(muted),border=rgba(border,.75),on=rgba('28634D'),off=rgba(button),round=round,alpha=alpha,bar=rgba(bg,alpha),overlay=rgba(bg,.88),timer=rgba('FFE4A1'),shortcut=rgba(text),highlight=rgba(accent,.75),mode=rgba(active)}
end
local themes={
  ['Arcane Glass']=make('171C30','1B2238','202840','343E68','49568A','505F98','A0AAFF','DCE1F7','A7B0CF','646FA3',8,.86),
  ['Modern Tactical']=make('151B22','19232B','202A33','35424E','405760','28594F','63DFB8','EDF2F7','A4B6C4','475B66',4,.94),
  ['Aetheric Gold']=make('231F1B','29231D','302A24','483B29','635139','705937','D5B77D','EEDFC3','C2B49D','8E754D',7,.94),
}
-- Source-derived colors: VanaCore 0.9.115, vana/draw.lua, M.P.
-- Avatar+ adaptation: existing icon geometry and user opacity remain independent.
local vc=make('161822','10121A','161822','0E1017','1F2334','1B2340','7AA2F7','E8EAF1','7B8095','2A2E3E',4,.94)
vc.vanacore=true
vc.section=rgba('5FD3B3'); vc.selection=rgba('4FD6FF'); vc.secondary=rgba('BDC1D0')
vc.line=rgba('242838'); vc.well_edge=rgba('272B3C'); vc.on=rgba('7AA2F7'); vc.off=rgba('2B2F42')
vc.knob=rgba('F2F3F8'); vc.track=rgba('2B2F42'); vc.timer=rgba('E8B45C')
vc.overlay=rgba('0E1017',.88); vc.highlight=rgba('7AA2F7',.75)
vc.mode=rgba('1B2340'); vc.success=rgba('9ECE6A'); vc.danger=rgba('EE6F78')
themes['VanaCore']=vc
-- Crystal source palette: VanaCore 0.9.115 vana/vana2.lua, G.
-- Flat adaptation: no backdrop blur or global renderer changes.
local crystal=make('0C1322','060A14','0C1322','060A14','183044','1D4759','62D8EA','E9EFFF','8E9BB8','96C3FF',5,.90)
crystal.vanacore=true
crystal.section=rgba('8EE9F6'); crystal.selection=rgba('62D8EA'); crystal.secondary=rgba('E9EFFF')
crystal.line=rgba('96C3FF',.16); crystal.well_edge=rgba('96C3FF',.24); crystal.border=rgba('96C3FF',.25)
crystal.on=rgba('1D7F93'); crystal.off=rgba('25354A'); crystal.knob=rgba('E9EFFF'); crystal.track=rgba('25354A')
crystal.timer=rgba('F2D27A'); crystal.overlay=rgba('060A14',.88); crystal.mode=rgba('1D4759')
crystal.success=rgba('9ECE6A'); crystal.danger=rgba('EE6F78')
themes['VanaCore Crystal']=crystal
-- Approved concept palettes; secondary control shades are Avatar+ adaptations.
themes['Obsidian']=make('111114','19191D','232328','303036','414149','50505A','A4A4AE','F0F0F3','A4A4AE','55555F',4,.94)
themes['Classic XI']=make('101B48','14204D','26386D','344779','455A8C','50659B','98A9CE','FFFFFF','B9C6E2','98A9CE',5,.94)
themes['Crimson']=make('211319','2B1820','3D202A','512C38','683745','773D50','D36C80','F5DCE3','C8A4AF','83515F',5,.94)
themes['Glacier']=make('14232B','1A2D36','253C48','314B59','3D5969','466878','83D1E5','E0F6FF','A8C6D3','537786',5,.94)
T.names={'Arcane Glass','Modern Tactical','Aetheric Gold','VanaCore','VanaCore Crystal','Obsidian','Classic XI','Crimson','Glacier'}
T.default=T.names[1]
function T:Valid(name) return themes[name]~=nil end
function T:Get(name) return themes[name] or themes[self.default] end
-- Curated effects are presentation-only. Overrides are resolved once per
-- preference revision, without mutating shared palettes.
local effects={
  ['Arcane Glass']={'373D65',9,'edge',true,'round'},
  ['Modern Tactical']={'25373B',0,'corners',false,'angular'},
  ['Aetheric Gold']={'493927',4,'double',false,'bevel'},
  ['VanaCore']={false,4,'none',false,'native'},
  ['VanaCore Crystal']={'244658',8,'edge',true,'round'},
  ['Obsidian']={false,3,'none',false,'minimal'},
  ['Classic XI']={'435A98',5,'double',false,'bevel'},
  ['Crimson']={'512735',4,'edge',true,'bevel'},
  ['Glacier']={'365764',7,'edge',true,'round'},
}
local last_values,last_revision,last_palette
local function enabled(v,default)
  if v=='On' then return true elseif v=='Off' then return false end
  return default
end
function T:Resolve(v,revision)
  if v==last_values and revision~=nil and revision==last_revision then return last_palette end
  local base=self:Get(v.theme); local e=effects[self:Valid(v.theme) and v.theme or self.default]
  local p={} for k,x in pairs(base) do p[k]=x end
  p.round=(type(v.cornerround)=='number' and v.cornerround>=0) and math.min(12,v.cornerround) or e[2]
  p.frame_round=e[5]=='angular' and 0 or math.max(0,p.round-3)
  if e[5]=='native' and (v.cornerround==nil or v.cornerround<0) then p.frame_round=math.max(2,p.round-3) end
  p.control=e[5]; p.gradient=enabled(v.gradients,e[1]~=false)
  p.gradient_color=e[1] and rgba(e[1],.32) or {p.hover[1],p.hover[2],p.hover[3],.32}
  p.gradient_clear={p.gradient_color[1],p.gradient_color[2],p.gradient_color[3],0}
  p.decoration=enabled(v.decorations,e[3]~='none') and (e[3]=='none' and 'edge' or e[3]) or 'none'
  p.glow=enabled(v.illumination,e[4]); p.opacity=math.max(0,math.min(1,(v.opacity or 100)/100))
  p.glow_color={p.accent[1],p.accent[2],p.accent[3],.18}
  p.trim_color={p.accent[1],p.accent[2],p.accent[3],.55}
  if e[5]=='angular' then p.on=p.active; p.off=p.button end
  if e[5]=='minimal' then p.on=p.active; p.off=p.button end
  last_values,last_revision,last_palette=v,revision,p
  return p
end
-- Only push constants defined in the local enum table. Counts are local
-- to this scope; pop exactly what was pushed, never reset global style.
function T:PushHotbars(imgui,name,values,revision)
  local p=values and self:Resolve(values,revision) or self:Get(name); local c,s=0,0
  local function color(k,v) if k~=nil then imgui.PushStyleColor(k,v); c=c+1 end end
  local function style(k,v) if k~=nil then imgui.PushStyleVar(k,v); s=s+1 end end
  color(C.ImGuiCol_WindowBg,p.bar); color(C.ImGuiCol_PopupBg,p.panel)
  color(C.ImGuiCol_Text,p.text); color(C.ImGuiCol_Button,p.panel)
  color(C.ImGuiCol_ButtonHovered,p.hover); color(C.ImGuiCol_ButtonActive,p.active)
  color(C.ImGuiCol_Border,p.border); color(C.ImGuiCol_Separator,p.line or p.border)
  style(C.ImGuiStyleVar_WindowRounding,p.round); style(C.ImGuiStyleVar_FrameRounding,p.frame_round or math.max(2,p.round-3))
  style(C.ImGuiStyleVar_WindowBorderSize,1); style(C.ImGuiStyleVar_FrameBorderSize,0)
  return c,s
end
function T:PopHotbars(imgui,c,s)
  if s>0 then imgui.PopStyleVar(s) end
  if c>0 then imgui.PopStyleColor(c) end
end
return T
