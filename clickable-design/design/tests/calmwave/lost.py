import sys;S=sys.argv[1];sys.path.insert(0,S+'/walk');from edge import run
from concurrent.futures import ThreadPoolExecutor
js="return ['continuous flibber gromp','continous shot from different angle','close up, flibber the gromp','wide shot then cut to blorp'].map(t=>split(t).map(toShot).map(missed))"
with ThreadPoolExecutor(2) as ex:
    a,b=ex.map(lambda f:run(f,js,'',1200),['iphone-design.html',S+'/wave/_was.html']);print('same as before:',a==b);[print(x) for x in a]
