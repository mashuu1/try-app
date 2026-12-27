"""said.py S [list.txt] : reads every line the shot page shows for every sentence and points out broken English, inner names and empty lines."""
import sys,json,re,concurrent.futures as cf;S=sys.argv[1];sys.path.insert(0,S+'/walk');from edge import run
import glob
F=[sys.argv[2]] if len(sys.argv)>2 else sorted(glob.glob(S+'/act/corpus*.txt'))
T=[l.split('|')[0].strip() for f in F for l in open(f,encoding='utf-8') if l.strip()];T=list(dict.fromkeys(T))
JS=r"""const T=%s,out=[];for(const t of T){try{const L=shotList(split(t));out.push([t,L.map(s=>[s.text,howTo(s),leftOut(s),s.actor||'',s.people,s.duo?1:0])])}catch(e){out.push([t,'CRASH '+e])}}return out"""
parts=[T[i::6] for i in range(6)]
with cf.ThreadPoolExecutor(3) as ex:r=[x for p in ex.map(lambda p:run('iphone-design.html',JS%json.dumps(p),wait=60000),parts) for x in p]
names=run('iphone-design.html',"return Object.keys(CALLED).filter(n=>!/^(?:bird|bee|hen|teddy|vinyl|perched|breakers|tv|corpse|vending)$/.test(n))")
inner=re.compile(r'\b(?:'+'|'.join(names)+r')\b')
OK=r'(?:is|glass|bus|dress|lens|its|his|this|focus|cross|across|press|kiss|toss|pass|princess|grass|address|less|chess|moss|boss|mess|loss|canvas|always|yes|us|gas|miss|dismiss|business|process|class|mass|stress|guess|bless|undress|harness|compass|wheelchairs?)'
seen={};bad=0;n=0
def say(k,t,l):
    global bad
    bad+=1;seen.setdefault(k,[]).append((t,l))
for t,L in r:
    if isinstance(L,str):say('crash',t,L);continue
    for text,lines,left,actor,people,duo in L:
        n+=1
        if re.search(r'\ba an? \b|\bthe the\b|\ban? the\b',text,re.I) and not re.search(r'\ba an? \b|\bthe the\b|\ban? the\b',t,re.I):say('caption',t,text)
        for l in lines:
            if inner.search(l):say('inner name',t,l)
            if re.search(r'undefined|null|NaN|\[object|\s\.|,\s*,|  |: ?\.|:\s*,|\(\s*\)',l):say('empty or broken',t,l)
            m=re.match(r'People: (?:both |all )?([\w-]+)',l)
            if m and re.search(r'[a-z]s$',m[1]) and not re.fullmatch(OK,m[1]) and not re.match(r'People: (?:both |all )?(?:she|he|one|the|[A-Z])',l):say('one person’s verb',t,l)
            if l.startswith('People: ') and people==2:
                for w in re.findall(r'\bboth (\w+)|\ball (\w+)',l):
                    w=''.join(w)
                    if re.search(r's$',w) and not re.fullmatch(OK,w):say('both + s',t,l)
            for w in re.findall(r'\ban? ([a-z-]+s)\b',l):
                if not re.fullmatch(OK,w):say('a + plural',t,l)
            if re.search(r'\ba [aeio]\w+',l) and not re.search(r'\ba (?:one|un[ií]|eu)',l):say('a + vowel',t,l)
            if l.startswith('In the picture: '):
                m=re.match(r'In the picture: (.+?)\.?$',l)
                if m and re.match(r'(?:\w+ )?\w*[^s\W]s \w+s\b',m[1]) :say('plural thing + s',t,l)
print(n,'shots read,',bad,'lines to look at')
for k,v in seen.items():
    print('==',k,len(v))
    for t,l in v[:14 if k!='crash' else 5]:print('   ',t[:70],'|',l[:170])
