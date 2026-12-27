# draws every known sentence at several moments, in both shapes, and lists what throws or gives a blank or not-a-number picture
import sys,json,glob,concurrent.futures as cf;S=sys.argv[1];sys.path.insert(0,S+'/walk');from edge import run
L=[]
for f in sorted(glob.glob(S+'/act/corpus*.txt'))+sorted(glob.glob(S+'/act/a*.txt')):
    if f.endswith('all.txt'):continue
    L+=[l.split('|')[0].strip() for l in open(f,encoding='utf-8') if l.strip()]
L=list(dict.fromkeys(L))
JS="""const L=%s,out=[],c=document.createElement('canvas'),x=c.getContext('2d',{willReadFrequently:true});let slow=0,bad='';
const P0=CanvasRenderingContext2D.prototype;let nan=0;for(const k of['moveTo','lineTo','arc'])if(1){const o=P0[k];P0[k]=function(...a){if(a.some(v=>typeof v==='number'&&!isFinite(v)))nan++;return o.apply(this,a)}}
for(const t of L)for(const[w,h]of[[160,90],[90,160]]){let s;try{s=toShot(t);undrawn(t);for(const u of[0,.33,.66,1]){c.width=w;c.height=h;nan=0;const a=performance.now();draw(x,w,h,s,u);slow=Math.max(slow,performance.now()-a);if(nan)throw Error('not a number '+nan);if(!s.fadeIn&&!s.fadeOut&&!(s.captionOnly&&u<.1)){const d=x.getImageData(0,0,w,h).data;let lo=255,hi=0;for(let i=0;i<d.length;i+=16){lo=Math.min(lo,d[i]);hi=Math.max(hi,d[i])}if(hi-lo<12)throw Error('blank')}}JSON.stringify(s);if(/undefined|NaN/.test(told(s)+' '+JSON.stringify(s)+' '+(typeof howTo==='function'?howTo(s):'')))out.push('ODD WORDS '+t+' '+told(s))}catch(e){out.push(t+' | '+w+'x'+h+' | '+String(e)+' '+(e.stack||'').split('\\n').slice(1,3).join(' ').replace(/\\(.*?\\)/g,''))}}
return JSON.stringify([L.length,slow.toFixed(1),[...new Set(out)]])"""
parts=[L[i::6] for i in range(6)]
with cf.ThreadPoolExecutor(3) as ex:r=list(ex.map(lambda p:json.loads(run('iphone-design.html',JS%json.dumps(p))),parts))
print(sum(a[0] for a in r),'sentences drawn, slowest picture',max(float(a[1]) for a in r),'ms');[print(l) for a in r for l in a[2]]
