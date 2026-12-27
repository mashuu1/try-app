import sys
f='design/screens.html';s=open(sys.argv[1]+'/fix9/screens.html',encoding='utf-8',newline='').read()
def sub(a,b,n=1):
    global s
    assert s.count(a)==n,(s.count(a),a[:90]);s=s.replace(a,b)
# --- 1. the editor's words, and what the drawing leaves out
sub("let projects=[start(",r"""/* The words of a description that change nothing in the drawing, as short phrases. Each word is taken out in turn: if the shot is read the same without it, and
   the word means nothing on its own either, it isn't drawn. Small words, film words and words for one person never count as left out. */
const SMALL=new Set(('a an the and or then as while with of to in on at for from by into onto over up down out off away back forward backward forwards backwards is are be being been it its it\'s she he they we i you who her his their him them me us my our this that these those there here so but when where until till after before during just very really quite slightly only also again some any each every both same one instead please around across through along past toward towards behind under between near '+
 'camera shot shots scene frame framing framed view lens angle angles take movement move moves moving show shows showing see we\'re make continue continues go goes going keep keeps keeping stay stays staying start starts starting begin begins beginning end ends ending finish finishes left right side second seconds sec secs s face faces eye eyes level bit little '+
 'person man woman girl boy guy lady kid child someone subject character actor actress talent bride groom mother mom father dad son daughter sister brother husband wife friend').split(' ')),
 CHANGES=/^(slower|longer|faster|quicker|shorter|closer|tighter|wider|further|farther|lower|higher|make|more|much|less|no|not|now|be)$/,MANY=/^(two|2|people|persons|men|women|friends|characters|actors|girls|boys|couple)$/,LINKS=/^(and|or|then|but|as|while|when|until|till|so)$/,TAIL=/^(up|down|around|back|away|off|out|over|past)$/,seen=new Map();
function undrawn(text,changing=false){
 const id=changing+text;if(seen.has(id))return seen.get(id);
 const r=read(text),key=t=>{const{sizes,move,dur,angle,side,action,style,people}=read(t);return JSON.stringify([sizes,move,dur,angle,side,action,style,people])},all=key(text),none=key(''),z=r.sizes,
  fin=changing?r:toShot(text),kind=a=>a?.split(' ')[0],beaten=o=>['angle','side','style'].some(k=>o[k]&&fin[k]&&o[k]!==fin[k])||(o.action&&fin.action&&kind(o.action)!==kind(fin.action)), // beaten: “runs, then jumps” draws the running only
  end=!changing&&z.length>1&&z.at(-1)!==z[0]&&!changesSize(fin.move); // a pan “from wide to close-up” stays wide
 const words=[...text.matchAll(/[\p{L}\p{N}][\p{L}\p{N}'’-]*/gu)].map(m=>{const w=m[0].toLowerCase().replace(/’/g,"'"),a=m.index,b=a+m[0].length,own=read(w),rest=text.slice(0,a)+text.slice(b);
  return{a,b,w,big:/^\p{Lu}/u.test(m[0]),drawn:!own.cannot&&!beaten(own)&&!SMALL.has(w)&&(key(rest)!==all||key(w)!==none),last:end&&read(rest).sizes.at(-1)!==z.at(-1),small:SMALL.has(w)||(changing&&CHANGES.test(w))||(MANY.test(w)&&r.people===2)}});
 words.forEach((x,i)=>{const slow=x.w==='motion'&&words[i-1]?.w==='slow';if(x.last)x.drawn=false;if(slow){words[i-1].drawn=false;words[i-1].lost=true}x.lost=slow||x.last||(!x.drawn&&!x.small);if(x.lost&&x.big&&words[i+1]?.drawn&&/^(walk|run|jog|sprint|sit|wave|waving|turn|jump|stand|enter|leave|exit|approach)/.test(words[i+1].w)&&!read(x.w).cannot)x.lost=false}); // "Maria walks in" is a name.
 const out=[];let from=null,to=0;
 words.forEach((x,i)=>{const apart=i&&/[.,;:!?\n]/.test(text.slice(words[i-1].b,x.a));if(from!==null&&(apart||x.drawn||LINKS.test(x.w))){out.push(text.slice(from,to));from=null}if(x.lost){if(from===null)from=x.a;const n=words[i+1];to=n&&TAIL.test(n.w)&&/^\s+$/.test(text.slice(x.b,n.a))?n.b:x.b}});
 if(from!==null)out.push(text.slice(from,to));
 seen.set(id,out);return out}
/* A shot has one camera move, the first one. These are the others. “Pan left, then pan right” counts as two, “orbit around her” as one. */
function otherMoves(text){
 const all=[];for(const part of text.split(/[,.;:!?\n]|\b(?:then|and|while|as|before|after)\b/i))for(let t=part,r;(r=read(t)).move;t=t.slice(Math.max(0,r.moveAt-1)).replace(/^\W*[\w-]+/,''))if(r.move!=='static'||!all.length)all.push([r.move,/\b(left|right)\b/i.test(part)]);
 const kin=m=>m.replace(/ (left|right)$/,''),[first]=all;
 return[...new Set(all.slice(1).filter(([m,side])=>kin(m)!==kin(first[0])||(side&&first[1]&&m!==first[0])).map(x=>x[0]))]}
/* One sentence for the editor. What a later change put right isn't left out any more. */
function leftOut(s,most=99){
 const kind=a=>a?.split(' ')[0],fixed=t=>{const q=read(t);return['angle','side','style','move'].some(k=>q[k]&&q[k]===s[k])||(q.action&&kind(q.action)===kind(s.action))||(q.sizes.length&&q.sizes.at(-1)===s.to)};
 const asked=s.asked||[],moves=[s.text,...asked].flatMap(otherMoves).filter(m=>m!==s.move),l=[...undrawn(s.text),...asked.flatMap(t=>undrawn(t,true))].filter(t=>!asked.length||!fixed(t)).concat(moves),more=l.length-most;
 return l.length?`Not drawn yet: ${l.slice(0,most).map(t=>`“${esc(t)}”`).join(', ')}${more>0?` and ${more} more`:''}.${moves.length&&most===99?' A shot has one camera move. Say “cut to” before the next one.':''}`:''}
let projects=[start(""")
sub("""${esc(cap(changesSize(s.move)?`${SIZES[s.from]} to ${SIZES[s.to]}, ${s.move}`:`${SIZES[s.from]}, ${s.move}`))}</p></button>`);b.prepend(panel(s))""","""${esc(cap(s.text))}</p></button>`);b.prepend(panel(s))""")
sub("""${s.cannot?`<p>Can’t draw “${esc(s.cannot)}” yet</p>`:''}</div>`);c.prepend""","""</div>`);c.prepend""")
sub("const lost=list.map(missed);h.textContent=!list.length?'':lost.every(x=>x.includes('any film'))?","const odd=list.map(missed),lost=list.map((s,i)=>[leftOut(s),odd[i]].filter(Boolean).join(' '));h.textContent=!list.length?'':odd.every(x=>x.includes('any film'))?")
sub("""if(s.cannot)add(el,`<p class="note">The drawing can’t show “${esc(s.cannot)}” yet.</p>`);""","")
sub(" const ask=()=>{const f=add(el,"," const gone=leftOut(s);add(el,`<div class=\"words\"><q>${esc(cap(s.text))}</q>${s.asked?`<p>Changed: ${esc(s.asked.join(', '))}</p>`:''}${gone?`<p class=\"note\">${gone}</p>`:''}</div>`);\n const ask=()=>{add(el,'<h2>Change this shot</h2>');const f=add(el,")
sub("if(change(s,t)){u=0;","if(change(s,t)){(s.asked??=[]).push(t);u=0;")
sub("guide();add(el,'<h2>Change this shot</h2>');ask()","guide();ask()")
sub("lost=list.map(missed).find(Boolean);p.shots.push(...list);","lost=[...list.map(s=>leftOut(s,2)),...list.map(missed)].find(Boolean);p.shots.push(...list);const was=p.example;delete p.example;")
sub("p.shots=p.shots.filter(s=>!list.includes(s));","p.shots=p.shots.filter(s=>!list.includes(s));if(was)p.example=was;")
sub(".panel{align-self:start;width:100%}",""".panel{align-self:start;width:100%}
button.panel p{display:-webkit-box;-webkit-line-clamp:4;-webkit-box-orient:vertical;overflow:hidden;overflow-wrap:anywhere;margin-top:1px}
.words{margin:14px 0 0}.words q{display:block;quotes:none;font-family:"Allo Oblique",Allo,sans-serif;font-weight:400;font-size:20px;line-height:1.32;overflow-wrap:anywhere}.words p{margin:6px 0 0;overflow-wrap:anywhere}
.more span{display:grid;place-items:center;border-radius:4px;background:var(--fill)}.more span svg{width:30px;height:30px}.more strong{display:block;margin-top:9px;font-size:16px;font-weight:600}
.example{display:inline-block;vertical-align:2px;margin-left:9px;padding:3px 10px;border-radius:12px;background:var(--fill);color:var(--mute);font-size:14px;font-weight:600}""")
# --- 2. the new project field belongs to the Projects page
sub("classList.toggle('settings',tab==='settings')","classList.toggle('plain',tab!=='projects')")
sub(".settings #new{opacity:0",".plain #new{opacity:0");sub(".settings #screen{padding-bottom:108px}",".plain #screen{padding-bottom:116px}.plain #toast{bottom:112px}")
sub("(in SwiftUI: tabViewBottomAccessory with a TextField)","(in SwiftUI: tabViewBottomAccessory with a TextField, enabled only while Projects is showing)")
# --- 3 and 4. a box that adds a shot, and a way back to the projects
sub("""add(el,`<div class="head"><h1>${esc(p.name)}</h1><button class="round" aria-label="Delete this storyboard">${ICONS.trash}</button></div>`).lastChild;b.onclick=()=>remove(open,b)}""","""top().lastChild;b.onclick=()=>remove(open,b);add(el,`<h1 class="name">${esc(p.name)}</h1>`)}""")
sub(" const p=project();if(!p||!p.shots.length){"," const p=project(),top=(more='')=>{const h=add(el,`<div class=\"head\"><button class=\"round\" aria-label=\"Back to projects\">${ICONS.back}</button><i></i>${more}<button class=\"round\" aria-label=\"Delete this storyboard\">${ICONS.trash}</button></div>`);h.firstChild.onclick=()=>go('projects');return h};if(!p||!p.shots.length){")
sub(""" const[,bin,send]=add(el,`<div class="head"><h1>${esc(p.name)}</h1><button class="round" aria-label="Delete this storyboard">${ICONS.trash}</button><button class="round" aria-label="Send to videographer">${ICONS.send}</button></div>`).children;""",""" const[,,send,bin]=top(`<button class="round" aria-label="Send to videographer">${ICONS.send}</button>`).children;add(el,`<h1 class="name">${esc(p.name)}</h1>`);""")
sub("()=>watch(i),()=>removeShot(i,b))})}","()=>watch(i),()=>removeShot(i,b))});\n add(g,`<button class=\"panel more\"><span style=\"aspect-ratio:${p.shape}\">${ICONS.plus}</span><strong>Add a shot</strong></button>`).onclick=()=>go('describe')}")
sub(".head h1{flex:1;min-width:0}",".head h1,.head i{flex:1;min-width:0}.name{margin:0 0 18px}")
# --- the small ones
sub('gap:12px;padding:14px 4px 16px 6px}','gap:12px;padding:13px 4px 13px 6px}')
sub("""<p class="mute small">Say or type “cut to” to start the next shot.</p>""","""<p class="mute small">Tap to speak. Say or type “cut to” to start the next shot.</p>""")
sub("pick(board,'New projects',","pick(board,'Video shape',");sub("['0.5625','Vertical','tall']],v=>{S.shape=v})","['0.5625','Vertical','tall']],v=>{if(v!==S.shape&&projects.length)toast(`Your next projects will be ${+v<1?'vertical':'horizontal'}.`);S.shape=v})")
sub("({name,shape,shots:split(text).map(toShot)})","({name,shape,example:true,shots:split(text).map(toShot)})")
sub("""<strong>${esc(p.name)}</strong><p class="mute small">${p.shots.length?""","""<strong>${esc(p.name)}</strong>${p.example?'<span class="example">Example</span>':''}<p class="mute small">${p.shots.length?""")
sub("project().shots.push(...list);draft='';go('storyboard')","project().shots.push(...list);delete project().example;draft='';go('storyboard')")
sub("accent-color:var(--acc);height:32px}","accent-color:var(--acc);height:48px}")
open(f,'w',encoding='utf-8',newline='').write(s)
