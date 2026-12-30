import sys,zipfile,re
from pathlib import Path
from extract_metadata import rows,write_lua
with zipfile.ZipFile(sys.argv[1]) as z:
    ids={int(r[0]) for r in rows(z,'spell_list') if 896<=int(r[0])<=1019 and int(r[0]) not in range(1000,1004)}
    out={}
    for r in rows(z,'mob_pools'):
        i=int(r[0])-5000
        if i not in ids: continue
        raw=bytes.fromhex(r[4][2:]); assert len(raw)>=4
        out[i]={'name':r[2], 'model':int.from_bytes(raw[2:4],'little'),'main':int(r[5]),'sub':int(r[6])}
    assert len(out)==120
    write_lua(Path('trust_source_identity.lua'),out)
