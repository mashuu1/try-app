"""lost.py S file [file…] : for each sentence: what isn't drawn, and how the shot was understood. With several files, each result goes to lost<n>.txt."""
import sys,json,re;S=sys.argv[1];sys.path.insert(0,S+'/walk');from edge import run
F=sys.argv[2:];G=[[l.strip() for l in open(f,encoding='utf-8') if l.strip()] for f in F];L=[l for g in G for l in g]
js='const L=%s;'%json.dumps(L)+r"""
return JSON.stringify(L.map(t=>{const s=toShot(t),parts=typeof split==='function'?split(t):[t],l=(parts.length>1?parts:[t]).flatMap(p=>undrawn(p));const c=[SIZES[s.from]+(s.to!==s.from?'>'+SIZES[s.to]:''),s.move,s.side!=='front'?s.side:'',s.empty?'EMPTY':'',s.actor?'ACTOR '+s.actor+' '+s.action:'',s.part?'part '+s.part:'',s.actor||s.empty?'':(s.people>1?s.people+'p ':'')+told(s),(s.things||[]).map(o=>o.n+':'+(o.how||'-')).join(' '),s.place||'',s.light||'',s.weather||''].filter(Boolean).join(' | ');return[t,l,c]}))"""
r=run('iphone-design.html',js)
if isinstance(r,str):
    try:r=json.loads(r)
    except Exception:print(r[:3000]);raise SystemExit
at=0
for f,g in zip(F,G):
    q=r[at:at+len(g)];at+=len(g);bad=[x for x in q if x[1]]
    out=[('X ' if l else '. ')+t+('   LOST: '+', '.join(l) if l else '')+'\n      '+c for t,l,c in q]+['%d of %d fully drawn'%(len(q)-len(bad),len(q))]
    if len(F)==1 and "corpus" not in f:print('\n'.join(out))
    else:open(S+'/act/lost'+re.search(r'corpus(\d*)\.txt',f)[1]+'.txt','w',encoding='utf-8').write('\n'.join(out)+'\n')
