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
def swell(ink):
    """Nothing but letters, bobbing on a wave you can't see. The dot is a red buoy."""
    w,r,gap=20,12.5,12;x,y,R=tuck(26,w,r,gap,119.5);R+=w/2+3;a=R+86;f=a+99;t=f+48
    def bob(body,cx,cy=119): # each piece rides the same wave: up, down, and leaning with the slope
        v=cx/270*2*math.pi+2.5;return f'<g transform="translate(0 {14+11*math.sin(v):.1f}) rotate({9.5*math.cos(v):.1f} {cx:.1f} {cy})">{body}</g>'
    return (bob(line(ink,w,glyph('D',26,w)),58)+bob(dot(RED,x,y,r),x)+bob(line(ink,w,glyph('R',R,w)),R+28)+bob(line(ink,w,glyph('a',a,w)),a+27)
      +bob(line(ink,w,glyph('f',f,w)+glyph('t',t,w)+f'M{f-15:.1f} 58H{t+22:.1f}'),f+26)),t+48
# ---- the three the user kept, refined
def sticks2(ink):
    """A little thicker with a bigger record light, and the same air between all letters."""
    w,r,gap=14.5,11.5,10;D=10+w/2;x,y,R=tuck(D,w,r,gap,119.5);R+=w/2;a=R+61+w;f=a+73.25-w/4*3+w+22;t=f+47
    return line(ink,w,glyph('D',D,w)+glyph('R',R,w)+glyph('a',a,w)+glyph('f',f,w)+glyph('t',t,w)+f'M{f-15:.1f} 58H{t+22:.1f}')+dot(RED,x,y,r),t+22+w/2+10
def afloat2(ink,k):
    """Five calm waves instead of six short ones, so they stay open when small. Every letter dips in with the same gap, and the dot floats."""
    w,r,gap=21,12.5,9;D=10+w/2;x,_,R=tuck(D,w,r,gap,112);R+=w/2;a=R+61+w;f=a+73.25-w/4*3+w+20;t=f+49;W=t+22+w/2+10;n=5;q=(W-24)/n/2
    wave=lambda y:f'M12 {y}q{q/2:.2f}-13 {q:.2f} 0'+f't{q:.2f} 0'*(2*n-1);sea=125
    letters=line(RED,w,glyph('D',D,w))+line(ink,w,glyph('R',R,w)+glyph('a',a,w)+glyph('f',f,w)+glyph('t',t,w)+f'M{f-15:.1f} 58H{t+22:.1f}')
    ride=sea-6.5*math.sin(math.pi*(x-12)/q)-5.5-7-r # the dot rides on the water at its own place
    return f'<mask id="{k}" maskUnits="userSpaceOnUse" x="0" y="0" width="{W:.0f}" height="140"><path fill="#fff" d="M0 0h{W:.0f}v140H0z"/><path d="{wave(sea-12)}L{W:.0f} {sea-12}V140H0V{sea-12}Z"/></mask><g mask="url(#{k})">{letters}</g>'+dot(ink,x,ride,r)+line(ink,11,wave(sea)),W
def swell2(ink):
    """The same bobbing letters, calmer and evenly spaced, with a bigger buoy."""
    w=21;out=''
    def bob(body,cx,down,lean): return f'<g transform="translate(0 {down}) rotate({lean} {cx:.1f} 65)">{body}</g>'
    D=26;R=161;a=243;f=337;t=f+49
    return (bob(line(ink,w,glyph('D',D,w)),58,14,-7)+dot(RED,121.5,128,13.5)+bob(line(ink,w,glyph('R',R,w)),R+26,17,7)+bob(line(ink,w,glyph('a',a,w)),a+27,25,-6)
      +bob(line(ink,w,glyph('f',f,w)+glyph('t',t,w)+f'M{f-15:.1f} 58H{t+22:.1f}'),f+26,13,4)),t+46
def svg(body,w,h,label=True): return f'<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 {w:.0f} {h}"'+(' role="img" aria-label="D.Raft"' if label else '')+f'>{body}</svg>'
# file, name, what it says, how it is drawn, height of the drawing, top and bottom of its capital letters
OPTIONS=[('1-sticks','1. Sticks','As it was: one thin stick width, the f and t held together by one stick.',lambda i,k:sticks(i),130,14,116),
 ('1-sticks-refined','1. Sticks, refined','A little thicker with a bigger record light, and even space between the letters.',lambda i,k:sticks2(i),130,10.5,119.5),
 ('2-afloat','2. Afloat','As it was: bold letters floating on six short waves.',waterline,148,15,115),
 ('2-afloat-refined','2. Afloat, refined','Calmer waves that stay open when small. Every letter dips in evenly, and the dot floats.',afloat2,139,10.5,115),
 ('11-swell','11. Swell','As it was: letters bobbing on a wave you can’t see, with a red buoy.',lambda i,k:swell(i),160,16,142),
 ('11-swell-refined','11. Swell, refined','Calmer and evenly spaced, with a bigger buoy.',lambda i,k:swell2(i),160,20,146)]
