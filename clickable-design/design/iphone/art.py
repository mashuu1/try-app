"""Turns the design's icons, app icon, name and opening letters into plain absolute points, and writes them as Swift (Views/Art.swift).
Swift then only has to read M, L, C and Z, so nothing about drawing them can go wrong there."""
import re,math
NUM=re.compile(r'[-+]?(?:\d+\.?\d*|\.\d+)(?:[eE][-+]?\d+)?')
def tokens(d):
    out=[];i=0
    for m in re.finditer(r'([MmLlHhVvCcSsQqTtAaZz])([^MmLlHhVvCcSsQqTtAaZz]*)',d):
        c,rest=m.groups()
        if c in 'Aa': # its two flags may be written without a space
            v=[];p=0
            while True:
                while p<len(rest) and rest[p] in ' ,\n\t':p+=1
                if p>=len(rest):break
                k=len(v)%7
                if k in(3,4):v.append(float(rest[p]));p+=1;continue
                n=NUM.match(rest,p);v.append(float(n.group()));p=n.end()
        else:v=[float(x) for x in NUM.findall(rest)]
        out.append((c,v))
    return out
def arc(x1,y1,rx,ry,phi,large,sweep,x2,y2):
    if x1==x2 and y1==y2:return []
    rx,ry=abs(rx),abs(ry)
    if not rx or not ry:return [('L',[x2,y2])]
    f=math.radians(phi);c,s=math.cos(f),math.sin(f);dx,dy=(x1-x2)/2,(y1-y2)/2;a,b=c*dx+s*dy,-s*dx+c*dy
    k=a*a/rx/rx+b*b/ry/ry
    if k>1:rx*=math.sqrt(k);ry*=math.sqrt(k)
    q=max(0,(rx*rx*ry*ry-rx*rx*b*b-ry*ry*a*a)/(rx*rx*b*b+ry*ry*a*a));q=math.sqrt(q)*(-1 if large==sweep else 1)
    u,v=q*rx*b/ry,-q*ry*a/rx;cx,cy=c*u-s*v+(x1+x2)/2,s*u+c*v+(y1+y2)/2
    t1=math.atan2((b-v)/ry,(a-u)/rx);t2=math.atan2((-b-v)/ry,(-a-u)/rx);d=t2-t1
    if sweep and d<0:d+=2*math.pi
    if not sweep and d>0:d-=2*math.pi
    n=max(1,math.ceil(abs(d)/(math.pi/2)-1e-9));h=d/n;k=4/3*math.tan(h/4);out=[]
    at=lambda t:(cx+rx*math.cos(t)*c-ry*math.sin(t)*s,cy+rx*math.cos(t)*s+ry*math.sin(t)*c)
    di=lambda t:(-rx*math.sin(t)*c-ry*math.cos(t)*s,-rx*math.sin(t)*s+ry*math.cos(t)*c)
    for i in range(n):
        a,b=t1+i*h,t1+(i+1)*h;p,q=at(a),at(b);u,v=di(a),di(b)
        out.append(('C',[p[0]+k*u[0],p[1]+k*u[1],q[0]-k*v[0],q[1]-k*v[1],q[0],q[1]]))
    out[-1][1][4:]=[x2,y2];return out
