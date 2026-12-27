import sys
B=sys.argv[1]+'/act/'
rd=lambda p:open(p,encoding='utf-8',newline='').read()
s=rd(B+'shot-visualizer.html')
def sub(a,b,n=1):
    global s
    assert s.count(a)==n,(s.count(a),a[:110]);s=s.replace(a,b)
# ---- reading the words
sub("/* ---------- text to shot settings (keyword rules, no AI) ---------- */",rd(B+'acting.js')+"\n/* ---------- text to shot settings (keyword rules, no AI) ---------- */")
sub(""" const t=' '+text.toLowerCase().replace(/[’']/g,"'")+' ',s={},has=r=>r.test(t);"""," const doing=acting(text),t=' '+doing.rest+' ',s={doing},has=r=>r.test(t);")
i=s.index(" else if(has(/\\b(she|he|they|who|person|man|woman|subject|and) turn(s|ing)?");j=s.index(" if(has(/\\b(two|2) (people|persons|men")
s=s[:i]+" else{const p=doing.steps[0]||{},b=p.body;if(b&&b!=='goes'||p.arms==='waves'){s.action=b==='stops'?'stands':/^(turns around|sits|jumps|stands)$/.test(b||'')?b:b?'stands':'waves'}}\n"+s[j:]
sub("if(d)s.dur=clamp(","if(d){s.timed=true;s.dur=clamp(");sub("WORDS[d[1]]||+d[1],1,30);","WORDS[d[1]]||+d[1],1,30)}")
sub("fight|danc|crowd|hug|kiss|car|driv","fight|crowd|hug|kiss|car|driv")
# ---- the shot
sub("""z=[/push|zoom in/.test(s.move)?1:/pull|zoom out/.test(s.move)?4:2];g.push(""","""const close=framing(r.doing.steps);z=[/push|zoom in/.test(s.move)?close===4?2:1:/pull|zoom out/.test(s.move)?4:close];g.push(""")
sub(" s.guesses=g;return s}"," perform(s,r.doing.steps,r.timed);if(r.dur==null&&s.dur!==4)g[g.indexOf('it lasts 4 seconds')]=`it lasts ${s.dur} seconds`;\n s.guesses=g;return s}")
sub("function toShot(text){","""/* Someone does one plain thing for the whole shot, as in the first version. Anything more is kept as steps, each with its share of the time. */
const PLAIN=/^(goes|sits|jumps|turns around|stands|stops)$/;
function perform(s,steps,timed){
 let list=steps.map(p=>({...p}));const only=list.length===1&&Object.keys(list[0]);
 if(!list.length||only.length===1&&(PLAIN.test(list[0].body||'')||list[0].arms==='waves')){delete s.steps;return}
 const goes=/^(walks|runs)/.test(s.action);
 // The words say that they walk, or the camera follows them: then they do, in the first step that leaves their legs free.
 if(goes&&!list.some(p=>p.body==='goes')){const p=list.find(p=>!p.body);p?p.body='goes':list.unshift({body:'goes'})}
 if(!goes)list.forEach(p=>{if(p.body==='goes')delete p.body});
 // They keep walking while they smile or wave, until they do something else. Someone who walks in stops first.
 if(goes&&!/ in$/.test(s.action))for(let i=1;i<list.length;i++)if(list[i-1].body==='goes'&&!list[i].body)list[i].body='goes';
 const slow=list.map(p=>p.body==='goes'?1.5:/^(falls|bends|turns)/.test(p.body||'')?1.2:1),all=slow.reduce((a,v)=>a+v,0);
 if(!timed&&list.length>1)s.dur=clamp(Math.max(s.dur,Math.round(1.8*list.length+.5)),1,30);
 let at=0;s.steps=list.map((p,i)=>({...p,a:at,b:i===list.length-1?1:at+=slow[i]/all}))}
/* How close the picture starts if nobody says it: faces need a close-up, hands a medium shot, everything else the whole body. */
const framing=l=>!l.length||l.some(p=>p.body)?2:l.every(p=>!p.arms)?4:l.length===1&&Object.keys(l[0]).length===1&&l[0].arms==='waves'?2:/^raises/.test(l[0].arms||'')?2:3;
/* The steps in words, such as “walks in and smiles, then sits down”. What goes on from the step before isn't repeated. */
function told(s){
 if(!s.steps)return s.action;
 return s.steps.map((p,i)=>{const was=s.steps[i-1]||{},l=['body','head','arms','mood','voice'].filter(k=>p[k]&&p[k]!==was[k]&&!(k==='body'&&p[k]==='stands'&&i)).map(k=>p[k]==='goes'?s.action:p[k]);return l.length>1?l.slice(0,-1).join(', ')+' and '+l.at(-1):l[0]||''}).filter(Boolean).join(', then ')}
function toShot(text){""")
sub(" for(const k of ['move','dur','angle','side','action','style','people'])"," const add=r.doing.steps,had=s.steps?s.steps.map(({a,b,...p})=>p):[/^(walks|runs)/.test(s.action)?{body:'goes'}:s.action==='waves'?{arms:'waves'}:{body:s.action}];\n for(const k of ['move','dur','angle','side','action','style','people'])")
sub(" if(open)s.move=unsaid(s);\n tidy(s);"," if(open)s.move=unsaid(s);\n tidy(s);\n // One new thing joins what they already do. Several new ones replace it.\n if(add.length===1)perform(s,had.map(p=>({...p,...add[0]})).filter((p,i,l)=>!i||JSON.stringify(p)!==JSON.stringify(l[i-1])),r.timed);else if(add.length)perform(s,add,r.timed);")
# ---- where people are
sub(" const a=s.action,v=/^runs/.test(a)?3:/^walks/.test(a)?1.2:0;if(!v)return null;"," const a=s.action,v=/^runs/.test(a)?3:/^walks/.test(a)?1.2:0;if(!v)return null;\n const legs=(s.steps||[]).filter(p=>p.body==='goes'),start=legs[0]?.a??0,share=(legs.at(-1)?.b??1)-start; // The part of the shot in which they walk.")
sub("full=v*s.dur,toward","full=v*s.dur*share,toward")
sub("({v,h:Math.atan2(Math.sin(h),Math.cos(h)),from,to,edge,pace:1,until:1,...more});","{const o={v,h:Math.atan2(Math.sin(h),Math.cos(h)),from,to,edge,pace:1,until:1,...more};o.start=start;o.until=start+o.until*share;return o};")
i=s.index(" const w=walk(s,ratio);\n if(!w)return{x:0");j=s.index("function camera(s,u,ratio){")
s=s[:i]+""" const w=walk(s,ratio);
 if(!w)return{x:0,z:0,h:turned(s,u),v:0,moving:false,sec:u*s.dur};
 const k=w.start?clamp((u-w.start)/(w.until-w.start),0,1):Math.min(1,u/w.until),at=mix(w.from,w.to,k),faces=w.enters&&!/side$/.test(s.side)?ease(clamp((u-w.until)/.2,0,1)):0; // After walking in they turn around to the front.
 return{x:Math.sin(w.h)*at,z:Math.cos(w.h)*at,h:mix(w.h,0,faces)+turned(s,u,w),v:w.v,moving:u>=w.start&&(k<1||w.until===1),sec:u*s.dur*w.pace,at}}
/* How far they have turned. Someone who turns around ends up facing the camera, or walks off the way they turned. */
function turned(s,u,w){
 const list=s.steps||[{body:s.action,a:0,b:1}],now=s.act??u;let h=0;
 list.forEach((p,i)=>{const L=p.b-p.a;
  if(p.body==='spins')h+=P*2*Math.max(1,Math.round(L*s.dur/1.3))*ease(clamp((now-p.a)/L,0,1));
  if(p.body==='turns around'){const k=ease(clamp((now-p.a-.15*L)/(.6*L),0,1)),first=w?p.a<w.start:!i&&s.side!=='behind';h+=P*(first?1-k:k)}});
 return h}
/* The step they are in, the one before it, and how far along it is. act holds a storyboard panel at one moment. */
function doing(s,u){
 const now=s.act??u,l=s.steps;if(!l)return{w:s.action==='waves'?{arms:'waves'}:{body:s.action},g:now,t:now*s.dur,k:1};
 const i=Math.max(0,l.findLastIndex(p=>now>=p.a)),p=l[i],t=(now-p.a)*s.dur,before=l[i-1];
 return{w:p,before,g:clamp((now-p.a)/(p.b-p.a),0,1),t,k:before?ease(clamp(t/(/^(sits|kneels|lies|crouches|stands)/.test(p.body||'')?.8:.45),0,1)):1}}
/* The moment that shows an action best: someone who falls is nearly down, someone who bends has reached the ground. */
function telling(s){const p=s.steps?.[0];if(!p||p.body==='goes')return null;return p.a+(p.b-p.a)*(p.body==='falls'?.34:p.body==='stands up'?.38:p.body==='jumps'?clamp(.4/s.dur/(p.b-p.a),0,1):/^dances/.test(p.body||'')?.12:p.arms==='drinks'||p.arms==='eats'?.02:.5)}
/* How much lower their head is than when they stand, and how far it is to the side when they lie. */
function sink(s,u){
 if(!s.steps)return{y:s.action==='sits'?-.4:0,x:0};
 const d=doing(s,u),of=(w,g)=>{const b=w?.body;return b==='sits'?[-.4,0]:b==='sits on the floor'?[-.76,0]:b==='kneels'?[-.42,0]:b==='crouches'?[-.56,0]:b==='lies down'||b==='sleeps'?[-1.36,1]:b==='falls'?[-1.36*clamp(fallen(g),0,1),clamp(fallen(g),0,1)]:b==='stands up'&&!d.before?[-.4*(1-ease(clamp((g-.15)/.4,0,1))),0]:[0,0]};
 const[y,x]=d.before?blend(of(d.before,1),of(d.w,d.g),d.k):of(d.w,d.g);return{y,x}}
"""+s[j:]
sub(" if(s.action==='sits')aim-=.4;"," // The camera keeps a face that goes down in the picture. In a wide shot there is room, so it hardly moves.\n const low=sink(s,u),near=mix(s.from>2?1:.45,s.to>2?1:.45,e),still=!s.steps||s.steps[0].body==='sits';aim+=low.y*(low.y>=-.41&&still?1:near);")
sub("aim+d:1.55, r=","aim+d:1.55+(still?0:.72*near*sink({...s,act:0},0).y), r=")
sub("let look=w.turns?[p.x,aim,p.z]:[bx,aim,bz];","let look=w.turns?[p.x,aim,p.z]:[bx,aim,bz];\n if(low.x){const reach=low.x*mix(s.from>3?.82:s.from>2?.45:0,s.to>3?.82:s.to>2?.45:0,e),[dx,dz]=tipping(s,p.h);look[0]+=dx*reach;look[2]+=dz*reach}")
sub("function draw(ctx,W,H,s,u){","""/* The direction in which someone falls or lies: across the picture, so it can be seen. */
const across=(s,h)=>Math.abs(Math.cos(h-AROUND[s.side]))>.6,tipping=(s,h)=>across(s,h)?[Math.cos(h),-Math.sin(h)]:[Math.sin(h),Math.cos(h)];
function draw(ctx,W,H,s,u){""")
i=s.index(" const body=(q,col,a)=>{");j=s.index(" const p=person(s,u,ratio);\n // The one whose shoulder")
s=s[:i]+r""" const area=(pts,fill,col,w)=>{const v=pts.map(V);if(v.some(p=>p[2]<N))return;ctx.beginPath();v.map(XY).forEach((p,i)=>i?ctx.lineTo(...p):ctx.moveTo(...p));ctx.closePath();ctx.fillStyle=fill;ctx.fill();if(col){ctx.strokeStyle=col;ctx.lineWidth=clamp(w*S/v[0][2],1,H*.03);ctx.lineJoin='round';ctx.stroke()}};
 const now=doing(s,u),seat=now.w.body==='sits'||s.steps?.some((p,i)=>p.body==='sits'||p.body==='stands up'&&!i);
 const chair=(x,z)=>items.push([V([x,1,z])[2]+.01,()=>{line([x-.25,.45,z],[x+.25,.45,z],'#8fa0aa',.06);[-.25,.25].forEach(k=>line([x+k,0,z],[x+k,.45,z],'#8fa0aa',.04))}]);
 const body=(q,col,d)=>{
  const sn=Math.sin(q.h),cs=Math.cos(q.h),t=.055,az=AROUND[s.side],w=d.w,sideways=across(s,q.h);
  const see={...q,g:d.g,t:d.t,after:!!d.before,near:s.side==='right side'?-1:1,right:Math.cos(q.h-az)>=0?1:-1,lens:Math.atan2(Math.sin(Math.atan2(c.pos[0]-q.x,c.pos[2]-q.z)-q.h),Math.cos(Math.atan2(c.pos[0]-q.x,c.pos[2]-q.z)-q.h))};
  let j=pose(w,see),look=gaze(w,see);if(d.k<1){j=blend(pose(d.before,{...see,g:1,t:9,moving:false,after:true}),j,d.k);look=blend(gaze(d.before,see),look,d.k)}
  // Someone who lies or falls is tipped over around their feet, and moved so that they stay in the middle.
  const st=Math.sin(j.tip),ct=Math.cos(j.tip),W3=([sd,y,fw])=>{if(j.tip){if(sideways)[sd,y]=[sd*ct+(y-.8)*st,y*ct-sd*st+.2*st];else[fw,y]=[fw*ct+(y-.8)*st,y*ct-fw*st+.12*st]}return[q.x+cs*sd+sn*fw,y,q.z-sn*sd+cs*fw]};
  items.push([V([q.x,1,q.z])[2],()=>{
   for(const i of[0,1]){line(W3(j.hip[i]),W3(j.knee[i]),col,t);line(W3(j.knee[i]),W3(j.foot[i]),col,t);line(W3(j.foot[i]),W3(j.toe[i]),col,t);
    line(W3(j.sh[i]),W3(j.el[i]),col,t*.85);line(W3(j.el[i]),W3(j.ha[i]),col,t*.85)}
   line(W3(j.pel),W3(j.neck),col,t);line(W3(j.sh[0]),W3(j.sh[1]),col,t);line(W3(j.hip[0]),W3(j.hip[1]),col,t);
   const hv=V(W3(j.head));if(hv[2]>N){const o=XY(hv),R=.14*S/hv[2],[yaw,nod,roll]=look,pitch=nod+j.back;
    ctx.fillStyle='#fff';ctx.strokeStyle=col;ctx.lineWidth=clamp(.022*S/hv[2],1,H*.03);ctx.beginPath();ctx.arc(...o,R,0,7);ctx.fill();ctx.stroke();
    // A point on the head: lean it over, nod, turn, and put it on the neck.
    const cr=Math.cos(roll),sr=Math.sin(roll),cp=Math.cos(pitch),sp=Math.sin(pitch),cy=Math.cos(yaw),sy=Math.sin(yaw);
    const on=([x,y,z])=>{[x,y]=[x*cr+y*sr,y*cr-x*sr];[y,z]=[y*cp-z*sp,z*cp+y*sp];[x,z]=[x*cy+z*sy,z*cy-x*sy];return W3([j.head[0]+x,j.head[1]+y,j.head[2]+z])};
    const mid=W3(j.head),nose=on([0,0,1]),seen=(nose[0]-mid[0])*(c.pos[0]-mid[0])+(nose[2]-mid[2])*(c.pos[2]-mid[2]);
    if(seen>-.01){const f=face(d.k<1&&d.t<.2?{...w,mood:d.before.mood,voice:d.before.voice}:w,q.sec);ctx.fillStyle=col;
     for(const[x,y,r]of f.dots){const e=XY(V(on([x,y,.12])));ctx.beginPath();ctx.arc(...e,R*r,0,7);ctx.fill()}
     line(on([0,.01,.13]),on([0,-.03,.16]),col,.012);
     f.fills.forEach(p=>area(p.map(([x,y])=>on([x,y,.118])),col,col,.01));f.lines.forEach(l=>l.forEach((p,i)=>i&&line(on([...l[i-1],.115]),on([...p,.115]),col,.012)));
     f.tears.forEach(l=>line(on([...l[0],.128]),on([...l[1],.128]),'#7a4a2b',.016))}
    else{ctx.lineWidth=Math.max(1,R*.07);for(const k of[-.5,0,.5]){ctx.beginPath();ctx.moveTo(o[0]+k*R,o[1]-R*.75);ctx.lineTo(o[0]+k*R*.9,o[1]+R*.1);ctx.stroke()}}}
   if(d.k>.5||!d.before)held(w.arms,j.ha,see).forEach(([pts,fill,wide])=>pts.length>2?area(pts.map(W3),fill?col:'#fff',col,wide||.014):line(W3(pts[0]),W3(pts[1]),col,wide||.02))
  }])};
"""+s[j:]
sub("body(p,'#22282d',s.action);body({...p,x:c.base[0]+.1,z:c.base[1]+1.6,h:P,moving:false},'#7a4a2b','stands')","body(p,'#22282d',now);body({...p,x:c.base[0]+.1,z:c.base[1]+1.6,h:P,moving:false},'#7a4a2b',{w:{body:'stands'},g:0,t:0,k:1})")
sub("z:p.z+.42*sn},'#22282d',s.action)","z:p.z+.42*sn},'#22282d',now)");sub("sec:p.sec+.2},'#7a4a2b',s.action)}","sec:p.sec+.2},'#7a4a2b',now)}")
sub(" else body(p,'#22282d',s.action);"," else body(p,'#22282d',now);\n if(seat){const at=s.steps?person(s,s.steps.find(p=>/^(sits|stands up)$/.test(p.body||'')).a,ratio):p,cs=Math.cos(at.h),sn=Math.sin(at.h);if(s.people==2&&s.side!=='over the shoulder'){chair(at.x-.42*cs,at.z+.42*sn);chair(at.x+.42*cs,at.z-.42*sn)}else chair(at.x,at.z)}")
sub("+s.action+(w.pace<.8?', slowly':'')","+told(s)+(w.pace<.8?', slowly':'')")
sub(" if(Math.abs(b.pos[1]-a.pos[1])>.15&&!/rise|lower/.test(m))"," if(s.steps&&s.to>2&&!/tilt|orbit|follow/.test(m)){const d=sink(s,1).y-sink(s,0).y;if(Math.abs(d)>.25)o.push(`Tilt ${d<0?'down':'up'} with them, so their face stays in the picture.`)}\n if(Math.abs(b.pos[1]-a.pos[1])>.15&&!/rise|lower/.test(m))")
sub("/* ---------- scene and camera, in meters ---------- */",rd(B+'poses.js')+"\n/* ---------- scene and camera, in meters ---------- */")
sub("/* Where the head points:",r"""/* What is in their hands, as shapes around the hands: points, filled or not, and the width of the line. */
function held(name,h,q){
 const i=q.near>0?1:0,[x,y,z]=h[i],box=(a,b,w,t,d=0)=>[[a-w,b+t,z+d],[a+w,b+t,z+d],[a+w,b-t,z+d],[a-w,b-t,z+d]];
 switch(name){
  case'looks at a phone':return[[box(x,y+.05,.036,.07,.03),true]];
  case'talks on the phone':return[[[[x,y+.075,z],[x-.005*q.near,y-.075,z+.03]],true,.045]];
  case'takes a selfie':return[[box(x,y+.05,.036,.07,.02),true]];
  case'takes a photo':{const m=(h[0][0]+h[1][0])/2;return[[box(m,y+.03,.095,.055,.03),true],[box(m,y+.03,.026,.026,.05),false]]}
  case'drinks':return[[[[x-.04,y+.075,z+.02],[x+.04,y+.075,z+.02],[x+.03,y-.045,z+.02],[x-.03,y-.045,z+.02]],false,.016]];
  case'eats':return[[box(x,y+.03,.022,.022,.02),true]];
  case'reads':{const m=(h[0][0]+h[1][0])/2,p=k=>[[m,y-.03,z+.06],[m+k*.17,y+.01,z+.02],[m+k*.17,y+.24,z],[m,y+.2,z+.04]];return[[p(-1),false],[p(1),false]]}
  case'writes':{const o=h[1-i];return[[[[o[0]-.03*q.near,y-.06,z+.02],[x+.1*q.near,y-.06,z+.02],[x+.1*q.near,y+.02,z-.04],[o[0]-.03*q.near,y+.02,z-.04]],false],[[[x,y-.02,z+.02],[x+.04*q.near,y+.11,z-.03]],true,.016]]}
  case'gives a thumbs up':return[[[[x,y,z],[x,y+.09,z]],true,.034],[box(x,y-.01,.035,.03),true]]}
 return[]}
/* Where the head points:""")
open('shot-visualizer.html','w',encoding='utf-8',newline='').write(s)
# ---- the design
s=rd(B+'screens.html')
sub("draw(x,cv.width,h,s,moment(s,ratio));if(S.arrows)marks(x,cv.width,h,s);","const q=posed(s);draw(x,cv.width,h,q,moment(s,ratio));if(S.arrows)marks(x,cv.width,h,q,moment(s,ratio));")
sub("person ${s.action}`);return cv}","person ${told(s)}`);return cv}")
sub("/* The moment a panel shows:","/* A drawing on paper shows the moment that tells the action best, wherever the camera is in its move. */\nconst posed=s=>{const act=telling(s);return act===null||act===undefined?s:{...s,act}};\n/* The moment a panel shows:")
sub("return w.until*Math.max(.3,1+.45*w.edge/w.from);","return w.start+(w.until-w.start)*Math.max(.3,1+.45*w.edge/w.from);")
sub("return w.from===0?0:w.to===0?1:.5;","return s.steps?w.start+(w.until-w.start)*(w.from===0?.02:w.to===0?.98:.5):w.from===0?0:w.to===0?1:.5;")
sub("if(t<words)at(s,still(s));else if(t<panel)at(s,still(s),!plain);","if(t<words)at(posed(s),still(s));else if(t<panel)at(posed(s),still(s),!plain);")
sub("at(s,loop?.1:still(s),!loop&&!plain);","at(loop?s:posed(s),loop?.1:still(s),!loop&&!plain);")
sub("toShot('Medium shot, static, she waves')","toShot('Medium shot, static, she smiles and waves')")
# words that were read as an action are drawn
sub("const{sizes,move,dur,angle,side,action,style,people}=read(t);return JSON.stringify([sizes,move,dur,angle,side,action,style,people])}","const{sizes,move,dur,angle,side,action,style,people,doing}=read(t);return JSON.stringify([sizes,move,dur,angle,side,action,style,people,doing.names])}")
sub("(o.action&&fin.action&&kind(o.action)!==kind(fin.action))","(/^(walks|runs)/.test(o.action||'')&&/^(walks|runs)/.test(fin.action||'')&&kind(o.action)!==kind(fin.action))")
sub(", // beaten: “runs, then jumps” draws the running only",", // beaten: “walks, then runs” draws the running only")
open('design/screens.html','w',encoding='utf-8',newline='').write(s)
s=rd(B+'build.py')
i=s.index("# The person who greets you in the introduction smiles");j=s.index("def gear(");s=s[:i]+s[j:]
open('design/build.py','w',encoding='utf-8',newline='').write(s)
