"""Rebuild the ACE RIOT foley library. Uses only the supplied CC0 packs, numpy, scipy and soundfile."""
from pathlib import Path
import io,sys,zipfile,math
from functools import lru_cache
base=Path(__file__).resolve().parent
sys.path.insert(0,str(base/'audio-deps'))
import numpy as np, soundfile as sf
from scipy import signal
used=set()
R=44100
out=base/'game/foley'
out.mkdir(parents=True,exist_ok=True)
archive=zipfile.ZipFile(base/'ace-audio-sources.zip')
bank={Path(n).stem:(archive,n) for n in archive.namelist() if n.endswith(('.wav','.ogg'))}
for n in archive.namelist():
 if n.endswith('.txt'):
  (out/Path(n).name).write_bytes(archive.read(n))
def sec(n):return round(n*R)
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
 return x/max(.00001,rms,abs(x).max()*.124)
@lru_cache(None)
def raw(key):
 z,p=bank[key]
 used.add(p)
 x,r=sf.read(io.BytesIO(z.read(p)))
 if x.ndim==2:x=x.mean(axis=1)
 x-=x.mean()
 i=np.flatnonzero(abs(x)>abs(x).max()*.025)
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
def combine(layers):
 x=np.zeros(max(sec(dt)+len(y) for dt,_,y in layers))
 for dt,vol,y in layers:
  a=sec(dt); x[a:a+len(y)]+=vol*y
 return x
files={}
def put(name,*layers,room=.065,tone=1):
 x=combine(layers)
 # Short, diffuse room response. The direct signal leads all the reflections.
 if room:
  tail=filt(x,155,5100)
  x=combine([(0,1,x)]+[(t,room*g,tail) for t,g in [(.013,1),(.021,-.76),(.035,.55),(.048,.43),(.073,-.27)]])
 x=norm(filt(x,37,11900))
 x=np.tanh(.233*tone*x)*.83
 nz=np.flatnonzero(abs(x)>.00065)
 x=fade(x[max(0,nz[0]-sec(.002)):nz[-1]+sec(.02)],.0006,.013)
 k=files.get(name,0)+1;files[name]=k
 path=out/(name+'-%02d.ogg'%k)
 sf.write(path,x,R,format='OGG',subtype='VORBIS')
 y,sr=sf.read(path)
 assert sr==R and np.isfinite(y).all() and abs(y).max()<1 and abs(y).max()>.12,(name,abs(y).max())
# A soft low-pass keeps close, bright arcade bleeps behind the physical transient.
def game(name,pitch=1,L=.28,hi=5200,lo=72,rev=False):
 return clip('sfx_'+name,pitch,L,lo,hi,rev)
def ui(name,j=1,pitch=1,L=.22):
 return clip(name+'_%03d'%j,pitch,L,142,7400)
