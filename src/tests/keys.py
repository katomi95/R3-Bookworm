#!/usr/bin/env python3
import json,sys,pathlib,time,socket
s=socket.socket(socket.AF_UNIX)
s.settimeout(10)
s.connect('ctrl')
fp=s.makefile()
json.loads(fp.readline())
def q(op,**kwargs):
    s.sendall((json.dumps({'execute':op,'arguments':kwargs})+'\n').encode())
    while True:
        a=json.loads(fp.readline())
        if 'return' in a:return a['return']
        if 'error' in a:raise RuntimeError(a)
q('qmp_capabilities')
def key(spec):
    keyset=[dict(type='qcode',data=k) for k in spec.split('+')]
    q('send-key',keys=keyset,**{'hold-time':45})
    time.sleep(.105)
layouts={' ':'spc','/':'slash','.':'dot','-':'minus','@':'bracket_left',':':'apostrophe','_':'shift+ro','~':'shift+equal','=':'shift+minus','|':'shift+yen','>':'shift+dot','<':'shift+comma',',':'comma',';':'semicolon','"':'shift+2',"'":'shift+7'}
for action in sys.argv[1:]:
    if action.startswith('wait='):time.sleep(float(action[5:]))
    elif action.startswith('shot='):
        name=action[5:]
        assert name.replace('-','').isalnum()
        q('screendump',filename=str(pathlib.Path(name+'.ppm').resolve()))
    elif action.startswith(('text=','line=')):
        for c in action[5:]:
            key(layouts.get(c,'shift+'+c.lower() if c.isupper() else c))
        if action.startswith('line='):key("ret")
    elif action=='stop':q("quit")
    else:key(action)
