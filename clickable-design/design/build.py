"""Builds iphone-design.html from the tested shot engine plus the design below."""
import math,re,os
here=os.path.dirname(os.path.abspath(__file__))
src=open(os.path.join(here,'..','shot-visualizer.html'),encoding='utf-8').read()
engine=src[src.index('const SIZES='):src.index('/* ---------- interface')]
engine+=src[src.index('const m1='):src.index('function details(){')]
def sub(a,b):
    global engine
    assert a in engine,a; engine=engine.replace(a,b)
for a,b in [("'#bcdcec'","'#d9d9d9'"),("'#8fa0aa'","'#a6a6a6'"),("'#22282d'","'#161616'"),("'#7a4a2b'","'#8a8a8a'"),("'#d8ebf4'","'#e9e9e9'"),("'#2f86b5'","'#161616'"),("'#c93a2b'","RED"),("'rgba(201,58,43,.13)'","RED+'24'"),("'#5b6770'","'#666'"),('13px "Segoe UI",sans-serif','500 13px Allo,sans-serif')]: sub(a,b)
def gear(teeth=8,ro=10.4,ri=7.9,hole=3.3):
    p=[]
    for i in range(teeth):
        c=2*math.pi*i/teeth
        for a,r in((-.27,ri),(-.17,ro),(.17,ro),(.27,ri)): p.append((12+r*math.sin(c+a),12-r*math.cos(c+a)))
    return 'M'+'L'.join(f'{x:.2f} {y:.2f}' for x,y in p)+f'ZM12 {12-hole}a{hole} {hole} 0 1 0 0 {2*hole}a{hole} {hole} 0 1 0 0 {-2*hole}Z'
