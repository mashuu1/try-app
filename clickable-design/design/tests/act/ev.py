"""ev.py S "js expression" : value in the engine page"""
import sys;S=sys.argv[1];sys.path.insert(0,S+'/walk');from edge import run
print(run('shot-visualizer.html','return JSON.stringify('+sys.argv[2]+')'))
