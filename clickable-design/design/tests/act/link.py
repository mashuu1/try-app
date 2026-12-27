"""link.py S : every known sentence through the shared link: the drawing must stay the same; and the videographer page, dark mode and changes"""
import sys,json,glob;S=sys.argv[1];sys.path.insert(0,S+'/walk');from edge import run
import concurrent.futures as cf
L=[l.split('|')[0].strip() for f in sorted(glob.glob(S+'/act/corpus*.txt')) for l in open(f,encoding='utf-8') if l.strip()]
JS="""const L=%s,out=[],keys=new Set();const c=document.createElement('canvas');c.width=128;c.height=72;const x=c.getContext('2d',{willReadFrequently:true}),pic=(s,u)=>{x.clearRect(0,0,128,72);draw(x,128,72,s,u);return x.getImageData(0,0,128,72).data};
for(const t of L){try{shots=[toShot(t)];const base=JSON.stringify(shots[0]);const h=shotLink().split('#')[1];history.replaceState(null,'','#'+h);const v=fromLink();if(!v||v.bad){out.push('BAD '+t);continue}for(const u of[.2,.8]){const a=pic(shots[0],u),b=pic(v.shots[0],u);let d=0;for(let i=0;i<a.length;i+=4)if(Math.abs(a[i]-b[i])>30)d++;if(d>3){const o=Object.keys(shots[0]).filter(k=>JSON.stringify(shots[0][k])!==JSON.stringify(v.shots[0][k]));out.push('DIFF '+d+' '+t+' '+o);break}}howTo(v.shots[0]);
 for(const w of['slower','at night','in the rain','closer','add a dog','he smiles','from behind','two people','he runs']){const s=toShot(t);change(s,w);draw(x,128,72,s,.5);if(/undefined|NaN/.test(told(s)+JSON.stringify(s)))out.push('ODD '+w+' '+t)}}catch(e){out.push('ERR '+t+' '+e+' '+(e.stack||'').split('\\n')[1])}}
return JSON.stringify([...new Set(out)])"""
with cf.ThreadPoolExecutor(3) as ex:r=list(ex.map(lambda p:run('shot-visualizer.html',JS%json.dumps(p)),[L[i::8] for i in range(8)]))
n=0
for q in r:
    try:q=json.loads(q) if isinstance(q,str) else q
    except Exception:print(q[:600]);continue
    n+=len(q);[print(l[:220]) for l in q[:14]]
print(len(L),'sentences,',n,'problems')
