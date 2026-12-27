import sys
s=open('shot-visualizer.html',encoding='utf-8').read()
n=int(sys.argv[1])
for w in sys.argv[2:]:
    i=-1;c=0;print('==',w)
    while (i:=s.find(w,i+1))>=0 and c<5:
        c+=1;print(s.count('\n',0,i)+1,'|',s[max(0,i-70):i+n].replace('\n','⏎'))
