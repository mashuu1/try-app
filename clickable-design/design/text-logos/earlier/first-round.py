"""Four hand-drawn text logos for D.Raft, no font used: python text-logos.py
Writes text-logos/*.svg (light and dark) and ../text-logos.html to compare them."""
import os,math,re
here=os.path.dirname(os.path.abspath(__file__));out=os.path.join(here,'text-logos');os.makedirs(out,exist_ok=True)
INK,PAPER,RED='#161616','#f4f4f2','#e8352b'
def line(c,w,d,join='round'): return f'<path fill="none" stroke="{c}" stroke-width="{w}" stroke-linecap="round" stroke-linejoin="{join}" d="{d}"/>'
def dot(c,x,y,r): return f'<circle fill="{c}" cx="{x:.1f}" cy="{y:g}" r="{r:g}"/>'
def sticks(ink):
    """One stick width everywhere; f and t are held together by one shared stick. The dot is a record light."""
    w,r,gap=12,9.5,13;y=116-r;d=line(ink,w,'M20 20V110H40a45 45 0 0 0 0-90Z')
    x=40+math.sqrt((45+w/2+gap+r)**2-(y-65)**2);R=x+r+gap+w/2 # the dot has the same space to the D as to the R
    a=R+95;f=a+64;t=f+46
    return (d+dot(RED,x,y,r)+line(ink,w,f'M{R:.1f} 110V20h28a24.500 24.500 0 0 1 0 49H{R:.1f}M{R+26:.1f} 69L{R+52:.1f} 110')
      +line(ink,w,f'M{a+27:.1f} 56V110M{a+27:.1f} 83a27 27 0 1 0-54 0a27 27 0 1 0 54 0')
      +line(ink,w,f'M{f+24:.1f} 20h-4a20 20 0 0 0-20 20V110M{t:.1f} 32V92a18 18 0 0 0 18 18h4M{f-15:.1f} 58H{t+22:.1f}')),t+42
def logs(ink):
    """Every letter is a stack of floating logs, like the raft."""
    u,h,p=17,16,19.5;e=1.45
    L={'D':[[(0,3.5)]]+[[(0,e),(4.4-e,4.4)]]*3+[[(0,3.5)]],
       'R':[[(0,3.6)],[(0,e),(4.3-e,4.3)],[(0,3.6)],[(0,e),(3.75-e,3.75)],[(0,e),(4.4-e,4.4)]],
       'A':[[(.8,3.6)],[(0,e),(4.4-e,4.4)],[(0,4.4)],[(0,e),(4.4-e,4.4)],[(0,e),(4.4-e,4.4)]],
       'F':[[(0,4)],[(0,e)],[(0,3.4)],[(0,e)],[(0,e)]],
       'T':[[(0,4.4)]]+[[(2.2-e/2,2.2+e/2)]]*4}
    s='';x=14
    for c in 'D.RAFT':
        if c=='.': s+=dot(ink,x+h/2,16+4*p+h/2,h/2);x+=h+9.2;continue
        for i,row in enumerate(L[c]):
            for a,b in row: s+=f'<rect fill="{RED if c=="D" else ink}" x="{x+a*u:.1f}" y="{16+i*p:g}" width="{(b-a)*u:.1f}" height="{h}" rx="{h/2}"/>'
        end=max(b for row in L[c] for a,b in row)*u
        x+=end+{'D':-1.2,'F':9}.get(c,11) # the D is shorter at the bottom, so the dot moves in
    return s,x-10+14
def frames(ink,k):
    """Each letter is cut out of a storyboard frame, and the frames bob on the water."""
    G={'D':'M-17-27V27H-6a23 27 0 0 0 0-54Z','R':'M-17 28V-27H1a15.500 15.500 0 0 1 0 31H-17M0 4L17 28','a':'M16-12V28M16 8a16 18 0 1 0-32 0a16 18 0 1 0 32 0',
       'f':'M14-28H11a13 13 0 0 0-13 13V28M-16-6H12','t':'M-4-28V13a14 14 0 0 0 14 14h4M-17-9H14'}
    s='';x=52
    for i,(c,y,a) in enumerate((('D',66,-4),('R',63,3),('a',69,-3),('f',63,4),('t',67,-3))):
        if c=='R': s+=dot(ink,x-22.6,104,9);x+=35
        s+=f'<g transform="translate({x} {y}) rotate({a})"><mask id="{k}{i}" maskUnits="userSpaceOnUse" x="-40" y="-50" width="80" height="100"><path fill="#fff" d="M-40-50h80v100h-80z"/>{line("#000",13,G[c])}</mask><rect mask="url(#{k}{i})" fill="{RED if c=="D" else ink}" x="-37" y="-47" width="74" height="94" rx="13"/></g>'
        x+=81
    return s,x-81+52
