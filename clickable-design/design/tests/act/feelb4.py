"""feel.py S : how often the adviser finds the feeling I wrote down before the test."""
import sys,json;S=sys.argv[1];sys.path.insert(0,S+'/walk');from edge import run
L=[l.strip().split('|') for l in open(S+'/act/feel4.txt',encoding='utf-8') if l.strip()]
r=json.loads(run('iphone-design.html','return JSON.stringify(%s.map(([f,t])=>{const s=toShot(t);return[f,t,feels(s),suggest(s).map(o=>o.name)]}))'%json.dumps(L)))
first=[x for x in r if (x[2] or ['None'])[0]==x[0]];some=[x for x in r if x[0] in (x[2] or ['None'])]
print(len(first),'first,',len(some),'among the found, of',len(r))
for x in r:
    if x not in first:print('  ',x)
