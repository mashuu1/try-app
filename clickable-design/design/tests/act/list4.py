import json
q=[('Medium shot, she walks up to him, then they hug, then he cries',6),('Full body, he gets down on one knee and proposes to her, then she hugs him',6),('Medium shot, he gives her a gift, then she smiles',6),('Close-up, she smiles, then he laughs',6)]
print(json.dumps([[f'{t} @{i/(n-1):.1f}',t,i/(n-1)] for t,n in q for i in range(n)]))
