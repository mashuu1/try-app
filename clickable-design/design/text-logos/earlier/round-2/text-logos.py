"""Text logos for D.Raft, all hand-drawn except the last one: python text-logos.py
Writes text-logos/*.svg (light and dark) and ../text-logos.html to compare them."""
import os,math,re,base64
here=os.path.dirname(os.path.abspath(__file__));out=os.path.join(here,'text-logos');os.makedirs(out,exist_ok=True)
INK,PAPER,RED='#161616','#f4f4f2','#e8352b'
def line(c,w,d,join='round'): return f'<path fill="none" stroke="{c}" stroke-width="{w}" stroke-linecap="round" stroke-linejoin="{join}" d="{d}"/>'
def dot(c,x,y,r): return f'<circle fill="{c}" cx="{x:.1f}" cy="{y:g}" r="{r:g}"/>'
def sticks(ink,w=12,r=9.5,gap=13):
    """One stick width everywhere; f and t are held together by one shared stick. The dot is a record light."""
    y=110+w/2-r;d=line(ink,w,'M20 20V110H40a45 45 0 0 0 0-90Z')
    x=40+math.sqrt((45+w/2+gap+r)**2-(y-65)**2);R=x+r+gap+w/2 # the dot has the same space to the D as to the R
    air=(w-12)*.95;a=R+95+air;f=a+64+air;t=f+46+air/3 # thicker sticks need more room
    return (d+dot(RED,x,y,r)+line(ink,w,f'M{R:.1f} 110V20h28a24.500 24.500 0 0 1 0 49H{R:.1f}M{R+26:.1f} 69L{R+52:.1f} 110')
      +line(ink,w,f'M{a+27:.1f} 56V110M{a+27:.1f} 83a27 27 0 1 0-54 0a27 27 0 1 0 54 0')
      +line(ink,w,f'M{f+24:.1f} 20h-4a20 20 0 0 0-20 20V110M{t:.1f} 32V92a18 18 0 0 0 18 18h4M{f-15:.1f} 58H{t+22:.1f}')),t+42
def waterline(ink,k):
    """Heavy letters floating on one long wave: their bottoms are under water."""
    w,r,gap=20,11.5,12;y=93;red=line(RED,w,'M25 25V105H38a40 40 0 0 0 0-80Z')
    x=38+math.sqrt((40+w/2+gap+r)**2-(y-65)**2);R=x+r+gap+w/2;a=R+99;f=a+69;t=f+53
    d=(line(ink,w,f'M{R:.1f} 105V25h27a22 22 0 0 1 0 44H{R:.1f}M{R+26:.1f} 69L{R+50:.1f} 105')
      +line(ink,w,f'M{a+24:.1f} 57V105M{a+24:.1f} 81a24 24 0 1 0-48 0a24 24 0 1 0 48 0')
      +line(ink,w,f'M{f+22:.1f} 25h-3a19 19 0 0 0-19 19V105M{f-14:.1f} 57H{t+21:.1f}M{t:.1f} 34V88a17 17 0 0 0 17 17h3'))
    W=t+45;n=round((W-36)/64);q=(W-36)/n/2;wave=lambda y,x=18:f'M{x} {y}q{q/2:.2f}-12 {q:.2f} 0'+f't{q:.2f} 0'*(2*n-1)
    return f'<mask id="{k}" maskUnits="userSpaceOnUse" x="0" y="0" width="{W:.0f}" height="146"><path fill="#fff" d="M0 0h{W:.0f}v146H0z"/><path d="{wave(109)}L{W:.0f} 109V146H0V109Z"/></mask><g mask="url(#{k})">{red}{d}</g>'+dot(ink,x,y,r)+line(ink,9,wave(125)),W
def viewfinder(ink):
    """All small letters, seen through a camera: four corners and a record light."""
    w,r,gap=15,9.5,10;d=78;x=d+25+w/2+gap+r;R=x+r+gap+w/2;a=R+77;f=a+61;t=f+53;o=26
    l=(line(ink,w,f'M{d+25} 34V120M{d+25} 95a25 25 0 1 0-50 0a25 25 0 1 0 50 0')+line(ink,w,f'M{R:.1f} 70V120M{R:.1f} 94a24 24 0 0 1 24-24h2')
      +line(ink,w,f'M{a+25:.1f} 70V120M{a+25:.1f} 95a25 25 0 1 0-50 0a25 25 0 1 0 50 0')
      +line(ink,w,f'M{f+20:.1f} 34h-2a18 18 0 0 0-18 18V120M{f-12:.1f} 70H{f+17:.1f}M{t:.1f} 48V103a17 17 0 0 0 17 17h2M{t-10:.1f} 70H{t+18:.1f}'))
    W=t+19+w/2+d-25-w/2;e=12 # as much air on the right as on the left
    c=line(RED,8,f'M{e} {e+o}V{e}H{e+o}M{W-e-o:.1f} {e}H{W-e:.1f}V{e+o}M{W-e:.1f} {154-e-o}V{154-e}H{W-e-o:.1f}M{e+o} {154-e}H{e}V{154-e-o}')
    return l+dot(RED,x,127.5-r,r)+c,W