def plain(d):
    """Any SVG path as absolute M, L, C and Z."""
    out=[];x=y=sx=sy=0;ctrl=None;last=''
    for c,v in tokens(d):
        r=c.islower();C=c.upper();n=dict(M=2,L=2,H=1,V=1,C=6,S=4,Q=4,T=2,A=7,Z=0)[C]
        if C=='Z':out.append(('Z',[]));x,y=sx,sy;last='Z';continue
        for i in range(0,len(v),n):
            p=v[i:i+n]
            if C=='M':
                x,y=(x+p[0],y+p[1]) if r else p
                if i==0:out.append(('M',[x,y]));sx,sy=x,y
                else:out.append(('L',[x,y]))
            elif C=='L':x,y=(x+p[0],y+p[1]) if r else p;out.append(('L',[x,y]))
            elif C=='H':x=x+p[0] if r else p[0];out.append(('L',[x,y]))
            elif C=='V':y=y+p[0] if r else p[0];out.append(('L',[x,y]))
            elif C in'CS':
                q=[a+(x,y)[j%2] if r else a for j,a in enumerate(p)]
                if C=='S':q=([2*x-ctrl[0],2*y-ctrl[1]] if last in'CS' and ctrl else [x,y])+q
                out.append(('C',q));ctrl=q[2:4];x,y=q[4:]
            elif C in'QT':
                q=[a+(x,y)[j%2] if r else a for j,a in enumerate(p)]
                if C=='T':q=([2*x-ctrl[0],2*y-ctrl[1]] if last in'QT' and ctrl else [x,y])+q
                a,b,X,Y=q;out.append(('C',[x+2/3*(a-x),y+2/3*(b-y),X+2/3*(a-X),Y+2/3*(b-Y),X,Y]));ctrl=[a,b];x,y=X,Y
            elif C=='A':
                X,Y=(x+p[5],y+p[6]) if r else p[5:];out+=arc(x,y,p[0],p[1],p[2],p[3]!=0,p[4]!=0,X,Y);x,y=X,Y
            last=C
    return out
f=lambda v:('%.3f'%v).rstrip('0').rstrip('.').replace('-0','0') if abs(v)<5e-4 else ('%.3f'%v).rstrip('0').rstrip('.')
def write(p):return ' '.join(c+(' ' if v else '')+' '.join(map(f,v)) for c,v in p)
attr=lambda t,k,d=None:(lambda m:m.group(1) if m else d)(re.search(r'(?<![\w-])'+k+r'="([^"]*)"',t))
def shapes(svg):
    """Every shape of a small SVG: (points, fill color or '', even-odd, stroke color or '', stroke width, round ends, round corners)."""
    out=[]
    for m in re.finditer(r'<(path|rect|circle)\b([^>]*?)/?>',svg):
        k,t=m.groups();n=lambda a,d=0:float(attr(t,a,d))
        if k=='path':p=plain(attr(t,'d'))
        elif k=='circle':x,y,r=n('cx'),n('cy'),n('r');p=plain(f'M{x-r} {y}A{r} {r} 0 1 1 {x+r} {y}A{r} {r} 0 1 1 {x-r} {y}Z')
        else:
            x,y,w,h,r=n('x'),n('y'),n('width'),n('height'),n('rx');p=plain(f'M{x+r} {y}H{x+w-r}A{r} {r} 0 0 1 {x+w} {y+r}V{y+h-r}A{r} {r} 0 0 1 {x+w-r} {y+h}H{x+r}A{r} {r} 0 0 1 {x} {y+h-r}V{y+r}A{r} {r} 0 0 1 {x+r} {y}Z' if r else f'M{x} {y}H{x+w}V{y+h}H{x}Z')
        fill,stroke=attr(t,'fill','currentColor'),attr(t,'stroke','');line='class="line"' in t
        if line:fill,stroke='none','currentColor'
        out.append((write(p),'' if fill=='none' else fill,'evenodd' in t,stroke,float(attr(t,'stroke-width',1)) if stroke else 0,line or attr(t,'stroke-linecap')=='round',line or attr(t,'stroke-linejoin')=='round'))
    return out

def move(d,k,x,y):
    """The same points, moved by x and y and then made k times as large."""
    out=[];i=0
    for v in d.split(' '):
        if v in 'MLCZ':out.append(v);i=0
        else:out.append(f((float(v)+(x if i%2==0 else y))*k));i+=1
    return ' '.join(out)
def pieces(svg,k=1,x=0,y=0,red='#e8352b'):
    """For Swift: d the points, f filled, o even-odd, w line width, c round ends, j round corners, r record red."""
    return [dict(d=move(d,k,x,y) if (k,x,y)!=(1,0,0) else d,f=bool(fill),o=odd,w=round(w*k,3),c=c,j=j,r=red in (fill,stroke)) for d,fill,odd,stroke,w,c,j in shapes(svg)]
