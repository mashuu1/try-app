"""expected.py S : writes shot-visualizer-ios/Tests/expected.json, what the rules and the drawings must be on the iPhone.
Readings and drawings come from the same rules here in a browser. The pictures are drawn by the browser from the numbers the iPhone gets, so the test finds mistakes in Engine/Sketch.swift."""
from lib import *
import random
L=[l for l in sentences() if len(l)<260];random.seed(7)
READ=L[::14]+['Start wide. Cut to a close-up, she cries. Cut to he runs away, handheld','continuous shot from different angles','Montage of a chef cooking','A phone call between two friends']
JS=r'''const L=__L__,M=__M__,U=__U__,F=t=>JSON.parse(t),J=x=>JSON.stringify(x);S.arrows=true;projects=[];
const say=(p,r)=>{const f=F(raft.facts(p,r));return{label:f.label,seconds:f.seconds,saying:f.saying,missed:f.missed,guess:f.guess,asked:f.asked,ai:f.ai,left:raft.left(p,r),how:F(raft.how(p,r))}};
const plans=(t,r)=>F(raft.read(J(F(raft.split(t)).map(text=>({text}))),r));
const reads=L.map((text,i)=>{const ratio=i%4===3?.5625:1.7778;return{text,ratio,parts:plans(text,ratio).map(p=>say(p,ratio))}});
const sketch=o=>{raft.hold('k',o.plan);return o.kind==='moving'?raft.picture('k',o.width,o.height,o.moment,o.arrows):o.kind==='panel'?raft.panel('k',o.width,o.height,o.arrows):o.kind==='waiting'?raft.posedAt('k',o.width,o.height,o.arrows):o.kind==='greeting'?raft.greeting('k',o.width,o.height,o.moment):raft.map('k',o.width,o.height,o.moment,o.ratio)};
const order=(text,kind,ratio,moment)=>({text,plan:plans(text,ratio)[0],kind,ratio,moment,arrows:kind!=='greeting'&&kind!=='map',width:kind==='map'?400:Math.round((kind==='panel'?300:kind==='greeting'?660:620)*(kind==='greeting'?1.2:ratio)),height:kind==='map'?220:kind==='panel'?300:kind==='greeting'?660:620});
const kinds=['panel','moving','map','moving','waiting'];
const drawings=L.map((t,i)=>{const o=order(t,kinds[i%5],i%4===3?.5625:1.7778,[.37,.8,.12,1][i%4]),s=sketch(o),{plan,...rest}=o;let sum=0;for(const v of s.d)if(Math.abs(v)<100000)sum+=v;return{...rest,count:s.d.length,sum,texts:s.texts,pages:s.pages.length}});
/* Every kind of step at least three times, in as few pictures as possible. */
const steps=s=>{const set=new Set,d=s.d,size={3:2,4:2,5:1,7:2,8:2,9:6,10:4,11:6,12:8,13:4,19:4,20:4,21:1,22:1,25:1,26:1,27:1,28:1,30:2,31:1,32:1,33:3,34:3,35:5,36:1};let i=0;
 while(i<d.length){const o=d[i++];let n=size[o]||0,name=o;if(o===4&&Math.abs(Math.abs(d[i])-Math.abs(d[i+1]))>.01)name='uneven';if(o===12&&d[i+4])name='tilted';if(o===36&&d[i])name='soft';if(o===26||o===27||o===31||o===32)name=o+'-'+d[i];if(o===11&&d[i+5])name='arc back';if(o===23){n=5+2*d[i+4]}else if(o===24){n=7+2*d[i+6]}else if(o===29){n=1+d[i];if(d[i])name='dashes'}set.add(String(name));i+=n}for(const p of s.pages)steps(p).forEach(v=>set.add('page '+v));return set};
const pool=M.map((t,i)=>{const o=order(t,['panel','moving','map','panel'][i%4],i%5===4?.5625:1.7778,[.4,.9,.1][i%3]);return[o,steps(sketch(o))]}),need=new Map;for(const[,s]of pool)for(const k of s)need.set(k,Math.min(3,(need.get(k)||0)+1));
const chosen=[];while(chosen.length<44){let best=null,most=0;for(const p of pool){if(chosen.includes(p))continue;let n=0;for(const k of p[1])if(need.get(k)>0)n+=1;if(n>most){most=n;best=p}}if(!best)break;chosen.push(best);for(const k of best[1])if(need.get(k)>0)need.set(k,need.get(k)-1)}
const list=[...chosen.map(p=>p[0]),order('Medium shot, static, she smiles and waves','greeting',1.7778,.1),...['Start wide, then slowly push in to her face as she turns around','Low angle, orbit right around her','Over the shoulder, two people, medium, static','Wide shot, a crowd in the street at night, pan right'].flatMap(t=>['panel','map'].map(k=>order(t,k,1.7778,.5))),...['Soft bokeh behind a woman at night','Split screen, two people talk on the phone','Rack focus from the cup to her face'].map(t=>order(t,'panel',1.7778,.5))]; // the last three use pictures inside the picture
const pictures=list.map(o=>{const s=sketch(o),detail=o.kind==='map'?1.5:o.kind==='panel'?1:.5,B=5,w=Math.round(o.width*detail),h=Math.round(o.height*detail),c=document.createElement('canvas');c.width=w;c.height=h;const x=c.getContext('2d',{willReadFrequently:true});x.scale(w/o.width,h/o.height);play(x,s);
 const p=x.getImageData(0,0,w,h).data,W=Math.floor(w/B),H=Math.floor(h/B);let g='';for(let y=0;y<H;y++)for(let X=0;X<W;X++){let n=0;for(let j=0;j<B;j++)for(let i=0;i<B;i++){const k=4*((y*B+j)*w+X*B+i);n+=p[k+1]*p[k+3]/255+255-p[k+3]}g+=String.fromCharCode(Math.round(n/B/B))}
 const{plan,...rest}=o;return{...rest,detail,across:W,down:H,green:btoa(g)}});
const answers=U.reads.map(r=>{const p=F(raft.read(J([{text:r.text,answer:r.answer}]),1.7778))[0];return{text:r.text,answer:r.answer,unclear:raft.unclear(r.text),part:say(p,1.7778)}});
const changes=U.changes.map(r=>{const p=F(raft.read(J([{text:r.text}]),1.7778))[0],n=raft.change(p,r.change,J(r.answer),1.7778);return{text:r.text,change:r.change,answer:r.answer,part:n?say(n,1.7778):null}});
const scenes=U.scenes.map(s=>({text:s.text,clauses:F(raft.clauses(s.text)),cuts:s.cuts,shots:F(raft.gather(s.text,J(s.cuts)))}));
const garden=projectsText=>plans(projectsText,1.7778),G=garden('Wide shot, she sits alone. Cut to a wide shot, she sits alone. Cut to a wide shot, he walks in');
const tips=F(raft.review(J(G),'[]',1.7778)),solved=tips.map(t=>F(raft.solve(J(G),'[]',t.id,1.7778)).length),advice=F(raft.advice(plans('High angle, she sits alone',1.7778)[0],1.7778));
return{reads,drawings,pictures,answers,changes,scenes,review:{text:'Wide shot, she sits alone. Cut to a wide shot, she sits alone. Cut to a wide shot, he walks in',tips:tips.map(t=>t.id),solved,says:advice.says.map(a=>a.name),ideas:advice.ideas.map(a=>a.key)}}'''
U=json.load(open('design/tests/iphone/answers.json',encoding='utf-8'))
JS=JS.replace('__L__',json.dumps(READ)).replace('__M__',json.dumps(L[5::9])).replace('__U__',json.dumps(U))
r=edge.run('iphone-design.html',JS,LOAD+PLAY,wait=90000,fonts=['400 20px Allo','800 20px Allo'])
out=json.dumps(r,ensure_ascii=False,separators=(',',':'));open('shot-visualizer-ios/Tests/expected.json','w',encoding='utf-8',newline='\n').write(out)
print('expected.json',len(out),{k:len(v) for k,v in r.items()});print([ (p['kind'],p['text'][:50]) for p in r['pictures']]);print(r['review'])
