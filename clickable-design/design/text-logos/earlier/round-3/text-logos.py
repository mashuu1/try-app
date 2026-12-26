"""Text logos for D.Raft, all hand-drawn: python text-logos.py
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
def raft(ink,x,w=19,bar=None):
    """The letters R, a, f and t of Thick sticks, starting at x (the left edge of the R)."""
    R=x+w/2;a=R+101.65;f=a+70.65;t=f+48.2
    d=(line(ink,w,f'M{R:.1f} 110V20h28a24.5 24.5 0 0 1 0 49H{R:.1f}M{R+26:.1f} 69L{R+52:.1f} 110')
      +line(ink,w,f'M{a+27:.1f} 56V110M{a+27:.1f} 83a27 27 0 1 0-54 0a27 27 0 1 0 54 0')
      +line(ink,w,f'M{f+24:.1f} 20h-4a20 20 0 0 0-20 20V110M{t:.1f} 32V92a18 18 0 0 0 18 18h4'+('' if bar else f'M{f-15:.1f} 58H{t+22:.1f}')))
    return (bar(f,t) if bar else '')+d,t+22+w/2
def panel(ink):
    """The name on one storyboard panel, with the record light on."""
    paper=PAPER if ink==INK else INK;w,r,gap=19,12,10;y=110+w/2-r;x=40+math.sqrt((45+w/2+gap+r)**2-(y-65)**2)
    d,end=raft(paper,x+r+gap);W=end+10.5+2*20;return f'<rect fill="{ink}" width="{W:.0f}" height="162" rx="34"/><g transform="translate(20 16)">'+line(paper,w,'M20 20V110H40a45 45 0 0 0 0-90Z')+dot(RED,x,y,r)+d+'</g>',W
def sail(ink):
    """The D is a mast with a red sail, the same one as on the icon. The camera is left out, it would be too small to see."""
    r,gap,m=12,10,48;y=119.5-r;cx=54;cy=10.5+m;x=cx+math.sqrt((m+gap+r)**2-(y-cy)**2);d,end=raft(ink,x+r+gap)
    return line(ink,19,'M20 20V110')+f'<path fill="{RED}" d="M36 10.5H{cx}a{m} {m} 0 0 1 0 {2*m}H36a3 3 0 0 1-3-3V13.5a3 3 0 0 1 3-3Z"/>'+dot(ink,x,y,r)+d,end+10
def arrow(ink):
    """The f and t stand in front of the red camera arrow from the drawings. Behind them, or it would cross out the word."""
    w,r,gap=19,12,10;y=110+w/2-r;x=40+math.sqrt((45+w/2+gap+r)**2-(y-65)**2);tip=[0]
    def bar(f,t):
        tip[0]=t+66;return line(RED,17,f'M{f-16:.1f} 58H{t+38:.1f}')+f'<path fill="{RED}" stroke="{RED}" stroke-width="7" stroke-linejoin="round" d="M{t+31:.1f} 34.5L{t+62:.1f} 58L{t+31:.1f} 81.5Z"/>'
    d,_=raft(ink,x+r+gap,w,bar);return line(ink,w,'M20 20V110H40a45 45 0 0 0 0-90Z')+dot(ink,x,y,r)+d,tip[0]+10
def glyph(c,x,w):
    """The center lines of one stick letter, for any thickness: all letters stay between 10.5 and 119.5. x is the middle of the first stick."""
    T,B=10.5+w/2,119.5-w/2
    if c=='D':r=(B-T)/2;return f'M{x:.1f} {T}V{B}H{x+20:.1f}a{r} {r} 0 0 0 0 {-2*r}Z'
    if c=='R':r=(B-T)*.272;m=T+2*r;return f'M{x:.1f} {B}V{T}h28a{r:.2f} {r:.2f} 0 0 1 0 {2*r:.2f}H{x:.1f}M{x+26:.1f} {m:.2f}L{x+52:.1f} {B}'
    if c=='a':r=(B-46.5-w/2)/2;y=B-r;x+=2*r;return f'M{x:.1f} {y-r:.1f}V{B}M{x:.1f} {y:.1f}a{r} {r} 0 1 0 {-2*r} 0a{r} {r} 0 1 0 {2*r} 0'
    if c=='f':return f'M{x+24:.1f} {T}h-4a20 20 0 0 0-20 20V{B}'
    if c=='t':return f'M{x:.1f} {T+12}V{B-18}a18 18 0 0 0 18 18h4'
def tuck(x,w,r,gap,by):
    """Where the dot goes so it has the same space to the curve of the D as to the R, and where the R starts."""
    R=54.5;y=by-r;at=x+20+math.sqrt((R+gap+r)**2-(y-65)**2);return at,y,at+r+gap
def stencil(ink):
    """Sprayed on like the letters on a camera case: solid shapes, split by one narrow cut."""
    c,q=5.5,'Z';s=24;p=[f'M10 10.5H{10+s}V119.5H10Z'];b=10+s+c;p.append(f'M{b} 10.5h6a54.5 54.5 0 0 1 0 109h-6Z')
    r=12.5;y=119.5-r;x=b+6+math.sqrt((54.5+8+r)**2-(y-65)**2);R=x+r+8
    p.append(f'M{R:.1f} 10.5h{s}V119.5h-{s}Z');b=R+s+c;p.append(f'M{b:.1f} 10.5h7a34 34 0 0 1 12 65.8L{b+44:.1f} 119.5h-28.5L{b:.1f} 86Z')
    a=b+49;m=37.5;p.append(f'M{a+m:.1f} 44.500a{m} {m} 0 0 0 0 {2*m}Z');b=a+m+c;p.append(f'M{b:.1f} 44.5h{s}V119.5h-{s}Z')
    f=b+s+9;p.append(f'M{f:.1f} 47h9V42a31.5 31.5 0 0 1 31.5-31.5h9.500v22h-6a11 11 0 0 0-11 11V47h14v21h-14V119.5h-{s}V68h-9Z')
    t=f+53;p.append(f'M{t:.1f} 47h5V22h{s}V47h17v21h-17V87a10.500 10.500 0 0 0 10.500 10.500h6.5v22h-10a31 31 0 0 1-31-31V68h-5Z')
    return f'<path fill="{ink}" d="{"".join(p)}"/>'+dot(RED,x,y,r),t+56
def lens(ink):
    """The app's own letters, but the a is a camera lens."""
    from fontTools.ttLib import TTFont
    from fontTools.varLib import instancer
    from fontTools.pens.svgPathPen import SVGPathPen
    from fontTools.pens.transformPen import TransformPen
    from fontTools.pens.boundsPen import BoundsPen
    font=instancer.instantiateVariableFont(TTFont(os.path.join(here,'fonts','AlloVariable.ttf')),{'wght':850,'ROND':100,'opsz':32});g=font.getGlyphSet();cm=font.getBestCmap()
    def box(c): p=BoundsPen(g);g[cm[ord(c)]].draw(p);return p.bounds
    k=104/(box('D')[3]-box('D')[1])
    def put(c,left): q=SVGPathPen(g,lambda v:f'{v:.1f}'.rstrip('0').rstrip('.'));b=box(c);g[cm[ord(c)]].draw(TransformPen(q,(k,0,0,-k,left-b[0]*k,118)));return q.getCommands(),left+(b[2]-b[0])*k
    d,right=put('D',12);r=13.5;gap=8;y=118-r;x=right-52+math.sqrt((52+gap+r)**2-(y-66)**2);R,end=put('R',x+r+gap)
    m=39;cx=end+5+m;cy=119-m;s=22;f,fe=put('f',cx+m+19);t,te=put('t',fe-3);bar=cx+m+30
    return (f'<path fill="{ink}" d="{d}{R}{f}{t}"/>'+line(ink,20.6,f'M{bar:.1f} 56.1H{fe+12:.1f}').replace('round"','butt"',1)+dot(ink,x,y,r)+f'<circle fill="none" stroke="{ink}" stroke-width="16" cx="{cx:.1f}" cy="{cy}" r="{m-8}"/>'
      +dot(RED,cx,cy,15.5)+line(ink,s-3,f'M{cx+m-3:.1f} {cy-m+9.5}V{119-9.5}')),te+12
