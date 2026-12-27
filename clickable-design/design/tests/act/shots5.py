"""shots5.py S : the shot page and the storyboard for sentences about two people, a match cut and quick cuts."""
import sys;S=sys.argv[1];sys.path.insert(0,S+'/walk');from edge import picture
from concurrent.futures import ThreadPoolExecutor
base="S.done=true;S.name='Sam';S.tips=%s;S.look='%s';intro(null);home.hidden=true;$('phone').classList.remove('home');"
P=[("light","true","projects=[start('Wedding','A couple cuts the wedding cake')];open=0;go('storyboard',0);$('screen').scrollTop=0;"),
 ("light","false","projects=[start('Wedding','A couple cuts the wedding cake')];open=0;go('storyboard',0);$('screen').scrollTop=330;"),
 ("light","false","projects=[start('Beach','Two friends ride horses on a beach')];open=0;go('storyboard',0);$('screen').scrollTop=330;"),
 ("light","true","projects=[start('Trailer','Match cut from a spinning coin to a spinning wheel\\nQuick cuts of a boxer punching a bag')];open=0;go('storyboard',null);$('screen').scrollTop=0;")]
def one(j):
    i,(l,t,js)=j;picture('iphone-design.html',base%(t,l)+js,f'{S}/act/t{i}.png',560,1010)
with ThreadPoolExecutor(3) as ex:list(ex.map(one,enumerate(P)))
from PIL import Image
ims=[Image.open(f'{S}/act/t{i}.png') for i in range(len(P))];w,h=ims[0].size
sh=Image.new('RGB',(w*len(P),h),'white')
for i,m in enumerate(ims):sh.paste(m,(i*w,0))
sh.save(S+'/act/screens5.png');print(sh.size)
