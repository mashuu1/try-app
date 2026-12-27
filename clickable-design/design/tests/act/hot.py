"""hot.py S : which regular expressions take the time while reading 300 known sentences and one long text"""
import sys,json;S=sys.argv[1];sys.path.insert(0,S+'/walk');from edge import run
L=[l.strip() for f in ('','3','5','8') for l in open(S+'/act/corpus%s.txt'%f,encoding='utf-8') if l.strip()][:300]
JS="""const L=%s,T=new Map(),raw=RegExp.prototype.exec;let depth=0;for(const t of L)read(t);
let a=performance.now();for(const t of L)read(t);const plain=(performance.now()-a)/L.length;
const wrap=(P,n)=>{const o=P[n];P[n]=function(...x){const r=n==='exec'||n==='test'?this:x[0];const k=(r&&r.source||'str').slice(0,90)+' /'+n;const a=performance.now();try{return o.apply(this,x)}finally{const e=T.get(k)||[0,0];e[0]+=performance.now()-a;e[1]++;T.set(k,e)}}};
wrap(String.prototype,'match');wrap(String.prototype,'replace');wrap(String.prototype,'search');wrap(RegExp.prototype,'test');wrap(RegExp.prototype,'exec');
const ma=String.prototype.matchAll;String.prototype.matchAll=function(r){const a=performance.now(),l=[...ma.call(this,r)],k=r.source.slice(0,90)+' /matchAll',e=T.get(k)||[0,0];e[0]+=performance.now()-a;e[1]++;T.set(k,e);return l[Symbol.iterator]()};
for(const t of L)read(t);const all=[...T].sort((a,b)=>b[1][0]-a[1][0]);return JSON.stringify([['plain ms each',plain.toFixed(2)],['in patterns ms each',(all.reduce((s,x)=>s+x[1][0],0)/L.length).toFixed(2),all.reduce((s,x)=>s+x[1][1],0)/L.length+' calls'],...all.slice(0,18).map(([k,[t,n]])=>[(t/L.length).toFixed(3),(n/L.length).toFixed(1),k])])"""
for r in json.loads(run('iphone-design.html',JS%json.dumps(L))):print(*r)
