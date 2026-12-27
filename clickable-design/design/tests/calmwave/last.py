import sys;S=sys.argv[1];sys.path.insert(0,S+'/walk');from edge import picture,run
from concurrent.futures import ThreadPoolExecutor
from PIL import Image
pre="home.hidden=true;$('phone').classList.remove('home');S.name='Ana';S.look='%s';paintLook();"
J=[('l-shape','light',"intro(3)"),('d-hello','dark',"intro(0)"),('l-end','light',"projects=[];$('intro').hidden=true;finish()")]
def p(x):n,l,j=x;return Image.open(picture('iphone-design.html',pre%l+j,f'{S}/calmwave/{n}.png',560,1000,wait=3500)).convert('RGB').crop((46,6,514,994))
with ThreadPoolExecutor(3) as ex:
    r=ex.submit(run,'iphone-design.html',"S.done=true;begun=true;go('describe');const t=document.querySelector('#screen textarea');t.value='wide shot, flibber the gromp';t.oninput?.();t.dispatchEvent(new Event('input'));return document.querySelector('#screen').innerText.slice(0,400)",'',1500)
    im=list(ex.map(p,J));print(r.result())
o=Image.new('RGB',(3*474,988),'#888')
for i,x in enumerate(im):o.paste(x,(i*474,0))
o.save(S+'/calmwave/last.png')
