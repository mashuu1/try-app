import sys
p='shot-visualizer.html';s=open(p,encoding='utf-8',newline='').read()
def sub(a,b,n=1):
    global s
    assert s.count(a)==n,(s.count(a),a[:150]);s=s.replace(a,b)
# windows away from the head
for a,b in [("B.put('lamp',.35,-2.2);B.hang('window',-1.1);","B.put('lamp',.3,-2.2);B.hang('window',-2.1);"),("B.hang('window',-.6,.15);B.cupboards(1.05)","B.hang('window',.5,.15);B.cupboards(-2.4)"),("B.put('plant',-2.6,-2.1);B.hang('window',-1.3);","B.put('plant',-2.9,-2.1);B.hang('window',-2);"),("B.hang('window',-.6);B.hang('window',.9)","B.hang('window',.35);B.hang('window',2)"),("B.board(0,2.6)","B.board(1.3,2.7)"),("B.drip(.35,-2);B.hang('window',-1.2)","B.drip(.35,-2);B.hang('window',-2.1)"),("B.hang('window',-1.2);B.hang('window',1.2)","B.hang('window',-2.3);B.hang('window',.8)")]:sub(a,b)
sub(" const found=[];\n for(const[n,re]of THING_RE)"," // “The train station” is a place, not a train.\n for(const n of['station','stadium','parking','studio','school']){const m=PLACES[n]&&rest.match(PLACE_RE.find(p=>p[0]===n)[1]);if(m){out.place=n;cut(m.index,m[0].length)}}\n const found=[];\n for(const[n,re]of THING_RE)")
sub("for(const[n,re]of PLACE_RE){const m=rest.match(re);if(m){out.place=n;","if(!out.place)for(const[n,re]of PLACE_RE){const m=rest.match(re);if(m){out.place=n;")
# riding and driving count as going
sub("filter(p=>p.body==='goes'),start=","filter(p=>/^(goes|rides)$/.test(p.body||'')),start=")
sub(" // A shot of a thing: it takes the place"," // Riding and driving: the camera goes along unless the words say something else. Walking to a thing: it waits on the other side of the picture.\n const does=doing.steps.flatMap(p=>[p,...p.others||[]]),rides=does.some(o=>/^(drives|rides)/.test(o.arms||''));\n if(rides){s.action='runs forward';doing.steps.forEach(p=>{if(!p.body||p.body==='goes'||p.body==='sits')p.body='rides'});if(!hits.length&&s.side==null)s.rides=true}\n else if(!doing.duo&&s.side==null&&set.things.some(t=>/^(goal|wall)$/.test(t.how||''))&&/^(walks|runs) (forward|in)$/.test(s.action||'')&&s.move!=='follow'){s.action=s.action.replace('forward','in');s.goal=set.things.find(t=>/^(goal|wall)$/.test(t.how||'')).n}\n if(does.some(o=>/^(types|plays the (piano|drums))/.test(o.arms||'')))doing.steps.forEach(p=>{p.body||='sits'});\n // A shot of a thing: it takes the place")
sub("const unsaid=s=>","const unsaid=s=>s.rides?'follow':")
sub("for(const k of['place','light','weather','actor','part'])if(r.set[k])s[k]=r.set[k];","for(const k of['place','light','weather','actor','part'])if(r.set[k])s[k]=r.set[k];if(r.goal)s.goal=r.goal;")
sub("if(!list.length||only.length===1&&(PLAIN","if(!list.length||only.length===1&&!s.goal&&(PLAIN")
sub("const goes=/^(walks|runs)/.test(s.action);\n","const goes=/^(walks|runs)/.test(s.action)&&!list.some(p=>p.body==='rides');\n")
sub("p[k]==='goes'?s.action:p[k]);return l.length>1?l.slice(0,-1).join(', ')+' and '+l.at(-1):l[0]||''}).filter(Boolean).join(', then ')}","p[k]==='goes'?s.goal?s.action.split(' ')[0]+' to the '+s.goal:s.action:p[k]==='rides'?'':k==='arms'&&p.thing&&p[k]==='holds'?'holds a '+p.thing:p[k]).filter(Boolean);return l.length>1?l.slice(0,-1).join(', ')+' and '+l.at(-1):l[0]||''}).filter(Boolean).join(', then ')}")
# facing a door, window or mirror; climbing
sub(" const w=walk(s,ratio);\n if(!w)return{x:0,z:0,h:turned(s,u),v:0,moving:false,sec:u*s.dur};",""" const w=walk(s,ratio),wall=!s.duo&&s.things?.some(t=>t.how==='wall')&&s.side!=='over the shoulder';
 if(!w){const up=s.steps?.find(p=>p.body==='climbs');if(up){const k=clamp(((s.act??u)-up.a)/(up.b-up.a),0,1),b=/side$/.test(s.side)?AROUND[s.side]:0;return{x:Math.cos(b)*mix(-.95,.95,k),z:-Math.sin(b)*mix(-.95,.95,k),h:b+P/2,v:1.2,moving:k<1,sec:u*s.dur*.8,lift:mix(0,1.3,k)}}
  return{x:0,z:0,h:turned(s,u)+(wall?/side$/.test(s.side)?0:s.side==='behind'?P:.95:0),v:0,moving:false,sec:u*s.dur}}""")
