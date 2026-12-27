import json
T="""He drives a car
Close-up of him driving at night
Side view of her driving
Close-up of his hands on the steering wheel as he drives
Close-up of her hands typing on a laptop
Close-up of her hands
Close-up of her feet as she walks
Close-up of her eyes
Extreme close-up of his eyes
Close-up of his mouth as he talks
Close-up of her lips
From behind, she looks out the window
From behind, he opens the door
A cat walks across the kitchen
Close-up of a glass of wine
A truck drives away
A train arrives at the station
Establishing shot of the city at night
Wide shot of the beach at sunset
Fog covers the forest
Drone shot of the mountains
It is raining in the street
The empty classroom
Aerial view of the forest
Low angle of a building
Sunset over the ocean
Snow falls on the house
Establishing shot of a hospital
Orbit around the car at night
Two friends drive through the desert
A couple rides a motorcycle
She pours a glass of wine
He puts the phone on the table
She picks up the phone and answers it
He throws a ball
She takes a cake out of the oven""".split('\n')
print(json.dumps([[t,t[0].lower()+t[1:],None] for t in T]))
