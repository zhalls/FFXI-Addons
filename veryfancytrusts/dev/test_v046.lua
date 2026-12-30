local L,T=require('ui.layout'),require('ui.theme')
local n=0;local function check(v,m)assert(v,m);n=n+1 end
for _,w in ipairs({320,480,599,600,620,800,1049,1050,1920})do
 local a,b=L.summary_widths(w)
 check((w<600 and a==0 and b==0) or (w>=600 and a+b<=w-16 and a>b and b>=230),'panel budget')
 check(L.preset_actions(w)==(w>=620),'preset threshold')
end
local nc,nv=0,0
local style={PushStyleColor=function()nc=nc+1 end,PopStyleColor=function(k)nc=nc-k end,PushStyleVar=function()nv=nv+1 end,PopStyleVar=function(k)nv=nv-k end}
local a,b=T.push_input(style);check(a==5 and b==1 and nc==a and nv==b,'input style');T.pop(style,a,b);check(nc==0 and nv==0,'input style restored')
a,b=T.push_input({});check(a==0 and b==0,'fallback input style')
local catalog={{id=900,name='Ayame'},{id=910,name='Valaineral'},{id=1010,name='Zeid II'}};local learned={[900]=true,[910]=true,[1010]=true}
local store={data={observations={}}};local O=require('trust_observer')
for _,w in ipairs({480,650,1200})do
 local texts,children,stack,counts,inputs,clicks={},{},{},{},{},{}
 local function text(s)texts[#texts+1]=s end
 local function seen(s)for _,t in ipairs(texts)do if t:find(s,1,true)then return true end end end
 local ui={SameLine=function()end,Separator=function()end,BeginChild=function(id,size)stack[#stack+1]=id;children[id]=size;return true end,EndChild=function()assert(#stack>0);stack[#stack]=nil end}
 local draw=require('skillchain_ui').new({ui=ui,button=function(s)return clicks[s]end,colors=T.colors,text=text,tint=text,heading=text,width=function()return w end,cell=text,table=function(k,h,ws,render)local count=0;render(function(fn)count=count+1;fn(function()end)end);counts[k]=count end,meta=function()return {jobs='SAM',role='Melee DPS'}end,family=function(s)return s.name end,input=function(id,hint,v,max,width)inputs[id]=v;check(width>0,'input width')end},store,{})
 draw(catalog,learned);check(#stack==0,'library children balanced');check(seen('Library summary') and seen('Search weapon skills') and seen('Skillchain property'),'labels and summary');check(counts.wsrows>0,'library data');check((children['##wsfiltersleft']~=nil)==(w-24>=600),'responsive library panels')
 inputs['##wsquery'][1]='Sanguine Blade';draw(catalog,learned);check(counts.wsrows==1,'search still filters');inputs['##wsquery'][1]=''
 clicks={['Trust Pairing##sc']=true};texts={};draw(catalog,learned);check(counts.pairrows==#O.pair(store,900,910),'pair count');check(seen('Selected pairing') and seen('Highest level:'),'pair summary');check(#stack==0,'pair children balanced')
 clicks={['Reverse order##pair']=true};draw(catalog,learned);check(counts.pairrows==#O.pair(store,910,900),'reversal retained')
 clicks={['Party Analysis##sc']=true};texts={};draw(catalog,learned,{});check(seen('Analysis summary') and seen('0 theoretical combinations'),'empty party summary');check(counts.partyrows==0 and #stack==0,'party empty balanced')
end
print(n..' v0.4.6 input, responsive summary and interaction assertions passed')
