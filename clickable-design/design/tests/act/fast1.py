p='shot-visualizer.html';s=open(p,encoding='utf-8',newline='').read()
def sub(a,b,n=1):
    global s
    assert s.count(a)==n,(s.count(a),a[:170]);s=s.replace(a,b)
sub("function stages(text,base){\n const legs=[];let size=null,angle=null,side=null;const say=read(text),","function stages(text,base,say){\n const legs=[];if(say.move==null&&!say.extra?.length)return legs;\n const parts=terms(text)[0].split(/[,.;:!?\\n]|\\b(?:and then|then|before|after that|finally|next|and|until)\\b/i);if(parts.filter(p=>/[a-z]/i.test(p)).length<2)return legs;\n let size=null,angle=null,side=null;const ")
sub(" for(const part of terms(text)[0].split(/[,.;:!?\\n]|\\b(?:and then|then|before|after that|finally|next|and|until)\\b/i)){"," for(const part of parts){")
sub("if(!read(text.split(/[,.;:!?\\n]|\\b(?:then|and)\\b/i)[0]).sizes.length&&say.sizes.length)base=2;","if(say.sizes.length&&!read(text.split(/[,.;:!?\\n]|\\b(?:then|and)\\b/i)[0]).sizes.length)base=2;")
sub("const legs=stages(text,wide);","const legs=stages(text,wide,r);")
# the reverse of an over the shoulder shot is its mirror image
sub("if(s.side==='over the shoulder')s.back=0;","if(s.side==='over the shoulder'){s.back=0;s.mirror=true}")
sub("if(film.quarter&&/^(front|behind)$/.test(s.side))","if(s.mirror&&s.side==='over the shoulder')az=-az;if(film.quarter&&/^(front|behind)$/.test(s.side))")
sub("x:c.base[0]+.1,z:c.base[1]+1.6,h:P,moving:false}","x:c.base[0]+(s.mirror?-.1:.1),z:c.base[1]+1.6,h:P,moving:false}")
sub("dotp(c.base[0]+.1,c.base[1]+1.6,P)","dotp(c.base[0]+(s.mirror?-.1:.1),c.base[1]+1.6,P)")
open(p,'w',encoding='utf-8',newline='').write(s)
