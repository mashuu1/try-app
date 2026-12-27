"""who.py S : sentences that name more people than the picture shows"""
import sys,json,glob;S=sys.argv[1];sys.path.insert(0,S+'/walk');from edge import run
L=[l.strip() for f in sorted(glob.glob(S+'/act/corpus*.txt')) for l in open(f,encoding='utf-8') if l.strip()]
js='const L=%s;'%json.dumps(L)+r"""return JSON.stringify(L.map(t=>{const r=read(t),s=toShot(t),c=people(t,t.toLowerCase()).cast.length;return s.empty||s.captionOnly?0:c>(s.actor?0:s.people)?[t,c,s.people,s.actor||'']:0}).filter(Boolean))"""
r=json.loads(run('shot-visualizer.html',js));print(len(r),'of',len(L));[print(x[1],x[2],x[3],'|',x[0]) for x in r]
