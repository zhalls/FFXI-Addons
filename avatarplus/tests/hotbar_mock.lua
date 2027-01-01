-- SMNBar v4.4.3.1: test actual UI renderer with synthetic item bounds.
-- Enforces the archived native API argument contract; not a live renderer test.
local count=0
local function check(ok,label) assert(ok,label); count=count+1; print('PASS '..label) end
local C = require "ui_constants"
local function bor(...)
  local r=0
  for _,v in ipairs({...}) do
    assert(type(v)=='number')
    local p=1
    while v>0 do
      if v%2==1 and math.floor(r/p)%2==0 then r=r+p end
      v=math.floor(v/2); p=p*2
    end
  end
  return r
end
bit={bor=bor}
local function hasbit(v,b) return math.floor(v/b)%2==1 end
local next_uncollapsed=false
local seen_flags={}
local function validate_begin(name,open,flags)
  assert(type(open)=='table' and open[1]==true,'native Begin p_open')
  assert(type(flags)=='number' and hasbit(flags,1) and hasbit(flags,2)
    and hasbit(flags,8) and hasbit(flags,16) and hasbit(flags,64)
    and hasbit(flags,4096),'hotbar must retain numeric no-title/no-resize/no-scroll/auto-fit flags')
  if name~='avatarplus' then assert(hasbit(flags,4),'secondary hotbar must not move') end
  assert(next_uncollapsed,'hotbar must clear stale collapse before Begin')
  next_uncollapsed=false; seen_flags[name]=flags
end
local function validate_image(id,ptr,size,uv0,uv1,bg,tint)
  assert(type(id)=='string' and id:match('^##avatarplus_icon_%d+_') and type(ptr)=='number')
  assert(type(size)=='table' and size[1]>0 and size[2]>0)
  assert(uv0[1]==0 and uv0[2]==0 and uv1[1]==1 and uv1[2]==1)
  assert((bg[4]==0 and bg[1]==0 and bg[2]==0 and bg[3]==0) or (bg[4]==1 and bg[1]>0 and bg[2]>0 and bg[3]>0),'image background must be transparent or an opaque contrasting theme color')
  assert(type(tint)=='table' and tint[4]==1 and (tint[1]==1 or tint[1]==.45) and tint[1]==tint[2] and tint[2]==tint[3],'image tint must be in final slot')