def click(j):return ui('click',1+j%4,1.1,.07)
def wood(j):return i('Wood_medium',j,1.23,.15)
def soft(j):return i('Soft_heavy',j,.96,.19)
def punch(j):return i('Punch_heavy',j,1.07,.217)
def glass(j):return i('Glass_light',j,1.08,.18,300,6400)
def spell(j,p=1,L=.4):return game('sounds_powerup'+str(j),p,L,5700)
def tick(n,p=1,L=.15):return game('sounds_Blip'+str(n),p,L,4250,170)
def coins(j,p=1,L=.25):return game('coin_double'+str(j),p,L,5810)
def snap(j,p=1):return game('exp_shortest_soft'+str(j),p,.149,5120)
def swish(j,p=1):return card('shove',1+j%4,p,.235,7200)
def plink(j):return card('place',j%4+1,1.2,.13)
def glide(j,p=1):return card('slide',j%8+1,p,.135,7880)
def split(j):return game('sounds_interaction'+str(j),1,.172,4900)
def echo(x,dt=.053):return combine([(0,1,x),(dt,.44,x),(dt*2,.19,x)])
def arc(j,p=1):return game('wpn_laser'+str(j),p,.151,6140)
def low(j,p=1):return game('exp_shortest_hard'+str(j),p,.19,3360)
def coin(j):return clip('chip-lay-'+str(1+j%3),1.06,.125)
# Six slots per deck, in game order. Each has its own characteristic attack.
for deck in range(6):
 for j,p in enumerate((.952,1.025,1.07,.984,1.022,1.083)):
  edge=glide(j+deck,p)
  if deck==0: # three-card trick
   put('throw',(0,.91,edge),(.012,.42,glide(j+4,1.34)),(.007,.34,snap(8,1.61*p)),(.003,.25,tick(2,p*.67,.056)),room=.025)
  if deck==1: # electric charge
   put('throw',(0,.67,edge),(.003,.55,arc(3,1.71*p)),(.004,.41,chip(j,.97,.056)),(.016,.24,ui('glitch',3,1.59,.067)),room=.027)
  if deck==2: # shield edge
   put('throw',(0,.62,edge),(.003,.63,i('Wood_light',j,1.28,.095)),(.006,.55,coin(j)),(.014,.33,snap(3,1.21*p)),room=.035)
  if deck==3: # rattling gears
   put('throw',(0,.73,edge),(.001,.72,ui('switch',1+j%3,1.08,.089)),(.007,.53,i('Wood_medium',j,.83,.1)),(.027,.26,ui('drop',3,p,.07)),room=.031)
  if deck==4: # reverse tail
   put('throw',(0,.53,click(j)),(.004,.64,edge),(.01,.52,clip('card-slide-'+str(j+1),1.3,.094,225,5980,True)),(.003,.31,tick(4,p*.75,.06)),room=.04)
  if deck==5: # fire/ice
   color=clip('cards-pack-open-2',1.5,.098,280,5800) if j%2 else glass(j)[:sec(.095)]
   put('throw',(0,.73,edge),(.002,.46,fade(color)),(.009,.34,arc(8,p*1.32) if j%2 else tick(2,p,.078)),room=.031)
 for j in range(3):
  primary=swish(j+deck,.827+j*.066)
  wink=[glide(j),ui('glitch',2,.88),i('Metal_medium',j,1.02,.2),ui('switch',3,.84),game('movement_portal2',1.17,.22,3960),glass(j)][deck]
  swoop=[snap(4,.8),arc(10,.79),low(1,.96),snap(2,.73),echo(clip('card-shove-3',1.2,.176,150,7000,True)),split(24)][deck]
  put('dash',(0,.46,primary),(.002,.62,swoop),(.013,.74,clip('cloth'+str(j+1),1,.26,155,7100)),(.022,.44,wink),(.009,.49,soft(j)),(.061,.33,glide(j,1.25)),(.115,.26,i('Soft_medium',j,1.18,.121)),room=.096)
 for j,p in enumerate((1,.965)):
  if deck==0:
   put('skill',(0,.62,card('fan',1+j,.94,.33)),(.049,.72,glide(j)),(.122,.81,glide(j+1)),(.205,.72,plink(j)),(.025,.55,spell(9,p)),(.2,.42,coins(4,.9)))
  if deck==1:
   put('skill',(0,.85,arc(5,.82)),(.011,.83,i('Plank_medium',j,.81,.17)),(.038,.56,clip('cards-pack-open-1',1.24,.22)),(.143,.58,arc(12,1.04)),(.19,.44,arc(12,1.36)))
  if deck==2:
   put('skill',(0,.72,low(2,.88)),(.01,.9,punch(j)),(.017,.58,i('Metal_heavy',j,.87,.32)),(.032,.67,i('Bell_heavy',1,.92,.44)),(.075,.41,ui('confirmation',1,.82)))
  if deck==3:
   put('skill',(0,.87,ui('switch',3,.89)),(.024,.82,game('exp_cluster4',p,.48)),(.039,.93,punch(j)),(.092,.68,i('Wood_heavy',j,.81,.31)),(.11,.67,clip('dice-throw-2',.78,.48)))
  if deck==4:
   put('skill',(0,.96,echo(ui('switch',2,.93),.092)),(.017,.67,game('movement_portal4',p,.54,4820)),(.156,.75,clip('card-fan-1',1.31,.35,185,6040,True)),(.493,.62,wood(2)))
  if deck==5:
   if j==0:put('skill',(0,.83,snap(2,.85)),(.01,.65,spell(2,1.34,.34)),(.026,.73,clip('cards-pack-open-2',.78,.38)),(.083,.6,game('exp_short_soft3',.93,.34)))
   else:put('skill',(0,.61,ui('glass',3,.91)),(.018,.76,glass(3)),(.052,.68,spell(4,.96,.42)),(.086,.82,clip('chips-handle-5',1.06,.36)))
