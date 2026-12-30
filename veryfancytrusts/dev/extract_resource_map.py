import sys,zipfile
from pathlib import Path
from collections import Counter
from extract_metadata import rows,compat,display,write_lua
with zipfile.ZipFile(sys.argv[1]) as z,zipfile.ZipFile(sys.argv[2]) as v:
    names=Counter(); standard={}
    for kind,table,col in [('ws','weapon_skills',1),('npc','mob_skills',2)]:
        ref=compat(v,'weapon_skills' if kind=='ws' else 'monster_abilities')
        for r in rows(z,table):
            i=int(r[0]); name=ref.get(i,{}).get('name',display(r[col])).lower(); names[name]+=1
            if kind=='ws' and i<=255: standard[name]='ws:'+str(i)
    write_lua(Path('trust_resource_map.lua'),{n:k for n,k in standard.items() if names[n]==1})
