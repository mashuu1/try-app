# sentences, one per line, optional |moment -> JSON for sheet.py
import sys,json
o=[]
for t in open(sys.argv[1],encoding='utf-8').read().strip().split('\n'):
    t,_,u=t.partition('|');o.append([t,t[0].lower()+t[1:],float(u) if u else None])
print(json.dumps(o))