for j in range(5):
 put('hit',(0,.74,i('Wood_light',j,1.21,.109)),(.004,.65,i('Soft_medium',j,1.3,.105)),(.001,.51,game('damage_hit'+str(2+j),1.21,.096,4710)),room=.025)
 put('pop',(0,.69,game('sounds_impact'+str(1+j%3),.96,.12,4690)),(.002,.79,wood(j)),(.005,.72,punch(j)[:sec(.145)]),(.014,.45,plink(j)),(.023,.17,chip(j,.95,.075)),room=.047)
 put('crit',(0,.82,i('Plank_medium',j,1.18,.17)),(.003,.83,punch(j)),(.003,.76,low(3,1.31)),(.025,.4,glass(j)),(.022,.47,ui('pluck',1+j%2,1.21,.15)),room=.071)
 put('gem',(0,.75,chip(j,1,.097)),(.006,.58,game('coin_single2',.88,.136,4410)),(.009,.31,ui('glass',4,.71,.113)),room=.032)
 put('boom',(0,.87,i('Punch_heavy',j,.85,.26)),(.002,.79,game('exp_short_soft'+str(1+j),.88,.233,3730)),(.007,.67,i('Wood_heavy',j,.78,.241)),(.041,.33,swish(j,.92)),room=.073)
for j in range(4):
 put('tick',(0,.67,click(j)),(.002,.72,chip(j,1.11,.076)),(.004,.56,ui('select',1,1.15,.072)),room=.019)
 put('tap',(0,.64,coin(j)),(.005,.66,wood(j)),(.002,.53,ui('select',3,1.04,.144)),(.024,.27,plink(j)))
 put('split',(0,.8,plink(j)),(.023,.55,glide(j,1.42)),(.029,.46,snap(3,1.24)),(.007,.43,game('damage_hit1',1.25,.097)),room=.029)
 put('deal',(0,.65,swish(j,1.09)),(.031,.93,plink(j)),(.036,.54,wood(j)),(.083,.5,ui('confirmation',1,1.1)),(.124,.27,chip(j)))
 put('cash',(0,.9,clip('chips-stack-'+str(j+1),1,.27)),(.035,.57,clip('handleCoins' if j%2 else 'handleCoins2',1.26,.32,225,7900)),(.053,.5,coins(1,.85,.23)),room=.082)
 put('dice',(0,.87,clip('die-throw-'+str(j+1),1.08,.389,85,7160)),(.025,.34,wood(j)),(.081,.29,ui('drop',2,.93,.13)))
for j in range(3):
 put('fan',(0,.42,card('fan',1+j%2,1.22,.32,6240)),(.012,.66,clip('bookFlip'+str(j+1),1.3,.3)),(.021,.76,glide(j,.88)),(.106,.65,plink(j)),(.031,.33,ui('open',2,1.14)))
 put('splash',(0,.72,ui('drop',3,.84,.16)),(.008,.62,spell(4,.79+j*.087,.35)),(.014,.87,clip('cloth'+str(j+1),1.08,.284,330,6700)),(.054,.51,ui('select',1,.71,.131)),(.092,.46,ui('drop',1,1.33,.15)),(.123,.34,glass(j)),room=.068)
 put('volley',(0,.68,glide(j)),(.018,.59,snap(5,.8)),(.037,.57,glide(5+j,1.28)),(.058,.6,plink(j)),(.102,.39,glide(j+2)))
 put('zap',(0,.74,clip('cards-pack-open-'+str(j%2+1),1.32,.16,440,9200)),(.006,.88,arc(1,.94)),(.023,.52,ui('glitch',4,.88,.145)),(.07,.41,i('Metal_light',j,1.47,.1)))
 put('ray',(0,.52,i('Metal_light',j,1.27,.122)),(.006,.85,arc(7,.84)),(.039,.44,arc(11,1.34)),(.013,.75,glide(j,1.45)))
 put('break',(0,.89,i('Plank_medium',j,1.03,.169)),(.007,.71,low(1)),(.012,.54,i('Glass_heavy',j,1.19,.29)),(.032,.72,clip('chips-handle-'+str(j+1),1.44,.31)))
 put('fire',(0,.68,game('exp_short_soft5',.73,.271,3190)),(.014,.83,soft(j)),(.043,.59,clip('cards-pack-open-1',.71,.32,130,5840)),(.109,.38,snap(6,.77)))
 put('hurt',(0,.86,punch(j)),(.005,.61,game('sounds_damage1',.83,.273,4690)),(.018,.73,i('Plank_medium',j,.88,.24)),(.038,.68,swish(j,.76)),(.11,.59,ui('error',2,.85,.18)))
 put('thunder',(0,.87,i('Wood_heavy',j,.73,.275)),(.008,.87,i('Punch_heavy',j,.83,.32)),(.014,.8,game('exp_medium'+str(j+1),.8,.55,3910)),(.059,.49,clip('dice-throw-'+str(j+1),.68,.46,96,4220)),(.125,.53,soft(j)),room=.125)
 put('freeze',(0,.86,i('Glass_medium',j,1.23,.231)),(.027,.5,spell(4,1.31,.313)),(.052,.61,clip('chips-handle-'+str(j+2),1.31,.33)),(.096,.33,ui('glass',5,.86)))
 put('mirror',(0,.8,glass(j)),(.006,.64,chip(j,1.04)),(.031,.49,ui('confirmation',2,.87)))
 put('echo',(0,.88,echo(swish(j,1.06),.086)),(.023,.66,wood(j)),(.075,.43,ui('back',2,.87,.186)),room=.089)
 put('bell',(0,.93,i('Bell_heavy',j,1.23,.314)),(.008,.35,chip(j)),(.023,.59,ui('glass',6,.84,.31)),room=.095)
