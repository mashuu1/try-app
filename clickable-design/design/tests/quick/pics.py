import sys;S=sys.argv[1];sys.path.insert(0,S+'/walk');from edge import picture
from concurrent.futures import ThreadPoolExecutor
from PIL import Image
raf='window.requestAnimationFrame=f=>setTimeout(()=>f(performance.now()),16);'
app="home.hidden=true;$('phone').classList.remove('home');$('intro').hidden=true;step=null;atHome(false);begun=true;S.done=true;S.name='Ana';"
J=[('home','light','',900),('hear','light',"$('action').click();",2700),('card','light',"$('action').click();own.value='Start wide, push in to her face';own.oninput();hearing();",2600),
('dark','dark',app+"go('storyboard');spoken=1;$('action').click();",2500),('tall','dark',app+"projects=[{name:'Coffee shop opening',shape:'0.5625',shots:[]}];go('storyboard');spoken=2;$('action').click();own.value='Low angle, orbit around the couple, cut to a close-up of her hands';own.oninput();hearing();",2600),
('lost','light',app+"go('projects');$('action').click();own.value='the flibber looks at the gromp';own.oninput();hearing();",2600)]
def p(x):
    n,l,j,w=x;return Image.open(picture('iphone-design.html',"S.look='%s';paintLook();"%l+j,f'{S}/quick/{n}.png',880,1000,extra=raf,wait=w)).convert('RGB').crop((0 if n in('home','hear') else 190,0,690,1000))
with ThreadPoolExecutor(3) as ex: im=list(ex.map(p,J))
o=Image.new('RGB',(max(sum(i.width+6 for i in im[:3]),sum(i.width+6 for i in im[3:])),2006),'#888')
for row in(0,1):
    x=0
    for i in im[row*3:row*3+3]:o.paste(i,(x,row*1006));x+=i.width+6
o.save(S+'/quick/all.png')
