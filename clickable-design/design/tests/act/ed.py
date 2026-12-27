"""ed.py FILE < edits.  Edits are blocks:  <<<<\nold\n====\nnew\n>>>>  Each old text must occur exactly once."""
import sys,re
f=sys.argv[1];s=open(f,encoding='utf-8',newline='').read();t=sys.stdin.read().replace('\r\n','\n');n=0
for m in re.finditer(r'<<<<\n(.*?)\n====\n(.*?)\n?>>>>',t,re.S):
    a,b=m[1],m[2]
    if s.count(a)!=1:sys.exit(f'found {s.count(a)} times: {a[:160]}')
    s=s.replace(a,b);n+=1
open(f,'w',encoding='utf-8',newline='').write(s);print(n,'edits in',f)
