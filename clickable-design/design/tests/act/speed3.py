import sys,json,glob;S=sys.argv[1];sys.path.insert(0,S+'/walk');from edge import run
L=[l.split('|')[0].strip() for f in sorted(glob.glob(S+'/act/corpus*.txt')) for l in open(f,encoding='utf-8') if l.strip()][::11]
JS="const L=%s;const m=(f)=>{const a=performance.now();for(const t of L)f(t);return +((performance.now()-a)/L.length).toFixed(2)};for(const t of L)read(t);const o=[];for(let i=0;i<3;i++)o.push(m(read),m(toShot));return JSON.stringify(o)"%json.dumps(L)
import os,re
src=open('shot-visualizer.html',encoding='utf-8').read()
v={'before today':open(S+'/act/r2/words93.html',encoding='utf-8').read(),'now':src,'now, no film rules':src.replace("let film;[text,film]=terms(text);","let film;"),'no shortened words':src.replace("for(const[re,to]of SHORT)text=text.replace(re,to);","")}
for n,t in v.items():
    p=S+'/act/run/v.html';open(p,'w',encoding='utf-8').write(t);print(n,run(p,JS))
