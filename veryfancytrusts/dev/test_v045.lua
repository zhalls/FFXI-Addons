local L=require('ui.layout');local T=require('ui.theme');local n=0
local function check(x,m)assert(x,m);n=n+1 end
for _,w in ipairs({320,480,640,800,980,1050,1280,1920}) do
 for _,spec in ipairs({{{130,90,95,95,85,100},{3,0,2,2,1,0}},{{150,90,145,150,150},{2,0,0,4,0}},{{120,85,145,150,150,95},{1,0,2,2,4,0}},{{180,180,145,155},{3,3,1,0}}}) do
  local cols=L.columns(w-24,spec[1],spec[2]);local sum,min=0,0
  for i,v in ipairs(cols)do check(v>=spec[1][i],'protected minimum');sum=sum+v;min=min+spec[1][i] end
  check(sum<=math.max(w-24,min),'budget');check(sum>=math.max(w-24,min)-#cols,'rounding')
 end
end
for _,compact in ipairs({true,false}) do
 check(L.height(3,compact,4,280)>=4*(compact and 31 or 39)+36,'four preset rows')
 check(L.height(50,compact,4,280)==280,'bounded preset list')
end
check(not L.split(900) and L.split(1050),'responsive breakpoint')
for _,p in ipairs({'Light','Darkness','Fusion','Fragmentation','Distortion','Gravitation','Transfixion','Compression','Scission','Reverberation','Detonation','Induration','Impaction','Liquefaction'})do check(T.properties[p]~=nil,p)end
for _,e in ipairs({'Source','Observed','Both'})do check(T.evidence[e]~=nil,e)end
print(n..' v0.4.5 layout and semantic palette assertions passed')
