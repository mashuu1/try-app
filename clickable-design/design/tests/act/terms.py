"""terms.py S file : like lost.py but survives a crash in one sentence, and prints a compact line per sentence."""
import sys,json;S=sys.argv[1];sys.path.insert(0,S+'/walk');from edge import run
L=[l.strip() for l in open(sys.argv[2],encoding='utf-8') if l.strip()]
js='const L=%s;'%json.dumps(L)+r"""
return JSON.stringify(L.map(t=>{try{const s=toShot(t),l=undrawn(t);const c=[s.path?s.path.map(p=>p.move+' '+p.from+'>'+p.to+(p.angle!=='eye level'?' '+p.angle:'')+(p.side!=='front'?' '+p.side:'')).join(' + '):SIZES[s.from]+(s.to!==s.from?'>'+SIZES[s.to]:'')+' '+s.move,s.film?JSON.stringify(s.film).replace(/"/g,''):'',s.side!=='front'?s.side:'',s.angle!=='eye level'?s.angle:'',s.empty?'EMPTY':'',s.actor?'ACTOR '+s.actor:'',s.part?'part '+s.part:'',(s.people>1?s.people+'p ':'')+(s.actor||s.empty?'':told(s)),(s.things||[]).map(o=>o.n+':'+(o.how||'-')).join(' '),s.place||'',s.light||'',s.weather||'',['slow','lapse','whip','rack','over','dutch','pov','drunk','fadeOut','fadeIn','split'].filter(k=>s[k]).join(' '),s.style!=='smooth'?s.style:'',s.dur+'s'].filter(Boolean).join(' | ');return[t,l,c]}catch(e){return[t,['CRASH '+e.message],'']}}))"""
r=run('iphone-design.html',js);r=json.loads(r) if isinstance(r,str) else r
for t,l,c in r:print(('X ' if l else '. ')+t+('   LOST: '+', '.join(l) if l else '')+'\n      '+c)
print(sum(1 for x in r if not x[1]),'of',len(r))
