"""Draws every logo option for D.Raft: python logo-options.py
Writes logo-options/*.svg (app icon and name, light and dark) and ../logo-options.html to compare them."""
import os,re
from fontTools.ttLib import TTFont
from fontTools.varLib import instancer
from fontTools.pens.svgPathPen import SVGPathPen
from fontTools.pens.transformPen import TransformPen
here=os.path.dirname(os.path.abspath(__file__));out=os.path.join(here,'logo-options');os.makedirs(out,exist_ok=True)
INK,PAPER,RED='#161616','#f4f4f2','#e8352b'
# The letters of the name, taken from the Allo font exactly as the splash screen draws them (large text, so opsz 32).
font=instancer.instantiateVariableFont(TTFont(os.path.join(here,'fonts','AlloVariable.ttf')),{'wght':850,'ROND':100,'opsz':32})
glyphs,cmap,size=font.getGlyphSet(),font.getBestCmap(),118.3/font['head'].unitsPerEm
def letter(c,x):
    p=SVGPathPen(glyphs,ntos=lambda v:str(round(v)) if abs(v-round(v))<.05 else '%.1f'%v);glyphs[cmap[ord(c)]].draw(TransformPen(p,(size,0,0,-size,x,109)))
    path,at='',None
    for cmd,args in re.findall(r'([MLHVQZ])([^MLHVQZ]*)',p.getCommands()):
        n=[float(v) for v in re.findall(r'-?[\d.]+',args)]
        if cmd=='Q' and n[:2]==n[2:]==at: continue # a curve that goes nowhere
        at={'H':lambda:[n[0],at[1]],'V':lambda:[at[0],n[0]],'Z':lambda:at}.get(cmd,lambda:n[-2:])();path+=cmd+args
    return path
DOT=letter('.',149.41) # as much space to the curve of the D as to the R
RAFT=''.join(letter(c,x) for c,x in (('R',179.3),('a',251),('f',313.3),('t',348.3)))
def stroke(color,width,d,cap='round'): return f'<path fill="none" stroke="{color}" stroke-width="{width}" stroke-linecap="{cap}" stroke-linejoin="round" d="{d}"/>'
def raft(ink,paper,end,ropes,waves): return (stroke(ink,8.5,'M30 172q14-15 28 0'+'t28 0'*(waves-1))+stroke(ink,17,f'M36.5 123.5H{end-8.5}M36.5 145.5H{end-8.5}')
    +stroke(paper,5.5,''.join(f'M{x} 113v43' for x in ropes),'butt'))
def mast(ink): return stroke(ink,12,'M59 23v95')
SAIL='M79 23H110a43 43 0 0 1 0 86H79a8 8 0 0 1-8-8V31a8 8 0 0 1 8-8Z'
PLAY='<path d="M94 50.8A4 4 0 0 1 100 47.4L126.8 62.5A4 4 0 0 1 126.8 69.5L100 84.6A4 4 0 0 1 94 81.2Z"/>'
PLAIN='<path d="M99 48H109a18 18 0 0 1 0 36H99a4 4 0 0 1-4-4V52a4 4 0 0 1 4-4Z"/>'
CAMERA='<rect x="83" y="64" width="33" height="22" rx="5.5"/><circle cx="91" cy="53.5" r="8.5"/><circle cx="109" cy="51" r="11"/><path stroke-width="4.5" stroke-linejoin="round" d="M123.5 75l8.5-7v14Z"/>'
def sail(color,paper,hole): return f'<path fill="{color}" d="{SAIL}"/><g fill="{paper}" stroke="{paper}" stroke-width="0">{hole}</g>'
def simple_camera(color,x,y,width): # the user's own camera: body 52 x 39 with round corners, a gap of 5, then a lens 20 x 29
    k=width/76;x-=width/2;j=4*k # j rounds the corners of the lens
    return (f'<rect fill="{color}" x="{x:.2f}" y="{y-19.5*k:.2f}" width="{52*k:.2f}" height="{39*k:.2f}" rx="{10*k:.2f}"/>'
      f'<path fill="{color}" stroke="{color}" stroke-width="{j:.2f}" stroke-linejoin="round" d="M{x+57*k+j*.9:.2f} {y}L{x+76*k-j/2:.2f} {y-14.5*k+j*.8:.2f}V{y+14.5*k-j*.8:.2f}Z"/>')
