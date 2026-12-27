import json
T="talks on the phone|takes a selfie|takes a photo|looks at her phone|covers her face|crosses her arms|stands with her hands on her hips|raises both arms|raises her hand|gives a thumbs up|drinks coffee|eats|writes a letter|reads a book|claps|prays|salutes|shrugs|thinks|waves|points|sleeps|lies down|falls|kneels|crouches|sits on the floor|stands up|sits|jumps|spins|dances|bends down|bows|kicks|leans forward|leans back|picks up a book".split('|')
print(json.dumps([['she '+t,'full body, static, she '+t,None] for t in T]))
