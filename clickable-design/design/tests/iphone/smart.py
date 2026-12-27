from lib import *
U=json.load(open('design/tests/iphone/answers.json',encoding='utf-8'))
JS=r'''const U=__U__,out=[];const look=s=>({from:s.from,to:s.to,move:s.move,seconds:s.dur,angle:s.angle,side:s.side,action:s.action,feel:s.style,people:s.people});
const cmp=(name,s,e)=>{if(!s||!e){if(!!s!==!!e)out.push([name,'made: '+!!s+' expected: '+!!e]);return}const g=look(s),d=Object.keys(g).filter(k=>g[k]!==e[k]).map(k=>`${k}: ${g[k]} (was ${e[k]})`),a=(s.ai||[]).join(' | '),b=e.understood.join(' | ');if(a!==b)d.push('AI: '+(a||'nothing')+' (was '+(b||'nothing')+')');if(d.length)out.push([name,d.join('; ')])};
let ok=0;for(const r of U.reads){const n=out.length;cmp(r.text,JSON.parse(JSON.parse(raft.read(JSON.stringify([{text:r.text,answer:r.answer}]),1.7778))[0]),r.shot);if(n===out.length)ok++}
for(const c of U.changes){const n=out.length,s=JSON.parse(JSON.parse(raft.read(JSON.stringify([{text:c.text}]),1.7778))[0]),t=raft.change(JSON.stringify(s),c.change,JSON.stringify(c.answer),1.7778);cmp(c.text+' + '+c.change,t?JSON.parse(t):null,c.shot);if(n===out.length)ok++}
for(const s of U.scenes){const n=out.length,a=raft.clauses(s.text),b=raft.gather(s.text,JSON.stringify(s.cuts));if(a!==JSON.stringify(s.clauses))out.push([s.text,'clauses '+a]);if(b!==JSON.stringify(s.shots))out.push([s.text,'shots '+b+' (was '+JSON.stringify(s.shots)+')']);if(n===out.length)ok++}
return{ok,different:out.length,out}'''.replace('__U__',json.dumps(U))
r=edge.run('iphone-design.html',JS,LOAD,wait=30000);print('same',r['ok'],'different',r['different'])
for a,b in r['out']:print('-',a,'\n     ',b)