sub("h:mix(w.h,0,faces)+turned(s,u,w)","h:mix(w.h,s.goal?w.h-.45:0,faces)+turned(s,u,w)")
# poses
sub("  case'sways':sway","""  case'rides':{const bike=/bike/.test(w.arms||''),car=w.arms==='drives',horse=/horse/.test(w.arms||'');dy=-.42;lean=bike?.5:car?-.08:horse?0:.22;const a=sec*(bike?7:0);
   legs=both(k=>{if(!bike)return car?[[.12*k,.52,.45],[.12*k,.25,.75],[.12*k,.3,.88]]:[[.2*k,.42,.3],[.2*k,.02,.12],[.2*k,.02,.26]];const c=a+(k<0?P:0),f=[.09*k,-.0+.13*Math.sin(c),.2+.13*Math.cos(c)];return[[.09*k,f[1]+.4,.36+.05*Math.cos(c)],f,[f[0],f[1],f[2]+.14]]});break}
  case'swims':dy=-.55;lean=1.32;legs=both(k=>[[.1*k,.36,-.42],[.12*k,.34+.09*Math.sin(sec*8+k),-.84],[.12*k,.33+.12*Math.sin(sec*8+k),-.98]]);break;
  case'crawls':dy=-.47;dz=-.2;lean=1.25;legs=both(k=>{const a=Math.sin(sec*4)*k*.12;return[[.12*k,.05,-.2+a],[.12*k,.05,-.62+a],[.12*k,.03,-.74+a]]});break;
  case'does push-ups':{const d=.5+.5*Math.cos(sec*3.2);dy=-.66+.14*d;lean=1.3+.07*d;dz=-.1;legs=both(k=>[[.1*k,.17+.08*d,-.5],[.1*k,.1,-.92],[.1*k,.02,-.95]]);break}
  case'does yoga':dy=-.79;legs=both(k=>[[.31*k,.24,.24],[-.08*k,.06,.34+.06*k],[-.17*k,.05,.38+.06*k]]);break;
  case'stretches':sway=.09*Math.sin(sec*1.4);break;
  case'climbs':legs=both(k=>{const a=Math.sin(sec*6+(k<0?P:0)),l=Math.max(0,a);return[[.1*k,.5+.16*l,.06+.26*l],[.1*k,.05+.22*l,.02+.2*a],[.1*k,.05+.22*l,.16+.2*a]]});lean=.12;break;
  case'sneaks':dy=-.2;lean=.35;legs=both(k=>{const a=Math.sin(sec*3+(k<0?P:0)),l=Math.max(0,Math.cos(sec*3+(k<0?P:0)))*.12;return[[.1*k,.4+l,.25+.12*a],[.1*k,.04+l,.02+.26*a],[.1*k,.04+l,.16+.26*a]]});break;
  case'sways':sway""")
sub("  if(b==='kneels'||b==='sits on the floor')","""  if(b==='swims'){const c=sec*4+(k<0?P:0);return reach(k,[k*.2,1.42+.5*Math.cos(c)*.9,.42*Math.sin(c)]).map(U)}
  if(b==='crawls'||b==='does push-ups'){const h=[k*(b==='crawls'?.17:.3),.03,dz+(b==='crawls'?.5-Math.sin(sec*4)*k*.12:.42)],sh=U([.19*k,1.4,0]);return reach(k,h,sh)}
  if(b==='does yoga')return reach(k,[k*.38,.98,.3]).map(U);
  if(b==='stretches')return[[k*.27,1.68,0],[k*.08,1.97,.02]].map(U);
  if(b==='climbs')return[[k*.26,1.13,-.1*Math.sin(sec*6)*k],[k*.23,.92,.12-.16*Math.sin(sec*6)*k]].map(U);
  if(b==='kneels'||b==='sits on the floor')""")
