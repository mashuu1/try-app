"""tipflow.py S : uses the suggestions like a person would, and checks every step."""
import sys,json;S=sys.argv[1];sys.path.insert(0,S+'/walk');from edge import run
r=run('iphone-design.html',r"""
const o=[],ok=(n,v)=>o.push((v?'ok   ':'FAIL ')+n),Q=q=>document.querySelector(q),A=q=>[...document.querySelectorAll(q)],J=x=>JSON.stringify(x);
S={...FRESH,done:true,name:'Sam'};intro(null);
projects=[start('Try','A hero stands on a rooftop, high angle\nA woman opens the fridge\nA woman drinks milk\nTwo people talk at a table')];open=0;
ok('off at first',S.tips===false);go('storyboard',0);ok('nothing on the shot page while off',!Q('.tips')&&!Q('.feels')&&!Q('.says'));go('storyboard');ok('nothing on the storyboard while off',!Q('.advice'));
go('settings');const sw=A('.switch')[1];ok('switch has a name',$(sw.getAttribute('aria-labelledby')).textContent==='Shot suggestions');sw.click();ok('switch on',S.tips&&sw.getAttribute('aria-checked')==='true');ok('choice is kept',JSON.parse(localStorage.getItem('design')).tips===true);
A('.switch')[0].click();ok('arrows switch still works',S.arrows===false);A('.switch')[0].click();
go('storyboard',0);ok('three ideas',A('.tip').length===3);ok('low angle first for a hero from above',A('.tip strong')[0].textContent==='Low angle');ok('says high angle',/High angle/.test(Q('.says').textContent));
const before=J(project().shots[0]);A('.tip')[0].click();pause();ok('shot is now low',project().shots[0].angle==='low');ok('words shown',/Changed: low angle/.test(Q('.words').textContent));ok('explains the new shot',/Low angle/.test(Q('.says').textContent));
ok('undo offered',/Undo/.test(Q('.undo').textContent));o.push('     then: '+A('.tip strong').map(b=>b.textContent).join(', '));if(A('.tip')[1])A('.tip')[1].click();pause();ok('second idea joins the first',project().shots[0].angle==='low'&&project().shots[0].asked.length===2);Q('.undo').click();ok('undo one step',project().shots[0].asked.length===1);Q('.undo').click();ok('undo both, nothing changed',J(project().shots[0])===before);
A('.feels button').find(b=>b.textContent==='Small').click();ok('choosing a feeling',feeling(project().shots[0])==='Small'&&Q('.feels [aria-pressed=true]').textContent==='Small');Q('.feels [aria-pressed=true]').click();ok('choosing it again clears it',feeling(project().shots[0])===null&&!Q('.tip'));
for(const f of FEELS){project().shots[3].feel=f.name;go('storyboard',3);A('.tip').forEach((b,i)=>{go('storyboard',3);const was=J(project().shots[3]);if(!A('.tip')[i]){o.push('FAIL idea gone '+f.name+' '+i);return}A('.tip')[i].click();pause();if(J(project().shots[3])===was)o.push('FAIL '+f.name+' '+i);Q('.undo').click();if(J(project().shots[3])!==was)o.push('FAIL undo '+f.name+' '+i)})}
go('storyboard');let n=A('.advice').length;ok('at most two notes',n>0&&n<=2);const t=Q('.advice strong').textContent;Q('.advice .round').click();ok('a note can be hidden',!A('.advice strong').some(x=>x.textContent===t));const L=project().shots.length;let k=0;while(Q('.advice .wide')&&k++<12)Q('.advice .wide').click();ok('notes run out',!Q('.advice')&&k<12);ok('drawings for every shot',A('.board canvas').length===project().shots.length);o.push('     shots: '+project().shots.map(s=>s.text).join(' / '));
project().shape='0.5625';delete project().shots[0].feel;go('storyboard',0);ok('works upright too',!!Q('.tips'));A('.tip,.feels button,.advice .round').forEach(b=>{if(b.offsetHeight<44)o.push('FAIL small button '+b.textContent)});
ok('nothing sticks out',$('screen').scrollWidth<=$('screen').clientWidth);
S.role='film';go('storyboard',0);const h=A('#screen h2').map(x=>x.textContent);ok('filmers see the guide first',h.indexOf('How to film it')<h.indexOf('What this shot says'));
startOver();ok('off again after deleting all data',S.tips===false);
return o.join('\n')""")
print(r);print('exit','bad' if 'FAIL' in r else 'good')
