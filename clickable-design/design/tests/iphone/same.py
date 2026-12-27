"""same.py S part parts : draws every test sentence twice, straight from the design and through the numbers the iPhone gets, and compares each dot."""
from lib import *
part,parts=int(sys.argv[2]),int(sys.argv[3]);L=sentences()[part::parts] if len(sys.argv)<5 else [l for l in sentences() if __import__('re').search(sys.argv[4],l,2)]
JS=r'''const L=__L__,bad=[],words=[];let n=0,ops=0,most=0,t0=performance.now(),dots=0;
const W=356,H=200,a=document.createElement('canvas'),b=document.createElement('canvas');a.width=b.width=W;a.height=b.height=H;const x=a.getContext('2d',{willReadFrequently:true}),y=b.getContext('2d',{willReadFrequently:true});
const clean=c=>{c.reset?c.reset():0};S.arrows=true;S.shape='1.7778';projects=[];
for(const t of L){let one,two;try{one=JSON.stringify(shotList(split(t)).map(s=>JSON.stringify(s)));two=raft.read(JSON.stringify(JSON.parse(raft.split(t)).map(t=>({text:t}))),1.7778)}catch(e){bad.push([t,'error '+e.message]);continue}
 if(one!==two){words.push(t);continue}
 const l=JSON.parse(one).map(s=>JSON.parse(s)),mine=shotList(split(t));raft.hold('k',JSON.stringify(l[0]));const s=mine[0];
 for(const[k,go,sheetOf]of[['panel',c=>{const q=posed(s),u=moment(s,W/H);draw(c,W,H,q,u);marks(c,W,H,q,u)},()=>raft.panel('k',W,H,true)],['late',c=>draw(c,W,H,s,.83),()=>raft.picture('k',W,H,.83,false)]]){
  clean(x);clean(y);try{go(x);const q=sheetOf();const c=play(y,q);ops+=c;most=Math.max(most,q.d.length);n++}catch(e){bad.push([t,k,'error '+e.message]);continue}
  const p=x.getImageData(0,0,W,H).data,r=y.getImageData(0,0,W,H).data;let d=0;for(let i=0;i<p.length;i+=4)if(Math.abs(p[i]-r[i])+Math.abs(p[i+1]-r[i+1])+Math.abs(p[i+2]-r[i+2])>12)d++;if(d>3){dots+=d;bad.push([t,k,d])}}}
return{sentences:L.length,drawings:n,steps:Math.round(ops/n),most,readDifferent:words.length,words:words.slice(0,8),bad:bad.length,first:bad.slice(0,14),ms:Math.round(performance.now()-t0)}'''.replace('__L__',json.dumps(L))
r=edge.run('iphone-design.html',JS,LOAD+PLAY,wait=90000);print(json.dumps(r,ensure_ascii=False,indent=1))