sub("  case'raises a hand':","""  case'opens the door':{const e=ease(clamp(q.g/.35,0,1));return one&&reach(k,blend([k*.2,.95,.12],[k*.02,1.02,.5],e))}
  case'knocks on the door':return one&&reach(k,[k*.03,1.42,.42+.07*Math.abs(Math.sin(s*7))]);
  case'looks out the window':return one&&reach(k,[k*.1,1.02,.45]);
  case'looks in the mirror':return one&&reach(k,[k*.07+.02*Math.sin(s*5),1.6+.02*Math.sin(s*5),.19]);
  case'drives':return reach(k,[k*.17,1.13+.03*Math.sin(s*1.3)*k,.44]);
  case'rides a bike':return reach(k,[k*.24,1.02,.42]);case'rides a motorcycle':return reach(k,[k*.3,1.14,.5]);case'rides a horse':return reach(k,[k*.05,1.08,.36]);
  case'plays the guitar':return k>0?reach(k,[.44,1.24+.02*Math.sin(s*2),.2]):reach(k,[-.03,1.05+.06*Math.sin(s*9),.22]);
  case'plays the violin':return k>0?reach(k,[.3,1.42,.36]):reach(k,[.02+.14*Math.sin(s*3),1.4,.32]);
  case'plays the drums':return reach(k,[k*.2,1.05+.14*Math.abs(Math.sin(s*7+(k<0?P/2:0))),.42]);
  case'plays the piano':return reach(k,[k*(.17+.05*Math.sin(s*1.7)),1.03+.025*Math.abs(Math.sin(s*8+k)),.44]);
  case'types':return reach(k,[k*.12+.02*Math.sin(s*11+k),1.03+.015*Math.abs(Math.sin(s*14+k)),.42]);
  case'cooks':return one?reach(k,[k*.1+.07*Math.cos(s*5),1.12,.42+.05*Math.sin(s*5)]):reach(k,[k*.3,1.02,.4]);
  case'holds an umbrella':return one&&reach(k,[k*.17,1.28,.2]);
  case'smokes':{const e=.5+.5*Math.cos(s*1.4);return one&&reach(k,blend([k*.34,1.2,.24],[k*.05,1.55,.17],e))}
  case'holds':return /suitcase|balloon/.test(q.thing||'')?one&&(q.thing==='balloon'?reach(k,[k*.3,1.3,.15]):[[k*.27,1.13,0],[k*.28,.88,.04]]):/gift|cake|baby|laptop|tray|box/.test(q.thing||'')?reach(k,[k*.12,1.1,.34]):/guitar/.test(q.thing||'')?one&&reach(k,[k*.3,1.05,.12]):one&&reach(k,[k*.13,1.22,.33]);
  case'lifts weights':{const e=.5+.5*Math.sin(s*2.6);return reach(k,[k*.3,mix(1.42,1.88,e),.08])}
  case'raises a hand':""")
