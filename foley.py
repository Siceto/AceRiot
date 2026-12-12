"""Rebuild the ACE RIOT foley library. Uses only the supplied CC0 packs, numpy, scipy and soundfile."""
from pathlib import Path
import io,sys,zipfile,math
from functools import lru_cache
base=Path(__file__).resolve().parent
sys.path.insert(0,str(base/'libs'))
import numpy as np, soundfile as sf
from scipy import signal
R=44100
rng=np.random.default_rng(71152)
out=base/'game/foley'
out.mkdir(parents=True,exist_ok=True)
bank={}
for pack in ('casino-audio','impact-sounds'):
 z=zipfile.ZipFile(base/('kenney_'+pack+'.zip'))
 for p in z.namelist():
  if p.lower().endswith(('.ogg','.wav')):bank[Path(p).stem]=(z,p)
  if Path(p).name.lower()=='license.txt':
   (out/('Kenney-'+pack+'.txt')).write_bytes(z.read(p))
def sec(n):return round(n*R)
def time(n):return np.arange(sec(n))/R
def filt(x,low,high):
 return signal.sosfilt(signal.butter(2,[low,high],btype='bandpass',fs=R,output='sos'),x)
def fade(y,a=.001,b=.012):
 t=np.arange(len(y))/R
 return y*np.minimum(1,t/a)*np.minimum(1,(t[-1]-t)/b)
def norm(x):
 # Scale by short-term energy, constraining the gain on very short transients.
 w=min(len(x),sec(.03))
 u=np.cumsum(np.r_[0,x*x])
 rms=np.sqrt(max(0,(u[w:]-u[:-w]).max()/w))
 return x/max(.00001,rms,abs(x).max()*.117)
@lru_cache(None)
def raw(key):
 z,p=bank[key]
 x,r=sf.read(io.BytesIO(z.read(p)))
 if x.ndim==2:x=x.mean(axis=1)
 x-=x.mean()
 i=np.flatnonzero(abs(x)>abs(x).max()*.045)
 return x[max(0,i[0]-int(r*.004)):i[-1]+int(r*.07)],r
def clip(key,pitch=1,L=.5,lo=55,hi=11500,back=False):
 x,r=raw(key)
 if back:x=x[::-1]
 # Polyphase conversion keeps very bright chip transients from aliasing.
 from fractions import Fraction
 q=Fraction(R/(r*pitch)).limit_denominator(400)
 x=signal.resample_poly(x,q.numerator,q.denominator)[:sec(L)]
 return norm(fade(filt(x,lo,hi),.0007,min(.032,len(x)/R*.24)))
def i(kind,j,speed=1,L=.34,lo=42,hi=8800):
 return clip('impact'+kind+'_%03d'%(j%5),speed,L,lo,hi)
def card(kind,j,speed=1,L=.29,hi=9900):
 return clip('card-'+kind+'-'+str(j),speed,L,136,hi)
def chip(j,speed=1,L=.16):
 return clip('chips-collide-'+str(1+j%4),speed,L,330,9400)
def air(L,peak,lo,hi):
 t=time(L)
 y=filt(rng.normal(size=len(t)),lo,hi)
 return norm(fade(y*np.exp(-((t-peak)/np.where(t<peak,max(.003,peak*.69),(L-peak)*.46))**2),.002,.012))
def body(f,L,depth=1.4):
 t=time(L)
 ph=2*np.pi*f*(t-depth*.017*np.exp(-t/.017))
 return norm(fade((np.sin(ph)+.31*np.sin(1.997*ph)+.13*np.sin(3.05*ph))*np.exp(-5*t/L),.0018))
def struck(n,L=.34,glass=False):
 t=time(L);hz=440*2**((n-69)/12)
 modes=[(1,.85,1),(2.008,.32,1.6),(3.982,.16,2.7),(5.58,.08,5)]
 if glass:modes=[(1,1,1),(1.003,.28,1.27),(2.68,.32,1.85),(4.17,.17,2.65),(5.41,.13,4)]
 y=sum(w*np.sin(2*np.pi*hz*f*t+.4*np.sin(17*t))*np.exp(-t*4.5*k/L) for f,w,k in modes if f*hz<11500)
 return norm(fade(y,.0025))
def combine(layers):
 x=np.zeros(max(sec(dt)+len(y) for dt,_,y in layers))
 for dt,vol,y in layers:
  a=sec(dt); x[a:a+len(y)]+=vol*y
 return x
def run(ns,spacing,L,glass=False):
 return norm(combine([(k*spacing,.98**k,struck(n,L,glass)) for k,n in enumerate(ns)]))