def take(ink):
    """Written in one go, like a one-take shot. The cross of the t is the app's camera arrow."""
    w=11;s=line(ink,w,'M40 28C38 56 35 82 31 107C66 118 112 100 110 64C108 30 66 14 18 29')
    s+=dot(ink,127.2,107,8)
    s+=line(ink,w,'M158 110C160 84 164 54 167 28C196 14 222 26 217 46C213 62 192 69 166 70C186 72 194 108 214 109C226 109 233 100 238 90C246 66 268 56 285 63C264 52 238 68 238 91C238 112 264 114 275 93C280 84 283 74 285 63C281 82 278 108 293 109C316 109 344 60 344 32C344 12 326 14 323 36C319 66 317 98 313 128C310 151 291 147 295 131C299 115 323 113 337 104C357 90 367 62 372 32C366 58 358 108 377 109C387 109 394 103 399 96')
    s+=line(RED,w,'M343 60H448')+line(RED,w,'M432 44L449 60L432 76')
    return s,466
def svg(body,w,h,label=True): return f'<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 {w:.0f} {h}"'+(' role="img" aria-label="D.Raft"' if label else '')+f'>{body}</svg>'
OPTIONS=[('1-sticks','Sticks','Drawn like the stick figures. One stick holds the f and t together, and the dot is a record light.',lambda i,k:sticks(i),130),
 ('2-logs','Logs','Every letter is a stack of logs, like a raft.',lambda i,k:logs(i),128),
 ('3-frames','Frames','Each letter is cut out of a storyboard frame, bobbing on the water.',frames,132),
 ('4-one-take','One take','“Raft” is one unbroken line, like a one-take shot. The t ends in the app’s red camera arrow.',lambda i,k:take(i),160)]
def make(o,i,k): b,w=o[3](i,k);return svg(b,w,o[4])
icon=open(os.path.join(here,'logo.svg'),encoding='utf-8').read();icon=icon[icon.index('<svg'):]
cards=''
for n,o in enumerate(OPTIONS,1):
    for kind,i in (('light',INK),('dark',PAPER)): open(os.path.join(out,f'{o[0]}-{kind}.svg'),'w',encoding='utf-8',newline='\n').write(make(o,i,f'm{kind[0]}')+'\n')
    cards+=(f'<section><div class="n">{make(o,INK,f"a{n}")}</div><div class="r"><div class="n k">{make(o,PAPER,f"b{n}")}</div><div class="n t"><i>{icon}</i>{make(o,INK,f"c{n}")}</div></div><h2>{n}. {o[1]}</h2><p>{o[2]}</p></section>')
open(os.path.join(here,'..','text-logos.html'),'w',encoding='utf-8',newline='\n').write('''<!DOCTYPE html><html lang="en"><meta charset="utf-8"><meta name="viewport" content="width=device-width"><title>D.Raft text logos</title>
<style>body{margin:0;padding:18px 14px;font-family:system-ui,sans-serif;background:#e4e4e1;color:#161616}h1{font-size:20px;margin:0 auto 14px;max-width:900px}main{display:grid;grid-template-columns:repeat(auto-fill,minmax(280px,1fr));gap:12px;max-width:900px;margin:auto}section{background:#fff;border-radius:16px;padding:14px}svg{display:block}.n{background:#f4f4f2;border-radius:12px;height:120px;display:flex;align-items:center;justify-content:center}.n svg{height:84px;max-width:88%}.r{display:grid;grid-template-columns:1fr 1fr;gap:10px;margin-top:10px}.r .n{height:62px}.k{background:#161616}.r .n svg{height:36px}.t{gap:8px}.t i{width:34px;border-radius:8px;overflow:hidden;box-shadow:0 0 0 1px #0002}.r .t i svg{width:34px;height:34px;max-width:none}.r .t>svg{height:22px}h2{font-size:15px;margin:12px 0 2px}p{font-size:13px;line-height:1.4;margin:0;color:#555}</style>
<h1>D.Raft text logos</h1><main>'''+cards+'</main></html>\n')
print(len(os.listdir(out)),'files')
