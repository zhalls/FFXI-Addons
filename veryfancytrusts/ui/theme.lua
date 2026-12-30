-- Addon-local ImGui 1.92 style. No global theme mutation.
local M={}
local function rgba(r,g,b,a) return {r/255,g/255,b/255,a or 1} end
M.colors={blue=rgba(48,70,105),green=rgba(29,61,51),amber=rgba(91,66,35),gray=rgba(35,40,56),red=rgba(83,40,52),danger=rgba(124,57,74),danger_border=rgba(177,93,115),panel=rgba(45,50,68),panel_border=rgba(92,100,127),white=rgba(237,240,247),muted=rgba(161,169,188),hp=rgba(82,199,160),mp=rgba(121,169,238),tp=rgba(230,183,101),accent=rgba(150,137,232),selected=rgba(75,63,120)}
M.roles={Tank=rgba(135,169,229),Healer=rgba(120,206,181),['Melee DPS']=rgba(224,163,121),['Ranged DPS']=rgba(208,187,134),['Offensive caster']=rgba(180,161,236),Support=rgba(222,193,129)}
M.properties={Liquefaction=rgba(239,152,122),Induration=rgba(141,206,240),Detonation=rgba(145,205,163),Impaction=rgba(211,163,240),Scission=rgba(195,173,130),Reverberation=rgba(130,182,239),Transfixion=rgba(230,216,163),Compression=rgba(182,162,218),Fusion=rgba(234,161,109),Fragmentation=rgba(169,207,155),Distortion=rgba(146,200,245),Gravitation=rgba(178,155,203),Light=rgba(243,220,150),Darkness=rgba(193,155,237)}
M.evidence={Source=rgba(164,191,237),Observed=rgba(198,175,233),Both=rgba(134,213,182)}
local c=M.colors
local palette={{0,c.white},{1,c.muted},{2,rgba(17,19,27)},{3,rgba(25,29,41)},{4,rgba(25,29,41)},{5,rgba(48,54,72)},{7,rgba(23,27,39)},{8,rgba(35,40,56)},{9,c.selected},{10,rgba(25,29,41)},{11,rgba(35,40,56)},{14,rgba(17,19,27)},{15,rgba(48,54,72)},{16,c.selected},{17,c.accent},{18,c.accent},{19,c.accent},{20,c.selected},{21,c.gray},{22,c.selected},{23,c.selected},{24,rgba(35,40,56)},{25,c.selected},{26,c.selected},{27,rgba(48,54,72)},{47,rgba(35,40,56)},{48,rgba(48,54,72)},{49,rgba(35,40,56)},{50,rgba(21,24,34)},{51,rgba(27,31,44)}}
function M.push(ui,compact)
 local nc,nv=0,0
 if ui.PushStyleColor and ui.PopStyleColor then for _,v in ipairs(palette) do ui.PushStyleColor(v[1],v[2]);nc=nc+1 end end
 if ui.PushStyleVar and ui.PopStyleVar then
  local vars={{2,{12,10}},{3,12},{4,1},{7,8},{9,8},{11,compact and {8,3} or {10,6}},{12,6},{13,0},{14,compact and {6,4} or {8,7}},{18,10},{19,8},{22,6},{17,compact and {5,3} or {7,5}}}
  for _,v in ipairs(vars) do ui.PushStyleVar(v[1],v[2]);nv=nv+1 end
 end
 return nc,nv
end
function M.pop(ui,nc,nv) if nv>0 then ui.PopStyleVar(nv) end;if nc>0 then ui.PopStyleColor(nc) end end
-- Emphasize editable fields without altering button or table styling.
function M.push_input(ui)
 local nc,nv=0,0
 if ui.PushStyleColor and ui.PopStyleColor then
  for _,v in ipairs({{5,rgba(91,102,130)},{7,rgba(38,44,61)},{8,rgba(48,55,75)},{9,rgba(57,62,85)},{1,rgba(181,190,209)}}) do ui.PushStyleColor(v[1],v[2]);nc=nc+1 end
 end
 if ui.PushStyleVar and ui.PopStyleVar then ui.PushStyleVar(13,1);nv=1 end
 return nc,nv
end
return M
