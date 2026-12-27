import json
T="""She hugs him
They kiss
She walks up to him and they shake hands
He gets down on one knee and proposes to her
A man and a woman argue
She sits, he stands behind her
He talks to her while she drinks coffee
She smiles at him, then he laughs
Two friends high-five
He slaps her
Two men fight
She walks away from him
The detective looks at the man. The man looks down.
A mother hugs her son
John enters and Mary stands up
He holds her hand
He gives her flowers
She waves at him
He whispers in her ear
A little girl sits next to her dad
She sits across from him
A couple dances together
He comforts her as she cries
He pushes him
Three friends laugh
Over his shoulder, she smiles
Close-up, she looks at him and smiles
He walks past her""".split('\n')
print(json.dumps([[t,'static, '+t[0].lower()+t[1:] if t[:4] not in('John',) else t,None] for t in T]))