def rails(ink):
    """Every letter is laid out like dolly track, two rails side by side. The camera is the red dot."""
    paper=PAPER if ink==INK else INK;w,r,gap=25,13,9;x,y,R=tuck(22.5,w,r,gap,119.5);R+=w/2;a=R+76;f=a+100;t=f+51
    d=glyph('D',22.5,w)+glyph('R',R,w)+glyph('a',a,w)+glyph('f',f,w)+glyph('t',t,w)+f'M{f-16:.1f} 58H{t+22:.1f}'
    return line(ink,w,d)+line(paper,8.5,d)+dot(RED,x,y,r),t+22+w/2+10
def pushin(ink):
    """From a thin first line to a bold last one: a rough draft getting finished, or a camera pushing in."""
    D,Rr,A,F,T=9,14,18.5,23,28;r,gap=10.5,10;x,y,R=tuck(10+D/2,D,r,gap,119.5);R+=Rr/2;a=R+73;f=a+97;t=f+51
    return (line(ink,D,glyph('D',10+D/2,D))+dot(RED,x,y,r)+line(ink,Rr,glyph('R',R,Rr))+line(ink,A,glyph('a',a,A))
      +line(ink,F,glyph('f',f,F)+f'M{f-14:.1f} 58H{t:.1f}')+line(ink,T,glyph('t',t,T)+f'M{t:.1f} 58h23')),t+47
def swell(ink):
    """Nothing but letters, bobbing on a wave you can't see. The dot is a red buoy."""
    w,r,gap=20,12.5,12;x,y,R=tuck(26,w,r,gap,119.5);R+=w/2+3;a=R+86;f=a+99;t=f+48
    def bob(body,cx,cy=119): # each piece rides the same wave: up, down, and leaning with the slope
        v=cx/270*2*math.pi+2.5;return f'<g transform="translate(0 {14+11*math.sin(v):.1f}) rotate({9.5*math.cos(v):.1f} {cx:.1f} {cy})">{body}</g>'
    return (bob(line(ink,w,glyph('D',26,w)),58)+bob(dot(RED,x,y,r),x)+bob(line(ink,w,glyph('R',R,w)),R+28)+bob(line(ink,w,glyph('a',a,w)),a+27)
      +bob(line(ink,w,glyph('f',f,w)+glyph('t',t,w)+f'M{f-15:.1f} 58H{t+22:.1f}'),f+26)),t+48
