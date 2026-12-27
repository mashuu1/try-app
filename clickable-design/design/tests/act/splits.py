import sys,json;S=sys.argv[1];sys.path.insert(0,S+'/walk');from edge import run
L=[l.strip() for l in open(S+'/act/splits.txt',encoding='utf-8') if l.strip()]
r=run('iphone-design.html','const L=%s;'%json.dumps(L)+"return JSON.stringify(L.map(t=>[t,shotList(split(t)).map(s=>s.text+'  =>  '+saying(s)+(s.side!=='front'?', '+s.side:'')+(s.back===0?' (other shoulder)':'')+' | '+(s.actor||told(s))+(s.film?' '+JSON.stringify(s.film):'')+' '+s.dur+'s'+(leftOut(s)?'   '+leftOut(s):''))]))")
for t,l in json.loads(r) if isinstance(r,str) else r:print(t);[print('    ',x) for x in l]
