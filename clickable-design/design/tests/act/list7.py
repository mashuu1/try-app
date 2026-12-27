import json
T="""He drives a car
Close-up of him driving at night
Wide shot of him driving through the desert
Side view of her driving
A car drives past her
A dog runs across
A phone rings on the table
Close-up of her hands
Close-up of her hands typing on a laptop
Close-up of his hands as he writes a letter
Close-up of her feet as she walks
Close-up of his shoes
Birds fly over the sea
A plane flies over the city
He rides a horse
She rides a bike through the park
He rides a motorcycle at sunset
She walks to the door and opens it|.85
He closes the door
A bus arrives
A train passes at the station
A truck drives away
A cat walks across the kitchen
A boat on the lake
Low angle, a building
A lighthouse by the sea
Close-up of a gun on the table
Close-up of a birthday cake
Close-up of a clock
Close-up of a key
Close-up of a photo
Close-up of a glass of wine
The camera pushes in on the door
Orbit around the car
Close-up of her eyes
Close-up of his mouth as he talks
From behind, she looks out the window
She sits by the window in the rain
He sleeps in the bed at night
A baby cries
She puts on makeup
Fog covers the forest""".split('\n')
o=[]
for t in T:
    t,_,u=t.partition('|');o.append([t,t[0].lower()+t[1:],float(u) if u else None])
print(json.dumps(o))