def svg(body,w,h,label=True): return f'<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 {w:.0f} {h}"'+(' role="img" aria-label="D.Raft"' if label else '')+f'>{body}</svg>'
# file, name, what it says, how it is drawn, height of the drawing, top and bottom of its capital letters
OPTIONS=[('1-sticks','Sticks','Drawn like your stick figures. One stick holds the f and t together, and the dot is a record light.',lambda i,k:sticks(i),130,14,116),
 ('2-afloat','Afloat','Bold letters floating on the wave from your icon, with a red D like its sail.',waterline,148,15,115),
 ('3-panel','Panel','The name sits on one storyboard panel, with the record light on.',lambda i,k:panel(i),162,0,131),
 ('4-sail','Sail','The D is a mast with a red sail, the same sail as on your app icon.',lambda i,k:sail(i),130,10.5,119.5),
 ('5-thick-sticks','Thick sticks','Number 1 with thicker sticks, so it stays strong when it is small.',lambda i,k:sticks(i,19,12,10),130,10.5,119.5),
 ('6-arrow','Arrow','The bar through the f and t is the red camera arrow from your storyboards.',lambda i,k:arrow(i),130,10.5,119.5),
 ('7-stencil','Stencil','Like the letters sprayed on camera cases: solid shapes with one clean cut.',lambda i,k:stencil(i),130,10.5,119.5),
 ('8-lens','Lens','Your app’s letters, but the a is a camera lens looking at you.',lambda i,k:lens(i),130,14,118),
 ('9-tracks','Tracks','Letters laid out like dolly tracks, with the camera as a red dot.',lambda i,k:rails(i),130,10.5,119.5),
 ('10-push-in','Push in','From a thin line to a bold one: a rough draft getting finished, like a camera pushing in.',lambda i,k:pushin(i),130,10.5,119.5),
 ('11-swell','Swell','The letters bob on a wave you can’t see. The dot is a red buoy.',lambda i,k:swell(i),160,16,142)]
def make(o,i,k): b,w=o[3](i,k);return svg(b,w,o[4])
allo=base64.b64encode(open(os.path.join(here,'fonts','AlloVariable.woff2'),'rb').read()).decode()
def sized(o,i,k,cap):
    if not o[5]: return make(o,i,k).replace('<svg ',f'<svg style="height:{o[4]*cap/o[6]:.1f}px" ',1) # a panel has its own edges
    return make(o,i,k).replace('<svg ',f'<svg style="height:{o[4]*cap/(o[6]-o[5]):.1f}px;margin:{-(o[5]-2)*cap/(o[6]-o[5]):.1f}px 0 {-(o[4]-o[6]-2)*cap/(o[6]-o[5]):.1f}px {-10*cap/(o[6]-o[5]):.1f}px" ',1)
def card(n,name,text,big,small,foot): return (f'<section id="w{n}"><h2>{f"{n}. " if n else ""}{name}</h2><p class="why">{text}</p><div class="big">{big}</div>'
 f'<div class="hello">{small}<h1>Rough draft.<br>Smooth sailing.</h1><p>Turn a few words into a moving storyboard, and film day goes your way.</p><b>Get started</b></div>'
 f'<div class="foot">{foot}<p>Version 0.1</p></div></section>')
cards=card(0,'Now','What your design shows today: plain text in the app’s font.','<span class="t" style="font-size:88px">D.Raft</span>','<span class="t" style="font-size:22px">D.Raft</span>','<span class="t" style="font-size:24px">D.Raft</span>')
glance=''
for n,o in enumerate(OPTIONS,1):
    glance+=f'<a href="#w{n}">{sized(o,INK,f"g{n}",42)}<span>{n}. {o[1]}</span></a>'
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
 '.foot{margin-top:10px;padding:20px;border-radius:20px;background:#161616;color:#f4f4f2;display:grid;justify-items:center;gap:7px}.foot p{color:#a8a8a3;font-size:15px}nav{display:grid;grid-template-columns:repeat(auto-fill,minmax(178px,1fr));gap:10px;max-width:1240px;margin:0 auto 18px}nav a{height:124px;border-radius:24px;background:#f4f4f2;color:#63635f;font-size:15px;text-decoration:none;display:flex;flex-direction:column;align-items:center;justify-content:flex-end;gap:12px;padding-bottom:13px}nav a:focus-visible{outline:3px solid #161616}section{scroll-margin:14px}</style><nav aria-label="All wordmarks">').replace('ALLO',allo)+glance+'</nav><main>'+cards+'</main></html>\n')
print(sum(f.endswith('.svg') for f in os.listdir(out)),'files')
