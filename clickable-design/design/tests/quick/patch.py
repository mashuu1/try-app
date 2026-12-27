import sys
f='design/screens.html';s=open(sys.argv[1]+'/quick/screens.html',encoding='utf-8',newline='').read()
def sub(a,b):
    global s
    assert s.count(a)==1,(s.count(a),a[:80]);s=s.replace(a,b)
sub("/* ---------- first run ---------- */\n#intro{",r"""/* ---------- quick add ---------- */
/* The Action button on the edge of the iPhone runs "Add Shot" without opening the app. The Dynamic Island listens (in SwiftUI: a Live Activity,
   at most 408 by 160), then a card shows the drawing (a result snippet: its own content at most 400 high, and the iPhone adds Done). */
#phone,#edge{grid-area:1/1}
#edge{position:relative;width:440px;height:956px;pointer-events:none}
#edge i{position:absolute;width:9px;border-radius:3px;background:#555}
#action{position:absolute;left:-60px;top:152px;width:52px;height:76px;pointer-events:auto}
#action::after{content:"";position:absolute;right:-8px;top:18px;width:14px;height:40px;border-radius:3px;background:#555;transition:transform .12s,background .15s}
#action:hover::after{background:#8a8a86}#action:active::after,#action.down::after{transform:translateX(4px)}
#edge p{position:absolute;right:calc(100% + 34px);top:158px;width:168px;text-align:right;font-size:15px;color:var(--mute)}#edge p b{display:block;font-size:18px;font-weight:700;color:var(--ink);margin-bottom:4px}
#edge.tight p{display:none}
#island{position:absolute;z-index:12;left:50%;top:14px;width:124px;height:36px;margin-left:-62px;border-radius:20px;background:#000;color:#fff;overflow:hidden;visibility:hidden;transition:width .42s cubic-bezier(.3,1.25,.5,1),height .42s cubic-bezier(.3,1.25,.5,1),margin .42s cubic-bezier(.3,1.25,.5,1),top .42s,border-radius .42s,visibility 0s .42s}
#island.on{top:11px;width:408px;height:148px;margin-left:-204px;border-radius:44px;visibility:visible;transition-delay:0s}
#island>*{opacity:0;filter:blur(8px);transition:opacity .16s,filter .16s}#island.on>*{opacity:1;filter:none;transition:opacity .3s .14s,filter .3s .14s}
#island .mark{position:absolute;left:24px;top:12px}#island .mark svg{width:30px;height:30px;border-radius:8px}
#island .hum{position:absolute;right:24px;top:12px;height:30px;display:flex;align-items:center;gap:4px}
#island .hum b{width:4px;height:26px;border-radius:2px;background:var(--acc);transform:scaleY(.2)}
#island.on .hum b{animation:hum .7s ease-in-out infinite alternate}#island .hum b:nth-child(2){animation-delay:-.45s}#island .hum b:nth-child(3){animation-delay:-.2s}#island .hum b:nth-child(4){animation-delay:-.6s}#island .hum b:nth-child(5){animation-delay:-.33s}
@keyframes hum{to{transform:none}}
#island .hears{position:absolute;left:24px;right:20px;bottom:18px;height:62px;display:flex;align-items:center;gap:14px}
#island p{flex:1;font-family:"Allo Oblique",Allo,sans-serif;font-weight:400;font-size:21px;line-height:1.25;max-height:54px;overflow:hidden;display:flex;flex-direction:column;justify-content:flex-end}#island p.wait{color:#a8a8a3}
#island input{position:absolute;width:1px;height:1px;opacity:0;pointer-events:none}
#island .round:focus-visible{outline-color:#fff}
#card{position:absolute;z-index:12;left:16px;right:16px;top:60px;padding:16px;border-radius:44px;background:var(--glass);color:var(--ink);backdrop-filter:blur(30px) saturate(1.5);-webkit-backdrop-filter:blur(30px) saturate(1.5);box-shadow:0 0 0 .5px var(--line),0 18px 50px rgba(0,0,0,.28);transform-origin:50% -20px;transition:opacity .3s,filter .3s,transform .42s cubic-bezier(.3,1.2,.5,1),visibility 0s .42s;opacity:0;filter:blur(10px);transform:translateY(-34px) scale(.86);visibility:hidden}
#card.on{opacity:1;filter:none;transform:none;visibility:visible;transition-delay:0s}
#card .see{position:relative;display:block;width:100%;border-radius:28px;overflow:hidden;background:#fff;box-shadow:0 0 0 .5px var(--line)}
#card .see canvas{position:absolute;inset:0;width:100%;height:100%}
#card .said2{display:flex;align-items:center;gap:12px;padding:14px 4px 16px 6px}#card .said2>span{flex:1;min-width:0}
#card q{display:block;quotes:none;font-family:"Allo Oblique",Allo,sans-serif;font-weight:400;font-size:18px;line-height:1.28;overflow-wrap:anywhere;display:-webkit-box;-webkit-line-clamp:3;-webkit-box-orient:vertical;overflow:hidden}
#card .kept{display:flex;align-items:center;gap:5px;margin-top:5px;font-size:15px;color:var(--mute)}#card .kept svg{width:17px;height:17px;flex:none}
#card .undo{flex:none;min-height:44px;padding:0 18px;border-radius:22px;background:var(--fill);font-weight:600}
#card .note{margin:6px 0 0}
#card.tall .hold{display:flex;align-items:center;gap:16px;margin-bottom:16px}#card.tall .see{flex:none;width:174px}#card.tall .said2{flex:1;min-width:0;flex-direction:column;align-items:flex-start;gap:16px;padding:0}#card.tall .said2>span{flex:none;width:100%}#card.tall q{-webkit-line-clamp:6}
@media(prefers-reduced-motion:reduce){#island,#card,#island>*{transition-duration:.01s!important}#island.on .hum b{animation:none;transform:scaleY(.6)}}
@media(max-width:500px) and (pointer:coarse){#edge,.edgeonly{display:none}}
/* ---------- first run ---------- */
#intro{""")
sub('<body>\n<div id="phone">','''<body>
<div id="edge"><i style="left:-19px;top:262px;height:66px"></i><i style="left:-19px;top:344px;height:66px"></i><i style="right:-19px;top:286px;height:106px"></i><button id="action" aria-label="Press the Action button to add a shot"></button><p><b>Action button</b>Press it for a quick shot. This design plays an example voice. To use your own words, type them and press Enter.</p></div>
<div id="phone">''')
sub(''' <section id="home" aria-label="iPhone Home Screen"></section>''',''' <section id="home" aria-label="iPhone Home Screen"></section>
 <section id="island" aria-label="D.Raft is listening"><span class="mark"></span><span class="hum" aria-hidden="true"><b></b><b></b><b></b><b></b><b></b></span><div class="hears"><p role="status"></p><button class="round live" aria-label="Stop listening"></button></div><input aria-label="Describe the shot" autocomplete="off" tabindex="-1"></section>
 <section id="card" aria-label="Shot saved"></section>''')