J='stroke="currentColor" stroke-linejoin="round" stroke-width='
ICONS={
 'projects':'<path fill-rule="evenodd" d="M2.6 6.9 19.7 2.4a1 1 0 0 1 1.2.7l.7 2.5L3.8 10.4a1 1 0 0 1-1.2-.7l-.5-1.6a1 1 0 0 1 .5-1.2ZM7.2 5.7l1.9 3 2.8-.8-1.9-2.9ZM13.4 4.1l1.9 2.9 2.8-.7-1.9-3Z"/><path d="M2.5 11.8h19V18a3.2 3.2 0 0 1-3.2 3.2H5.7A3.2 3.2 0 0 1 2.5 18Z"/>',
 'storyboard':'<path fill-rule="evenodd" d="M5 2.8h14a2.4 2.4 0 0 1 2.4 2.4v6.2a2.4 2.4 0 0 1-2.4 2.4H5a2.4 2.4 0 0 1-2.4-2.4V5.2A2.4 2.4 0 0 1 5 2.8ZM10.2 5.6v5.4a.5.5 0 0 0 .8.4l4.1-2.7a.5.5 0 0 0 0-.8L11 5.2a.5.5 0 0 0-.8.4Z"/><rect x="2.6" y="15.6" width="8.5" height="5.6" rx="1.8"/><rect x="12.9" y="15.6" width="8.5" height="5.6" rx="1.8"/>',
 'describe':'<path fill-rule="evenodd" d="M6 2.8h12a3.6 3.6 0 0 1 3.6 3.6v7.2a3.6 3.6 0 0 1-3.6 3.6h-5.4l-4.7 4a.8.8 0 0 1-1.3-.6v-3.4H6a3.6 3.6 0 0 1-3.6-3.6V6.400A3.6 3.6 0 0 1 6 2.8ZM7.300 8.300a.9.9 0 0 0-.9.9v1.600a.9.9 0 0 0 1.800 0V9.200a.9.9 0 0 0-.9-.9ZM12 5.700a.9.9 0 0 0-.9.9v6.800a.9.9 0 0 0 1.800 0V6.600a.9.9 0 0 0-.9-.9ZM16.700 7.500a.9.9 0 0 0-.9.9v3.200a.9.9 0 0 0 1.800 0V8.400a.9.9 0 0 0-.9-.9Z"/>',
 'settings':f'<path fill-rule="evenodd" {J}"1.2" d="{gear()}"/>',
 'play':f'<path {J}"2.6" d="M7.500 5.200v13.600L18.600 12Z"/>',
 'pause':'<rect x="5.200" y="4" width="5" height="16" rx="1.700"/><rect x="13.800" y="4" width="5" height="16" rx="1.700"/>',
 'mic':'<rect x="8" y="2" width="8" height="12.500" rx="4"/><path d="M5.900 10.200a1.100 1.100 0 0 0-2.200 0 8.300 8.300 0 0 0 7 8.200v1.400H8.600a1.100 1.100 0 0 0 0 2.200h6.800a1.100 1.100 0 0 0 0-2.200h-2.100v-1.400a8.300 8.300 0 0 0 7-8.200 1.100 1.100 0 0 0-2.200 0 6.100 6.100 0 0 1-12.200 0Z"/>',
 'stop':'<rect x="5" y="5" width="14" height="14" rx="3.200"/>',
 'send':f'<path {J}"1.600" d="M3 11 20.600 3.400 16.400 20.400 11.500 14.700 15.600 8.700 8.700 13.200Z"/>',
 'plus':'<path d="M12 3.200a1.700 1.700 0 0 1 1.700 1.700v5.400h5.400a1.700 1.700 0 0 1 0 3.400h-5.400v5.400a1.700 1.700 0 0 1-3.400 0v-5.400H4.900a1.700 1.700 0 0 1 0-3.400h5.400V4.900A1.700 1.700 0 0 1 12 3.200Z"/>',
 'back':f'<path {J}"1.800" d="M15.600 4 7.600 12l8 8 1.500-1.500L10.600 12l6.500-6.500Z"/>',
 'next':f'<path {J}"1.200" d="m9 5-1.200 1.200L13.600 12l-5.800 5.800L9 19l7-7Z"/>',
 'check':f'<path {J}"1.400" d="m4.200 12.400 1.500-1.500 4.100 4 8.5-8.900 1.500 1.500L9.800 18Z"/>',
 'camera':f'<rect x="1.600" y="5.200" width="14" height="13.600" rx="3.400"/><path {J}"1.800" d="M18 12 21.500 8.700v6.600Z"/>',
 'cut':'<path fill-rule="evenodd" d="M6.300 13.900a4.100 4.100 0 1 0 0 8.200 4.100 4.100 0 0 0 0-8.200Zm0 2.500a1.600 1.600 0 1 1 0 3.200 1.600 1.600 0 0 1 0-3.200ZM17.700 13.900a4.100 4.100 0 1 0 0 8.200 4.100 4.100 0 0 0 0-8.200Zm0 2.500a1.600 1.600 0 1 1 0 3.200 1.600 1.600 0 0 1 0-3.200Z"/><path d="M7.900 15.700 16.300 3.200M16.100 15.700 7.700 3.200" fill="none" stroke="currentColor" stroke-width="2.700" stroke-linecap="round"/>',
 'tap':'<path d="M10 6.2a1.7 1.7 0 0 1 1.7 1.7v3.2a1.5 1.5 0 0 1 2.7.5 1.45 1.45 0 0 1 2.65.7 1.4 1.4 0 0 1 2.7.9v3.1c0 3.5-2.35 5.7-5.65 5.7H13c-2.100 0-3.700-.8-4.900-2.400L4.300 14.700a1.600 1.600 0 0 1 2.400-2.100l1.600 1.500V7.900A1.700 1.700 0 0 1 10 6.200Z"/><path d="M5.400 7.900a4.600 4.600 0 0 1 9.200 0" fill="none" stroke="currentColor" stroke-width="1.900" stroke-linecap="round"/>',
 'person':'<circle cx="12" cy="7.3" r="4.6"/><path d="M12 13.6c5 0 8.700 2.700 8.700 6.500a1.400 1.400 0 0 1-1.400 1.400H4.700a1.400 1.400 0 0 1-1.400-1.400c0-3.800 3.700-6.500 8.700-6.500Z"/>',
 'half':'<path fill-rule="evenodd" d="M12 2a10 10 0 1 0 0 20 10 10 0 0 0 0-20Zm0 2.300a7.700 7.700 0 0 1 0 15.400Z"/>',
 'sun':'<circle cx="12" cy="12" r="5"/><path fill="none" stroke="currentColor" stroke-width="2.300" stroke-linecap="round" d="M12 2.300v1.200M12 20.500v1.200M2.300 12h1.200M20.500 12h1.200M5.140 5.140l.85.85M18.010 18.010l.85.85M5.140 18.860l.85-.85M18.010 5.990l.85-.85"/>',
 'moon':f'<path {J}"1.600" d="M20.300 14.700A9 9 0 1 1 9.300 3.700a7.300 7.300 0 0 0 11 11Z"/>',
 'updown':'<path d="M12 3.800a1.300 1.300 0 0 1 .95.4l4 4.300a1.300 1.300 0 0 1-1.900 1.770L12 7l-3.050 3.270A1.300 1.300 0 0 1 7.050 8.500l4-4.300a1.300 1.300 0 0 1 .95-.4ZM12 20.200a1.300 1.300 0 0 0 .95-.4l4-4.300a1.300 1.300 0 0 0-1.900-1.770L12 17l-3.050-3.270a1.300 1.300 0 0 0-1.900 1.770l4 4.300a1.300 1.300 0 0 0 .95.4Z"/>',
 'wide':'<path fill-rule="evenodd" d="M4.900 6h14.200a3.200 3.200 0 0 1 3.200 3.200v5.600a3.200 3.200 0 0 1-3.200 3.200H4.900a3.200 3.200 0 0 1-3.200-3.200V9.200A3.200 3.200 0 0 1 4.900 6ZM5 9.700a.8.8 0 0 0-.8.8v3a.8.8 0 0 0 1.600 0v-3a.8.8 0 0 0-.8-.8Z"/>',
 'tall':'<path fill-rule="evenodd" d="M18 4.900v14.200a3.200 3.200 0 0 1-3.200 3.200H9.200A3.200 3.200 0 0 1 6 19.100V4.900a3.200 3.200 0 0 1 3.200-3.200h5.600A3.200 3.200 0 0 1 18 4.900ZM14.300 5a.8.8 0 0 0-.8-.8h-3a.8.8 0 0 0 0 1.600h3a.8.8 0 0 0 .8-.8Z"/>',
 'arrow':f'<path {J}"1.800" d="M3 9.900h10V6.100L20.900 12 13 17.900v-3.800H3Z"/>',
 'replay':f'<path fill="none" stroke="currentColor" stroke-width="2.700" stroke-linecap="round" d="M6.400 6.600A8 8 0 1 1 4.150 13.550"/><path {J}"1.400" d="M3.400 3.300v6.600H10Z"/>',
 'bulb':'<path d="M12 1.900a7.200 7.200 0 0 0-4.300 12.980c.65.5 1.050 1.150 1.150 1.920h6.300c.1-.77.5-1.420 1.150-1.920A7.200 7.200 0 0 0 12 1.900Z"/><path d="M9 18.300h6v.9a3 3 0 0 1-6 0Z"/>',
 'close':'<path d="M5.400 7.800 7.800 5.400 12 9.600l4.200-4.200 2.400 2.400-4.200 4.200 4.200 4.200-2.400 2.400-4.200-4.200-4.200 4.200-2.400-2.400L9.600 12Z"/>',
 'trash':'<path d="M9.300 2.500h5.400l.9 1.800h4.100a1.100 1.100 0 0 1 0 2.200H4.300a1.100 1.100 0 0 1 0-2.200h4.100Z"/><path fill-rule="evenodd" d="M5.300 8h13.400l-.8 11.200a2.500 2.500 0 0 1-2.500 2.300H8.600a2.500 2.500 0 0 1-2.500-2.300ZM9.200 10.500l.4 8h1.700l-.3-8Zm3.800 0-.3 8h1.700l.4-8Z"/>',
}
def svg(body): return f'<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 24 24" fill="currentColor">{body}</svg>'
os.makedirs(os.path.join(here,'icons'),exist_ok=True)
for n,b in ICONS.items(): open(os.path.join(here,'icons',n+'.svg'),'w',encoding='utf-8',newline='\n').write(svg(b)+'\n')
# The D.Raft logo: a raft whose sail is the D, with a camera (its body, then its lens) cut out of it. Black parts follow the text color.
CAMERA=['M88.84 52.66H110.74A6.84 6.84 0 0 1 117.58 59.5V72.5A6.84 6.84 0 0 1 110.74 79.34H88.84A6.84 6.84 0 0 1 82 72.5V59.5A6.84 6.84 0 0 1 88.84 52.66Z',
 'M122.58 67.05A1.37 1.37 0 0 1 122.58 64.95L131.75 57.22A1.37 1.37 0 0 1 134 58.27V73.73A1.37 1.37 0 0 1 131.75 74.78Z']
