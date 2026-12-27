import sys;S=sys.argv[1];sys.path.insert(0,S+'/walk');from edge import picture
from concurrent.futures import ThreadPoolExecutor
from PIL import Image
raf='window.requestAnimationFrame=f=>setTimeout(()=>f(performance.now()),16);'
app=lambda l:"home.hidden=true;$('phone').classList.remove('home');$('intro').hidden=true;step=null;atHome(false);begun=true;S.done=true;S.name='Ana';S.look='%s';paintLook();"%l
a,d=app('light'),app('dark')
J=[('proj',a+"projects.unshift({name:'My film',shape:'1.7778',shots:split('Wide, she runs in').map(toShot)});open=0;go('projects')"),('board',a+"go('storyboard')"),('tall',d+"open=1;go('storyboard')"),
('empty',a+"projects=[{name:'My film',shape:'1.7778',shots:[]}];go('storyboard')"),('desc',a+"go('describe');const t=document.querySelector('#screen textarea');t.value='Wide shot, she walks in, pan right, cut to a close-up as she smiles at him, tilt up';t.dispatchEvent(new Event('input'))"),
('shot',a+"projects[0].shots.push(toShot('Wide shot, the bride walks slowly to the old gate as she cries'));go('storyboard',6);"),('shot2',d+"S.role='film';const s=toShot('Push in, then pan right as she laughs');projects[0].shots=[s];go('storyboard',0);const f=document.querySelector('.field input');f.value='slower, from a lower angle';document.querySelector('.field').requestSubmit();pause()"),
('set',a+"go('settings');document.querySelectorAll('.opt')[3].click();setTimeout(()=>document.querySelectorAll('.menu button')[1].click(),300)"),
('card',a+"go('projects');$('action').click();own.value='Close-up, tilt up as she smiles, then he opens the door and drinks coffee';own.oninput();hearing();"),('cardtall',d+"open=1;go('storyboard');$('action').click();own.value='the flibber looks at the gromp and jumps over it';own.oninput();hearing();")]
def p(x):return Image.open(picture('iphone-design.html',x[1],f'{S}/fix9/{x[0]}.png',560,1000,extra=raf,wait=2200)).convert('RGB').crop((56,18,504,982))
with ThreadPoolExecutor(3) as ex:im=list(ex.map(p,J))
for k in(0,5):
    o=Image.new('RGB',(5*454,970),'#888')
    for i,x in enumerate(im[k:k+5]):o.paste(x,(i*454,0))
    o.save(f'{S}/fix9/sheet{k//5}.png')