files={}
def put(name,*layers,room=.065,tone=1):
 x=combine(layers)
 # Short, diffuse room response. The direct signal leads all the reflections.
 if room:
  tail=filt(x,155,5100)
  x=combine([(0,1,x)]+[(t,room*g,tail) for t,g in [(.013,1),(.021,-.76),(.035,.55),(.048,.43),(.073,-.27)]])
 x=norm(filt(x,34,15100))
 x=np.tanh(.24*tone*x)*.85
 nz=np.flatnonzero(abs(x)>.00065)
 x=fade(x[max(0,nz[0]-sec(.002)):nz[-1]+sec(.02)],.0006,.013)
 k=files.get(name,0)+1;files[name]=k
 path=out/(name+'-%02d.ogg'%k)
 sf.write(path,x,R,format='OGG',subtype='VORBIS')
 y,sr=sf.read(path)
 assert sr==R and np.isfinite(y).all() and abs(y).max()<1 and abs(y).max()>.12,(name,abs(y).max())
for j in range(8):
 put('throw',(0,.94,card('slide',j+1,1.06,.176,8700)),(.002,.43,air(.114,.017,530,5400)),(.008,.28,body(219+j*4,.072)),room=.045)
for j in range(5):
 put('hit',(0,.79,i('Wood_light',j,1.08,.115)),(.004,.61,i('Soft_medium',j,1.28,.12)),(0,.41,card('place',j%4+1,1.36,.092)),room=.05)
 put('pop',(0,.74,i('Punch_medium',j,1.24,.134)),(.004,.67,i('Wood_medium',j,1.12,.15)),(.005,.64,body(120-j*6,.113)),(.006,.66,card('place',j%4+1,1.12,.109)),(.019,.21,chip(j,.94,.073)))
 put('crit',(0,.83,i('Plank_medium',j,1.14,.18)),(.004,.69,body(83,.167)),(.003,.59,i('Punch_heavy',j,1.12,.18)),(.016,.39,i('Glass_light',j,1.32,.132)),(.009,.64,chip(j,.94)))
 put('gem',(0,.65,chip(j,1.12,.099)),(.004,.68,struck(81,.178,True)),(.012,.22,struck(88,.126)),room=.064,tone=.9)
 put('boom',(0,1.15,i('Punch_heavy',j,.97,.21)),(.006,.91,body(67+j*1.8,.27,2.15)),(.002,.81,i('Plank_medium',j,.72,.17)),(.013,.35,air(.23,.022,112,1680)),(.034,.32,card('shove',j%4+1,.73,.21,5600)),(.073,.19,chip(j,.81)),room=.086)
for j in range(4):
 put('tick',(0,.74,chip(j,1.04,.08)),(.003,.46,i('Wood_light',j,1.61,.074)),room=.035)
 put('tap',(0,.81,clip('chip-lay-'+str(j%3+1),.99,.145)),(.005,.74,i('Wood_medium',j,1.23,.155)),(.027,.32,card('place',j+1,1.05,.12)))
 put('split',(0,1,card('place',j+1,1.26,.105)),(.023,.62,card('slide',j+1,1.44,.111)),(.042,.29,i('Wood_light',j,1.53,.11)))
 put('deal',(0,.62,card('shove',j+1,1.04,.245)),(.036,.92,card('place',1+(j+2)%4,1,.186)),(.046,.49,i('Wood_medium',j,1.32,.152)),(.105,.37,chip(j,1.08)))
 put('dash',(0,.25,body(100,.211,1.54)),(.012,.32,card('shove',j+1,.81,.232,5240)),(0,1.07,air(.299,.061,122,1670)),(.033,.26,air(.191,.074,1260,5610)),(.123,.21,i('Soft_medium',j,.79,.165)),room=.083)
 put('cash',(0,.85,clip('chips-stack-'+str(j+1),1,.24)),(.038,.44,chip(j,1.07)),(.066,.39,struck(81,.25,True)),(.119,.31,struck(86,.31,True)),room=.077)
 put('dice',(0,.98,clip('die-throw-'+str(j+1),1.13,.39,110,7250)),(.021,.31,i('Wood_light',j,1.49,.075)))
