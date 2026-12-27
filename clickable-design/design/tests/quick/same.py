# the other pages should look as they did before the red version (its backup is in wave/)
import sys;S=sys.argv[1];sys.path.insert(0,S+'/walk');from edge import picture
from concurrent.futures import ThreadPoolExecutor
from PIL import Image,ImageChops
pre="home.hidden=true;$('phone').classList.remove('home');$('intro').hidden=true;step=null;atHome(false);begun=true;S.name='Ana';S.done=true;S.look='%s';paintLook();"
J=[('dark','settings',"go('settings')"),('light','projects',"go('projects')"),('dark','role',"intro(2)")]
A=[(j,t) for j in J for t in(('now','iphone-design.html'),('was',S+'/quick/_was.html'))]
with ThreadPoolExecutor(2) as ex:list(ex.map(lambda x:picture(x[1][1],pre%x[0][0]+x[0][2],f'{S}/quick/same-{x[1][0]}-{x[0][1]}.png',560,1000,wait=2500),A))
for _,n,_ in J:
    a,b=[Image.open(f'{S}/quick/same-{t}-{n}.png').convert('RGB') for t in('now','was')];print(n,'different area:',ImageChops.difference(a,b).getbbox())
