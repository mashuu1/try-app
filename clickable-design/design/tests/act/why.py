"""why.py S page : says what error stops the page's script."""
import sys,re,json,os;S=sys.argv[1];sys.path.insert(0,S+'/walk');from edge import run
h=open(sys.argv[2],encoding='utf-8').read();codes=re.findall(r'<script(?![^>]*src)[^>]*>(.*?)</script>',h,re.S)
os.makedirs(S+'/act/why',exist_ok=True)
open(S+'/act/why/blank.html','w',encoding='utf-8').write('<!DOCTYPE html><body><div id=x></div><script>var ok=1;</script></body>')
code=max(codes,key=len)
print(run(S+'/act/why/blank.html','const c=%s;try{(0,eval)(c);return "no error"}catch(e){return String(e)+" "+(e.stack||"").slice(0,600)}'%json.dumps(code).replace('</','<\\/')))
