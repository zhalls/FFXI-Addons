local n=0; local function check(v,m) assert(v,m); n=n+1 end
local O=require('trust_observer');local B=require('trust_verified_observations');local D=require('trust_weaponskills')
local fresh={data={observations={},enabled=false}};local count,total=0,0
for id,list in pairs(B) do
 local inv=O.inventory(fresh,id)
 for _,name in ipairs(list) do
  local found,k=nil,0
  for _,r in ipairs(inv) do if r.name:lower()==name:lower() then found=r;k=k+1 end end
  check(k==1 and found.bundled_observed and found.observed and found.definition,'unique bundled '..name)
  check(not found.personal_observed,'fresh personal absent');count=count+1
 end
end
for id in pairs(D.trusts)do total=total+#O.inventory(fresh,id)end
check(count==16 and total==163,'counts');check(next(fresh.data.observations)==nil,'read only')
local store={data={observations={[910]={'sanguine blade'},['910']={'SANGUINE BLADE','New Move'}}}}
local records={};for _,r in ipairs(O.inventory(store,910))do records[r.name:lower()]=r end
check(#O.inventory(store,910)==7,'mixed key case dedup');check(records['sanguine blade'].personal_observed and records['sanguine blade'].bundled_observed,'dual evidence');check(#records['sanguine blade'].properties==0,'no chain');check(records['circle blade'].historical_observed and records['circle blade'].bundled_observed,'historical retained');check(records['savage blade'].source_defined and records['savage blade'].bundled_observed,'source retained');check(not records['new move'].definition,'unknown stays unknown')
for _,r in ipairs(O.pair(fresh,910,900,true)) do check(r.open.name~='Sanguine Blade' and r.close.name~='Sanguine Blade','no invalid chain') end
local theme=require('ui.theme');local fonts=require('ui.fonts');local nc,nv,nf=0,0,0
local ui={PushStyleColor=function()nc=nc+1 end,PopStyleColor=function(k)nc=nc-k end,PushStyleVar=function()nv=nv+1 end,PopStyleVar=function(k)nv=nv-k end,AddFontFromFileTTF=function()return {} end,PushFont=function()nf=nf+1 end,PopFont=function()nf=nf-1 end}
fonts.load({imgui=ui,paths={addon='mock'}})
for _,compact in ipairs({false,true})do local c,v=theme.push(ui,compact);local f=fonts.push(ui,'Regular',16);check(nc==c and nv==v and nf==1,'stack pushed');fonts.pop(ui,f);theme.pop(ui,c,v);check(nc==0 and nv==0 and nf==0,'stack balanced')end
print(n..' v0.4.4 assertions passed (bundled evidence and theme/font stack)')
