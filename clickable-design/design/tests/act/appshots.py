import sys;S=sys.argv[1];sys.path.insert(0,S+'/walk');from edge import picture
from concurrent.futures import ThreadPoolExecutor
from PIL import Image
raf='window.requestAnimationFrame=f=>setTimeout(()=>f(performance.now()),16);'
app="home.hidden=true;$('phone').classList.remove('home');$('intro').hidden=true;step=null;atHome(false);begun=true;S.done=true;S.name='Ana';S.look='%s';paintLook();"
P="projects=[{name:'Diner scene',shape:'1.7778',shots:shotList(['A family sits at a table and eats','The door creaks open and light spills in','A singer stands in a spotlight','Whip pan from a man to a woman','Top-down shot of a desk with a laptop, coffee and a notebook','A knight fights a dragon'])}];open=0;"
D="go('describe');const t=document.querySelector('#screen textarea');t.value='A singer stands in a spotlight, cut to a woman walking down the stairs in a red dress with a gromp';t.dispatchEvent(new Event('input'));"
J=[('d1',app%'dark'+P+"go('storyboard')"),('d2',app%'dark'+D),('l1',app%'light'+P+"go('storyboard')"),('l2',app%'light'+P+"go('storyboard',0);$('screen').scrollTop=900")]
def p(x):return Image.open(picture('iphone-design.html',x[1],f'{S}/act/{x[0]}.png',560,1000,extra=raf,wait=2200)).convert('RGB').crop((56,18,504,982))
with ThreadPoolExecutor(3) as ex:im=list(ex.map(p,J))
o=Image.new('RGB',(4*454,970),'#888')
for i,x in enumerate(im):o.paste(x,(i*454,0))
o.save(S+'/act/app.png')
