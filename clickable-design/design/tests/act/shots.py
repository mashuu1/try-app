"""shots.py S : pictures of the adviser's screens, light and dark."""
import sys,os;S=sys.argv[1];sys.path.insert(0,S+'/walk');from edge import picture
from concurrent.futures import ThreadPoolExecutor
base="S.done=true;S.name='Sam';S.tips=%s;S.look='%s';intro(null);home.hidden=true;$('phone').classList.remove('home');"
P={'shot':"projects=[start('Try','A hero stands on a rooftop, high angle\\nTwo people talk at a table')];open=0;go('storyboard',0);",
 'shot2':"projects=[start('Try','A hero stands on a rooftop, high angle\\nTwo people talk at a table')];open=0;go('storyboard',0);$('screen').scrollTop=430;",
 'used':"projects=[start('Try','A sad woman sits alone on a bench')];open=0;go('storyboard',0);document.querySelector('.tip').click();pause();$('screen').scrollTop=430;",
 'board':"projects=[start('Try','A woman walks into a kitchen\\nA woman opens the fridge\\nA woman drinks milk')];open=0;go('storyboard');$('screen').scrollTop=9999;",
 'settings':"go('settings');"}
jobs=[(k,l) for k in P for l in(['light','dark'] if k!='shot' else ['light'])]
def one(j):
    k,l=j;picture('iphone-design.html',base%('true',l)+P[k],f'{S}/act/s_{k}_{l}.png',560,1010)
with ThreadPoolExecutor(3) as ex:list(ex.map(one,jobs))
from PIL import Image
ims=[Image.open(f'{S}/act/s_{k}_{l}.png') for k,l in jobs];w,h=ims[0].size
sh=Image.new('RGB',(w*5,h*2),'white')
for i,m in enumerate(ims):sh.paste(m,(i%5*w,i//5*h))
sh.save(S+'/act/screens.png');print(sh.size)