for j in range(3):
 put('fan',(0,.49,card('fan',1+j%2,1.17,.36,6800)),(.021,.76,card('slide',5+j,.92,.22)),(.106,.65,card('place',1+j,1.12,.18)))
 put('volley',(0,.62,card('slide',1+j,1.25,.117)),(.018,.75,air(.194,.044,285,3450)),(.037,.53,card('slide',6+j,1.28,.14)),(.058,.49,card('place',j+2,1.34,.111)),(.055,.29,body(159,.11)))
 put('zap',(0,.75,clip('cards-pack-open-'+str(j%2+1),1.32,.16,480,10200)),(.004,.64,air(.085,.009,1500,8300)),(.009,.57,body(188,.12,3.3)),(.05,.37,chip(j,1.46,.07)),(.077,.37,i('Metal_light',j,1.52,.107)))
 put('ray',(0,.53,i('Metal_light',j,1.28,.12)),(.007,.7,air(.225,.021,740,6000)),(0,.75,body(141,.172,5.4)),(.029,.45,card('slide',j+2,1.5,.135)))
 put('break',(0,.81,i('Plank_medium',j,1.1,.17)),(.01,.76,body(105,.21)),(.012,.49,i('Glass_heavy',j,1.21,.31)),(.043,.62,clip('chips-handle-'+str(j+1),1.43,.301)))
 put('fire',(0,.77,air(.447,.069,90,1320)),(.004,.71,body(76,.321)),(.053,.32,clip('cards-pack-open-'+str(j%2+1),.73,.342)))
 put('hurt',(0,.91,i('Punch_heavy',j,1.05,.272)),(.003,.85,body(100,.312,2.4)),(.013,.75,i('Plank_medium',j,.87,.23)),(.034,.5,card('shove',j+1,.72,.213)),(.063,.45,struck(46,.28)),(.119,.39,struck(41,.3)))
 put('thunder',(0,.95,i('Wood_heavy',j,.72,.26)),(.008,.84,i('Punch_heavy',j,.91,.31)),(.016,.93,body(50,.586,2.73)),(.007,.65,air(.34,.023,112,2865)),(.061,.4,clip('dice-throw-'+str(j+1),.64,.43,85,3600)),(.119,.43,body(67,.38)),room=.145)
 put('freeze',(0,.82,i('Glass_medium',j,1.24,.207)),(.015,.5,air(.41,.038,1520,5800)),(.023,.57,run([81,86,88],.039,.34,True)),(.048,.45,clip('chips-handle-'+str(j+2),1.35,.31)))
 put('mirror',(0,.9,i('Glass_light',j,1.19,.18)),(.005,.61,chip(j,1.1)),(.028,.49,run([74,81],.048,.249,True)))
 put('echo',(0,.83,card('shove',1+j,.92,.214)),(.027,.74,i('Wood_light',j,1.24,.149)),(.108,.37,card('shove',1+j,.98,.21)),(.147,.32,struck(74,.26)),room=.11)
 put('bell',(0,.9,i('Bell_heavy',j,1.24,.31)),(.006,.42,chip(j)),(.016,.55,struck(81,.381,True)),room=.105)
put('warp',(0,1,air(.72,.3,90,1060)),(.02,.66,clip('card-fan-2',.79,.52,200,4300,True)),(.081,.67,run([50,57,62,69],.088,.54)),(.32,.72,body(63,.44,2.8)),room=.14)
put('alert',(0,.86,i('Bell_heavy',1,.82,.42)),(0,.63,i('Wood_heavy',2,1.18,.23)),(.008,.85,struck(74,.388,True)),(.167,.65,i('Bell_heavy',2,.88,.31)),(.169,.84,struck(69,.36,True)),room=.098)
put('aces',*[(.077*j,.78,card('place',j+1,1.03,.174)) for j in range(4)],(.006,.69,run([57,62,69,74],.077,.37)),(.246,.51,clip('chips-stack-6',.93,.287)))
put('slam',(0,.98,i('Plank_medium',3,.79,.21)),(.012,1.04,body(54,.69,3.24)),(.01,.67,i('Punch_heavy',4,.83,.29)),(.02,.8,air(.55,.035,84,3400)),(.072,.73,clip('chips-handle-6',.74,.59)),(.127,.51,body(73,.48)),(.156,.43,i('Bell_heavy',1,.82,.5)),(.232,.41,clip('dice-throw-1',.89,.54)),room=.17)
def cue(name,notes,interval,L,stamp,glass=False):
 put(name,(0,.75,stamp),(.02,.89,run(notes,interval,L,glass)),(.014,.44,struck(notes[0]-12,L+.1)),(.039+interval*(len(notes)-1),.33,chip(len(notes),1.06)),room=.133)
cue('heal',[69,74,81],.088,.54,i('Glass_light',2,.81),True)
cue('level',[62,69,74,77,81],.064,.67,combine([(q*.051,.64,card('slide',q+1,1.05)) for q in range(3)]))
cue('rush',[50,57,62,65,69,74],.043,.44,combine([(0,.37,card('fan',1,1.23,.31)),(.025,.61,air(.275,.038,226,3120))]))
cue('altar',[50,57,62,69,72,76],.072,.75,card('fan',2,1.04,.56),True)
cue('sigil',[55,62,67,69,74,79],.055,.64,clip('chips-stack-4',1.09,.35))
cue('win',[50,57,62,66,69,74,81],.109,1.1,clip('chips-handle-5',.89,.68))
cue('over',[65,62,57,53,50],.176,.89,card('shove',3,.71,.326))
print('Events',len(files),'variants',sum(files.values()),'compressed',sum(p.stat().st_size for p in out.glob('*.ogg')))
print(files)
