import sys,json;S=sys.argv[1];sys.path.insert(0,S+'/walk');from edge import run
print(run('iphone-design.html',"return %s.map(b=>shotList(b.split(' / ')).map(s=>s.text+' | people '+s.people+' '+JSON.stringify(s.cast||0)+' '+(s.actor||'')+' duo '+JSON.stringify(s.steps||s.body||0).slice(0,120)).join('\\n')).join('\\n\\n')"%json.dumps(sys.argv[2:])))