def open_d(ink): return stroke(ink,15,'M62 24V118')+stroke(ink,15,'M62 30.5H110a35.5 35.5 0 0 1 0 71H62') # the mast is the straight side of the D
def men(ink,k=1,right=137): # one stands straight, the other leans out; hand in hand they are a D
    b=(stroke(RED,14,'M88 50.5H103.75a26.25 26.25 0 0 1 0 52.5H72')+f'<circle fill="{RED}" cx="118.75" cy="31" r="12"/>'
      +stroke(ink,14,'M72 103V50.5H88')+f'<circle fill="{ink}" cx="72" cy="29" r="12"/>')
    return b if k==1 else f'<g transform="translate({right-137*k:g} {109.5-110*k:g}) scale({k})">{b}</g>'
OPTIONS=[ # file, title, line, color of the dot, what stands on the raft (in the icon, in the name)
 ('A-black-d-red-dot','Black D, red dot','Play button plus record light',True,lambda i,p,big:mast(i)+sail(i,p,PLAY)+('' if big else f'<circle fill="{RED}" cx="161" cy="98" r="11"/>')),
 ('B-red-d-plain','Red D, no play button','Just the letter',False,lambda i,p,big:mast(i)+sail(RED,p,PLAIN)),
 ('C-red-d-camera','Red D, film camera','Camera instead of play',False,lambda i,p,big:mast(i)+sail(RED,p,CAMERA)),
 ('D-two-stickmen','Two stickmen','Hand in hand, they make the D',False,lambda i,p,big:men(i,1.3,153) if big else men(i)),
 ('E-black-d-red-camera','Black D, red camera','Your simple camera in the middle',False,lambda i,p,big:open_d(i)+simple_camera(RED,104,66,52)),
 ('F-red-d-simple-camera','Red D, simple camera','The same camera, cut out',False,lambda i,p,big:mast(i)+sail(RED,p,'')+simple_camera(p,108,66,52))]
NEW='EF' # shown first on the page
def icon(o,i=INK,p=PAPER): return f'<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 200 200"><path fill="{p}" d="M0 0h200v200H0z"/>{raft(i,p,172,[46.75,153.25],5)}{o[4](i,p,False)}</svg>'
def name(o,i=INK,p=PAPER): return f'<svg xmlns="http://www.w3.org/2000/svg" viewBox="4 -22 437 212">{raft(i,p,417,[46.75,164,281,398.25],14)}{o[4](i,p,True)}<path fill="{RED if o[3] else i}" d="{DOT}"/><path fill="{i}" d="{RAFT}"/></svg>'
cards={}
for o in OPTIONS:
    for kind,svg in (('icon',icon(o)),('icon-dark',icon(o,PAPER,INK)),('name',name(o)),('name-dark',name(o,PAPER,INK))):
        open(os.path.join(out,f'{o[0]}-{kind}.svg'),'w',encoding='utf-8',newline='\n').write(svg+'\n')
    cards[o[0][0]]=(f'<section><div class="i"><span>{icon(o)}</span><span class="s">{icon(o)}</span><span class="s">{icon(o,PAPER,INK)}</span></div><div class="n">{name(o)}</div><div class="n k">{name(o,PAPER,INK)}</div>'
      f'<h2>{o[0][0]}. {o[1]}</h2><p>{o[2]}</p></section>')
open(os.path.join(here,'..','logo-options.html'),'w',encoding='utf-8',newline='\n').write('''<!DOCTYPE html><html lang="en"><meta charset="utf-8"><meta name="viewport" content="width=device-width"><title>D.Raft logo options</title>
<style>body{margin:0;padding:18px 14px;font-family:system-ui,sans-serif;background:#e4e4e1;color:#161616}h1{font-size:20px;margin:0 auto;max-width:900px}h3{font-size:14px;font-weight:600;color:#555;margin:14px auto 8px;max-width:900px}main{display:grid;grid-template-columns:repeat(auto-fill,minmax(170px,1fr));gap:12px;max-width:900px;margin:auto}section{background:#fff;border-radius:16px;padding:14px}svg{display:block}.i{display:flex;align-items:flex-end;gap:8px}.i span{width:88px;border-radius:20px;overflow:hidden;box-shadow:0 0 0 1px #0002}.i .s{width:28px;border-radius:6.5px}.n{background:#f4f4f2;border-radius:12px;padding:6px 8px;margin-top:10px}.k{background:#161616}h2{font-size:15px;margin:12px 0 2px}p{font-size:13px;margin:0;color:#555}</style>
<h1>D.Raft logo options</h1><h3>New</h3><main>'''+''.join(c for k,c in cards.items() if k in NEW)+'</main><h3>Earlier options</h3><main>'+''.join(c for k,c in cards.items() if k not in NEW)+'</main></html>\n')
print(len(OPTIONS),'options,',len(os.listdir(out)),'files')