def logo(sail): return ('<path fill="none" stroke="currentColor" stroke-width="12" stroke-linecap="round" d="M59 23v95"/>'
 f'<path fill-rule="evenodd" fill="{sail}" d="M79 23H110a43 43 0 0 1 0 86H79a8 8 0 0 1-8-8V31a8 8 0 0 1 8-8Z{CAMERA[0]}{CAMERA[1]}"/>'
 '<path fill="currentColor" d="M36.5 115H44v17H36.5a8.5 8.5 0 0 1 0-17ZM49.5 115H150.5v17H49.5ZM156 115H163.5a8.5 8.5 0 0 1 0 17H156ZM36.5 137H44v17H36.5a8.5 8.5 0 0 1 0-17ZM49.5 137H150.5v17H49.5ZM156 137H163.5a8.5 8.5 0 0 1 0 17H156Z"/>'
 '<path fill="none" stroke="currentColor" stroke-width="8.5" stroke-linecap="round" stroke-linejoin="round" d="M30 172q14-15 28 0t28 0 28 0 28 0 28 0"/>')
# The app icon is a full square: the iPhone rounds the corners itself.
ICON=f'<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 200 200" color="#161616"><rect width="200" height="200" fill="#f4f4f2"/>{logo("#e8352b")}</svg>'
open(os.path.join(here,'logo.svg'),'w',encoding='utf-8',newline='\n').write(ICON+'\n')
import json
page=open(os.path.join(here,'screens.html'),encoding='utf-8').read()
import base64
def face(name,file,weight):
    data=base64.b64encode(open(os.path.join(here,'fonts',file),'rb').read()).decode()
    return f'@font-face{{font-family:"{name}";src:url(data:font/woff2;base64,{data}) format("woff2");font-weight:{weight};font-display:block}}'
