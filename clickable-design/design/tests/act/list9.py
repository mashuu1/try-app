import json
T="""He drives a car
Close-up of her hands typing on a laptop
Close-up of her eyes
Extreme close-up of his eyes
Close-up of his mouth as he talks
The empty classroom
Establishing shot of a hospital
Two friends drive through the desert
A couple rides a motorcycle
Two kids ride bikes in the park
She pours a glass of wine
He puts the phone on the table|.2
He puts the phone on the table|.9
He throws a ball|.1
He throws a ball|.3
She pours coffee in the kitchen
Wide shot of a wedding in a church
Wide shot, a man sits alone in a restaurant at night""".split('\n')
o=[]
for t in T:
    t,_,u=t.partition('|');o.append([t,t[0].lower()+t[1:],float(u) if u else None])
print(json.dumps(o))