# heads: what they look at
sub("/phone$|^reads|^writes/.test(w.arms||'')&&w.arms!=='talks on the phone'","/phone$|^reads|^writes|^types|^cooks|guitar$|piano$|^holds$/.test(w.arms||'')&&w.arms!=='talks on the phone'&&!/suitcase|balloon|flowers/.test(w.thing||'')")
# held things use the same drawings as things on their own
sub("  case'offers a ring':return[[box","  case'holds':{if(/suitcase/.test(q.thing||''))return[[null,'suitcase',[x,y-.72,z],1]];const o=THINGS[q.thing],two=/gift|cake|laptop|tray|box|baby/.test(q.thing||'');if(q.thing==='balloon')return[[null,'balloon',[x,y-.62,z],1]];if(o)return[[null,q.thing,[two?(h[0][0]+h[1][0])/2:x,y-(two?.02:.05),z+.05],Math.max(o.size[1],.13)]];return small(x,y,.05,.05,q.thing)}\n  case'holds an umbrella':return[[null,'umbrella',[x,y-.12,z],1]];\n  case'plays the guitar':return[[[...Array(14)].map((_,i)=>[-.04+.17*Math.cos(i*P/7),1.03+.13*Math.sin(i*P/7),.17]),false,.02],[[[.1,1.08,.18],[.52,1.27,.2]],true,.045]];\n  case'plays the violin':return[[[...Array(12)].map((_,i)=>[.12+.12*Math.cos(i*P/6),1.45+.06*Math.sin(i*P/6),.22]),false,.018],[[[.22,1.45,.24],[.38,1.43,.38]],true,.025],[[[h[0][0]-.28,h[0][1]+.03,h[0][2]],[h[0][0]+.32,h[0][1]+.03,h[0][2]+.02]],true,.012]];\n  case'smokes':return[[[[x,y+.01,z+.02],[x+.02*q.near,y+.03,z+.1]],true,.016],...[0,1,2].map(i=>{const e=(q.sec*.5+i/3)%1,a=x+.05*Math.sin(i*2+q.sec*2);return[[...Array(8)].map((_,n)=>[a+.03*(.5+e)*Math.cos(n*P/4),y+.12+.35*e+.03*(.5+e)*Math.sin(n*P/4),z+.1]),false,.006]})];\n  case'lifts weights':return[[[[-.62,y,z],[.62,y,z]],true,.03],...SIDES.flatMap(k=>[[[...Array(14)].map((_,i)=>[k*.55,y+.17*Math.sin(i*P/7),z+.17*Math.cos(i*P/7)]),false,.03]])];\n  case'drives':return[];case'cooks':return[[[[x,y,z],[x+.02,y-.16,z+.04]],true,.02]];\n  case'offers a ring':return[[box")
sub(".forEach(([pts,fill,wide])=>{const at=pts.reduce(",".forEach(([pts,fill,wide,k])=>{if(!pts){const o=W3(wide),T=solid(K,o[0],o[2],q.h,k*sz,o[1]);parts.push([V(o)[2]-.04,()=>THINGS[fill].draw(T,{sec:q.sec})]);return}const at=pts.reduce(")
# lifted: on a bed, a horse, a stair
sub("sd*=sz;y*=sz;fw*=sz;return[q.x+cs*sd+sn*fw,y,q.z-sn*sd+cs*fw]};","sd*=sz;y*=sz;fw*=sz;return[q.x+cs*sd+sn*fw,y+(q.lift||0),q.z-sn*sd+cs*fw]};")
sub("floor.push(()=>{const lie","if(!q.lift)floor.push(()=>{const lie")
sub("mate:mate&&[","thing:w.thing,mate:mate&&[")
# white edge around the whole body
sub("   parts.sort((a,b)=>b[0]-a[0]).forEach(p=>p[1]())","   if(set||dark||s.light||s.weather)for(const[a,b]of[[j.sh[0],j.sh[1]],[j.hip[0],j.hip[1]],...[0,1].flatMap(i=>[[j.hip[i],j.knee[i]],[j.knee[i],j.foot[i]],[j.foot[i],j.toe[i]],[j.sh[i],j.el[i]],[j.el[i],j.ha[i]]])])line(W3(a),W3(b),'#fff',(t+.034)*sz);\n   parts.sort((a,b)=>b[0]-a[0]).forEach(p=>p[1]())")
# the actor can be a thing
sub(" spots.forEach((q,i)=>{if(q.out)return;"," const deepOf=(x,z)=>V([x,1,z])[2],put=(n,x,z,h,more={},k=1,y=0,d=0)=>{const T=solid(K,x,z,h,k,y);T.deep=m=>V(T.at(m))[2];items.push([deepOf(x,z)+d,()=>THINGS[n].draw(T,{sec:u*s.dur,...more})])};\n if(s.actor){const o=THINGS[s.actor],q=spots[0],turn=q.moving||q.v?0:o.small?.0:/car|truck|bus|train|motor|bike|boat|plane|dog|cat|horse/.test(s.actor)&&/front/.test(s.side)?.85:0;q.out=true;put(s.actor,q.x,q.z,q.h+turn,{moving:q.moving,v:q.v,open:s.actor==='door'?ease(clamp(u*1.4-.2,0,1)):0},1,(o.fly||0)+(s.actor==='plane'&&q.moving?u*.8:0));\n  if(!o.fly)floor.push(()=>{const[w,h]=o.small?[.9,.5]:/car|truck|bus|train|motor|bike|boat|plane|dog|cat|horse/.test(s.actor)?[.32*o.size[0],o.size[0]*.52]:[o.size[0]*.55,.4],a=q.h+turn,C=Math.cos(a),D=Math.sin(a);area([...Array(18)].map((_,i)=>{const x=w*Math.cos(i*P/9),z=h*Math.sin(i*P/9);return[q.x+C*x+D*z,.004,q.z-D*x+C*z]}),'rgba(0,0,0,.09)')})}\n props(s,u,ratio,{put,spots,items,V,c,K,line,area,person:k=>person({...s,act:undefined},k,ratio),place:(k,i)=>place({...s,act:undefined},k,i,ratio),half:HALF*distOf(s,Math.min(s.from,s.to),ratio)*ratio});\n spots.forEach((q,i)=>{if(q.out)return;")
sub("  if(s.steps?at<0:s.action!=='sits')continue;","  if((s.steps?at<0:s.action!=='sits')||s.things?.some(t=>t.how==='seat'))continue;")
# props
sub("/* The sky: sun, moon and stars.",r"""/* Puts the things from the words where they belong: under somebody who sits on them, in front of somebody who works at them, or beside. */
const SEAT={bedroom:'bed',livingroom:'couch',park:'bench',church:'bench',hospital:'bed',station:'bench'};
function props(s,u,ratio,D){
 const{put,spots,place,half}=D,list=[...s.things||[]],n=s.people||1,right=-1,b=/side$/.test(s.side)?AROUND[s.side]:s.side==='behind'?P:0,cb=Math.cos(b),sb=Math.sin(b),at=(x,z)=>[cb*x+sb*z,cb*z-sb*x],sec=u*s.dur,now=s.act??u;
 const base=s.actor?{x:0,z:0,h:0}:(()=>{const q=D.person(1);return q})(),sits=s.steps?.findIndex(p=>/^sits$/.test(p.body||''))??-1,rest=i=>place(sits>=0?s.steps[sits].b:1,i),wide=n>1?.95:.35;let side=0;
 const table=list.find(t=>/table|desk|counter/.test(t.n)),beside=w=>{const k=side++;return(k%2?-1:1)*(wide+.55+w/2+(k>1?1.2:0))};let onTable=0;
 if(s.steps&&sits>=0&&!list.some(t=>t.how==='seat')&&SEAT[s.place]&&!s.steps.some(p=>/^(types|plays)/.test(p.arms||''))&&!table)list.push({n:SEAT[s.place],how:'seat'});
 // The table comes first, so that small things can lie on it.
 list.sort((a,b)=>(b===table)-(a===table));let desk=null;
 for(const t of list){const o=THINGS[t.n],w=o.size[0],how=t.how;
  if(how==='hand')continue;
  if(how==='seat'){const q=n>1&&o.wide&&s.duo&&s.steps.every(p=>/^(side|hands|near)$/.test(p.lay))?(p=>({x:(p[0].x+p[1].x)/2,z:(p[0].z+p[1].z)/2,h:b}))([rest(0),rest(1)]):rest(0),k=n>1&&!o.wide?1:0;for(let i=0;i<=k;i++){const e=i?rest(1):q;put(t.n,e.x,e.z,e.h,{},1,0,/behind/.test(s.side)?-.01:.012)}continue}
  if(how==='lie'){const q=rest(0);put(t.n,q.x,q.z,q.h,{},1,0,.05);spots.forEach((e,i)=>{const d=s.steps?.findLast(p=>now>=p.a);if(/^(sleeps|lies)/.test(d?.body||''))e.lift=(o.lie||0)});continue}
  if(how==='ride'){const q=spots[0];put(t.n,q.x,q.z,q.h,{sec:q.sec,moving:q.moving,v:q.v},1,0,.02);q.lift=o.ride-.5;if(/horse/.test(t.n))q.lift+=.03*Math.sin(q.sec*13);continue}
  if(how==='inside'){const q=spots[0],C=Math.cos(q.h),N=Math.sin(q.h),l=[-.36,.35];q.lift=.02;put(t.n,q.x+C*l[0]+N*l[1],q.z-N*l[0]+C*l[1],q.h,{sec:q.sec,moving:q.moving,glass:true},1,0,-.02);continue}
  if(how==='under'){const p=at(-.95+.2,0);put('stairs',p[0],p[1],b-P/2,{},1,0,.05);continue}
  if(how==='wall'||how==='goal'){const q=s.goal?D.person(1):base,far=how==='wall'?.72:.75+w/2,h=s.goal?b+P/2:q.h,e=[q.x+Math.sin(h)*far,q.z+Math.cos(h)*far],st=s.steps?.find(p=>/^(opens the door|knocks)/.test(p.arms||'')),g=st?.arms==='opens the door'?clamp((now-st.a)/(st.b-st.a),0,1):0;put(t.n,e[0],e[1],h+P,{open:ease(clamp((g-.3)/.55,0,1))},1,0,Math.sin(0));continue}
  if(how==='gate'){const x=/ in$/.test(s.action)?-1.25:/away/.test(s.action)?0:-1.25,p=/away/.test(s.action)?at(0,-2.2):at(x,0),q=spots[0];put(t.n,p[0],p[1],/away/.test(s.action)?b:b+P/2,{open:1},1,0,.3);continue}
  if(how==='cover'){const p=at(.28,.62);put(t.n,p[0],p[1],b,{},1,0,-.05);continue}
  if(/^(passes|comes|leaves)$/.test(how||'')){const reach=half*1.5+w,k=how==='passes'?mix(-reach,reach,now):how==='comes'?mix(-reach,-wide-.5-w/2,ease(clamp(now/.8,0,1))):mix(wide+.5+w/2,reach,ease(clamp((now-.15)/.85,0,1))),p=at(k,o.fly?-1.4:-1.1-w*.16);put(t.n,p[0],p[1],b+P/2,{sec,moving:how!=='comes'||now<.8,v:3,solo:false},1,(o.fly||0)*.9);continue}
  if(how==='front'){let q=n>1&&s.duo?{x:(rest(0).x+rest(1).x)/2,z:(rest(0).z+rest(1).z)/2,h:rest(0).h+0}:rest(0),far=n>1&&s.duo?0:.56,h=q.h;if(n>1&&s.duo)h=b+P/2+(/^(face|table|touch|far)$/.test(s.steps[0].lay)?0:P/2);const x=q.x+Math.sin(h)*far,z=q.z+Math.cos(h)*far;put(t.n,x,z,/piano|desk|counter/.test(t.n)?h+P:h,{},1,0,-.02);desk=[x,z,h,o.on||.77];if(t.n==='desk'&&s.steps?.some(p=>p.arms==='types'))put('laptop',x,z,h+P,{},.3,.77,-.03);if(t.n==='counter'&&s.steps?.some(p=>p.arms==='cooks'))D.items.push([D.V([x,1,z])[2]-.03,()=>{const T=solid(D.K,x,z,h);T.disc(0,1.02,-.05,.17,'y','#fff',INK,.025,1);T.face([[-.17,1.02,-.05],[.17,1.02,-.05],[.15,.94,-.05],[-.15,.94,-.05]],'#fff',INK,.02);T.line([.17,1.01,-.05],[.42,1.03,-.05],.03,INK);for(const k of[-.05,.06])T.poly(smooth([0,1,2,3].map(i=>[k+.03*Math.sin(i*2+sec*3),1.1+i*.09,-.05])),.012,EDGE)}]);continue}
  // A small thing lies on the table, or on a little one of its own.
  if(o.small){const k=Math.max(o.size[1],.17);if(!desk){const p=at(beside(1),-.35);put('table',p[0],p[1],b,{},.85);desk=[p[0],p[1],b,.655]}const e=(onTable++-.5)*.3*(onTable>1||1);put(t.n,desk[0]+Math.cos(desk[2])*e,desk[1]-Math.sin(desk[2])*e,desk[2],{},k,desk[3],-.04);continue}
  const big=w>3,p=big?at(side++?-w*.5-1.5:w*.35+1,-2.6-w*.5):at(beside(w),o.alive?.1:-.45);if(t===table)desk=[p[0],p[1],b,o.on||.77];put(t.n,p[0],p[1],/car|truck|bus|train|motor|bike|boat/.test(t.n)?b+P/2-.35:o.alive?b-.7:b,{sec,solo:false},1,(o.fly||0)*(o.fly>3?1:.85))}}

/* The sky: sun, moon and stars.""")
open(p,'w',encoding='utf-8',newline='').write(s)
