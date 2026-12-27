"""cmp.py S old new : older sentences whose shot changed, in short words."""
import sys,json
S=sys.argv[1]
rd=lambda n:dict(l.rstrip('\n').split(' => ',1) for l in open(S+'/act/'+n,encoding='utf-8') if ' => ' in l)
a,b=rd(sys.argv[2]),rd(sys.argv[3])
def brief(j):
    try:o=json.loads(j)
    except Exception:return j[:120]
    o=o if isinstance(o,list) else [o];r=[]
    st=lambda s:','.join(str(v) for k,v in s.items() if k in('body','arms','mood','voice','head','thing','lay'))+(('['+'|'.join(st(x) for x in s['others'])+']') if s.get('others') else '')
    for q in o:
        r.append(' '.join(filter(None,[q.get('actor') or '',q.get('does') or '','p%s'%q.get('people'),str(q.get('action') or ''),q.get('place') or '',q.get('light') or '',q.get('weather') or '',q.get('move') if q.get('move')!='static' else '','%s>%s'%(q.get('from'),q.get('to')),'/'.join('%s:%s'%(t['n'],t.get('how','')) for t in q.get('things') or []),' + '.join(st(s) for s in q.get('steps') or []),json.dumps(q.get('film')) if q.get('film') else '',q.get('part') or ''])))
    return ' || '.join(r)
ch=[k for k in a if k in b and brief(a[k])!=brief(b[k])]
print(len(ch),'changed')
for k in ch:print('-',k,'\n    was',brief(a[k])[:210],'\n    now',brief(b[k])[:210])
