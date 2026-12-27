"""Builds what the iPhone app takes from the design: the drawing rules (Resources/raft.js) and every icon, logo and letter as plain
points (Views/Art.swift). Run it after design/build.py, whenever the design changes:  python -X utf8 design/iphone/build.py"""
import os,re,sys
here=os.path.dirname(os.path.abspath(__file__));design=os.path.join(here,'..');root=os.path.join(design,'..')
read=lambda *p:open(os.path.join(*p),encoding='utf-8').read()
app=os.path.join(root,'shot-visualizer-ios')
if not os.path.isdir(os.path.join(app,'Views')):app=os.path.join(root,'..') # inside the repository the design is a folder of the app
sys.path.insert(0,here)
def rules():
    """The drawing rules, taken from the finished page, so the app can't drift away from the design."""
    page=read(root,'iphone-design.html');cut=lambda a,b:page[page.index(a)+len(a):page.index(b,page.index(a))]
    engine=cut('/* ---------- tested shot engine ---------- */','/* ---------- the shot adviser').split('\n',2)[2] # without the line that asks the page for the shape
    adviser=page[page.index('/* ---------- the shot adviser'):page.index('/* ---------- storyboard panels ---------- */')]
    panels=page[page.index('/* ---------- storyboard panels ---------- */'):page.index("let projects=[start(")]
    a=panels.index('function panel(s,h=300');b=panels.index('/* ---------- content ---------- */');panels=panels[:a]+panels[b:]
    a=panels.index("const start=(name,text");b=panels.index('\n',a);panels=panels[:a]+panels[b+1:]
    saying=re.search(r'^const saying=.*$',page,re.M).group()
    out=read(here,'brain.js')
    for k,v in (('ENGINE',engine),('ADVISER',adviser),('PANELS',panels),('SAYING',saying),('SMART',read(here,'smart.js'))):
        assert out.count('/*'+k+'*/')==1,k;out=out.replace('/*'+k+'*/',v.rstrip('\n'))
    for word in ('document.getElementById','localStorage','$(','requestAnimationFrame','window.'):
        assert word not in out or word=='$(' and not re.search(r"(?<![\w`'])\$\('",out.replace("cv=$('map')",'')),word+' needs a web page'
    return out.replace("cv=$('map')",'cv')
def art():
    """Icons, the name and the opening letters, as points."""
    import art as a,json,glob
    page=read(root,'iphone-design.html');value=lambda k:json.JSONDecoder().raw_decode(page[page.index(k)+len(k):])[0]
    icons={os.path.basename(f)[:-4]:a.pieces(open(f,encoding='utf-8').read()) for f in sorted(glob.glob(os.path.join(design,'icons','*.svg')))}
    mark=value('const WORDMARK=');mask=re.search(r'<mask.*?</mask>',mark).group();water=re.findall(r' d="([^"]+)"',mask)[1];body=mark.replace(mask,'')
    letters=[]
    for svg,x in value(',WORD='):
        k,dx,dy=map(float,re.search(r'scale\(([\d.]+)\) translate\((-?[\d.]+) (-?[\d.]+)\)',svg).groups());letters.append(dict(x=x,pieces=a.pieces(svg,k,dx,dy)))
    sail=re.search(r'const APPICON=.*?,CAMERA=',page,re.S) and value(',CAMERA=')
    return json.dumps(dict(icons=icons,name=dict(cut=a.write(a.plain(water)),pieces=a.pieces(body)),letters=letters,camera=[a.write(a.plain(d)) for d in sail]),separators=(',',':'))
if __name__=='__main__':
    out=rules();os.makedirs(os.path.join(app,'Resources'),exist_ok=True)
    open(os.path.join(app,'Resources','raft.js'),'w',encoding='utf-8',newline='\n').write(out);print('raft.js',len(out))
    out=art();open(os.path.join(app,'Resources','art.json'),'w',encoding='utf-8',newline='\n').write(out);print('art.json',len(out))
    import shutil
    for f in ('AlloVariable.ttf','Allo-Oblique.otf','OFL.txt'):shutil.copyfile(os.path.join(design,'fonts',f),os.path.join(app,'Resources',f))