sub("<p>Tap D.Raft to open it</p>","<p>Tap D.Raft to open it<span class=\"edgeonly\">,<br>or press the Action button on the left edge</span></p>")
sub("function reel(cv,shots,{type,loop}={}){","function reel(cv,shots,{type,loop,plain}={}){")
sub("at(s,loop?.1:still(s),!loop);","at(s,loop?.1:still(s),!loop&&!plain);");sub("else if(t<panel)at(s,still(s),true);","else if(t<panel)at(s,still(s),!plain);")
sub("/* ---------- voice ---------- */",r"""/* ---------- quick add ---------- */
const VOICE=['Start wide, push in to her face','Follow him from behind as he runs','Low angle, orbit around the couple'];let spoken=0,hearing=null,endCard=()=>{};
const island=$('island'),card=$('card'),heard=island.querySelector('p'),own=island.querySelector('input');island.querySelector('.mark').innerHTML=APPICON;island.querySelector('button').innerHTML=ICONS.stop;
function addShot(){ // One press listens. Stop, a second press or a pause ends it. The words are kept even when no film word is in them.
 if(!$('sure').hidden)return;if(hearing){hearing();return}
 stopRec();if(playing)pause();closeCard();const words=VOICE[spoken++%VOICE.length].split(' ');let n=0,text='',w;
 const hear=t=>{text=t;heard.textContent=t||'What’s the shot?';heard.classList.toggle('wait',!t)},close=()=>{clearTimeout(w);hearing=null;island.classList.remove('on');own.blur()};
 const next=()=>{if(n===words.length){hearing();return}hear(words.slice(0,++n).join(' '));w=setTimeout(next,n===words.length?1000:230)};
 hearing=()=>{close();saveQuick(text)};hear('');own.value='';island.classList.add('on');w=setTimeout(next,1100);
 own.oninput=()=>{clearTimeout(w);hear(own.value)};own.onkeydown=e=>{if(e.key==='Enter'){e.preventDefault();hearing()}else if(e.key==='Escape')close()};own.focus({preventScroll:true})}
function redraw(){const y=$('screen').scrollTop;if(shot!==null&&!project()?.shots[shot])shot=null;show();$('screen').scrollTop=y}
function closeCard(){endCard();endCard=()=>{};card.classList.remove('on')}
function saveQuick(text){
 const list=split(text).map(toShot);if(!list.length)return;
 const fresh=!project();if(fresh){projects=[{name:'New project',shape:S.shape,shots:[]}];open=0} // It goes to the storyboard that was open last.
 const p=project(),first=p.shots.length,lost=list.map(missed).find(Boolean);p.shots.push(...list);redraw();
 card.className=asp()<1?'tall':'';card.innerHTML=`<div class="hold"><button class="see" style="aspect-ratio:${p.shape}" aria-label="Open this shot in D.Raft"><canvas></canvas></button><div class="said2"><span><q>${esc(cap(text.trim()))}</q><span class="kept">${ICONS.check}<span>${list.length>1?`${list.length} shots saved`:'Saved'} to ${esc(p.name)}</span></span>${lost?`<p class="note">${lost}</p>`:''}</span><button class="undo">Undo</button></div></div><button class="wide">Done</button>`;
 card.offsetWidth;card.classList.add('on');endCard=reel(card.querySelector('canvas'),list,{plain:!S.arrows});
 const[see,undo,ok]=card.querySelectorAll('button');ok.onclick=closeCard;card.onkeydown=e=>{if(e.key==='Escape')closeCard()};ok.focus({preventScroll:true});
 undo.onclick=()=>{p.shots=p.shots.filter(s=>!list.includes(s));if(fresh&&!p.shots.length){projects=projects.filter(x=>x!==p);open=0}closeCard();redraw()};
 see.onclick=()=>{closeCard();if(step!==null)return;open=projects.indexOf(p);if(!home.hidden)launch();if(step===null)watch(first)}}
island.querySelector('button').onclick=()=>hearing?.();$('action').onclick=()=>{$('action').classList.add('down');setTimeout(()=>$('action').classList.remove('down'),160);addShot()};
/* ---------- voice ---------- */""")
sub("function fit(){$('phone').style.zoom=Math.min(1,(innerHeight-44)/956,(innerWidth-36)/440)}","function fit(){const z=$('phone').style.zoom=$('edge').style.zoom=Math.min(1,(innerHeight-44)/956,(innerWidth-48)/440);$('edge').classList.toggle('tight',(innerWidth/z-440)/2<212)}")
open(f,'w',encoding='utf-8',newline='').write(s)
