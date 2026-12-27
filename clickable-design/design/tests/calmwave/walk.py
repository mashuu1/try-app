# Real clicks through the whole onboarding, each path in its own hidden window, two at a time so timing stays honest.
import sys,re,json,base64;S=sys.argv[1];sys.path.insert(0,S+'/walk');from edge import _go,picture
from concurrent.futures import ThreadPoolExecutor
pre="home.hidden=true;$('phone').classList.remove('home');const L=[],w=ms=>new Promise(r=>setTimeout(r,ms)),q=s=>document.querySelector(s),st=n=>L.push([n,step,q('#intro h1')?.textContent||'',q('.progress')?.getAttribute('aria-label')||'',document.querySelectorAll('.progress i').length,$('intro').hidden?tab+': '+$('screen').innerText.split('\\n')[0]:'']);const op=()=>q('.go')?+(+q('.go').style.opacity).toFixed(2):null;"
C={'all three answers':"intro(0);q('#intro .wide').click();st('1');const i=q('#intro input');i.value='Ana';i.oninput();q('.foot .wide').click();st('2');document.querySelectorAll('.choice')[1].click();await w(400);st('3');document.querySelectorAll('.choice')[1].click();await w(400);st('end');L.push([JSON.stringify(S),projects.length]);",
'skip everything':"intro(0);q('#intro .wide').click();for(let k=0;k<3;k++){q('.skip').click();st('skip '+(k+1))}L.push([S.done,projects.length]);intro(3);q('#intro button').click();st('back from 3');",
'again keeps projects':"projects=[{name:'Mine',shape:S.shape,shots:[toShot('wide shot')]}];S.name='Ana';S.done=true;intro(3);document.querySelectorAll('.choice')[0].click();await w(400);st('end');L.push([projects.length,projects[0].name]);",
'early tap':"intro(-1);await w(900);q('.splash').click();await w(60);L.push(['skipped',op()]);await w(900);L.push(['ready',op()]);q('.splash').click();await w(1900);st('welcome');",
'three fast taps':"intro(-1);await w(900);for(let k=0;k<3;k++){q('.splash')?.click();await w(120)}await w(1900);st('welcome');",
'describe page':"S.done=true;begun=true;go('describe');const t=q('#screen textarea');t.value='continuous flibber gromp';t.dispatchEvent(new Event('input'));await w(600);L.push([$('screen').innerText.replace(/\\n+/g,' | ')]);",
'drawings still move':"intro(0);await w(300);const a=q('.hero canvas').toDataURL().length;await w(3200);L.push(['hero changed',a!==q('.hero canvas').toDataURL().length,q('.said p').textContent]);"}
def case(k):
    js="\n;(async()=>{let r;try{"+pre+C[k]+"r=L}catch(e){r=String(e.stack||e)}document.documentElement.innerHTML='<body><pre></pre>';document.querySelector('pre').textContent='@@'+btoa(unescape(encodeURIComponent(JSON.stringify(r))))+'@@'})();\n"
    m=re.search(rb'@@([A-Za-z0-9+/=]+)@@',_go('iphone-design.html','window.requestAnimationFrame=f=>setTimeout(()=>f(performance.now()),16);',js,['--dump-dom','--window-size=560,1000'],9000).stdout);return json.loads(base64.b64decode(m[1])) if m else 'no answer'
with ThreadPoolExecutor(2) as ex:
    for k,v in zip(C,ex.map(case,C)):
        print('--',k);[print('  ',x) for x in v] if isinstance(v,list) else print('  ',v)