def filming(ink):
    """The dot is a small camera, and it films the t, who holds hands with the f."""
    w=14;d=line(ink,w,'M21 21V109H38a44 44 0 0 0 0-88Z');x=92.5;R=147;a=R+94;f=a+62;t=f+50
    cam=f'<rect fill="{RED}" x="{x}" y="94" width="22" height="22" rx="6"/><path fill="{RED}" stroke="{RED}" stroke-width="2" stroke-linejoin="round" d="M{x+26} 105l7.500-6.500v13Z"/>'
    return (d+cam+line(ink,w,f'M{R} 109V21h28a23.500 23.500 0 0 1 0 47H{R}M{R+26} 68L{R+51} 109M{a+26} 57V109M{a+26} 83a26 26 0 1 0-52 0a26 26 0 1 0 52 0')
      +line(ink,w,f'M{f+22} 21h-3a19 19 0 0 0-19 19V109M{f-15} 57H{t+24}M{t} 36V90L{t-12} 109M{t} 90L{t+12} 109')+dot(ink,t,27,12)),t+45
def record(ink):
    """The app's own letters (Allo, as large as they get), so it matches the headlines. Only the dot changes: it is a record light."""
    from fontTools.ttLib import TTFont
    from fontTools.varLib import instancer
    from fontTools.pens.svgPathPen import SVGPathPen
    from fontTools.pens.transformPen import TransformPen
    from fontTools.pens.boundsPen import BoundsPen
    if not hasattr(record,'font'):record.font=instancer.instantiateVariableFont(TTFont(os.path.join(here,'fonts','AlloVariable.ttf')),{'wght':850,'ROND':100,'opsz':32})
    g=record.font.getGlyphSet();cm=record.font.getBestCmap();b=BoundsPen(g);g[cm[ord('D')]].draw(b);k=92/(b.bounds[3]-b.bounds[1])
    def put(c,left):
        n=g[cm[ord(c)]];p=BoundsPen(g);n.draw(p);x=left-p.bounds[0]*k;q=SVGPathPen(g,lambda v:f'{v:.1f}'.rstrip('0').rstrip('.'));n.draw(TransformPen(q,(k,0,0,-k,x,112)));return q.getCommands(),left+(p.bounds[2]-p.bounds[0])*k,x+n.width*k
    d,right,_=put('D',14);r=12.5;gap=7;y=112-r
    # The curve of the D bends away at the bottom, so the dot tucks in under it: as much space to the D as to the R.
    cx=right-46;x=cx+math.sqrt((46+gap+r)**2-(y-66)**2);R,_,at=put('R',x+r+gap);paths=[d,R]
    for c in 'aft':
        n=g[cm[ord(c)]];p=BoundsPen(g);n.draw(p);left=at+p.bounds[0]*k-1.6;path,end,at=put(c,left);paths.append(path)
        if c=='f':bar=left+8
        if c=='t':paths.append(f'M{bar:.1f} 48H{left+30:.1f}V66H{bar:.1f}Z') # the f and t hold on to one bar, as in the app's text
    return f'<path fill="{ink}" d="{"".join(paths)}"/>'+dot(RED,x,y,r),end+14
def svg(body,w,h,label=True): return f'<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 {w:.0f} {h}"'+(' role="img" aria-label="D.Raft"' if label else '')+f'>{body}</svg>'
# file, name, what it says, how it is drawn, height of the drawing, top and bottom of its capital letters
OPTIONS=[('1-sticks','Sticks','Drawn like your stick figures. One stick holds the f and t together, and the dot is a record light.',lambda i,k:sticks(i),130,14,116),
 ('2-afloat','Afloat','Bold letters floating on the wave from your icon, with a red D like its sail.',waterline,148,15,115),
 ('3-viewfinder','Viewfinder','All small letters, seen through a camera. The dot is the record light.',lambda i,k:viewfinder(i),154,26,128),
 ('4-filming','Filming','The dot is a tiny camera, and the t is a stick figure holding on to the f.',lambda i,k:filming(i),130,14,116),
 ('5-thick-sticks','Thick sticks','Number 1 with thicker sticks, so it stays strong when it is small.',lambda i,k:sticks(i,19,12,10),130,10.5,119.5),
 ('6-record-dot','Record dot','The letters of your app, so it matches your headlines. The dot turns into a record light.',lambda i,k:record(i),130,20,112)]
