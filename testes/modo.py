import json,os,sys
c=json.load(open(os.path.expanduser('~/.config/tuxstyle/config.json'))); m=c['mode']; m.update(json.loads(sys.argv[1])); os.makedirs(os.environ['S']+'/cfg/tuxstyle',exist_ok=True)
json.dump({'before':{'a':1},'mode':m},open(os.environ['S']+'/cfg/tuxstyle/config.json','w'))