put('warp',(0,.88,game('movement_portal2',.81,.68,4250)),(.011,.64,clip('card-fan-2',.84,.46,172,4309,True)),(.26,.74,soft(3)),(.272,.41,ui('open',3,.79)),room=.12)
put('alert',(0,.84,i('Bell_heavy',1,.86,.404)),(0,.69,wood(2)),(.006,.72,ui('error',3,.94,.186)),(.17,.6,i('Bell_heavy',1,.73,.31)),(.172,.72,ui('error',3,.77,.238)),room=.082)
put('aces',*[(.077*j,.8,card('place',j+1,1.03,.173)) for j in range(4)],(.024,.63,spell(1,1.08,.376)),(.246,.53,clip('chips-stack-6',.91,.273)))
put('slam',(0,.99,i('Plank_medium',3,.72,.24)),(.006,.97,i('Punch_heavy',4,.83,.32)),(.018,.87,game('exp_long1',.84,.78,4620)),(.074,.73,clip('chips-handle-6',.71,.61)),(.122,.51,soft(2)),(.142,.46,i('Bell_heavy',1,.88,.52)),(.236,.42,clip('dice-throw-1',.87,.52)),room=.142)
put('heal',(0,.61,glass(2)),(.025,.73,ui('confirmation',4,.88,.31)),(.127,.42,ui('glass',3,1.28,.27)))
put('level',*[(k*.055,.59,glide(k,1.12)) for k in range(3)],(.031,.76,ui('confirmation',2,.88,.35)),(.171,.43,coins(2,1.04,.278)),(.221,.38,chip(1,.93)))
put('rush',(0,.59,card('fan',1,1.17,.34)),(.017,.74,spell(2,.94,.394)),(.093,.59,swish(3)),(.206,.44,chip(2,.92)))
put('altar',(0,.65,card('fan',2,1.02,.41)),(.029,.75,game('sounds_fanfare1',.88,.73,4540)),(.11,.61,ui('open',3,.98)),(.183,.42,glass(3)),room=.098)
put('sigil',(0,.69,clip('chips-stack-4',1.1,.36)),(.036,.87,spell(12,1.03,.57)),(.128,.62,ui('confirmation',3,.86,.32)),(.292,.54,plink(1)))
put('win',(0,.72,clip('chips-handle-5',.96,.61)),(.029,.83,game('sounds_fanfare3',.93,1.64,6610)),(.44,.35,coins(1)),(.67,.44,clip('chips-stack-6',.96,.352)),room=.143)
put('over',(0,.78,swish(2,.83)),(.063,.64,game('sounds_falling2',.82,1.31,4410)),(.272,.63,ui('back',3,.68,.368)),(.566,.67,coin(1)),room=.122)
print('Events',len(files),'samples',sum(files.values()),'source clips',len(used))
print(files)
