import sys,os,json,glob
S=sys.argv[1];sys.path.insert(0,S+'/walk');sys.path.insert(0,'design/tests/walk');import edge
ROOT=os.getcwd()
def sentences():
    out=[];seen=set()
    for f in sorted(glob.glob('design/tests/act/corpus*.txt'),key=lambda f:int(''.join(c for c in os.path.basename(f) if c.isdigit()) or 1)):
        for l in open(f,encoding='utf-8'):
            l=l.strip()
            if l and not l.startswith('#') and l not in seen:seen.add(l);out.append(l)
    return out
# the app's folder: beside the design, or around it when the design is inside the app's repository
APP='shot-visualizer-ios' if os.path.isdir('shot-visualizer-ios/Resources') else '..'
RAFT=open(APP+'/Resources/raft.js',encoding='utf-8').read()
# measures text like the app will, then loads the rules without letting them touch the page
LOAD='const ruler=document.createElement("canvas").getContext("2d");window.textWidth=(t,w,s)=>{ruler.font=`${w} ${s}px Allo,"Segoe UI",sans-serif`;return ruler.measureText(t).width};\n'+RAFT.replace('</script','<\\/script')+'\n'
# replays the numbers on a real canvas: the same steps as Engine/Sketch.swift
PLAY=r'''
function hue(n){const a=(n%256)/255,b=Math.floor(n/256)%256,g=Math.floor(n/65536)%256,r=Math.floor(n/16777216);return`rgba(${r},${g},${b},${a})`}
function play(x,s){const d=s.d,F='Allo,"Segoe UI",sans-serif';let i=0,n=0;const C=['butt','round','square'],J=['miter','round','bevel'],A=['left','center','right'],B=['alphabetic','middle'];
 while(i<d.length){n++;const o=d[i++],v=k=>{const a=Array.from(d.subarray(i,i+k));i+=k;return a};
  if(o===1)x.save();else if(o===2)x.restore();else if(o===3)x.translate(...v(2));else if(o===4)x.scale(...v(2));else if(o===5)x.rotate(...v(1));else if(o===6)x.beginPath();else if(o===7)x.moveTo(...v(2));else if(o===8)x.lineTo(...v(2));
  else if(o===9)x.bezierCurveTo(...v(6));else if(o===10)x.quadraticCurveTo(...v(4));else if(o===11){const a=v(6);x.arc(a[0],a[1],a[2],a[3],a[4],!!a[5])}else if(o===12){const a=v(8);x.ellipse(...a.slice(0,7),!!a[7])}else if(o===13)x.rect(...v(4));else if(o===14)x.closePath();
  else if(o===15)x.fill();else if(o===16)x.fill('evenodd');else if(o===17)x.stroke();else if(o===18)x.clip();else if(o===19)x.fillRect(...v(4));else if(o===20)x.strokeRect(...v(4));else if(o===21)x.fillStyle=hue(v(1)[0]);else if(o===22)x.strokeStyle=hue(v(1)[0]);
  else if(o===23||o===24){const p=v(o===23?4:6),g=o===23?x.createLinearGradient(...p):x.createRadialGradient(...p),c=v(1)[0];for(let k=0;k<c;k++){const[q,h]=v(2);g.addColorStop(q,hue(h))}x.fillStyle=g}
  else if(o===25)x.lineWidth=v(1)[0];else if(o===26)x.lineCap=C[v(1)[0]];else if(o===27)x.lineJoin=J[v(1)[0]];else if(o===28)x.globalAlpha=v(1)[0];else if(o===29){const c=v(1)[0];x.setLineDash(v(c))}
  else if(o===30){const[w,z]=v(2);x.font=`${w} ${z}px ${F}`}else if(o===31)x.textAlign=A[v(1)[0]];else if(o===32)x.textBaseline=B[v(1)[0]];
  else if(o===33){const[k,X,Y]=v(3);x.fillText(s.texts[k],X,Y)}else if(o===34){const[k,X,Y]=v(3);x.strokeText(s.texts[k],X,Y)}
  else if(o===35){const[k,X,Y,w,h]=v(5),p=s.pages[k],c=document.createElement('canvas');c.width=p.w;c.height=p.h;play(c.getContext('2d'),p);x.drawImage(c,X,Y,w,h)}
  else if(o===36){const r=v(1)[0];x.filter=r?`blur(${r}px)`:'none'}
  else throw new Error('unknown step '+o+' at '+i)}
 return n}
'''
