"""fuzz.py S [count] [seed] : random combinations of all known words; reports crashes, NaN and slow pictures"""
import sys,json;S=sys.argv[1];N=int(sys.argv[2]) if len(sys.argv)>2 else 6000;seed=int(sys.argv[3]) if len(sys.argv)>3 else 1;sys.path.insert(0,S+'/walk');from edge import run
import concurrent.futures as cf
JS=r"""let z=%d;const R=()=>(z=(z*1103515245+12345)%%2147483648)/2147483648,pick=l=>l[Math.floor(R()*l.length)];
const plain=w=>w.split('|').map(x=>x.replace(/\(\?[<!=:][^)]*\)|[()?\\]|\[[^\]]*\]/g,' ').replace(/ +/g,' ').trim()).filter(x=>/^[a-z' -]{3,24}$/i.test(x));
const T=Object.values(THINGS).flatMap(o=>plain(o.words)),H=plain(HANDY),PL=Object.values(PLACES).flatMap(o=>plain(o.words)),W=['man','woman','boy','girl','child','doctor','crowd','family','couple','dog','cat','horse','car','bird','baby','soldier','group of friends','two kids'];
const V=['holds','throws','drops','picks up','puts down','breaks','carries','pushes','pulls','kicks','eats','drinks','reads','opens','closes','sits on','stands on','hides behind','hides under','looks at','points at','runs to','walks past','jumps over','climbs','rides','paints','cleans','fixes','cuts','gives','shows','steals','hugs','fights','chases','follows','throws something at','sleeps on','dances with','plays','washes','hammers','lights','films','aims at','falls off','leans on','waves at','feeds','examines','catches','swings','drags','lifts','opens a','spills','writes on','kisses','knocks over','crawls under','swims past','crashes into'];
const C=['','','','Close-up of ','Overhead shot, ','Low angle, ','Extreme wide shot, ','POV, ','Pan left, ','Slow motion, ','Follow shot, ','Orbit around ','Over the shoulder, ','Push in, ','Whip pan, ','Side view, '],E=['','','',' at night',' in the rain',' and smiles',' then runs away',' while crying',' at sunset',', then falls',' with a dog',' and another man',' in the snow'];
const c=document.createElement('canvas');c.width=96;c.height=54;const x=c.getContext('2d'),out=[];let slow=0,worst='';
for(let i=0;i<%d;i++){const t=pick(C)+'a '+pick(W)+' '+pick(V)+' '+pick(['a','the','his','her'])+' '+pick(R()<.5?T:H)+(R()<.35?' '+pick(['at','on','with','near','behind','in'])+' '+pick(['a','the'])+' '+pick(R()<.6?T:W):'')+(R()<.3?' in the '+pick(PL):'')+pick(E);
 try{const s=toShot(t);if(R()<.2)change(s,pick(['slower','he runs','add a dog','at night','two people','from behind','closer','she throws a ball']));const a=performance.now();for(const u of[0,.45,.9])draw(x,96,54,s,u);howTo(s);const d=(performance.now()-a)/3;if(d>slow){slow=d;worst=t}if(/NaN|undefined|null/.test(told(s)))out.push('ODD '+t+' -> '+told(s))}catch(e){out.push('ERR '+t+' | '+e+' '+(e.stack||'').split('\n')[1]?.trim().slice(0,60))}}
return JSON.stringify([out.length,out.slice(0,25),slow.toFixed(1),worst])"""
with cf.ThreadPoolExecutor(3) as ex:r=list(ex.map(lambda k:run('shot-visualizer.html',JS%(seed*1000+k*77+5,N//3)),range(3)))
for q in r:
    try:q=json.loads(q)
    except Exception:print(str(q)[:500]);continue
    print(q[0],'problems; slowest',q[2],'ms',q[3]);[print('  ',l[:230]) for l in q[1]]
