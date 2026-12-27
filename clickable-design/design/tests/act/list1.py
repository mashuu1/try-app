import json
T='smiles,laughs,cries,looks sad,looks angry,looks surprised,looks scared,looks worried,looks serious,winks,yawns,closes her eyes,yells,sings,talks,looks up,looks down,looks left,looks right,looks at the camera,looks back,nods,shakes her head,tilts her head'.split(',')
print(json.dumps([['close-up, she '+t,'close-up, static, she '+t,None] for t in T]))