def make(o,i,k): b,w=o[3](i,k);return svg(b,w,o[4])
allo=base64.b64encode(open(os.path.join(here,'fonts','AlloVariable.woff2'),'rb').read()).decode()
def sized(o,i,k,cap): return make(o,i,k).replace('<svg ',f'<svg style="height:{o[4]*cap/(o[6]-o[5]):.1f}px;margin:{-(o[5]-2)*cap/(o[6]-o[5]):.1f}px 0 {-(o[4]-o[6]-2)*cap/(o[6]-o[5]):.1f}px {-10*cap/(o[6]-o[5]):.1f}px" ',1)
def card(n,name,text,big,small,foot): return (f'<section><h2>{f"{n}. " if n else ""}{name}</h2><p class="why">{text}</p><div class="big">{big}</div>'
 f'<div class="hello">{small}<h1>Rough draft.<br>Smooth sailing.</h1><p>Turn a few words into a moving storyboard, and film day goes your way.</p><b>Get started</b></div>'
 f'<div class="foot">{foot}<p>Version 0.1</p></div></section>')
cards=card(0,'Now','What your design shows today: plain text in the app’s font.','<span class="t" style="font-size:88px">D.Raft</span>','<span class="t" style="font-size:22px">D.Raft</span>','<span class="t" style="font-size:24px">D.Raft</span>')
for n,o in enumerate(OPTIONS,1):
    for kind,i in (('light',INK),('dark',PAPER)): open(os.path.join(out,f'{o[0]}-{kind}.svg'),'w',encoding='utf-8',newline='\n').write(make(o,i,f'm{kind[0]}')+'\n')
    cards+=card(n,o[1],o[2],sized(o,INK,f'a{n}',64),sized(o,INK,f'b{n}',19),sized(o,PAPER,f'c{n}',20))
open(os.path.join(here,'..','text-logos.html'),'w',encoding='utf-8',newline='\n').write(('<!DOCTYPE html><html lang="en"><meta charset="utf-8"><meta name="viewport" content="width=device-width"><title>D.Raft wordmarks</title><style>'
 '@font-face{font-family:Allo;src:url(data:font/woff2;base64,ALLO) format("woff2");font-weight:100 900}'
 'body{margin:0;padding:22px 16px 40px;background:#d3d3d0;color:#161616;font:420 16px/1.38 Allo,system-ui,sans-serif;font-variation-settings:"ROND" 50}'
 'main{display:grid;grid-template-columns:repeat(auto-fill,minmax(340px,1fr));gap:18px;max-width:1240px;margin:auto}section{background:#fff;border-radius:30px;padding:20px;display:flex;flex-direction:column}'
 'svg{display:block;overflow:visible}h2{font-size:22px;line-height:1.2;margin:0;font-weight:800;font-variation-settings:"ROND" 100}p{margin:0}.why{color:#63635f;font-size:15px;margin:4px 0 14px;flex:1}'
 '.t{font-weight:850;line-height:1;letter-spacing:-.02em;font-variation-settings:"ROND" 100}'
 '.big{height:138px;border-radius:20px;background:#f4f4f2;display:grid;place-items:center}'
 '.hello{margin-top:10px;padding:22px 20px 20px;border-radius:20px;background:#f4f4f2}.hello h1{font-size:34px;line-height:1.08;letter-spacing:-.02em;margin:11px 0 9px;font-weight:850;font-variation-settings:"ROND" 100}.hello p{color:#63635f}.hello b{display:block;margin-top:18px;padding:14px;border-radius:26px;background:#161616;color:#fff;text-align:center;font-weight:600}'
 '.foot{margin-top:10px;padding:20px;border-radius:20px;background:#161616;color:#f4f4f2;display:grid;justify-items:center;gap:7px}.foot p{color:#a8a8a3;font-size:15px}</style><main>').replace('ALLO',allo)+cards+'</main></html>\n')
print(sum(f.endswith('.svg') for f in os.listdir(out)),'files')