end
local trace,styles,colors,fonts,children,windows= {},0,0,0,0,0
local draw_enabled=true
local clicked_id=nil
local function record(kind,...) trace[#trace+1]={kind,...} end
local dl={AddRect=function(_,a,b,c,r,flags,width)
  local kind=width==4 and 'glow' or (a[1]==50 and a[2]==50 and b[1]==94 and b[2]==94) and 'outline' or 'trim'
  record(kind,a,b,c,r,flags,width)
end,AddRectFilledMultiColor=function(_,...) record('gradient',...) end,AddLine=function(_,...) record('corner',...) end,AddRectFilled=function(_,...) record('fill',...) end,AddText=function(_,...) record('overlay',...) end}
local imgui=setmetatable({
 PushStyleVar=function() styles=styles+1 end,PopStyleVar=function(n) styles=styles-(n or 1) end,
 PushStyleColor=function() colors=colors+1 end,PopStyleColor=function(n) colors=colors-(n or 1) end,
 SetNextWindowCollapsed=function(collapsed,cond) assert(collapsed==false and cond==1); next_uncollapsed=true end,
 Begin=function(name,open,flags) validate_begin(name,open,flags); windows=windows+1 end,End=function() windows=windows-1 end,
 BeginChild=function(_,size,child_flags,window_flags) assert(type(size)=='table' and child_flags==0 and window_flags==0); children=children+1; record('child') end,EndChild=function() children=children-1 end,
 GetWindowPos=function() return 0,100 end,GetWindowSize=function() return 400,60 end,
 GetCursorScreenPos=function() return 50,50 end,GetItemRectMin=function() return 50,50 end,GetItemRectMax=function() return 94,94 end,
 GetWindowDrawList=function() if draw_enabled then return dl end end,
 GetFont=function() return {} end,GetFontSize=function() return 20 end,CalcTextSize=function(s) return #s*8,20 end,
 TextColored=function(c,s) record('label',s,c) end,Text=function(s) record('text',s) end,
 IsItemHovered=function() return false end,Button=function(s) record('button',s); return false end,
 ImageButton=function(id,ptr,size,uv0,uv1,bg,tint) validate_image(id,ptr,size,uv0,uv1,bg,tint); record('image',id,bg,tint); return clicked_id==id end,
 },{__index=function() return function() end end})
local pet={name='Garuda',hpp=63}; local state={pet=pet}
local button={ptr=1,name='Garuda',resource=1,action=function() end}
local ability={ptr=2,name='Claw',resource=2,action=function() end}
local remaining=23
local prefs={revision=1,values={scale=100,summon=44,ability=32,frame=2,window=2,hgap=2,vgap=2,opacity=100,theme='Arcane Glass',headers=true,avatar=true,avatarhp=true,multibox=true,shortcuts=true,dim=true,up=true}}
local modules={d3d8={},imgui=imgui,preferences=prefs,ipc={ReadyNames=function() return {'Market'} end},
 textures={Buttons=function() return {button} end,SpiritButtons=function() return {button} end,PetButtons=function() return {ability} end,JaButtons=function() return {ability} end},
 actions={State=function() return state end,Learned=function() return true end,Status=function(_,r) return true,r==2 and remaining or 0 end},
 duo={enabled=true,Name=function() return 'Market' end,State=function() return state end,Buttons=function() return {button},{ability} end,Status=function(_,b) return true,b.resource==2 and remaining or 0 end},
 headers={LocalName=function() return 'Lunez' end,Format=function(n,s,v) return n..' | Garuda | 63%' end,Coordinated=function() return 'Lunez + Market' end},
 typography={Push=function() fonts=fonts+1; return true end,Pop=function(_,p) if p then fonts=fonts-1 end end,Size=function() return 20 end,Measure=function(_,r,s,n) return #s*8,n or 20 end}}
vana={imgui=imgui}
modules.imgui=nil
for k,v in pairs(modules) do package.loaded[k]=v end
for _,name in ipairs({'common','sugar','switch','imgui'}) do
  package.loaded[name]=nil
  package.preload[name]=function() error('unexpected compatibility utility import: '..name) end
end
local ui=require('ui')
local function reset() trace={} end
local function has(kind,value) for _,e in ipairs(trace) do if e[1]==kind and (not value or e[2]==value) then return true end end end
local function n(kind) local a=0; for _,e in ipairs(trace) do if e[1]==kind then a=a+1 end end; return a end
local function balanced() return styles==0 and colors==0 and fonts==0 and children==0 and windows==0 end
local function overlay_text() for _,e in ipairs(trace) do if e[1]=='overlay' then return e[6],e[4] end end end
ui:MainBar(false,false,false,false,nil)
check(has('label','Lunez') and has('label','Garuda') and has('label','63%'),'header segments retain name, avatar and HP')
check(has('button','LOCAL') and n('outline')==1 and n('fill')==1,'mode accent and active summon outline rendered')
check(balanced(),'main hotbar stacks balanced')
check(n('glow')==1 and n('gradient')>0 and n('trim')>0,'Arcane Glass effects rendered independently of original outline')
reset(); ui:PetBar(false,false,false,false,nil)
local text,pos=overlay_text()
check(text=='23' and pos[1]>=50 and pos[2]>=50,'local recast uses direct overlay inside item bounds')
check(n('child')==0 and balanced(),'direct overlay creates no child windows and balances stack')
remaining=0; reset(); ui:PetBar(false,false,false,false,nil)
check(overlay_text()=='`','ready ability uses shortcut overlay')
remaining=23; reset(); ui:JaBar(false,false,true,false,nil)
check(overlay_text()=='23' and n('child')==0 and balanced(),'job ability timer uses direct overlay')
reset(); ui:RemoteBar(false)
check(has('button','REMOTE') and has('label','Market') and overlay_text()=='23','remote header and timer rendered')
check(balanced(),'remote stacks balanced')
check(seen_flags.avatarplus==4187 and seen_flags.avatarplus_petbar==4191 and seen_flags.avatarplus_jabar==4191 and seen_flags.avatarplus_remote==4191 and seen_flags.avatarplus_remote_abilities==4191,'exact numeric window flags on all five hotbars')
local image_count,dim_count=0,0
for _,e in ipairs(trace) do if e[1]=='image' then image_count=image_count+1; if e[4][1]==.45 then dim_count=dim_count+1 end end end
check(image_count==2 and dim_count==1,'remote active icon tint and ready ability remain distinct')
local backing,clear=0,0
for _,e in ipairs(trace) do if e[1]=='image' then if e[3][4]==1 then backing=backing+1 else clear=clear+1 end end end
check(backing==1 and clear==1,'summon gets contrasting backing while ability remains transparent')
-- NAT-07.3: background policy is identical for local and remote rows.
local function image_bg(id)
  for _,e in ipairs(trace) do if e[1]=='image' and e[2]==id then return e[3] end end
end
local function same_color(a,b)
  return a and b and a[1]==b[1] and a[2]==b[2] and a[3]==b[3] and a[4]==b[4]
end
local function image_tint(id)
  for _,e in ipairs(trace) do if e[1]=='image' and e[2]==id then return e[4] end end
end
local theme=require('theme')
prefs.values.dim=false
for _,name in ipairs(theme.names) do
  prefs.values.theme=name; prefs.revision=prefs.revision+1
  reset(); ui:MainBar(false,false,false,false,nil)
  check(same_color(image_bg('##avatarplus_icon_1_1'),{1,1,1,1}),name..' local avatar white')
  reset(); ui:RemoteBar(false)
  check(same_color(image_bg('##avatarplus_icon_1_1'),{1,1,1,1}) and same_color(image_bg('##avatarplus_icon_1_2'),{0,0,0,0}),name..' remote avatar white and ability unchanged')
  reset(); ui:MainBar(false,false,true,false,nil)
  check(same_color(image_bg('##avatarplus_icon_1_1'),theme:Get(name).button),name..' local spirit unchanged')
  reset(); ui:RemoteBar(true)
  check(same_color(image_bg('##avatarplus_icon_1_1'),theme:Get(name).button) and same_color(image_bg('##avatarplus_icon_1_2'),{0,0,0,0}),name..' remote spirit and ability unchanged')
  local id='##avatarplus_icon_1_1'
  local white={1,1,1,1}; local dim={.45,.45,.45,1}
  local spirit=theme:Get(name).button
  local dim_spirit={spirit[1]*.45,spirit[2]*.45,spirit[3]*.45,spirit[4]}
  prefs.values.dim=true
  reset(); ui:MainBar(false,false,false,false,nil)
  check(same_color(image_bg(id),dim) and same_color(image_tint(id),dim) and n('outline')==1,name..' local deployed avatar whole tile dims')
  reset(); ui:RemoteBar(false)
  check(same_color(image_bg(id),dim) and same_color(image_tint(id),dim) and n('outline')==1 and same_color(image_bg('##avatarplus_icon_1_2'),{0,0,0,0}),name..' remote deployed avatar whole tile dims; ability unchanged')
  reset(); ui:MainBar(false,false,true,false,nil)
  check(same_color(image_bg(id),dim_spirit) and same_color(image_tint(id),dim) and n('outline')==1,name..' local deployed spirit whole tile dims')
  reset(); ui:RemoteBar(true)
  check(same_color(image_bg(id),dim_spirit) and same_color(image_tint(id),dim) and n('outline')==1,name..' remote deployed spirit whole tile dims')
  state.pet={name='Other'}
  reset(); ui:MainBar(false,false,false,false,nil)
  check(same_color(image_bg(id),white) and same_color(image_tint(id),white) and n('outline')==0,name..' nondeployed avatar stays bright')
  reset(); ui:RemoteBar(true)
  check(same_color(image_bg(id),spirit) and same_color(image_tint(id),white) and n('outline')==0,name..' nondeployed spirit unchanged')
  state.pet=pet
  prefs.values.dim=false
  reset(); ui:MainBar(false,false,false,false,nil)
  check(same_color(image_bg(id),white) and same_color(image_tint(id),white) and n('outline')==1,name..' toggle off restores full avatar tile')
  reset(); ui:RemoteBar(true)
  check(same_color(image_bg(id),spirit) and same_color(image_tint(id),white) and n('outline')==1,name..' toggle off restores full spirit tile')
end
prefs.values.dim=true
prefs.values.theme='Arcane Glass'; prefs.revision=prefs.revision+1
local local_clicks,remote_clicks=0,0
button.action=function() local_clicks=local_clicks+1 end
modules.duo.Click=function(_,b) assert(b==button); remote_clicks=remote_clicks+1 end
clicked_id='##avatarplus_icon_1_1'
reset(); ui:MainBar(false,false,false,false,nil)
check(local_clicks==1 and remote_clicks==0,'ID-based local icon click preserves local action')
reset(); ui:RemoteBar(false)
check(local_clicks==1 and remote_clicks==1,'ID-based remote icon click preserves remote action')
clicked_id=nil
-- NAT-03: all three tooltip consumers accept the native field shape.
local original_hover=imgui.IsItemHovered
imgui.IsItemHovered=function() return true end
modules.actions.Complement=function() return nil end
ability.ability={name='Claw',description='Native claw description'}
reset(); ui:PetBar(false,false,false,false,nil)
check(has('label','Claw') and has('label','Native claw description') and balanced(),'local pet tooltip reads native metadata')
reset(); ui:JaBar(false,false,true,false,nil)
check(has('label','Claw') and has('label','Native claw description') and balanced(),'job ability tooltip reads native metadata')
reset(); ui:RemoteBar(false)
check(has('label','Claw') and has('label','Native claw description') and balanced(),'remote tooltip reads native metadata')
ability.ability=nil
imgui.IsItemHovered=original_hover
draw_enabled=false; reset(); ui:PetBar(false,false,false,false,nil)
check(n('child')==2 and not has('overlay') and balanced(),'missing draw-list falls back to legacy overlay')
draw_enabled=true; prefs.values.shortcuts=false; remaining=0; reset(); ui:PetBar(false,false,false,false,nil)
check(n('overlay')==0 and n('child')==0,'disabled shortcuts omit idle overlay')
prefs.values.headers=false; reset(); ui:MainBar(false,false,false,false,nil)
check(not has('label','Lunez') and balanced(),'header master toggle respected')
-- Synthetic geometry for the integrated header path, including the
-- first-frame capability probe and sticky native-background fallback.
local channel,split,clip=0,0,0
local fail_fill=false
local current_window, cx, cy, indent, last
local mode_align, mode_geometry
local window_padding, window_pad_stack = {2,2}, {}
local header_bounds
local bg_fills={}
local function item(w,h)
  last={cx,cy,cx+w,cy+h}; cx=window_padding[1]+indent; cy=last[4]+2
end
local base_push,base_pop=imgui.PushStyleVar,imgui.PopStyleVar
local style_keys={}
imgui.PushStyleVar=function(k,v)
  style_keys[#style_keys+1]=k
  if k==C.ImGuiStyleVar_WindowPadding then window_pad_stack[#window_pad_stack+1]=window_padding; window_padding=v end
  if k==C.ImGuiStyleVar_ButtonTextAlign then mode_align=v end
  base_push(k,v)
end
imgui.PopStyleVar=function(n)
  for _=1,n or 1 do local k=table.remove(style_keys); if k==C.ImGuiStyleVar_ButtonTextAlign then mode_align=nil elseif k==C.ImGuiStyleVar_WindowPadding then window_padding=table.remove(window_pad_stack) end end
  base_pop(n)
end
imgui.Begin=function(name,open,flags)
  validate_begin(name,open,flags)
  windows=windows+1; current_window=name; cx,cy,indent,last=window_padding[1],102,0,nil
  record("padding",name,window_padding[1],window_padding[2])
  record('begin',name,flags)
end
imgui.End=function() assert(split==0 and clip==0); windows=windows-1 end
imgui.GetWindowSize=function() return 600,100 end
imgui.GetCursorScreenPos=function() return cx,cy end
imgui.SetCursorScreenPos=function(pos) cx,cy=pos[1],pos[2] end
imgui.GetItemRectMin=function() return last[1],last[2] end
imgui.GetItemRectMax=function() return last[3],last[4] end
imgui.Indent=function(n) indent=indent+n; cx=cx+n end
imgui.Unindent=function(n) indent=indent-n; cx=cx-n end
imgui.SameLine=function(_,gap) if last then cx,cy=last[3]+(gap or 2),last[2] end end
imgui.TextColored=function(c,t) record('label',t,c); item(#t*8,20); if t=='Waiting for remote Avatar+' then header_bounds=last end end
imgui.Text=function(t) record('text',t); item(#t*8,20) end
imgui.Button=function(t,size)
  record('button',t,size); if t=='REMOTE' or t=='LOCAL' or t=='SYNC' or t=='SOLO' then
    mode_geometry={size=size,align=mode_align,label=t}
  end
  item(size[1],size[2]); return false
end
imgui.ImageButton=function(id,ptr,size,uv0,uv1,bg,tint) validate_image(id,ptr,size,uv0,uv1,bg,tint); item(size[1]+4,size[2]+4); record('image',id,bg,tint); return false end
function dl:ChannelsSplit(n) assert(split==0 and n==2); split=1; channel=0 end
function dl:ChannelsSetCurrent(n) assert(split==1); channel=n end
function dl:ChannelsMerge() assert(split==1); split=0; channel=0 end
function dl:PushClipRect() clip=clip+1 end
function dl:PopClipRect() clip=clip-1; assert(clip>=0) end
function dl:AddRectFilled(a,b,c,r,flags)
  if split==1 and channel==0 then
    if fail_fill then error('synthetic unsupported draw signature') end
    bg_fills[#bg_fills+1]={a=a,b=b,c=c,r=r,flags=flags,window=current_window}
  else record('fill',a,b,c,r,flags) end
end
local all={}
for i=1,8 do all[i]=button end
modules.textures.Buttons=function() return all end
modules.duo.Buttons=function() return all,{} end
modules.headers.Format=function(n,s,v)
  if s.pet then return n..' | '..s.pet.name..' | 63%' end
  return n..' | No Pet'
end
prefs.values.headers=true; prefs.values.shortcuts=true
package.loaded.ui=nil; ui=require('ui')
local function main()
  reset(); bg_fills={}; ui:MainBar(false,false,false,false,nil)
end
local function custom()
  for _,e in ipairs(trace) do if e[1]=='begin' and e[2]=='avatarplus' and hasbit(e[3],128) then return true end end
  return false
end
main(); check(not custom() and #bg_fills==0,'first frame retains native background while probing draw-list support')
main(); check(custom() and #bg_fills==2 and bg_fills[1].b[1]<bg_fills[2].b[1],'content-sized header narrower than icon row')
check(seen_flags.avatarplus==4315,'custom header adds only the native no-background flag')
local ids, unique={},true
for _,e in ipairs(trace) do if e[1]=='image' then if ids[e[2]] then unique=false end; ids[e[2]]=true end end
check(unique and n('image')==8,'eight avatar slots have distinct native image IDs even with shared texture')
prefs.values.locked=true; main(); check(seen_flags.avatarplus==4319,'locked main bar retains native no-move flag'); prefs.values.locked=false; main()
check(bg_fills[1].b[2]==bg_fills[2].a[2] and bg_fills[1].a[1]==bg_fills[2].a[1],'integrated tab joins body without overlap or gap')
check(has('label','·') and balanced() and split==0 and clip==0,'header separators and custom drawing scopes balanced')
local pet_width=bg_fills[1].b[1]
state.pet=nil; main(); check(has('label','No Pet') and bg_fills[1].b[1]<pet_width,'no-pet tab contracts to content')
state.pet=pet; modules.duo.enabled=false; main()
check(has('label','Lunez + Market') and #bg_fills==2,'SYNC combined header remains integrated')
modules.duo.enabled=true; main(); ui:RemoteBar(false); bg_fills={}; ui:RemoteBar(false)
check(has('button','REMOTE') and #bg_fills==2 and bg_fills[1].window=='avatarplus_remote','remote tab has its own measured silhouette')
local m=mode_geometry; local slack=m.size[1]-4-#m.label*8
local text_left=2+slack*m.align[1]
check(m.label=='REMOTE' and text_left>=10 and m.size[1]>=#m.label*8+20,'REMOTE reserves a distinct accent gutter')
check(balanced() and split==0 and clip==0,'remote integrated draw-list scopes balanced')
-- Disconnected remote: show the status once, including when headers are hidden.
local original_state,original_buttons=modules.duo.State,modules.duo.Buttons
modules.duo.State=function() return nil end; modules.duo.Buttons=function() return nil,nil end
modules.duo.reason='Waiting for remote Avatar+'
reset(); bg_fills={}; ui:RemoteBar(false)
check(has('label','Waiting for remote Avatar+') and not has('text','Waiting for remote Avatar+') and balanced(),'waiting remote header is not duplicated in body')
check(#bg_fills==1 and bg_fills[1].flags==240 and bg_fills[1].r>0,'waiting background has one silhouette with rounded outer corners only')
check(header_bounds[1]==16 and bg_fills[1].b[1]-header_bounds[3]==10,'waiting header gains eight pixels of window padding per side')
check(bg_fills[1].a[1]==0 and bg_fills[1].a[2]==100 and bg_fills[1].b[2]>header_bounds[4],'waiting silhouette spans header and body')
prefs.values.headers=false; reset(); bg_fills={}; ui:RemoteBar(false)
check(not has('label','Waiting for remote Avatar+') and has('text','Waiting for remote Avatar+') and balanced(),'waiting remote status retained when headers disabled')
local function remote_pad()
  for _,e in ipairs(trace) do if e[1]=='padding' and e[2]=='avatarplus_remote' then return e[3] end end
end
check(remote_pad()==10 and #bg_fills==0,'headerless waiting uses wider native background')
modules.duo.State,modules.duo.Buttons=original_state,original_buttons; modules.duo.reason=nil
prefs.values.headers=true; reset(); bg_fills={}; ui:RemoteBar(false)
check(remote_pad()==2 and #bg_fills==2 and bg_fills[1].b[1]<bg_fills[2].b[1],'connected remote restores original padding and two-part silhouette')
check(balanced() and split==0 and clip==0,'waiting and reconnect paths balance drawing scopes')
prefs.values.headers=false; main(); check(not custom() and #bg_fills==0 and not has('label','Lunez'),'headers disabled restores native body-only background')
prefs.values.headers=true; fail_fill=true; main()
check(custom() and balanced() and split==0 and clip==0,'draw failure still unwinds channel and clip state')
fail_fill=false; main(); check(not custom() and #bg_fills==0,'failed custom rendering selects sticky native fallback')
main(); check(not custom() and #bg_fills==0,'fallback does not alternate and flicker')
print('TOTAL '..count..' hotbar checks passed')
