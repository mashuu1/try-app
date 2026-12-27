"""chg.py S : what the changes that suggestions use do to a few shots."""
import sys,json;S=sys.argv[1];sys.path.insert(0,S+'/walk');from edge import run
r=run('iphone-design.html',r"""const T=['A hero stands on a rooftop','A sad woman sits alone on a bench','Two people talk at a table','Push in to a scared girl in a hallway','A man walks down the street','continous shot of person from different angles'];
const C=['low angle','high angle','eye level','close-up','extreme close-up','wide shot','push in','pull out','slow push in to a close-up','slow pull out to a wide shot','static','handheld','dutch angle','negative space','over the shoulder','two shot','from behind','follow','orbit','silhouette','half lit face','shallow focus','one take','slower','dolly zoom','full body','medium shot','overhead','centered','longer'];
const k=s=>[s.from+'>'+s.to,moveName(s),s.angle,s.side,s.style,JSON.stringify(s.film||{}),s.dur,s.path?'path'+s.path.length:'',told(s)].join(' | ');
return JSON.stringify(T.map(t=>[t,k(toShot(t)),C.map(c=>{const s=toShot(t),b=k(s),ok=change(s,c);return c+': '+ok+(k(s)===b?' SAME':' '+k(s))})]))""")
for t,b,l in json.loads(r):print(t,'=>',b);[print('    ',x) for x in l]
