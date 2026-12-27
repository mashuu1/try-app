"""speed.py S [slow] : how long one picture, one sentence and one note take. slow: without the browser's speed-ups, as inside an iPhone app."""
from lib import *
slow=len(sys.argv)>2;L=sentences()[7::60]
JS=r'''const L=__L__,ms=f=>{const a=performance.now();f();return performance.now()-a},mid=l=>{l=l.slice().sort((a,b)=>a-b);return[l[l.length>>1],l[Math.floor(l.length*.9)],l.at(-1)].map(v=>+v.toFixed(1))};
const read=[],left=[],how=[],pic=[],panel=[],map=[];for(const t of L){let j;read.push(ms(()=>{j=raft.read(JSON.stringify(JSON.parse(raft.split(t)).map(t=>({text:t}))),1.7778)}));const s=JSON.parse(j)[0];left.push(ms(()=>raft.left(s,1.7778)));how.push(ms(()=>raft.how(s,1.7778)));raft.hold('k',s);panel.push(ms(()=>raft.panel('k',533,300,true)));for(const u of[.2,.5,.8])pic.push(ms(()=>raft.picture('k',1102,620,u,false)));map.push(ms(()=>raft.map('k',400,220,.4,1.7778)))}
return{n:L.length,'middle, slow tenth, worst (ms)':{read:mid(read),left:mid(left),how:mid(how),panel:mid(panel),picture:mid(pic),map:mid(map)}}'''.replace('__L__',json.dumps(L))
if slow:
    old=edge.subprocess.run
    edge.subprocess.run=lambda a,**k:old([a[0],'--js-flags=--jitless']+a[1:],**k)
print(json.dumps(edge.run('iphone-design.html',JS,LOAD,wait=60000),indent=1))
