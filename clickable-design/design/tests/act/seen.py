# things that are counted as drawn but never show in the picture: each shot is drawn with and without the thing, and compared
import sys,json,glob,concurrent.futures as cf;S=sys.argv[1];sys.path.insert(0,S+'/walk');from edge import run
L=[]
for f in sorted(glob.glob(S+'/act/corpus*.txt'))+sorted(glob.glob(S+'/act/a*.txt')):
    if f.endswith('all.txt'):continue
    L+=[l.split('|')[0].strip() for l in open(f,encoding='utf-8') if l.strip()]
if len(sys.argv)>2:L=[l.split('|')[0].strip() for l in open(sys.argv[2],encoding='utf-8') if l.strip()]
L=list(dict.fromkeys(L))
JS="""const L=%s,out=[],c=document.createElement('canvas'),x=c.getContext('2d',{willReadFrequently:true}),w=192,h=108;c.width=w;c.height=h;const pic=(s,u)=>{x.clearRect(0,0,w,h);draw(x,w,h,s,u);return x.getImageData(0,0,w,h).data};
for(const t of L){let s;try{s=toShot(t);if(!s.things?.length||s.part)continue;for(const o of s.things){let best=0;const r={...s,things:s.things.filter(e=>e!==o)};if(!r.things.length)delete r.things;for(const u of[.08,.5,.92]){const a=pic(s,u),b=pic(r,u);let d=0;for(let i=0;i<a.length;i+=4)if(Math.abs(a[i]-b[i])>40)d++;best=Math.max(best,d)}if(best<14)out.push(best+' '+o.n+(o.how?':'+o.how:'')+' | '+t)}}catch(e){out.push('ERR '+t+' '+e)}}
return JSON.stringify(out)"""
parts=[L[i::6] for i in range(6)]
with cf.ThreadPoolExecutor(3) as ex:r=list(ex.map(lambda p:json.loads(run('iphone-design.html',JS%json.dumps(p))),parts))
a=sorted(l for q in r for l in q);print(len(L),'sentences,',len(a),'things never seen');[print(l) for l in a]
