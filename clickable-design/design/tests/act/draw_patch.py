import sys
p='shot-visualizer.html';s=open(p,encoding='utf-8',newline='').read()
def sub(a,b,n=1):
    global s
    assert s.count(a)==n,(s.count(a),a[:150]);s=s.replace(a,b)
sub(" return{rest,steps,duo,cast:who,"," return{full,rest,steps,duo,cast:who,")
sub(" const doing=acting(text),t=' '+doing.rest+' ',s={doing},has=r=>r.test(t);"," const doing=acting(text),set=scene(doing.full,doing.rest,doing),t=' '+set.rest+' ',s={doing,set},has=r=>r.test(t);")
sub(" if(doing.cast.length>1)s.people=doing.cast.length;"," if(doing.cast.length>1)s.people=doing.cast.length;\n // A shot of a thing: it takes the place of the person, and moves like one.\n if(set.actor){s.people=1;s.action=set.actorMoves?(set.fast?'runs ':'walks ')+({passes:'forward',comes:'in',leaves:'away'})[set.actorMoves]:s.action&&/walks|runs/.test(s.action)&&s.move==='follow'?s.action:'stands'}")
import re as _r
s,_n=_r.subn(r' const no=t\.match\([^\n]*\n','',s);assert _n==1
sub(" if(r.doing.cast.length)s.cast=r.doing.cast;"," for(const k of['place','light','weather','actor','part'])if(r.set[k])s[k]=r.set[k];if(r.set.things.length)s.things=r.set.things;\n if(r.doing.cast.length)s.cast=r.doing.cast;")
sub("if(!z.length){const close=framing(r.doing.steps,r.people);","if(!z.length){const o=THINGS[r.set.actor],close=r.set.part?4:o?o.small?4:2:framing(r.doing.steps,r.people);")
# distances follow the size of a thing
sub("/* Someone who walks","/* Someone who walks") if False else None
sub("function walk(s,ratio=asp()){","""/* How far the camera is and where it looks for each framing. For a thing, both follow its size: a close-up of a ring shows the ring. */
const thingSize=s=>{const o=THINGS[s.actor];return o.small?[1.25,1.2]:o.size},distOf=(s,i,ratio=asp())=>{if(!s.actor)return DIST[i];const[w,h]=thingSize(s),o=THINGS[s.actor];return Math.max(.6,(o.small?[6,4,2.6,2,1.5,.95]:[5,2.9,1.7,1.25,.85,.5])[i]*Math.max(h,w/ratio*(o.small?1:.8))/.728)},
 aimOf=(s,i)=>s.actor?thingSize(s)[1]*(i>4?.6:.5)+(THINGS[s.actor].fly||0):AIM[i];
function walk(s,ratio=asp()){""")
i=s.index("function walk(s,ratio=asp()){");j=s.index("function draw(ctx,W,H,s,u){");q=s[i:j]
q=q.replace("Math.max(DIST[s.from],2.7):DIST[s.from]","Math.max(DIST[s.from],2.7):distOf(s,s.from,ratio)")
q=q.replace("d=mix(DIST[s.from],DIST[s.to],e),aim=mix(AIM[s.from],AIM[s.to],e)","d=mix(distOf(s,s.from,ratio),distOf(s,s.to,ratio),e),aim=mix(aimOf(s,s.from),aimOf(s,s.to),e)")
q=q.replace("d=DIST[Math.min(s.from,s.to)];fov","d=distOf(s,Math.min(s.from,s.to),ratio);fov")
q=q.replace("aim+d:1.55+","aim+d:s.actor?Math.min(1.55,aim+d*(THINGS[s.actor].small?.3:.12)):1.55+")
s=s[:i]+q+s[j:]
# shapes are cut off at the camera instead of disappearing
i=s.index(" const area=(pts,fill,col,w)=>{");j=s.index("\n",i)
s=s[:i]+""" const area=(pts,fill,col,w)=>{let v=pts.map(V);if(v.every(p=>p[2]<N))return;const first=v[0][2];
  if(v.some(p=>p[2]<N)){const o=[];v.forEach((p,i)=>{const q=v[(i+1)%v.length],a=p[2]>=N,b=q[2]>=N;if(a)o.push(p);if(a!==b){const k=(N-p[2])/(q[2]-p[2]);o.push([mix(p[0],q[0],k),mix(p[1],q[1],k),N])}});v=o}
  ctx.beginPath();v.map(XY).forEach((p,i)=>i?ctx.lineTo(...p):ctx.moveTo(...p));ctx.closePath();ctx.fillStyle=fill;ctx.fill();if(col){ctx.strokeStyle=col;ctx.lineWidth=clamp(w*S/Math.max(first,.5),.6,H*.03);ctx.lineJoin='round';ctx.stroke()}};"""+s[j:]
