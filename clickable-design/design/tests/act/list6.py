import json
T="""She opens the door
He knocks on the door
She walks to the door and opens it
She looks out the window
She sits on the couch and reads a book
He sits at a table and drinks coffee
She lies on the bed
He drives a car
She rides a bike
He rides a horse
She plays the guitar
He plays the piano
She types on her laptop
He cooks dinner in the kitchen
She holds an umbrella in the rain
She holds flowers
He carries a suitcase
She walks her dog
A car drives past her
A dog runs across
Close-up of the ring
Close-up of a letter
Wide shot of a house
A phone rings on the table
She climbs the stairs
He smokes at night in the street
They sit on a bench in the park
Two people sit at a table in a restaurant
She stands on the beach at sunset
He walks through the snow
She walks in the fog
A plane flies over the city
Close-up of her hands
Close-up of her feet as she walks
She looks in the mirror
He swims in the pool
She does yoga on the beach at sunrise
He does push-ups in the gym
Birds fly over the sea
A car stops in front of a house at night
She blows out the candles on the cake
He lifts weights""".split('\n')
print(json.dumps([[t,'Static, '+t[0].lower()+t[1:],None] for t in T]))
