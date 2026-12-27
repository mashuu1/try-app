import re
p='shot-visualizer.html';s=open(p,encoding='utf-8',newline='').read()
import re as _r
m=_r.search(r"\bTERMS=\[",s);i=m.start();j=s.index("\n",i)
print(s[i:i+160])
new=r""" ['((?:an?|the|two|three|his|her) (?:(?!and |who |runs)\\w+ )?\\w+|he|she|they) (?:is |are )?(?:runs?|running|flees?|fleeing|escapes?|escaping|sprints?) (?:away )?from ((?:an?|the|two|three) (?:\\w+ )?(?:'+NOUNS+'|police|cops|dog|bear|wolf|lion|tiger|dinosaur))(?= down| through| across| into| in | on |[.,;]|$)',(m,a,b)=>`${/police/i.test(b)?'two cops':b} ${/^(?:two|three)|police|cops$/i.test(b)?'chase':'chases'} ${/^he$/i.test(a)?'a man':/^she$/i.test(a)?'a woman':/^they$/i.test(a)?'two people':a}`],
 ['(left|right)[- ]side(?: (?:shot|view|angle))?(?: of|,)','from the $1 side,'],"""
s=s[:j]+"\n"+new+s[j:]
open(p,'w',encoding='utf-8',newline='').write(s)
p='design/adviser.js';s=open(p,encoding='utf-8').read()
def sub(a,b,n=1):
    global s
    assert s.count(a)==n,(s.count(a),a[:170]);s=s.replace(a,b)
sub("|speech|throne","|speech|knight|sword|raises? (?:both )?(?:his |her )?fists?|medal|trophy|throne")
sub("|vulnerable|bullied|","|vulnerable|bullied|gets? yelled at|")
sub("|coffin)","|coffin|dead (?:wife|husband|son|daughter|mother|father|friend|dog)|late (?:wife|husband))")
sub("|breaks? in|","|breaks? in|burglar|robber\\w*|")
# words that only hint at a feeling count half: a villain who laughs is still a villain
sub("/* Which feelings the words","const HINT=/^(laugh\\w*|smil\\w*|jump\\w*|danc\\w*|happy|sings?|singing|sleep\\w*|reads?|reading|morning|tea|lake|garden|quiet\\w*|soldier|boss|king|queen|small|couple|dark|gentle|empty|waits?|waiting|figure|mask|beach|slips?|strong)$/;\n/* Which feelings the words")
sub("n=f=>(t.match(new RegExp(f.words.source,'g'))||[]).length*2+","n=f=>(t.match(new RegExp(f.words.source,'g'))||[]).reduce((a,w)=>a+(HINT.test(w)?1:2),0)+")
sub("|commands?|","|commands?|ceo|troops|everyone stands up|bows? to|")
sub("['Small',/\\b(small|","['Small',/\\b(small|tiny|beggar|mercy|principal|")
sub("|cuddl\\w*|","|cuddl\\w*|shares? (?:a|an|the|his|her) \\w+|leans? on (?:his|her)|hair from|grand(?:son|daughter|child)|look(?:s|ing)? at each other|")
sub("['Sad',/\\b(","['Sad',/\\b(bad news|sad news|bur(?:y|ies|ying)|widow\\w*|")
sub("['Tense',/\\b(","['Tense',/\\b(door handle|door ?knob|holds? (?:his|her|their) breath|holding (?:his|her|their) breath|guards?|")
sub("['Uneasy',/\\b(","['Uneasy',/\\b(mirror|two of (?:him|her)self|")
sub("['Urgent',/\\b(","['Urgent',/\\b(explosions?|")
sub("['Calm',/\\b(","['Calm',/\\b(silent\\w*|snow falls|floats?|")
open(p,'w',encoding='utf-8',newline='\n').write(s)
