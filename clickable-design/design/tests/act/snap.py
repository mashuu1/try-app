"""snap.py S page out : every known sentence's shot as text, to compare two versions."""
import sys,json,glob;S=sys.argv[1];sys.path.insert(0,S+'/walk');from edge import run
L=[l.split('|')[0].strip() for f in sorted(glob.glob(S+'/act/corpus*.txt'))+sorted(glob.glob(S+'/act/feel*.txt')) for l in open(f,encoding='utf-8') if l.strip()]
r=run(sys.argv[2],"const a=performance.now();const r=%s.map(t=>t+' => '+JSON.stringify(toShot(t)));return[(performance.now()-a)/r.length,r]"%json.dumps(L));print('ms',round(r[0],2));open(sys.argv[3],'w',encoding='utf-8').write('\n'.join(r[1]))
