"""shown.py S : what a person sees on the shot page for sentences about two people: their own words, the filming list, what is called not drawn."""
import sys,json;S=sys.argv[1];sys.path.insert(0,S+'/walk');from edge import run
T=["Two men cut a cake","They cook dinner","A father and his son paint a wall","Two friends ride horses on a beach","Anna and Tom light a candle and sit down","A couple put up a tent in the forest",
"Match cut from a spinning coin to a spinning wheel","A match cut from a clock to a full moon","Two kids hold hands","The family set the table","Two friends and their pet dog","The crew film a scene","Two men in paint covered clothes talk","Two people in the water","People fish from a pier","A man and a woman light up the room","They try to open the door","Two women study a map","Both of them watch the sunset","Three friends lift a car","The two water bottles on a table","A man and his pet cat","Two people hug and cry","Children draw on the sidewalk","They hold signs and shout"]
JS=r"""const T=%s,out=[];S.done=true;S.name='Sam';S.tips=false;intro(null);home.hidden=true;
for(const t of T){projects.splice(0,projects.length,start('Try',t));open=0;const p=projects[0],n=p.shots?.length??p.texts?.length;const pages=[];for(let k=0;k<(n||1);k++){go('storyboard',k);pages.push($('screen').innerText.replace(/\s*\n\s*/g,' | ').slice(0,900))}out.push({t,n,keys:Object.keys(p).join(','),pages})}
return JSON.stringify(out)"""%json.dumps(T)
try:r=run('iphone-design.html',JS)
except Exception as e:
    import edge;print('failed',repr(e));sys.exit(1)
try:
    d=json.loads(r)
    if isinstance(d,str):d=json.loads(d)
except Exception:print(r[:1500]);sys.exit(1)
for o in d:
    print('#',o['t'],'->',o['n'],'shot(s)')
    for p in o['pages']:print('    ',p[:430])
