"""load.py S : does the rules file start on its own, without any web page around it? It runs in a worker, where there is no page at all."""
from lib import *
import base64,tempfile,subprocess,re,shutil
code='self.textWidth=(t,w,s)=>t.length*s*.55;\n'+RAFT+'\n;["document","window","localStorage"].forEach(k=>{});const ask=JSON.parse(raft.split("Start wide, then slowly push in to her face as she turns around. Cut to a close-up, he waves"));const l=JSON.parse(raft.read(JSON.stringify(ask.map(t=>({text:t}))),1.7778));raft.hold("a",JSON.stringify(l[0]));const q=raft.panel("a",533,300,true),m=raft.map("a",400,220,.5,1.7778);postMessage(JSON.stringify({parts:ask,shots:l.length,numbers:q.d.length,map:m.d.length,texts:m.texts,facts:JSON.parse(raft.facts(JSON.stringify(l[0]),1.7778)),left:raft.left(JSON.stringify(l[0]),1.7778),how:JSON.parse(raft.how(JSON.stringify(l[0]),1.7778)),own:Object.getOwnPropertyNames(self).filter(k=>/^(raft|textWidth)$/.test(k))}))'
page='<!DOCTYPE html><meta charset="utf-8"><body><pre id="out">waiting</pre><script>const out=document.getElementById("out");try{const w=new Worker(URL.createObjectURL(new Blob([decodeURIComponent(escape(atob("%s")))],{type:"text/javascript"})));w.onmessage=e=>out.textContent="@@"+btoa(unescape(encodeURIComponent(e.data)))+"@@";w.onerror=e=>out.textContent="@@"+btoa(unescape(encodeURIComponent(JSON.stringify({error:e.message,line:e.lineno,col:e.colno}))))+"@@"}catch(e){out.textContent=String(e)}</script>'%base64.b64encode(code.encode()).decode()
d=tempfile.mkdtemp();f=os.path.join(d,'p.html');open(f,'w',encoding='utf-8').write(page)
p=subprocess.run([edge.EDGE,'--headless=new','--disable-gpu','--no-first-run','--user-data-dir='+os.path.join(d,'u'),'--virtual-time-budget=15000','--dump-dom','file:///'+f.replace('\\','/')],capture_output=True,timeout=100);shutil.rmtree(d,ignore_errors=True)
m=re.search(rb'@@([A-Za-z0-9+/=]+)@@',p.stdout)
r=json.loads(base64.b64decode(m[1])) if m else {'nothing':p.stdout[-300:].decode('utf-8','replace')}
print(json.dumps(r,ensure_ascii=False,indent=1))
if 'error' in r:
    l=code.split('\n')[r['line']-1];print('near:',l[max(0,r['col']-120):r['col']+80])
