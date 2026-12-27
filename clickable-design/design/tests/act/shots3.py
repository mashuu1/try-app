"""shots.py S : pictures of the adviser's screens, light and dark."""
import sys,os;S=sys.argv[1];sys.path.insert(0,S+'/walk');from edge import picture
from concurrent.futures import ThreadPoolExecutor
base="S.done=true;S.name='Sam';S.tips=%s;S.look='%s';intro(null);home.hidden=true;$('phone').classList.remove('home');"
P={'d1':"projects=[start('Try','A man walks')];open=0;draft='continous shot of person from different angles';go('describe');",
 'd2':"projects=[start('Try','A man walks')];open=0;draft='Shot reverse shot between two people talking at a table';go('describe');",
 'd3':"projects=[start('Try','continous shot of person from different angles')];open=0;S.tips=false;go('storyboard',0);u=.7;frame();",
 'd4':"projects=[start('Try','continous shot of person from different angles')];open=0;go('storyboard',0);$('screen').scrollTop=430;",
 'd5':"projects=[start('Try','continous shot of person from different angles')];open=0;S.tips=false;go('storyboard',0);u=.7;frame();$('screen').scrollTop=430;",
 'd6':"projects=[start('Try','continous shot of person from different angles')];open=0;S.tips=false;go('storyboard',0);u=.7;frame();$('screen').scrollTop=9999;",
 'd7':"projects=[start('Try','A thief runs from the police\\nA king sits on his throne','0.5625')];open=0;go('storyboard',1);$('screen').scrollTop=700;",
 'd8':"projects=[start('Try','A thief runs from the police\\nA king sits on his throne','0.5625')];open=0;go('storyboard',0);$('screen').scrollTop=700;"}
jobs=[(k,'light') for k in ('d2','d7')]
def one(j):
    k,l=j;picture('iphone-design.html',base%('true',l)+P[k],f'{S}/act/s_{k}_{l}.png',560,1010)
with ThreadPoolExecutor(1) as ex:list(ex.map(one,jobs))
from PIL import Image
ims=[Image.open(f'{S}/act/s_{k}_{l}.png') for k,l in jobs];w,h=ims[0].size
sh=Image.new('RGB',(w*2,h),'white')
for i,m in enumerate(ims):sh.paste(m,(i%4*w,i//4*h))
sh.save(S+'/act/screens2.png');print(sh.size)
