"""advise.py S : what the adviser says about sample shots and storyboards, then every list sentence as a crash and sanity check."""
import sys,json,glob,re;S=sys.argv[1];sys.path.insert(0,S+'/walk');from edge import run
T=['Low angle of a villain','High angle of a hero on a rooftop','A sad woman sits alone on a bench','Two people kiss','A man walks down a dark alley','A girl hides under a bed, scared','Wide shot of a couple talking at a table','A thief runs from the police','Close-up of a boy crying','Continous shot of person from different angles','A drone shot of a forest','A car drives on a road','Handheld shot of a man sleeping','A man stands in a kitchen','A mysterious stranger in the fog','A clown slips on a banana peel','Friends celebrate on a beach','Dutch angle of a drunk man','A detective finds a clue','A king sits on his throne','POV of a man walking through a haunted house','Over the shoulder, two people argue','Slow push in to her face as she cries']
B=[['A woman walks into a kitchen','A woman opens the fridge','A woman drinks milk','A woman sits at a table'],['Medium shot of a man','Medium shot of a man','Close-up of a man crying'],['Two people talk at a table','From behind, two people talk at a table','Close-up of a phone'],['Follow a man running from the police','Follow a man running down the street','Push in to a man hiding','Orbit around a man standing'],['Right side, a man runs from a killer','Left side, a man runs from a killer','A man escapes in a car']]
A=[l.strip() for f in ['corpus.txt']+['corpus%d.txt'%i for i in range(2,60)] for l in (open(S+'/act/'+f,encoding='utf-8') if glob.glob(S+'/act/'+f) else []) if l.strip()]
part=int(sys.argv[2]) if len(sys.argv)>2 else -1
if part>=0:A=A[part::9]
js='const T=%s,B=%s,A=%s;'%(json.dumps(T),json.dumps(B),json.dumps(A))+r"""
const one=t=>{const s=toShot(t);return[t,feeling(s),feels(s),analyze(s).map(a=>a.name+': '+a.say),suggest(s).map(o=>(o.against?'! ':'')+o.name+' ('+o.say+'): '+o.why+'  -> '+saying(o.next)+', '+o.next.angle+(leftOut(o.next)?' LEFT '+leftOut(o.next):''))]};
const out={t:T.map(one),b:B.map(l=>[l,review({shots:shotList(l)}).map(o=>o.name+' | '+o.why+' ['+o.doing+']')])},err=[],count={},none=[];let said=0,ms=0,worst=0,all=0;
for(const t of A){try{for(const s of shotList(split(t))){const a=performance.now();const f=feeling(s),l=suggest(s),z=analyze(s);const d=performance.now()-a;ms+=d;worst=Math.max(worst,d);all++;if(!z.length)err.push('says nothing: '+t);count[f]=(count[f]||0)+1;if(f){said++;if(!l.length)none.push(t+' ('+f+')')}
 for(const n of FEELS.map(f=>f.name)){s.feel=n;for(const o of suggest(s)){if(!TIPS[o.key].has(o.next))err.push(n+' '+o.key+': '+t);if(o.next.actor!==s.actor||o.next.people!==s.people||o.next.place!==s.place||told(o.next)!==told(s)&&!/^(follow|along)$/.test(o.key))err.push('changed the scene: '+n+' '+o.key+': '+t+' => '+told(o.next))}}}}catch(e){err.push(t+' '+e.stack.slice(0,200))}}
try{for(let i=0;i<A.length;i+=5){const p={shots:shotList(A.slice(i,i+5))};let k=0;for(let r;(r=review(p)).length&&k<12;k++){const n=JSON.stringify(p.shots);r[0].run();if(JSON.stringify(p.shots)===n){err.push('no effect: '+r[0].name+' '+A.slice(i,i+5).join(' / '));p.hush=[...p.hush||[],r[0].id]}}if(k>11)err.push('never ends: '+A.slice(i,i+5).join(' / '))}}catch(e){err.push(e.stack.slice(0,300))}
return JSON.stringify({...out,err,count,none:none.slice(0,14),nn:none.length,all,said,ms:ms/all,worst})"""
r=json.loads(run('iphone-design.html',js))
if part>0:r['t']=[];r['b']=[]
for t,f,fs,a,l in r['t']:
    print('\n'+t,'=>',f,fs[1:]);[print('   .',x) for x in a];[print('   +',x) for x in l]
for l,o in r['b']:
    print('\n'+' / '.join(l));[print('   *',x) for x in o]
print('\n',r['all'],'shots, a feeling found in',r['said'],r['count'],'| ms',round(r['ms'],2),'worst',round(r['worst'],1));print('no idea for',r['nn'],r['none']);print(len(r['err']),'problems');[print('  ',e[:230]) for e in r['err'][:40]]
