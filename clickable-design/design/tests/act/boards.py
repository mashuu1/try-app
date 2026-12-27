"""boards.py S : every note for each storyboard in boards.txt (' / ' between shots); * marks the two that are shown."""
import sys,json;S=sys.argv[1];sys.path.insert(0,S+'/walk');from edge import run
B=[l.strip() for l in open(S+'/act/'+(sys.argv[2] if len(sys.argv)>2 else 'boards.txt'),encoding='utf-8') if l.strip()]
for b,o in json.loads(run('iphone-design.html',"return JSON.stringify(%s.map(b=>{const L=shotList(b.split(' / '));const p={shots:L};return[b,review(p).map(o=>{const c={shots:shotList(b.split(' / '))},r=review(c).find(q=>q.id===o.id);r.run();return o.name+' ('+o.by+') | '+o.why+' ['+o.doing+'] => '+c.shots.map(s=>s.text+' {'+saying(s)+'}').filter((t,i,l)=>!L.some(s=>s.text+' {'+saying(s)+'}'===t)).join(' + ')})]}))"%json.dumps(B))):
    print('\n'+b);[print('  ','*' if i<2 else ' ',x) for i,x in enumerate(o)]
