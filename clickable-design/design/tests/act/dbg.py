import sys;S=sys.argv[1];sys.path.insert(0,S+'/walk');from edge import run
print(run('iphone-design.html',"const L=%r;return L.map(t=>{const a=acting(t),s=toShot(t);return t+' || rest='+JSON.stringify(a.rest)+' steps='+JSON.stringify(a.steps)+' things='+JSON.stringify(s.things)+' act='+s.action+' actor='+s.actor+' cannot='+JSON.stringify(s.cannot)}).join('\\n')"%sys.argv[2:]))
