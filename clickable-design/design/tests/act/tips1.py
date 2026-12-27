p='design/screens.html';s=open(p,encoding='utf-8',newline='').read()
def sub(a,b,n=1):
    global s
    assert s.count(a)==n,(s.count(a),a[:170]);s=s.replace(a,b)
sub("/*ENGINE*/","/*ENGINE*/\n/*ADVISER*/")
sub("arrows:true,shape","arrows:true,tips:false,shape")
# the switch in Settings
i=s.index(" const sw=add(board,");j=s.index("\n",s.index(" sw.onclick=",i))
s=s[:i]+""" /* One row with a switch (in SwiftUI: a Toggle). */
 const flip=(g,title,icon,key,color)=>{const b=add(g,`<div class="opt still">${ICONS[icon]}<span id="${key}L">${title}</span><button class="switch" role="switch" aria-checked="${S[key]}" aria-labelledby="${key}L"></button></div>`),w=b.lastChild;if(color)b.firstChild.style.color=color;
  w.onclick=()=>{S[key]=!S[key];keep();w.setAttribute('aria-checked',S[key])}};
 flip(board,'Camera arrows','arrow','arrows','var(--acc)');flip(board,'Shot suggestions','bulb','tips');"""+s[j:]
# the shot page
sub(" if(S.role==='film'){guide();ask()}else{ask();guide()}",""" const tips=()=>{if(S.tips)Advice(el,s)};
 if(S.role==='film'){guide();ask();tips()}else{tips();ask();guide()}""")
sub("function frame(){const v=$('live')","""/* Shown only when the person switched on “Shot suggestions”. It explains the shot, and each idea is drawn before it is used. */
function Advice(el,s){
 const again=()=>{const y=$('screen').scrollTop;show();$('screen').scrollTop=y};
 add(el,'<h2>What this shot says</h2>');const ul=add(el,'<ul class="list says"></ul>');analyze(s).forEach(a=>add(ul,`<li><strong>${esc(a.name)}</strong><span>${esc(a.say)}</span></li>`));
 add(el,'<h2>What should we feel?</h2>');const now=feeling(s),{feel,...plain}=s,first=feels(plain),names=[...first,...FEELS.map(f=>f.name).filter(n=>!first.includes(n))],row=add(el,'<div class="feels" role="group" aria-label="What should we feel?"></div>');
 names.forEach(n=>add(row,`<button aria-pressed="${n===now}">${n}</button>`).onclick=()=>{const x=row.scrollLeft;s.feel=n===now?null:n;again();document.querySelector('.feels').scrollLeft=x});
 const list=suggest(s);if(!list.length&&!s.was){if(now)add(el,'<p class="mute small tipnote">This shot already says it.</p>');return}
 const g=add(el,'<div class="group tips"></div>');
 if(s.was){const b=add(g,`<button class="tip undo">${ICONS.replay}<span><strong>Undo “${esc(s.was.say)}”</strong></span></button>`);b.onclick=()=>{pause();project().shots[shot]=s.was.shot;u=0;again()}}
 list.forEach(t=>{const b=add(g,`<button class="tip" aria-label="${esc(t.name)}. ${esc(t.why)}"><span><strong>${esc(t.name)}</strong><em>${esc(t.why)}</em></span>${ICONS.plus}</button>`);b.prepend(panel(t.next,150));
  b.onclick=()=>{const{was,...old}=s,next=t.next;next.feel=s.feel===undefined?now:s.feel;next.asked=[...s.asked||[],t.say];next.was={say:t.name,shot:old};project().shots[shot]=next;u=0;playing=false;show();if(!calm.matches)play(false)}})}
/* The same for the whole storyboard: at most two notes, each with one button that solves it. */
function Review(el,p){const list=review(p).slice(0,2);if(!list.length)return;add(el,'<h2>Suggestions</h2>');
 list.forEach(o=>{const c=add(el,`<div class="advice"><div><strong>${esc(o.name)}</strong><button class="round" aria-label="Hide this suggestion">${ICONS.close}</button></div><p>${esc(o.why)}</p><button class="wide">${esc(o.doing)}</button></div>`),[hide,go]=c.querySelectorAll('button');
  const after=()=>{const y=$('screen').scrollTop;show();$('screen').scrollTop=y};hide.onclick=()=>{(p.hush??=[]).push(o.id);after()};go.onclick=()=>{o.run();after();toast(o.doing.replace(/^(Add|Make|Turn|Hold|Push|Shorten)/,w=>({Add:'Added',Make:'Made',Turn:'Turned',Hold:'Held',Push:'Pushing',Shorten:'Shortened'})[w])+'.')}})}
function frame(){const v=$('live')""")
sub("<strong>Add a shot</strong></button>`).onclick=()=>go('describe')}","<strong>Add a shot</strong></button>`).onclick=()=>go('describe');\n if(S.tips)Review(el,p)}")
# looks
sub("textarea{display:block;","""/* The adviser. */
.says li{display:flex;flex-direction:column;gap:2px;font-size:16px;line-height:1.35}.says strong{font-size:18px}.says span{color:var(--mute)}
.feels{display:flex;gap:8px;overflow-x:auto;scrollbar-width:none;margin:0 -20px;padding:0 20px}.feels::-webkit-scrollbar{display:none}
.feels button{flex:none;min-height:44px;padding:0 18px;border-radius:22px;background:var(--card);font-size:17px;font-weight:600}.feels [aria-pressed=true]{background:var(--ink);color:var(--bg)}
.tips{margin-top:14px}.tip{display:flex;align-items:center;gap:14px;width:100%;padding:12px 16px 12px 12px;text-align:left;border-top:1px solid var(--line)}.tip:first-child{border:0}
.tip canvas{width:112px;height:auto;max-height:112px;object-fit:contain;border-radius:12px;flex:none}.tip span{flex:1;min-width:0}.tip strong{display:block;font-size:18px;line-height:1.2}.tip em{display:block;font-style:normal;font-size:15px;line-height:1.35;color:var(--mute);margin-top:3px}
.tip svg{flex:none}.undo{padding:14px 16px 14px 18px}.tipnote{margin:14px 18px 0}
.advice{background:var(--card);border-radius:28px;padding:10px 18px 18px;margin-top:12px}.advice div{display:flex;align-items:center;justify-content:space-between;gap:10px;font-size:18px}.advice .round{background:none;margin-right:-12px}.advice p{margin:0 0 14px;color:var(--mute);font-size:16px;line-height:1.4}
textarea{display:block;""")
open(p,'w',encoding='utf-8',newline='').write(s)
p='design/build.py';s=open(p,encoding='utf-8').read()
b=" 'trash':'";assert s.count(b)==1
s=s.replace(b," 'close':'<path d=\"M5.400 7.800 7.800 5.400 12 9.600l4.200-4.200 2.400 2.400-4.200 4.200 4.200 4.200-2.400 2.400-4.200-4.200-4.200 4.200-2.400-2.400L9.600 12Z\"/>',\n"+b)
open(p,'w',encoding='utf-8',newline='\n').write(s)
