"""feelall.py S : for every labelled set: right, silent (the person chooses) and wrong. Add a set number to see its misses."""
import sys,json,os;S=sys.argv[1];sys.path.insert(0,S+'/walk');from edge import run
sets={f:[l.strip().split('|') for l in open(f'{S}/act/{f}.txt',encoding='utf-8') if l.strip()] for f in['feel','feel2','feel3','feel4','feel5','feel6','feel7','feel8'] if os.path.exists(f'{S}/act/{f}.txt')}
r=json.loads(run('iphone-design.html','const o={},A=%s;for(const k in A)o[k]=A[k].map(([f,t])=>{const s=toShot(t);return[f,t,feeling(s)||"None",feels(s)]});return JSON.stringify(o)'%json.dumps(sets)))
for k,l in r.items():
    ok=[x for x in l if x[0]==x[2]];si=[x for x in l if x[2]=='None' and x[0]!='None'];w=[x for x in l if x[2]!='None' and x[0]!=x[2]]
    print(k,'right',len(ok),'silent',len(si),'wrong',len(w),'of',len(l))
    if k in sys.argv[2:]:
        for x in w:print('   WRONG ',x)
        for x in si:print('   silent',x[0],'|',x[1],x[3][:3])
