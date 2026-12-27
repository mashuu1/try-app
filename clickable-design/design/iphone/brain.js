/* D.Raft's drawing rules for the iPhone app. Built by design/iphone/build.py from the same files as the clickable design, so both draw the same.
   Don't edit the built file (Resources/raft.js): change the design, then build again.
   There is no web page here. Pad stands in for the browser's canvas: it writes every line and shape down as numbers, and the app draws them (Engine/Sketch.swift). */
(function(global){
const P=Math.PI,RED='#e8352b',S={arrows:true};
let shape=1.7778;const asp=()=>shape,esc=t=>String(t),cap=t=>t?t[0].toUpperCase()+t.slice(1):'';
/* ---------- the pad ---------- */
const OP={save:1,restore:2,translate:3,scale:4,rotate:5,begin:6,move:7,line:8,curve:9,quad:10,arc:11,ellipse:12,rect:13,close:14,fill:15,fillOdd:16,stroke:17,clip:18,fillRect:19,strokeRect:20,
 fillColor:21,strokeColor:22,fillLinear:23,fillRadial:24,width:25,cap:26,join:27,alpha:28,dash:29,font:30,align:31,base:32,fillText:33,strokeText:34,page:35,blur:36};
const colors=new Map;
function color(c){ // as one number: red, green, blue, and how solid it is, each 0 to 255
 let n=colors.get(c);if(n!==undefined)return n;let m,r=0,g=0,b=0,a=1;const t=String(c).trim();
 if(m=/^#([0-9a-f]{3,8})$/i.exec(t)){let h=m[1];if(h.length<6)h=[...h].map(x=>x+x).join('');r=parseInt(h.slice(0,2),16);g=parseInt(h.slice(2,4),16);b=parseInt(h.slice(4,6),16);if(h.length===8)a=parseInt(h.slice(6),16)/255}
 else if(m=/^rgba?\(([^)]+)\)$/i.exec(t)){const v=m[1].split(/[\s,\/]+/).filter(Boolean).map(Number);[r,g,b]=v;if(v.length>3)a=v[3]}
 else if(t==='white')r=g=b=255;else if(t!=='black')throw new Error('unknown color '+t);
 [r,g,b]=[r,g,b].map(v=>Math.round(Math.min(255,Math.max(0,v))));
 n=((r*256+g)*256+b)*256+Math.round(Math.min(1,Math.max(0,a))*255);if(colors.size>4000)colors.clear();colors.set(c,n);return n}
class Shade{constructor(kind,at){this.kind=kind;this.at=at;this.stops=[]}addColorStop(p,c){this.stops.push(p,color(c))}}
class Pad{
 constructor(canvas){this.canvas=canvas;this.d=[];this.texts=[];this.pages=[];this.face=[400,10];this.faces=[]}
 save(){this.d.push(1);this.faces.push(this.face)}
 restore(){if(this.faces.length){this.d.push(2);this.face=this.faces.pop()}}
 translate(x,y){this.d.push(3,x,y)}
 scale(x,y){this.d.push(4,x,y)}
 rotate(a){this.d.push(5,a)}
 beginPath(){this.d.push(6)}
 moveTo(x,y){this.d.push(7,x,y)}
 lineTo(x,y){this.d.push(8,x,y)}
 bezierCurveTo(a,b,c,d,x,y){this.d.push(9,a,b,c,d,x,y)}
 quadraticCurveTo(a,b,x,y){this.d.push(10,a,b,x,y)}
 arc(x,y,r,a,b,back){this.d.push(11,x,y,r,a,b,back?1:0)}
 ellipse(x,y,rx,ry,turn,a,b,back){this.d.push(12,x,y,rx,ry,turn,a,b,back?1:0)}
 rect(x,y,w,h){this.d.push(13,x,y,w,h)}
 roundRect(x,y,w,h,r){r=Math.min(r,w/2,h/2);const q=P/2;this.moveTo(x+r,y);this.lineTo(x+w-r,y);this.arc(x+w-r,y+r,r,-q,0);this.lineTo(x+w,y+h-r);this.arc(x+w-r,y+h-r,r,0,q);this.lineTo(x+r,y+h);this.arc(x+r,y+h-r,r,q,P);this.lineTo(x,y+r);this.arc(x+r,y+r,r,P,P+q);this.closePath()}
 closePath(){this.d.push(14)}
 fill(rule){this.d.push(rule==='evenodd'?16:15)}
 stroke(){this.d.push(17)}
 clip(){this.d.push(18)}
 fillRect(x,y,w,h){this.d.push(19,x,y,w,h)}
 strokeRect(x,y,w,h){this.d.push(20,x,y,w,h)}
 set fillStyle(c){if(c instanceof Shade)this.d.push(c.kind,...c.at,c.stops.length/2,...c.stops);else this.d.push(21,color(c))}
 set strokeStyle(c){this.d.push(22,color(c))}
 createLinearGradient(...at){return new Shade(23,at)}
 createRadialGradient(...at){return new Shade(24,at)}
 set lineWidth(w){this.d.push(25,w)}
 set lineCap(c){this.d.push(26,c==='round'?1:c==='square'?2:0)}
 set lineJoin(c){this.d.push(27,c==='round'?1:c==='bevel'?2:0)}
 set globalAlpha(a){this.d.push(28,a)}
 setLineDash(l){this.d.push(29,l.length,...l)}
 set font(f){const m=/^(?:(\d+) )?([\d.]+)px/.exec(f);if(!m)throw new Error('unknown font '+f);this.face=[+(m[1]||400),+m[2]];this.d.push(30,...this.face)}
 set filter(f){const m=/^blur\(([\d.eE+-]+)px\)$/.exec(f);if(!m&&f!=='none')throw new Error('unknown filter '+f);this.d.push(36,m?+m[1]:0)}
 set textAlign(a){this.d.push(31,a==='center'?1:a==='right'?2:0)}
 set textBaseline(b){this.d.push(32,b==='middle'?1:0)}
 measureText(t){return{width:global.textWidth(String(t),this.face[0],this.face[1])}}
 fillText(t,x,y){this.d.push(33,this.texts.push(String(t))-1,x,y)}
 strokeText(t,x,y){this.d.push(34,this.texts.push(String(t))-1,x,y)}
 /* Another pad, or this one as it is now, drawn as a picture. The same picture used several times is written down once. */
 drawImage(cv,x,y,w=cv.width,h=cv.height){const pad=cv.getContext('2d');let p=pad.copy;
  if(!p||p.d.length!==pad.d.length||p.w!==cv.width||p.h!==cv.height)p=pad.copy={w:cv.width,h:cv.height,d:Float64Array.from(pad.d),texts:pad.texts.slice(),pages:pad.pages.slice()};
  let i=this.pages.indexOf(p);if(i<0)i=this.pages.push(p)-1;this.d.push(35,i,x,y,w,h)}
}
/* A page of paper: its sizes are whole numbers, like a canvas. */
class Paper{constructor(w,h){this.width=w;this.height=h}get width(){return this.w}set width(v){this.w=Math.trunc(v)}get height(){return this.h}set height(v){this.h=Math.trunc(v)}getContext(){return this.pad||(this.pad=new Pad(this))}}
const blank=(w=300,h=150)=>new Paper(w,h);
const document={createElement:()=>blank()},devicePixelRatio=1;
const sheet=(w,h,paint)=>{const cv=blank(w,h),x=cv.getContext('2d');paint(x,cv);return{w,h,d:Float64Array.from(x.d),texts:x.texts,pages:x.pages}};
/*ENGINE*/
/*ADVISER*/
/*PANELS*/
/*SAYING*/
{ // names of their own, apart from those of the rules
/*SMART*/
/* ---------- what the app can ask for: words and shots go in and out as text ---------- */
const held=new Map; // shots by a name the app gives them, so a moving drawing isn't read again for every picture
const shotOf=t=>typeof t==='string'?JSON.parse(t):t,at=r=>{shape=+r||1.7778},text=JSON.stringify;
const label=s=>`${SIZES[s.from]}, ${moveName(s)}${s.empty?'':', '+(s.actor?thingDoes(s):(s.people>1?'people ':'person ')+told(s,true))}`;
const raft={
 /* Words to shots. “Cut to” always starts a new one. */
 split:t=>text(split(t)),
 clauses:t=>text(clauses(t).map(([a,b])=>t.slice(a,b))),
 gather:(t,cuts)=>text(gather(t,shotOf(cuts))),
 unclear:(t,s)=>openIn(t,s?shotOf(s):undefined).ask,
 /* A list of {text, answer}: the shots of one scene stay in the same place with the same people, until the words say something else. */
 read:(l,r)=>{at(r);return text(shotList(shotOf(l),smartShot).map(s=>text(s)))},
 change:(s,t,a,r)=>{at(r);s=shotOf(s);if(!smartChange(s,t,a?shotOf(a):null))return'';delete s.was;(s.asked=s.asked||[]).push(t);return text(s)},
 /* What the screens say about a shot. The words that aren't drawn take longer to find, so they are asked for on their own. */
 facts:(s,r)=>{at(r);s=shotOf(s);return text({text:s.text||'',seconds:s.dur,saying:cap(saying(s)),label:label(s),asked:s.asked||[],missed:missed(s),guess:s.guesses&&s.guesses.length?`You didn’t say, so I assumed ${assumed(s)}.`:'',ai:s.ai||[]})},
 left:(s,r)=>{at(r);return leftOut(shotOf(s))},
 leftShort:(s,r)=>{at(r);return leftOut(shotOf(s),2)},
 how:(s,r)=>{at(r);return text(howTo(shotOf(s)))},
 /* Drawings. */
 hold:(k,s)=>{if(held.size>80)held.delete(held.keys().next().value);held.set(k,shotOf(s));return true},
 has:k=>held.has(k),
 picture:(k,w,h,u,arrows)=>{const s=held.get(k);shape=w/h;return sheet(w,h,x=>{draw(x,w,h,s,u);if(arrows)marks(x,w,h,s,u)})},
 /* As on paper: at the moment that tells the action best, with the arrow of the camera move. */
 panel:(k,w,h,arrows)=>{const s=held.get(k);shape=w/h;const q=posed(s),u=moment(s,w/h);return sheet(w,h,x=>{draw(x,w,h,q,u);if(arrows)marks(x,w,h,q,u)})},
 /* Panels of the introduction wait at this moment before they move. */
 posedAt:(k,w,h,arrows)=>{const s=held.get(k);shape=w/h;const q=posed(s),u=/pull|zoom out|pan|tilt|rise|lower/.test(s.move)||/ in$/.test(s.action)?moment(s,w/h):0;return sheet(w,h,x=>{draw(x,w,h,q,u);if(arrows)marks(x,w,h,q,u)})},
 /* The first question greets with someone who stands a little left and low, so the hand stays in the picture and the speech bubble fits above. */
 greeting:(k,w,h,u)=>{const s=held.get(k);s.dur=P*1.25;const room=2*Math.max(0,h*.43+28-w/2);shape=w/h;return sheet(w,h,x=>{x.fillStyle='#fff';x.fillRect(0,0,w,h);if(h>=800)x.translate(0,56);draw(x,w-room,h,s,u)})},
 map:(k,w,h,u,r)=>{const s=held.get(k);at(r);const cv=blank(w,h);cv.clientWidth=w;cv.clientHeight=h;drawMap(s,u,cv);const x=cv.getContext('2d');return{w,h,d:Float64Array.from(x.d),texts:x.texts,pages:[]}},
 /* The adviser, only asked when “Shot suggestions” is on. */
 advice:(s,r)=>{at(r);s=shotOf(s);const now=feeling(s),{feel,...plain}=s,first=feels(plain);
  return text({says:analyze(s).map(a=>({name:a.name,say:a.say})),feels:[...first,...FEELS.map(f=>f.name).filter(n=>!first.includes(n))],now:now||'',
   ideas:suggest(s).map(t=>{const next=t.next;next.feel=s.feel===undefined?now:s.feel;next.asked=[...s.asked||[],t.say];return{key:t.key,name:t.name,why:t.why,by:t.by||'',next:text(next)}})})},
 feel:(s,f)=>{s=shotOf(s);s.feel=f||null;return text(s)},
 review:(l,hush,r)=>{at(r);return text(review({shots:shotOf(l).map(shotOf),hush:shotOf(hush)}).slice(0,2).map(o=>({id:o.id,name:o.name,by:o.by||'',why:o.why,doing:o.doing})))},
 solve:(l,hush,id,r)=>{at(r);const p={shots:shotOf(l).map(shotOf),hush:shotOf(hush)},o=review(p).find(o=>o.id===id);if(!o)return'';const old=p.shots.slice();o.run();return text(p.shots.map(s=>({from:old.indexOf(s),plan:text(s)})))}
};
global.raft=raft}
})(globalThis);
