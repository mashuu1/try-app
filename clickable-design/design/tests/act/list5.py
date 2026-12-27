import json
T="bedroom|kitchen|living room|office|classroom|hospital room|restaurant|bar|bathroom|hallway|elevator|church|library|supermarket|museum|gym|photo studio|garage|prison|on stage|train station|airport|beach|lake|forest|park|field|mountains|desert|snowy mountain|city street|highway|parking lot|rooftop|cemetery|stadium|the moon|underwater".split('|')
print(json.dumps([[t,'Full body, static, she stands '+(t if t=='on stage' else 'on '+t if t in('the moon',) else t if t=='underwater' else 'in the '+t),None] for t in T]))