# background
i=s.index(" ctx.fillStyle='#fff';ctx.fillRect(0,0,W,H);ctx.lineCap='round';");j=s.index(" const area=(pts,fill,col,w)=>{")
grid=s[i:j]
s=s[:i]+" ctx.fillStyle='#fff';ctx.fillRect(0,0,W,H);ctx.lineCap='round';\n const items=[],floor=[];\n"+s[j:]
grid=grid.replace(" ctx.fillStyle='#fff';ctx.fillRect(0,0,W,H);ctx.lineCap='round';\n","").replace(" const items=[];\n","")
a=" const now=doing(s,u);\n";assert s.count(a)==1
ind=lambda t:'\n'.join(' '+l for l in t.rstrip('\n').split('\n'))
s=s.replace(a,a+""" // Where the ground meets the sky, and what is around the people.
 const small=s.actor&&THINGS[s.actor].small,dark=s.light==='night'||PLACES[s.place]?.light==='night',dusk=s.light==='sunset',inside=PLACES[s.place]?.inside,level=Math.hypot(c.f[0],c.f[2]),horizon=c.up[1]*0+H/2+S*c.f[1]/level;
 const p0=person(s,u,ratio),aim=Math.max(.3,V([p0.x,1,p0.z])[2]),side0=AROUND[s.side],back0=s.side==='behind'?P:/side$/.test(s.side)?side0:0,cb=Math.cos(back0),sb=Math.sin(back0);
 const K={ctx,W,H,S,N,V,XY,line,area,items,floor,c,s,u,sec:u*s.dur,dark:dark||s.light==='dim',aim,half:W/2/S,used:new Set((s.things||[]).map(t=>t.n)),path:[0,.25,.5,.75,1].map(k=>{const q=person(s,k,ratio);return[q.x*cb-q.z*sb,q.z*cb+q.x*sb]}),land:null};
 const set=s.place&&!small?scenery(K,s,back0):null;
 sky(K,{horizon,dark,dusk,inside,small});
 if(set){set.far();if(K.land){ctx.fillStyle=K.land;ctx.fillRect(0,Math.max(0,horizon),W,H)}set.base()}
 else if(!small){"""+ind(grid).lstrip()+"""}
 weather(K,{dark,dusk,inside,horizon,small});
""")
sub(" const floor=[];\n const body="," const body=")
# before the function draw: sky and weather
sub("function draw(ctx,W,H,s,u){",r"""/* The sky: sun, moon and stars. A small thing lies on a table instead. */
function sky(K,{horizon,dark,dusk,inside,small}){
 const{ctx,W,H,V,XY,s}=K,far=(a,y)=>{const r=80,h=a+Math.atan2(K.c.f[0],K.c.f[2])*0+(AROUND[s.side]+P);return V([K.c.pos[0]+r*Math.sin(h),K.c.pos[1]+y*r,K.c.pos[2]+r*Math.cos(h)])};
 if(small){ctx.fillStyle='#fafafa';ctx.fillRect(0,0,W,H);const e=[-6,6].map(x=>[x,0,-1.7]);K.area([e[0],e[1],[6,0,4],[-6,0,4]],'#eeeeee','#c9c9c9',.02);return}
 if(inside)return;
 if(dark){ctx.fillStyle='#8c8c8c';ctx.fillRect(0,0,W,H);if(horizon>0){const g=ctx.createLinearGradient(0,0,0,Math.max(1,horizon));g.addColorStop(0,'#3d3d3d');g.addColorStop(1,'#7a7a7a');ctx.fillStyle=g;ctx.fillRect(0,0,W,Math.min(H,horizon))}
  for(let i=0;i<70;i++){const r=v=>{const q=Math.sin(v*78.2)*4375.5;return q-Math.floor(q)},p=far((r(i)-.5)*2.4,.05+r(i+99)*.8);if(p[2]<1)continue;const[x,y]=XY(p);if(y>horizon)continue;ctx.fillStyle='#fff';ctx.beginPath();ctx.arc(x,y,H*(.0016+.0022*r(i+7))*(1+.35*Math.sin(K.sec*3+i)),0,7);ctx.fill()}
  const m=far(-.27,.3);if(m[2]>1){const[x,y]=XY(m),r=H*.045;ctx.fillStyle='#fff';ctx.beginPath();ctx.arc(x,y,r,0,7);ctx.fill();ctx.fillStyle='#555';ctx.beginPath();ctx.arc(x+r*.42,y-r*.16,r*.86,0,7);ctx.fill()}}
 else if(dusk){if(horizon>0){const g=ctx.createLinearGradient(0,Math.min(0,horizon-H),0,horizon);g.addColorStop(0,'#c4c4c4');g.addColorStop(1,'#fbfbfb');ctx.fillStyle=g;ctx.fillRect(0,0,W,Math.min(H,horizon))}
  const m=far(-.2,.012);if(m[2]>1){const[x]=XY(m),r=H*.13;ctx.save();ctx.beginPath();ctx.rect(0,0,W,Math.max(0,horizon));ctx.clip();ctx.fillStyle='#fff';ctx.strokeStyle='#8a8a8a';ctx.lineWidth=H*.005;ctx.beginPath();ctx.arc(x,horizon-r*.25,r,0,7);ctx.fill();ctx.stroke();for(const k of[1.28,1.62,2.05]){ctx.globalAlpha=.4/k;ctx.beginPath();ctx.arc(x,horizon-r*.25,r*k,0,7);ctx.stroke()}ctx.restore()}}
 else if(s.light==='sunny'||K.sun){const m=far(-.33,.33);if(m[2]>1){const[x,y]=XY(m),r=H*.045;ctx.strokeStyle='#8a8a8a';ctx.fillStyle='#fff';ctx.lineWidth=H*.005;ctx.beginPath();ctx.arc(x,y,r,0,7);ctx.fill();ctx.stroke();for(let i=0;i<10;i++){const a=i*P/5+K.sec*.15;ctx.beginPath();ctx.moveTo(x+r*1.35*Math.cos(a),y+r*1.35*Math.sin(a));ctx.lineTo(x+r*1.8*Math.cos(a),y+r*1.8*Math.sin(a));ctx.stroke()}}}}
/* Rain, snow, fog, wind and darkness. What is behind the people gets darker or paler, so they stay easy to see. */
function weather(K,{dark,dusk,inside,small}){
 const{ctx,W,H,s,items,aim,sec}=K,w=s.weather,r=v=>{const q=Math.sin(v*91.7+2)*9341.3;return q-Math.floor(q)},veil=(d,c)=>items.push([d,()=>{ctx.fillStyle=c;ctx.fillRect(0,0,W,H)}]);
 if(small)return;
 if(dark||s.light==='dim')veil(aim+.355,inside?'rgba(25,25,25,.5)':s.light==='dim'?'rgba(25,25,25,.36)':'rgba(20,20,20,.3)');
 if(w==='fog'){veil(aim+.9,'rgba(255,255,255,.72)');veil(.1,'rgba(255,255,255,.2)');items.push([aim+.85,()=>{for(let i=0;i<5;i++){const y=H*(.35+i*.13),x=((i*.37+sec*.015)%1.4-.2)*W;ctx.strokeStyle='rgba(160,160,160,.35)';ctx.lineWidth=H*.012;ctx.beginPath();ctx.moveTo(x-W*.25,y);ctx.bezierCurveTo(x-W*.1,y-H*.03,x+W*.1,y+H*.03,x+W*.28,y);ctx.stroke()}}])}
 if(inside&&/rain|snow|wind/.test(w||''))return;
 if(w==='storm'&&!inside){veil(aim+.36,'rgba(30,30,30,.34)');const f=(sec+.4)%2.6;if(f<.5||s.act!==undefined)items.push([aim+.3595,()=>{const x=W*(.24+.5*r(Math.floor((sec+.4)/2.6))),l=[];for(let i=0;i<=6;i++)l.push([x+(i%2?1:-1)*W*.018+i*W*.006,H*.07*i]);ctx.strokeStyle='#fff';ctx.lineWidth=H*.012;ctx.lineJoin='miter';ctx.beginPath();l.forEach((p,i)=>i?ctx.lineTo(...p):ctx.moveTo(...p));ctx.stroke()}])}
 if(w==='rain'||w==='storm')items.push([.09,()=>{ctx.strokeStyle=dark||w==='storm'?'rgba(255,255,255,.75)':'rgba(110,110,110,.6)';for(let i=0;i<150;i++){const z=.35+r(i)*.65,x=((r(i+400)+sec*.12*z)%1)*W*1.1-W*.05,y=((r(i+800)+sec*(1.5+z))%1.15-.1)*H,l=H*.07*z;ctx.lineWidth=Math.max(1,H*.0034*z);ctx.beginPath();ctx.moveTo(x,y);ctx.lineTo(x+l*.14,y+l);ctx.stroke()}}]);
 if(w==='snow')items.push([.09,()=>{for(let i=0;i<130;i++){const z=.35+r(i)*.65,x=((r(i+400)+.02*Math.sin(sec*1.3+i))%1)*W,y=((r(i+800)+sec*.13*(.5+z))%1.1-.05)*H,q=H*.0085*z;ctx.fillStyle='#fff';ctx.strokeStyle=dark?'#fff':'#a6a6a6';ctx.lineWidth=Math.max(.8,H*.002);ctx.beginPath();ctx.arc(x,y,q,0,7);ctx.fill();ctx.stroke()}}]);
 if(w==='wind')items.push([.09,()=>{for(let i=0;i<7;i++){const y=H*(.1+.12*i),x=((r(i)+sec*(.45+.2*r(i+5)))%1.5-.25)*W,l=W*(.12+.08*r(i+9));ctx.strokeStyle='rgba(130,130,130,.75)';ctx.lineWidth=H*.005;ctx.beginPath();ctx.moveTo(x-l,y);ctx.bezierCurveTo(x-l*.5,y-H*.02,x-l*.2,y+H*.015,x,y);ctx.arc(x,y-H*.018,H*.018,P/2,-P*.8,true);ctx.stroke()}for(let i=0;i<12;i++){const x=((r(i+30)+sec*(.4+.3*r(i+3)))%1.2-.1)*W,y=H*(.15+.75*r(i+60))+H*.03*Math.sin(sec*3+i),q=H*.011;ctx.fillStyle='#fff';ctx.strokeStyle='#8a8a8a';ctx.lineWidth=H*.003;ctx.beginPath();ctx.ellipse(x,y,q,q*.5,sec*4+i,0,7);ctx.fill();ctx.stroke()}}])}
function draw(ctx,W,H,s,u){""")
# two people at night
sub("inks=['#22282d','#7a4a2b']","inks=['#22282d',dark||s.light==='dim'||s.weather==='storm'?'#dadada':'#7a4a2b']")
open(p,'w',encoding='utf-8',newline='').write(s)