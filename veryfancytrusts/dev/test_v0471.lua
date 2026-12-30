local C=require('ui.compact')
local n=0;local function check(v,m)assert(v,m);n=n+1 end
local catalog={{id=900,name='Ayame'},{id=910,name='Valaineral'},{id=972,name='Halver'}}
local owned={{id=7,name='Halver',resolved=catalog[3]},{id=8,name='Unknown entity'}}
local r=C.rows(catalog,{910,900,910},owned)
check(#r==4,'deduplicate preset and retain extra active trusts');check(r[1].name=='Valaineral' and r[2].name=='Ayame','preset order');check(r[3].entity.id==7 and r[4].entity.id==8,'off-preset and unresolved release targets retained');check(not r[3].spell and not r[4].spell,'no inferred summon identity');r=C.rows(catalog,nil,owned);check(#r==4 and r[3].entity.id==7,'all learned and active merged');r=C.rows(catalog,{972},owned);check(#r==2 and r[1].entity.id==7,'exact match merged');r=C.rows(catalog,{1010},{});check(#r==1 and r[1].name=='Zeid II' and not r[1].spell,'unlearned preset entry cannot summon');r=C.rows(catalog,{},{});check(#r==0,'empty preset');print(n..' compact roster assertions passed')