def make(o,i,k): b,w=o[3](i,k);return svg(b,w,o[4])
allo=base64.b64encode(open(os.path.join(here,'fonts','AlloVariable.woff2'),'rb').read()).decode()
def sized(o,i,k,cap):
    if not o[5]: return make(o,i,k).replace('<svg ',f'<svg style="height:{o[4]*cap/o[6]:.1f}px" ',1) # a panel has its own edges
    return make(o,i,k).replace('<svg ',f'<svg style="height:{o[4]*cap/(o[6]-o[5]):.1f}px;margin:{-(o[5]-2)*cap/(o[6]-o[5]):.1f}px 0 {-(o[4]-o[6]-2)*cap/(o[6]-o[5]):.1f}px {-10*cap/(o[6]-o[5]):.1f}px" ',1)
def card(n,name,text,big,small,foot): return (f'<section id="w{n}"><h2>{name}</h2><p class="why">{text}</p><div class="big">{big}</div>'
 f'<div class="hello">{small}<h1>Rough draft.<br>Smooth sailing.</h1><p>Turn a few words into a moving storyboard, and film day goes your way.</p><b>Get started</b></div>'
 f'<div class="foot">{foot}<p>Version 0.1</p></div></section>')
now=card(0,'Now','What your design shows today: plain text in the app’s font.','<span class="t" style="font-size:88px">D.Raft</span>','<span class="t" style="font-size:22px">D.Raft</span>','<span class="t" style="font-size:24px">D.Raft</span>')
glance=cards=''
for n,o in enumerate(OPTIONS,1):
    glance+=f'<a href="#w{n}">{sized(o,INK,f"g{n}",42)}<span>{o[1]}</span></a>'
    for kind,i in (('light',INK),('dark',PAPER)): open(os.path.join(out,f'{o[0]}-{kind}.svg'),'w',encoding='utf-8',newline='\n').write(make(o,i,f'm{kind[0]}')+'\n')
    cards+=card(n,o[1],o[2],sized(o,INK,f'a{n}',64),sized(o,INK,f'b{n}',19),sized(o,PAPER,f'c{n}',20))
open(os.path.join(here,'..','text-logos.html'),'w',encoding='utf-8',newline='\n').write(('<!DOCTYPE html><html lang="en"><meta charset="utf-8"><meta name="viewport" content="width=device-width"><title>D.Raft wordmarks</title><style>'
 '@font-face{font-family:Allo;src:url(data:font/woff2;base64,ALLO) format("woff2");font-weight:100 900}'
 'body{margin:0;padding:22px 16px 40px;background:#d3d3d0;color:#161616;font:420 16px/1.38 Allo,system-ui,sans-serif;font-variation-settings:"ROND" 50}'
 'main{display:grid;grid-template-columns:repeat(auto-fit,minmax(340px,1fr));gap:18px;max-width:1240px;margin:auto}section{background:#fff;border-radius:30px;padding:20px;display:flex;flex-direction:column}'
 'svg{display:block;overflow:visible}h2{font-size:22px;line-height:1.2;margin:0;font-weight:800;font-variation-settings:"ROND" 100}p{margin:0}.why{color:#63635f;font-size:15px;margin:4px 0 14px;flex:1}'
 '.t{font-weight:850;line-height:1;letter-spacing:-.02em;font-variation-settings:"ROND" 100}'
 '.big{height:138px;border-radius:20px;background:#f4f4f2;display:grid;place-items:center}'
 '.hello{margin-top:10px;padding:22px 20px 20px;border-radius:20px;background:#f4f4f2}.hello h1{font-size:34px;line-height:1.08;letter-spacing:-.02em;margin:11px 0 9px;font-weight:850;font-variation-settings:"ROND" 100}.hello p{color:#63635f}.hello b{display:block;margin-top:18px;padding:14px;border-radius:26px;background:#161616;color:#fff;text-align:center;font-weight:600}'
 '.foot{margin-top:10px;padding:20px;border-radius:20px;background:#161616;color:#f4f4f2;display:grid;justify-items:center;gap:7px}.foot p{color:#a8a8a3;font-size:15px}nav{display:grid;grid-template-columns:1fr 1fr;gap:10px;max-width:1240px;margin:0 auto 18px}nav a{height:124px;border-radius:24px;background:#f4f4f2;color:#63635f;font-size:15px;text-decoration:none;display:flex;flex-direction:column;align-items:center;justify-content:flex-end;gap:19px;padding-bottom:13px}nav a:focus-visible{outline:3px solid #161616}section{scroll-margin:14px}</style><nav aria-label="All wordmarks">').replace('ALLO',allo)+glance+'</nav><main>'+cards+now+'</main></html>\n')
print(sum(f.endswith('.svg') for f in os.listdir(out)),'files')