page=page.replace('/*FONT*/',face('Allo','AlloVariable.woff2','100 900')+'\n'+face('Allo Oblique','Allo-Oblique.woff2','400'))
page=page.replace('/*ICONS*/','const ICONS='+json.dumps({n:svg(b).replace('<svg ','<svg aria-hidden="true" ') for n,b in ICONS.items()})+';').replace('/*ENGINE*/',engine).replace('/*ADVISER*/',open(os.path.join(here,'adviser.js'),encoding='utf-8').read())
page=page.replace('/*LOGO*/','const APPICON='+json.dumps(ICON.replace('<svg ','<svg aria-hidden="true" '))+',CAMERA='+json.dumps(CAMERA)+';')
# The name as the user chose it: "Afloat, refined" from text-logos.py, cut close to its edges. Black parts follow the text color.
WORDMARK=open(os.path.join(here,'text-logos','2-afloat-refined-light.svg'),encoding='utf-8').read().strip()
for a,b in ((re.search('viewBox="[^"]*"',WORDMARK).group(),'viewBox="6 10 400 128"'),('#161616','currentColor'),('ml"','afloat"'),('#ml)','#afloat)')): assert a in WORDMARK,a;WORDMARK=WORDMARK.replace(a,b)
# The same letters for the opening, one by one so each can jump onto the raft. There the D is the sail, so the rest is scaled to fit it: a
# sail 86 high instead of a D 109 high, both ending in the same half circle, whose middle is at 40.5 in the wordmark and at 110 on the raft.
parts=re.findall('M[^M]+',re.search(r'stroke="currentColor" stroke-width="21"[^>]* d="([^"]+)"',WORDMARK).group(1));assert len(parts)==7,parts
R1,R2,a1,a2,f1,t1,bar=parts;left,y,right=re.fullmatch(r'M([\d.]+) ([\d.]+)H([\d.]+)',bar).groups();K=86/109;NEAR=4.4 # standing, not floating, the dot tucks in closer to the D
def letter(body,x,shift=NEAR): return [f'<g transform="scale({K:.4f}) translate({-x:.1f} -119.5)">{body}</g>',round(110+(x-shift-40.5)*K,1)]
def stick(d): return f'<path class="line" stroke-width="21" d="{d}"/>'
WORD=[letter('<circle cx="103.8" cy="107" r="12.5"/>',91.3,0),letter(stick(R1+R2),129.7),letter(stick(a1+a2),211.7),
 letter(stick(f'{f1}M{left} {y}H350'),float(left)-10.5),letter(stick(f'{t1}M345 {y}H{right}'),334.5)] # f and t each bring half of the bar they share
page=page.replace('/*WORDMARK*/','const WORDMARK='+json.dumps(WORDMARK)+',WORD='+json.dumps(WORD)+'; // WORD: each letter for the opening, and where it stands')
page=page.replace('ICON_URL','data:image/svg+xml;base64,'+base64.b64encode(ICON.encode()).decode())
assert not re.search(r'/\*(FONT|ICONS|ENGINE|ADVISER|LOGO|WORDMARK)\*/|ICON_URL',page),'a placeholder was not filled in'
import time;page=page.replace('</html>',time.strftime('</html>\n<!-- Built %Y-%m-%d %H:%M:%S -->'))
open(os.path.join(here,'..','iphone-design.html'),'w',encoding='utf-8',newline='\n').write(page)
print('built',len(page))
