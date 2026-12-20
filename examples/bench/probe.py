
import os,pty,fcntl,termios,struct,subprocess,select,time
m,s=pty.openpty();fcntl.ioctl(s,termios.TIOCSWINSZ,struct.pack('HHHH',5,46,0,0))
env=dict(os.environ,TERM='xterm-256color')
t=time.perf_counter()
p=subprocess.Popen(['/data/home/ospbench/osprey/examples/dist/gallery-linux-x86_64','counter'],stdin=s,stdout=s,stderr=s,env=env,close_fds=True);os.close(s)
def rd(to=2):
    d=b'';end=time.time()+to
    while time.time()<end:
        r,_,_=select.select([m],[],[],0.1)
        if r:
            try:d+=os.read(m,65536)
            except OSError:break
            end=time.time()+0.3
    return d
print('first',(time.perf_counter()-t)*1000,'ms',repr(rd(5)))
for k in b'kkdq':
    t=time.perf_counter();os.write(m,bytes([k]));d=rd(1);print(chr(k),(time.perf_counter()-t)*1000,repr(d))
time.sleep(.5);print('rc',p.poll())
