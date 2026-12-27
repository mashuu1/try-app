import sys;S=sys.argv[1];sys.path.insert(0,S+'/walk');from edge import picture
from concurrent.futures import ThreadPoolExecutor
from PIL import Image
raf='window.requestAnimationFrame=f=>setTimeout(()=>f(performance.now()),16);'
app="home.hidden=true;$('phone').classList.remove('home');$('intro').hidden=true;step=null;atHome(false);begun=true;S.done=true;S.name='Ana';S.look='light';paintLook();"
ob="home.hidden=true;$('phone').classList.remove('home');atHome(false);S.look='light';S.name='Ana';paintLook();"
J=[('name',ob+"S.name='';intro(1)"),('role',ob+"intro(2)"),('proj0',app+"projects=[];go('projects')"),('proj',app+"go('projects')"),('board0',app+"projects=[{name:'My film',shape:'1.7778',shots:[]}];go('storyboard')"),
('board',app+"go('storyboard')"),('noproj',app+"projects=[];go('storyboard')"),('desc0',app+"go('describe')"),('desc',app+"go('describe');const t=document.querySelector('#screen textarea');t.value='Wide shot, she walks in, pan right, cut to a close-up as she smiles';t.dispatchEvent(new Event('input'))"),('shot',app+"go('storyboard',0)"),
('shot2',app+"go('storyboard',0);$('screen').scrollTop=9999"),('set',app+"go('settings')")]
def p(x):return Image.open(picture('iphone-design.html',x[1],f'{S}/review/{x[0]}.png',560,1000,extra=raf,wait=2200)).convert('RGB').crop((56,18,504,982))
with ThreadPoolExecutor(3) as ex:im=list(ex.map(p,J))
for k in(0,6):
    o=Image.new('RGB',(3*454,2*970),'#888')
    for i,x in enumerate(im[k:k+6]):o.paste(x,((i%3)*454,(i//3)*970))
    o.save(f'{S}/review/sheet{k//6}.png')
