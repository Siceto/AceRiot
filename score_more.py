import sys
sys.path.insert(0,'libs')
import soundfile as sf, numpy as np
np.random.seed(14)
r=32000
P=2*np.pi
exp=np.exp
sin=np.sin
def tm(sec):return np.arange(int(sec*r))/r
def fade(t,att=.004,rel=.02):return np.minimum(1,t/att)*np.clip((t[-1]-t)/rel,0,1)
def noise(t,n=1):
 a=np.random.normal(0,1,len(t))
 return np.convolve(a,np.ones(n)/n,'same')
def write(n,a):
 a=np.tanh(a)
 a=a/max(.05,abs(a).max())*.88
 with sf.SoundFile('game/sound/'+n+'.ogg','w',r,channels=1 if a.ndim==1 else 2) as out:
  for pos in range(0,len(a),4096):out.write(a[pos:pos+4096])
def f(n):return 440*2**((n-69)/12)
def note(k,n,L):
 t=tm(L)
 p=f(n)*P*t
 if k=='bass':return (sin(p+.55*sin(p)*exp(-t*7))+.24*sin(2*p)+.13*sin(3*p))*exp(-t*3)*fade(t)
 if k=='keys':return (sin(p+sin(2*p)*.92*exp(-t*5))+.1*sin(p*3.996)+.22*sin(1.002*p))*exp(-t*2.7)*fade(t,rel=.15)
 if k=='pad':return (sin(.996*p)+sin(1.004*p)+.32*sin(2*p))*fade(t,.24,.3)
 if k=='lead':return sum(sin(p*h+.049*h*sin(t*35))/h**1.28 for h in [1,2,3,5,7,9])*exp(-t*3.9)*fade(t,.006,.048)
 if k=='pluck':return (sin(p+1.8*sin(3*p)*exp(-t*28))+.33*sin(2*p))*exp(-t*8)*fade(t)
 if k=='kick':return (sin(t*P*49-6*exp(-t*45)-2*exp(-t*430))+.21*noise(t)*exp(-t*100))*exp(-t*12)*fade(t,.001)
 if k=='sn':return (sin(t*P*185-4*exp(-t*43))*exp(-t*34)+noise(t,2)*exp(-t*15))*fade(t,.001)
 if k=='hat':return np.diff(noise(t),prepend=0)*exp(-t*n)*fade(t,.001)
def track(play):
 beat=60/([96,128,137,148,156][play])
 a=np.zeros((round(beat*4*32*r),2))
 def add(i,k,n,L,v,pan=0,delay=0):
  s=note(k,n,beat*L)*v
  for j in range(3 if delay else 1):
   pos=int((i+j*.75)*beat*r)%len(a)
   b=s[:,None]*np.array([1-pan,1+pan])*delay**j
   pan=-pan
   d=min(len(b),len(a)-pos)
   a[pos:pos+d]+=b[:d]
   a[:len(b)-d]+=b[d:]
 # Dorian turnarounds, two bridges
 loop=[(38,[53,57,60,64]),(43,[53,57,59,62]),(36,[52,55,59,62]),(41,[52,55,57,60]),(35,[50,53,57,62]),(40,[50,56,60,65]),(33,[48,52,55,59]),(45,[49,55,58,64])]
 bridge=[(34,[53,57,60,62]),(36,[52,55,58,62]),(33,[52,55,59,60]),(38,[53,57,60,64]),(31,[50,53,57,58]),(36,[52,55,58,62]),(41,[52,55,57,60]),(33,[49,55,58,64])]
 hooks=[[76,74,72,69,72,74],[71,69,67,62,65],[67,71,72,76,79,76],[76,72,69,67],[65,69,74,77,81],[80,76,74,72,68],[69,72,76,79,83,81],[76,79,77,73]]
 for i in range(32):
  root,c=(bridge if i//8==2 else loop)[i%8]
  if play>=2:
   root,c=(bridge if (i//8)%2==0 else loop)[[0,1,2,3,6,4,5,7][i%8]]
   if play==3:root,c=loop[[6,6,0,4,6,4,7,5][i%8]]
   if play==4:root,c=loop[[0,4,0,4,6,5,7,7][i%8]]
   shift={2:3,3:-2,4:1}[play]
   root=root+shift
   c=[n+shift for n in c]
  off=i*4
  for j in range(8):
   at=off+j*.5+(j%2)*(.03 if play else .067)
   add(at,'hat',21 if j==6 else 65,.45,.069 if j%2 else .032,(j%3-1)*.32)
   if j in ([0,2,4,6,7] if play and i%4==3 else [0,2,4,6] if play else [0,3,5] if i%2 else [0,3,4]):add(at,'kick',0,.7,.78)
   if j in [2,6]:add(at+.02,'sn',0,.45,.36)
   if i%4==3 and j in (5,7):add(at+.25,'sn',0,.34,.16)
  for j,b in enumerate([0,.78,1.5,2,2.55,3.5] if play else [0,1.56,2.55,3.56]):
   add(off+b,'bass',root+[0,12,7,0,12,7][j]+(-12 if root>=41 and j%2==0 else 0),(.43 if j else .72),.5)
  for j,n in enumerate(c):
   add(off,'pad',n,4.25,.027,(-1)**j*.42)
   for b in ([.5,1.5,2.5,3.5] if play else [0,1.57,3.08]):
    add(off+b+j*.014,'keys',n,.7 if play else 1.25,.1 if play else .116,(j-2)*.23,.18)
  if play>=3:
   for q in range(8):
    add(off+q*.5+.25,'pluck',root+24,.24,.19,.32*(-1)**q,.24)
    if play==4 and i%2==1:add(off+q*.5+.25,'hat',64,.21,.045,-.2)
  if play or i//8 in (1,2):
   for j in range(8):
    add(off+j*.5+.03,'pluck',c[[0,2,3,1,2,0,3,1][j]]+12,.55,.085,(-1)**j*.45,.31)
  if i//8!=2 and (i>3 or play):
   seq=hooks[i%8]
   if play>=2:
    seq=[c[k]+12 for k in ([0,3,2,1,3,2] if play==2 else [2,1,0,3,2,1])]
    seq=seq[:6-i%2]
    if play==2:seq[4]+=12
    if play==4:seq=[m-12 for m in seq]
   if i//8==3:seq=seq[::-1]
   for j,n in enumerate(seq):
    b=[0,.55,.8,1.55,2.55,3.05][j] if i%2==0 else [.55,1.3,1.55,2.55,3.55][j]
    if play>=3:add(off+b+.03,'lead',n-12,.48,.1,-.27,.22)
    add(off+b,'lead',n,.27 if j in (1,4) else .66,.15 if play else .125,.1,.34)
  elif i//8==2:
   for j in range(4):add(off+j+.53,'lead',c[3-j]+12,.95,.14,.1,.38)
 write(['lounge','riot','clock','rose','court'][play],a*.92)

for i in [2,3,4]:track(i)
