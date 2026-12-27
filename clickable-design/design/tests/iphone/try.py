from lib import *
print(json.dumps(edge.run('iphone-design.html',open(sys.argv[2],encoding='utf-8').read(),LOAD,wait=30000),ensure_ascii=False,indent=1))
