/* ---------- Apple Intelligence: only for words the rules don't know ----------
   The rules read first. For what they had to assume, Apple Intelligence may name a film term, but it has to quote the words behind it, and
   those must really be in the text and not be drawn already. The terms are then read along with the text, so everything is drawn by the same rules. */
const plainWords=t=>(t.toLowerCase().replace(/’/g,"'").match(/[\p{L}\p{N}][\p{L}\p{N}']*/gu)||[]),
 /* What a word can be about. “Push in” says nothing about the angle, so it can't be the reason for one. */
 TOPICS=Object.fromEntries(Object.entries({
  move:"push pushes pushing pull pulls pulling zoom zooms zooming dolly track tracks tracking pan pans panning tilt tilts tilting slide slides sliding truck slider orbit orbits orbiting circle circles arc crane jib boom steadicam gimbal follow follows following static locked tripod in out up down back away off around across alongside left right",
  speed:"slow slowly fast quick quickly whip sec secs second seconds",feel:"handheld shaky smooth steady steadicam gimbal",
  framing:"extreme wide long full body medium waist close closeup close-up ups face faces eyes establishing cu ecu",
  angle:"low high overhead eye level above below bird's top down",side:"behind over shoulder profile front alongside",
  action:"walk walks walking run runs running sit sits sitting stand stands standing turn turns turning wave waves waving jump jumps jumping",
  people:"two three four five six seven eight nine ten both they them their we us couple bride groom friends family group people men women kids children together everyone alone only just single nobody without",
  nothing:"a an the and or but of to into on at as is are be it its this that for then so just now also too her him his she he they them their we us our you i one two three four five six seven eight nine ten camera shot shots film filmed scene view angle from start starts end ends person people man woman couple make instead please more less bit little"
 }).map(([k,l])=>[k,new Set(l.split(' '))])),
 FRAMES=['extreme wide','wide','full body','medium','close-up','extreme close-up'],
 MOVES={static:'static','push in':'push in','pull out':'pull out','zoom in':'zoom in','zoom out':'zoom out','pan left':'pan left','pan right':'pan right','tilt up':'tilt up','tilt down':'tilt down','slide left':'slide left','slide right':'slide right','orbit left':'orbit left','orbit right':'orbit right',follow:'the camera follows',rise:'crane up',lower:'crane down'},
 ANGLES={'eye level':'eye level',low:'low angle',high:'high angle',overhead:'overhead shot'},SIDES={front:'from the front',behind:'from behind','left side':'from the left','right side':'from the right','over the shoulder':'over the shoulder'},
 COUNT=['','','two','three','four','five','six','seven','eight','nine','ten'];
const letters=q=>String(q||'').replace(/^[^\p{L}\p{N}]+|[^\p{L}\p{N}]+$/gu,'');
/* Changes made of these words are always clear. */
const SIMPLE=new Set('a an and the it make but bit little much more please camera shot angle from at to slower faster quicker longer shorter closer tighter wider further farther lower higher handheld smooth static second seconds one two three four five six seven eight nine ten'.split(' '));
const LESS=/\b(?:less|not|no longer|no more|without)\b[^,.;]*?\b(?:shak\w*|handheld|hand-held|wobbl\w*|jitter\w*)/i;
/* What is still open after the rules have read the text: nobody needs to wait for Apple Intelligence if every word is drawn. */
function openIn(words,was){
 const q=read(words),lost=undrawn(words,!!was),g=was?[]:toShot(words).guesses,film=!!q.film||!!q.dutch||!!q.pov||!!q.whip||!!q.rack||!!q.over||!!q.split;
 const o=was?{move:q.move==null,size:!q.sizes.length,angle:!q.angle,side:!q.side,time:!q.dur,style:!q.style}:{move:!film&&(g.includes(STILL)||g.includes(ALONG)),size:g.some(x=>x.startsWith('it starts as'))&&!q.set.part,angle:!q.angle&&!q.pov,side:!q.side&&!q.pov,time:!q.dur&&!q.film,style:!q.style};
 if(!was&&q.move==='static'&&/\bstill \w+ing\b/i.test(words))o.move=true; // “she is still walking” says nothing about the camera
 if(was&&LESS.test(words))o.style=true;
 o.act=!q.doing.steps.length&&!q.action&&!q.set.actor&&!q.empty&&!was?.actor;o.people=!q.people&&(was?!was.actor&&!was.empty:!q.doing.cast.length&&!q.set.actor&&!q.empty);
 // A word is left open if it isn't drawn and could still say something: “around” does, unless the camera move is already clear.
 const free={move:o.move,speed:o.time,feel:o.style,framing:o.size,angle:o.angle,side:o.side,action:o.act,people:o.people},about=w=>Object.keys(free).filter(k=>TOPICS[k].has(w));
 const ask=!(was&&plainWords(words).every(w=>SIMPLE.has(w)||/^\d+$/.test(w)))&&(!!was&&LESS.test(words)||plainWords(words).some(w=>{const l=about(w);return!lost.drawn.has(w)&&!/^\d+$/.test(w)&&(l.length?l.some(k=>free[k]):!TOPICS.nothing.has(w))}));
 return{q,lost,open:o,ask:ask&&Object.values(o).some(Boolean)}}
function understand(words,a,was){
 const{q,open,ask}=openIn(words,was);if(!ask)return{before:'',after:'',notes:[],known:[]};
 const drawn=undrawn(words,!!was).drawn,all=new Set(plainWords(words)),low=' '+words.toLowerCase().replace(/’/g,"'")+' ',before=[],after=[],notes=[],known=[];
 const stated=(quote,topic)=>{const l=plainWords(quote||'');return l.length>0&&l.filter(w=>all.has(w)).length*3>=l.length*2&&l.some(w=>TOPICS[topic].has(w)||!/^\d+$/.test(w)&&!drawn.has(w)&&!Object.values(TOPICS).some(s=>s.has(w)))};
 const where=quote=>low.indexOf(letters(quote).toLowerCase().replace(/’/g,"'"));
 const note=(what,quote)=>{const s=letters(quote);known.push(s);notes.push(s.length<=45&&where(quote)>=0?`${what} (“${s}”)`:what)};
 const relative=/\b(?:closer|tighter|wider|further|farther|lower|higher|slower|longer|faster|quicker|shorter)\b/.test(low)&&!!was; // these are worked out from the shot as it is now
 const move=MOVES[a.move]&&open.move&&!relative&&stated(a.moveWords,'move')?a.move:'';
 const z=q.sizes,fits=!z.length||z[0]===z.at(-1)||changesSize(move)&&/in$/.test(move)===z.at(-1)>z[0];
 const sizes=()=>{ // a framing in film terms stays where the editor put it, so only the other end can be added
  if(relative||!stated(a.framingWords,'framing'))return;const from=FRAMES.indexOf(a.start),to=FRAMES.indexOf(a.end),m=move||q.move||'',grow=changesSize(m),inward=/in$/.test(m);
  const changes=/\b(?:start|begin|open|end|finish)(?:s|es|ing|ning)?\b|\b(?:then|until|till)\b|\bfrom\b.*\bto\b/.test(low);
  if(z.length>1||z.length&&!grow&&!(from>=0&&to>=0&&from!==to&&changes&&(from===z[0]||to===z[0])))return;const own=z.length?z[0]:-1;
  if(own>=0){const s=was||toShot(words),last=/\b(?:end|finish)\w*|\b(?:until|till)\b/.exec(low),end=s.to===own&&s.from!==own||!!last&&!/\b(?:face|eyes?|close|medium|wide|full|body|waist)\b/.test(low.slice(0,last.index)),o=end?from:to;if(o<0||o===own||grow&&(o>own)!==(end?!inward:inward))return;(end?before:after).push(FRAMES[o]+' shot');note(`${FRAMES[end?o:own]} to ${FRAMES[end?own:o]}`,a.framingWords);return}
  if(from>=0&&to>=0&&from!==to&&(grow?inward===to>from:changes)){before.push(`from a ${FRAMES[from]} shot to a ${FRAMES[to]} shot`);note(`${FRAMES[from]} to ${FRAMES[to]}`,a.framingWords);return}
  const one=from>=0?from:to;if(one<0)return;note(FRAMES[one],a.framingWords);
  if(grow&&(from>=0&&to<0||from<0&&to<0))before.push(`starting ${FRAMES[one]}`);else if(grow&&from<0)after.push(`to a ${FRAMES[one]} shot`);else before.push(FRAMES[one]+' shot')};
 if(move&&fits){note(move,a.moveWords)}
 sizes();if(move&&fits)(after.length?after.unshift(MOVES[move]):after.push(MOVES[move]));
 if(open.angle&&!relative&&ANGLES[a.angle]&&stated(a.angleWords,'angle')){after.push(ANGLES[a.angle]);note(/^(low|high)$/.test(a.angle)?a.angle+' angle':a.angle,a.angleWords)}
 if(open.side&&SIDES[a.side]&&stated(a.sideWords,'side')){after.push(SIDES[a.side]);note(a.side==='over the shoulder'?a.side:a.side==='behind'?'from behind':`from the ${a.side}`,a.sideWords)}
 if(open.act&&a.action&&!/^(?:not stated|something else|stands)$/.test(a.action)&&stated(a.actionWords,'action')){after.push('she '+a.action);note(a.action,a.actionWords)}
 if(open.people&&a.people>1&&a.people!==was?.people&&stated(a.peopleWords,'people')){after.push(`${COUNT[a.people]||'ten'} people`);note(`${a.people} people`,a.peopleWords)}
 if(open.style&&/^(?:smooth|handheld)$/.test(a.feel||'')&&stated(a.feelWords,'feel')){after.push(a.feel);note(a.feel,a.feelWords)}
 if(open.time&&!relative){if(a.seconds>0&&/\b(?:secs?|seconds?|minutes?|moments?|beats?)\b/.test(low)){after.push(`${Math.min(30,a.seconds)} seconds`);notes.push(a.seconds===1?'1 second':`${Math.min(30,a.seconds)} seconds`)}
  else if(/^(?:slow|fast)$/.test(a.speed||'')&&stated(a.speedWords,'speed')){after.push(was?a.speed==='slow'?'slower':'faster':a.speed==='slow'?'slowly':'quickly');note(a.speed,a.speedWords)}}
 return{before:before.join(', '),after:after.join(', '),notes,known,move:move&&fits}}
const joined=(words,u)=>[u.before,(/smooth/.test(u.after)?words.replace(LESS,''):u.move?words.replace(/\bstill (?=\w+ing\b)/gi,''):words).trim().replace(/[\s,.;:]+$/,''),u.after].filter(Boolean).join(', ');
/* A sentence with the answer of Apple Intelligence, if there is one. The shot keeps the editor's own words. */
function smartShot({text:t,answer}){
 if(!answer)return toShot(t);const u=understand(t,answer);if(!u.notes.length)return toShot(t);
 const s=toShot(joined(t,u));s.text=t;s.known=u.known;s.ai=u.notes;return s}
function smartChange(s,t,answer){
 const u=answer?understand(t,answer,s):{notes:[],before:'',after:''};if(!change(s,u.notes.length?joined(t,u):t))return false;
 delete s.ai;if(u.notes.length){s.known=[...s.known||[],...u.known];s.ai=u.notes}return true}
/* ---------- which parts of a scene are shots of their own ---------- */
/* Sentences, and parts that start with “then” or “next”. */
function clauses(t){
 const joins=/(?<=[.!?;])(?<!\b(?:mr|mrs|ms|dr|st)\.)\s+|(?<!\band),?\s+(?=(?:and )?(?:then|after that|finally)\b)|,\s+(?=(?:and )?next\b(?! to\b))/gi,l=[];let at=0;
 for(const m of t.matchAll(joins)){l.push([at,m.index]);at=m.index+m[0].length}l.push([at,t.length]);return l.filter(([a,b])=>/\p{L}/u.test(t.slice(a,b)))}
function newShot(now,last,model){
 const a=read(now),b=read(last),lead=now.replace(/^\W*(?:(?:and|then|next|finally|after that|now)\W+)*/i,'').split(/[,.;:!?]/)[0],q=read(lead),size=q.sizes.length>0&&/^(?:an? |the )?(?:(?:slow|static|handheld|low|high|tight|big|super|very|extreme|medium|full) ?(?:angle )?)*(?:wide|close|medium|full|long|extreme|establishing|insert|cu\b|ecu\b|ws\b)/i.test(lead),angle=!!q.angle&&/^(?:an? |the )?(?:low|high|overhead|bird|top|from (?:above|below))/i.test(lead);
 if(/^\W*(?:(?:and|then|finally)\W+)*(?:end|ends|ending|finish|finishes) (?:on|with|in|at)\b/i.test(now))return false; // “End on her eyes” finishes the shot before it
 if(/[.!?;]\s*$/.test(last)&&(size&&b.sizes.length>0||angle&&!!b.angle))return true; // nobody states the framing twice for one shot
 if(plainWords(now).length<3)return false; // “Handheld.” belongs to the shot before it
 if(a.move&&a.move!=='static'&&!b.move&&!size&&!angle)return false; // “Start wide, then slowly push in.”
 return model}
function gather(t,cuts){
 const l=clauses(t),out=[];l.forEach(([a,b],i)=>{const last=out.at(-1);if(last&&!newShot(t.slice(a,b),t.slice(...last),cuts.includes(i)))last[1]=b;else out.push([a,b])});return out.map(([a,b])=>t.slice(a,b))}
