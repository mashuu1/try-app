"""sayeye.py S n seed : a random sample of the lines about people and things, to read by eye"""
import sys,json,glob,random;S=sys.argv[1];sys.path.insert(0,S+'/walk');from edge import run
random.seed(int(sys.argv[3]));T=list(dict.fromkeys(l.split('|')[0].strip() for f in sorted(glob.glob(S+'/act/corpus*.txt')) for l in open(f,encoding='utf-8') if l.strip()))
r=run('iphone-design.html',"const T=%s,out=[];for(const t of T){for(const s of shotList(split(t)))out.push([t,s.people,!!s.actor,howTo(s).filter(l=>/^(People|Person|In the picture|Start)/.test(l))])}return out"%json.dumps(random.sample(T,900)),wait=60000)
two=[x for x in r if x[1]>1 and not x[2]];act=[x for x in r if x[2]];n=int(sys.argv[2])
for g in(two,act):
    print('-----')
    for t,p,a,l in random.sample(g,min(n,len(g))):print(t[:74],'|',' '.join(q for q in l if not q.startswith('Start'))[:150],'|',l[0][:44] if a else '')
