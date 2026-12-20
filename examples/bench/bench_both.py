import os,pty,fcntl,termios,struct,subprocess,select,time,statistics,json,random,pathlib,math
ROOT='/data/home/ospbench'
NODE='node'
BASE='/data/home/ospbench'
SPECS={
 'neojac-tui-counter':{'cmd':['/data/home/ospbench/ntui/counter'],'cwd':'/data/home/ospbench/ntui','fps':None,'artifact':'/data/home/ospbench/ntui/counter'},
 'osprey-counter':{'cmd':['/data/home/ospbench/osprey/examples/dist/gallery-linux-x86_64','counter'],'cwd':ROOT,'fps':None,'artifact':'/data/home/ospbench/osprey/dist'},
}
BEGIN=b'\x1b[?2026h'; END=b'\x1b[?2026l'
def rss(pid):
 try:
  for line in open(f'/proc/{pid}/status'):
   if line.startswith('VmHWM:'): return int(line.split()[1])*1024
 except: pass
 return 0
def size(path):
 if os.path.isfile(path): return os.path.getsize(path)
 return sum(os.path.getsize(os.path.join(d,f)) for d,_,fs in os.walk(path) for f in fs)
def readframe(fd,timeout=4):
 data=b''; deadline=time.monotonic()+timeout
 while time.monotonic()<deadline:
  rr,_,_=select.select([fd],[],[],min(.05,max(.001,deadline-time.monotonic())))
  if rr:
   try: chunk=os.read(fd,65536)
   except OSError: break
   data+=chunk
   if END in data:
    # Every sampled presentation must be exactly one complete synchronized frame.
    if data.count(BEGIN)!=1 or data.count(END)!=1 or data.index(BEGIN)>data.index(END):
     raise RuntimeError('bad frame envelope '+repr((data.count(BEGIN),data.count(END),data[-300:])))
    return data
 raise RuntimeError('frame end timeout '+repr(data[-500:]))
def quant(a,p): return sorted(a)[min(len(a)-1,math.ceil(p*len(a))-1)]
def summary(a): return {'median_ms':statistics.median(a),'p95_ms':quant(a,.95),'p99_ms':quant(a,.99),'mean_ms':statistics.mean(a)}
def trial(name,roundno,orderidx):
 spec=SPECS[name];env=dict(os.environ,TERM='xterm-256color',CI='1',NO_COLOR='1')
 env.pop('BENCH_MAX_FPS',None)
 if spec['fps'] is not None and spec['fps']!=60: env['BENCH_MAX_FPS']=str(spec['fps'])
 m,s=pty.openpty();fcntl.ioctl(s,termios.TIOCSWINSZ,struct.pack('HHHH',5,46,0,0))
 started=time.perf_counter_ns();p=subprocess.Popen(spec['cmd'],stdin=s,stdout=s,stderr=s,cwd=spec['cwd'],env=env,close_fds=True);os.close(s)
 first=readframe(m,10);startup=(time.perf_counter_ns()-started)/1e6
 if b'Count: 0' not in first: raise RuntimeError(name+' startup missing Count: 0')
 actual_fps=None
 if spec.get('fpsfile'):
  end=time.monotonic()+2
  while time.monotonic()<end and not os.path.exists(spec['fpsfile']):time.sleep(.002)
  actual_fps=int(open(spec['fpsfile']).read().strip())
  if actual_fps!=spec['fps']:raise RuntimeError(f'{name}: requested {spec["fps"]} got {actual_fps}')
 keylat=[];keybytes=[];dlat=[];dbytes=[];peak=rss(p.pid)
 # 300 k/j updates, starting at zero and ending at zero.
 for i in range(300):
  key=b'k' if i%2==0 else b'j';t=time.perf_counter_ns();os.write(m,key);data=readframe(m)
  keylat.append((time.perf_counter_ns()-t)/1e6);keybytes.append(len(data));peak=max(peak,rss(p.pid))
 for i in range(100):
  t=time.perf_counter_ns();os.write(m,b'd');data=readframe(m)
  dlat.append((time.perf_counter_ns()-t)/1e6);dbytes.append(len(data));peak=max(peak,rss(p.pid))
 os.write(m,b'q');deadline=time.monotonic()+3
 while time.monotonic()<deadline and p.poll() is None:time.sleep(.005)
 if p.poll()!=0:
  if p.poll() is None:p.kill();p.wait()
  raise RuntimeError(f'{name} did not cleanly exit on q: rc={p.returncode}')
 os.close(m)
 return {'variant':name,'trial':roundno,'interleave_order_index':orderidx,'startup_ms':startup,'keypress':summary(keylat),'keypress_samples_ms':keylat,'bytes_per_key_update':statistics.mean(keybytes),'detail_toggle':summary(dlat),'detail_samples_ms':dlat,'bytes_per_detail_update':statistics.mean(dbytes),'throughput_updates_s':1000/statistics.mean(keylat),'peak_rss_bytes':peak,'artifact_bytes':size(spec['artifact']),'maxFps_configured':actual_fps}
random.seed(20261218);rows=[];orders=[]
names=list(SPECS)
for r in range(1,6):
 order=names[:];random.shuffle(order);orders.append(order)
 for ix,name in enumerate(order):
  row=trial(name,r,ix+1);rows.append(row)
  print('done trial',r,name,'startup_ms',round(row['startup_ms'],3),'key_median_ms',round(row['keypress']['median_ms'],4),'d_median_ms',round(row['detail_toggle']['median_ms'],4),flush=True)
out=pathlib.Path(ROOT+'/results');out.mkdir(exist_ok=True);json.dump({'method':{'trials':5,'keypresses_per_trial':300,'d_toggles_per_trial':100,'interleave_order':orders,'terminal_cols':46,'terminal_rows':5,'frame_start':BEGIN.decode('ascii'),'frame_end':END.decode('ascii')},'rows':rows},open(out/'raw.json','w'),indent=2)
def compact(r):return {k:v for k,v in r.items() if 'samples' not in k}
print(json.dumps([compact(r) for r in rows],indent=2))
