# Old kinds of shots must look exactly as before: compares every pixel of the page before the acting work with the page now.
import sys,json;S=sys.argv[1];sys.path.insert(0,S+'/walk');from edge import run
from concurrent.futures import ThreadPoolExecutor
js=r"""
const sizes=['extreme wide shot','wide shot','full body','medium shot','close-up','extreme close-up'],moves=['static','slow push in','pull out','pan left','truck right','orbit','tilt up','crane up','follow'],
 acts=['she stands','she walks in','he walks forward','she walks toward camera','he walks away','he runs','she turns around','he sits','she waves','he jumps'],sides=['','from the left','from behind','over the shoulder','two people'],out=[];
let n=0;for(const z of sizes)for(const m of moves)for(const a of acts){const sd=sides[(n+Math.floor(n++/10))%5];const t=`${z}, ${m}, ${a}${sd?', '+sd:''}`,s=toShot(t);const c=document.createElement('canvas');c.width=240;c.height=135;const x=c.getContext('2d');let h=0;
 for(const u of[0,.35,.7,1]){draw(x,240,135,s,u);const d=x.getImageData(0,0,240,135).data;for(let i=0;i<d.length;i+=4)h=(h*31+d[i]+d[i+1]*3+d[i+2]*7)|0}
 const{doing,steps,...r}=s;out.push([t,h,JSON.stringify([s.move,s.from,s.to,s.dur,s.angle,s.side,s.action,s.style,s.people])])}
return out"""
with ThreadPoolExecutor(2) as p:a,b=p.map(lambda f:run(f,js,'',9000),[S+'/act/iphone-design.html','iphone-design.html'])
print(len(a),len(b));d=[(x,y) for x,y in zip(a,b) if x[1:]!=y[1:]];print('different:',len(d))
import collections
print(collections.Counter((json.loads(x[2])[6],json.loads(x[2])[5],json.loads(x[2])[8]) for x,y in d))
for x,y in [q for q in d if json.loads(q[0][2])[6]!='sits'][:12]:print(x[0],'|',x[2],'->',y[2],'| pixels same' if x[1]==y[1] else '| PIXELS DIFFER')
