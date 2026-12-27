import sys,json,glob;S=sys.argv[1];sys.path.insert(0,S+'/walk');from edge import run
L=[l.split('|')[0].strip() for f in sorted(glob.glob(S+'/act/corpus*.txt')) for l in open(f,encoding='utf-8') if l.strip()][::11]
print(sys.argv[2][-14:],run(sys.argv[2],"const L=%s;for(const t of L.slice(0,40))toShot(t);const a=performance.now();for(const t of L)read(t);const b=performance.now();for(const t of L)toShot(t);const c=performance.now();return JSON.stringify([L.length,'read',(b-a)/L.length,'toShot',(c-b)/L.length])"%json.dumps(L)))
