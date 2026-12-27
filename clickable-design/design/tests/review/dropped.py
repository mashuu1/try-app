import sys;S=sys.argv[1];sys.path.insert(0,S+'/walk');from edge import run
T=['close-up as she smiles','medium shot, he cries','wide shot, two people hug','close-up, she looks at her phone','medium shot, he opens the door','wide shot, she dances in the rain','medium shot, he drinks coffee','close-up of her hands','wide shot, a car drives past','medium shot, she waves','wide shot, he runs','medium shot, she sits down','wide shot, he jumps','medium shot, she points at the sign','close-up of the ring','medium shot, he falls','wide shot, they kiss at sunset','push in as she turns around']
js="return %s.map(t=>{const s=toShot(t);return [t,s.action,s.people,s.cannot||'',missed(s)||'']})"%__import__('json').dumps(T)
for r in run('iphone-design.html',js,'',2500):print(r)
