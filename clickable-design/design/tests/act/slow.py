"""slow.py S : time of each step per known sentence on the engine page; prints the slowest. Every part logs as it goes, so a hang shows where."""
import sys,json,glob;S=sys.argv[1];sys.path.insert(0,S+'/walk');from edge import run
L=[l.split('|')[0].strip() for f in sorted(glob.glob(S+'/act/corpus*.txt')) for l in open(f,encoding='utf-8') if l.strip()]
k=int(sys.argv[2]) if len(sys.argv)>2 else 1;L=L[::k]
r=run('shot-visualizer.html',"""const L=%s,T={},W=[];const c=document.createElement('canvas');c.width=128;c.height=72;const x=c.getContext('2d',{willReadFrequently:true});
const at=(n,t,f)=>{const a=performance.now(),v=f(),d=performance.now()-a;T[n]=(T[n]||0)+d;if(d>60)W.push([Math.round(d),n,t]);return v},t0=performance.now();let i=0;
for(const t of L){if(performance.now()-t0>45000)break;i++;try{const s=at('toShot',t,()=>toShot(t));shots=[s];const h=at('link',t,()=>shotLink().split('#')[1]);history.replaceState(null,'','#'+h);at('fromLink',t,()=>fromLink());at('draw',t,()=>{draw(x,128,72,s,.2);x.getImageData(0,0,1,1)});at('howTo',t,()=>howTo(s));for(const w of['slower','from behind','he runs']){const q=toShot(t);at('change '+w,t,()=>change(q,w));at('drawn '+w,t,()=>{draw(x,128,72,q,.5);x.getImageData(0,0,1,1)})}}catch(e){W.push([0,'ERR '+e,t])}}
for(const k in T)T[k]=+(T[k]/i).toFixed(2);return JSON.stringify([i,L.length,T,W.sort((a,b)=>b[0]-a[0]).slice(0,14)])"""%json.dumps(L))
r=json.loads(r);print(r[0],'of',r[1],r[2]);[print(w) for w in r[3]]
