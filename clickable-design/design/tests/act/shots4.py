"""shots.py S : pictures of the adviser's screens, light and dark."""
import sys,os;S=sys.argv[1];sys.path.insert(0,S+'/walk');from edge import picture
from concurrent.futures import ThreadPoolExecutor
base="S.done=true;S.name='Sam';S.tips=%s;S.look='%s';intro(null);home.hidden=true;$('phone').classList.remove('home');"
P={'e1':"projects=[start('Try','A boy looks up at a rainbow')];open=0;go('storyboard',0);$('screen').scrollTop=430;",
 'e2':"projects=[start('Try','A boy looks up at a rainbow')];open=0;go('storyboard',0);$('screen').scrollTop=900;",
 'e3':"projects=[start('Try','A widow stands at a grave and cries')];open=0;go('storyboard',0);$('screen').scrollTop=620;",
 'e4':"projects=[start('Try','A cook puts a pot on the stove')];open=0;go('storyboard',0);$('screen').scrollTop=620;",
 'e5':"projects=[start('Dinner','Four friends play cards at a table, a bomb under the table\\nThey laugh\\nThey run away')];open=0;go('storyboard',null);$('screen').scrollTop=0;",
 'e6':"projects=[start('Dinner','Four friends play cards at a table, a bomb under the table\\nThey laugh\\nThey run away')];open=0;go('storyboard',null);$('screen').scrollTop=9999;",
 'e7':"projects=[start('Map','A boy finds a map\\nHe shows it to his sister\\nThey run into the forest')];open=0;go('storyboard',null);$('screen').scrollTop=9999;",
 'e8':"projects=[start('Try','Short side close-up of a scared woman')];open=0;go('storyboard',0);$('screen').scrollTop=430;"}
jobs=[(k,'light') for k in P]
def one(j):
    k,l=j;picture('iphone-design.html',base%('true',l)+P[k],f'{S}/act/s_{k}_{l}.png',560,1010)
with ThreadPoolExecutor(3) as ex:list(ex.map(one,jobs))
from PIL import Image
ims=[Image.open(f'{S}/act/s_{k}_{l}.png') for k,l in jobs];w,h=ims[0].size
sh=Image.new('RGB',(w*4,h*2),'white')
for i,m in enumerate(ims):sh.paste(m,(i%4*w,i//4*h))
sh.save(S+'/act/screens4.png');print(sh.size)
