"""Runs code inside a page with a hidden Edge or Chrome window that has its own empty profile. The user's browser is never touched."""
import tempfile,os,subprocess,json,re,shutil,base64,pathlib
PLACES=[r'C:\Program Files (x86)\Microsoft\Edge\Application\msedge.exe',r'C:\Program Files\Microsoft\Edge\Application\msedge.exe',r'C:\Program Files\Google\Chrome\Application\chrome.exe',
 '/Applications/Google Chrome.app/Contents/MacOS/Google Chrome','/Applications/Microsoft Edge.app/Contents/MacOS/Microsoft Edge',shutil.which('google-chrome'),shutil.which('chromium')]
EDGE=next((p for p in PLACES if p and os.path.exists(p)),'msedge')
def _go(page,extra,js,args,wait):
    src=open(page,encoding='utf-8').read();i=src.rindex('</script>')
    d=tempfile.mkdtemp();f=os.path.join(d,'p.html');open(f,'w',encoding='utf-8').write(src[:i]+'\n'+extra+js+src[i:])
    try:return subprocess.run([EDGE,'--headless=new','--disable-gpu','--no-first-run','--hide-scrollbars','--disable-ipc-flooding-protection','--user-data-dir='+os.path.join(d,'u'),f'--virtual-time-budget={wait}',*args,pathlib.Path(f).as_uri()],capture_output=True,timeout=110)
    finally:shutil.rmtree(d,ignore_errors=True)
def run(page,js,extra='',wait=4000,fonts=()):
    """js is the body of a function; what it returns comes back as Python data. fonts: waits until these are loaded, for text on a canvas."""
    first,last=('\n;Promise.all('+json.dumps(list(fonts))+'.map(f=>document.fonts.load(f))).then(()=>{','});\n') if fonts else ('\n;(()=>{','})();\n')
    body=first+'let r;try{r={ok:(()=>{'+js+'\n})()}}catch(e){r={error:String(e.stack||e)}}document.documentElement.innerHTML=\'<body><pre id="out"></pre>\';document.getElementById("out").textContent="@@"+btoa(unescape(encodeURIComponent(JSON.stringify(r))))+"@@"'+last
    p=_go(page,extra,body,['--dump-dom'],wait);m=re.search(rb'@@([A-Za-z0-9+/=]+)@@',p.stdout)
    if not m:raise SystemExit('no answer from the page: '+p.stderr[-800:].decode('utf-8','replace'))
    r=json.loads(base64.b64decode(m[1]))
    if 'error' in r:raise SystemExit('error in the page: '+r['error'])
    return r['ok']
def picture(page,js,out,w,h,extra='',wait=4000):
    out=os.path.abspath(out);_go(page,extra,'\n;(()=>{'+js+'\n})();\n',[f'--window-size={w},{h}','--screenshot='+out],wait);return out
