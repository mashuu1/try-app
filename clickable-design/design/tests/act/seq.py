"""sheet.py S out.png cols w ratio page ; reads a JSON list of [title, sentence, u or null] from stdin. null = the panel's own moment. HAIR=long gives everyone that hair."""
import sys,json,os;S=sys.argv[1];sys.path.insert(0,S+'/walk');from edge import picture
out,cols,w,ratio,page=sys.argv[2],int(sys.argv[3]),int(sys.argv[4]),float(sys.argv[5]),sys.argv[6]
L=json.load(sys.stdin);h=round(w/ratio);rows=int(os.environ["ROWS"])
js='const L0=%s,HAIR=%s,W=%d,H=%d,C=%d;'%(json.dumps(L),json.dumps(os.environ.get('HAIR','')),w,h,cols)+r"""
document.documentElement.innerHTML=`<body style="margin:0;background:#ddd;display:grid;grid-template-columns:repeat(${C},${W}px);gap:8px;padding:8px;font:12px Segoe UI"></body>`;
const L=L0.flatMap(([,t])=>{const p=split(t);return shotList(p).map((s,i)=>[p[i],s,null])});for(const[title,s0,u]of L){const s=s0;if(HAIR)s.cast=[{hair:HAIR}];const b=document.createElement('div');b.style.cssText='background:#fff';const c=document.createElement('canvas');c.width=W*2;c.height=H*2;c.style.cssText=`width:${W}px;height:${H}px;display:block`;
 const q=u==null&&typeof posed==='function'?posed(s):s,k=u==null?(typeof moment==='function'?moment(s,W/H):.5):u;draw(c.getContext('2d'),W*2,H*2,q,k);
 const p=document.createElement('div');p.style.cssText='padding:3px 6px;height:30px;overflow:hidden;line-height:15px';p.textContent=title;b.append(c,p);document.body.append(b)}"""
picture(page,js,out,cols*(w+8)+8,rows*(h+36+8)+8,'',6000);print(out,cols*(w+8)+8,rows*(h+36+8)+8)
