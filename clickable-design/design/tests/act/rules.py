import sys,json,glob;S=sys.argv[1];sys.path.insert(0,S+'/walk');from edge import run
L=[l.split('|')[0].strip() for f in sorted(glob.glob(S+'/act/corpus*.txt')) for l in open(f,encoding='utf-8') if l.strip()][::7]
print(run('shot-visualizer.html',"""const L=%s,o=[];let all=0;for(let k=0;k<2;k++)TERMS.forEach(([re],i)=>{const a=performance.now();for(const t of L){re.lastIndex=0;re.exec(t)}const d=(performance.now()-a)/L.length;if(k){all+=d;o.push([+d.toFixed(4),i,re.source.slice(0,110)])}});
const a=performance.now();for(const t of L)terms(t);const b=performance.now();return 'terms '+((b-a)/L.length).toFixed(3)+' sum '+all.toFixed(3)+'\\n'+o.sort((x,y)=>y[0]-x[0]).slice(0,7).map(x=>x.join('  ')).join('\\n')"""%json.dumps(L)))
