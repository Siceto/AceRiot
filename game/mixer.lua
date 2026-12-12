-- Voice management for table sounds and combat. All foley is mono and listener relative.
-- Each row specifies the retrigger interval, gain, priority and optional shared bus.
local mix={}
local cfg={
 tick={.072,.72,2},tap={.062,.87,3},deal={.085,.94,3},fan={.16,.84,3},
 throw={.077,1.13,1},split={.185,.75,1},gem={.114,.87,1},volley={.176,.90,2},
 hit={.103,1.00,1,'contact'},pop={.078,1.23,1,'contact'},crit={.13,1.08,2},
 boom={.145,.93,1},thunder={.225,.93,2},['break']={.149,.92,2},
 dash={.125,.93,3},hurt={.29,1.10,4},alert={.31,1.04,4},bell={.245,.80,2},
 cash={.193,.78,2},level={.4,.88,4},altar={.48,.82,4},sigil={.38,.89,4},
 aces={.42,1.09,4},slam={.42,1.09,4},over={.5,.91,4},win={.5,.91,4},
 dice={.205,.91,2},warp={.30,.87,2},rush={.53,.76,3},heal={.26,.81,3},
 zap={.155,.93,2},mirror={.193,.86,2},ray={.181,.9,2},fire={.229,.86,2},
 echo={.208,.82,1},freeze={.255,.84,2},skill={.21,1.05,4},splash={.212,.94,2}
}
local banks,live,queue,previous={},{},{},{}
local order={}
local rng
local duck,hold,wet,ambient=1,0,1,1
local gemNotes={-7,-5,-2,0,3,5,3,0,-2,0}
local gemIndex,lastGem=0,-3
-- Relative loudness trims for each mastered loop. Keep attacks above the music.
local tracks={lounge=1.04,clock=.77,rose=.92,riot=.93,court=.95}
local heroVoices={throw=6,dash=3,skill=2}
local musicSources={}
local current,old,fade,oldGain=nil,nil,1,1
function mix.load()
 if not love.audio then return end
 rng=love.math.newRandomGenerator(13570)
 for n in pairs(tracks) do
  local ok,src=pcall(love.audio.newSource,'sound/'..n..'.ogg','stream')
  if ok then musicSources[n]=src src:setLooping(true) end
 end
 for _,file in ipairs(love.filesystem.getDirectoryItems('foley')) do
  local n=file:match('^(%a+)%-%d+%.ogg$')
  if cfg[n] then
   local ok,src=pcall(love.audio.newSource,'foley/'..file,'static')
   if ok then
    src:setRelative(true) src:setRolloff(0)
    local bank=banks[n] or {last=0}
    -- Explicit indices make the character ranges independent of filesystem order.
    bank[tonumber(file:match('%-(%d+)%.ogg$'))]=src banks[n]=bank
   end
  end
 end
 for n in pairs(cfg) do order[#order+1]=n end
 table.sort(order,function(a,b)
  if cfg[a][3]~=cfg[b][3] then return cfg[a][3]>cfg[b][3] end
  return a<b
 end)
end
function mix.music(name)
 if current==name then return end
 if old then old:stop() end
 old=musicSources[current]
 oldGain=tracks[current] or 1
 fade=0 current=name
 local nextSong=musicSources[name]
 if nextSong then nextSong:setVolume(0) nextSong:play() end
end
-- Accept one representative event per frame per family. An enemy that dies can
-- produce both a hit and a kill. Only the kill should sound at that position.
function mix.queue(name,vol,pitch,x)
 local c=cfg[name]
 if not banks[name] or save.sound==0 then return end
 local bus=c[4] or name
 if T-(previous[bus] or -2)<c[1] then return end
 local q=queue[bus]
 vol=vol or .6
 if not q then q={} queue[bus]=q end
 if q.name and (q.name=='pop' and name=='hit' or q.name==name and q.vol>=vol) then return end
 q.name,q.vol,q.pitch=name,vol,pitch or 1
 q.pan=x and R and clamp((x-R.x)*.0011,-.58,.58) or 0
 q.remote=x~=nil
end
local function perform(q,c,ambientVoices)
 local name,priority=q.name,c[3]
 local bank=banks[name]
 -- Voices are reused, so there is no native Source allocation during combat.
 if #live>=18 or (priority<3 and #live>=11) or (priority==1 and ambientVoices>=6) then return false end
 local first,step,size=0,1,#bank
 if heroVoices[name] then
  local h=R and R.hero
  local id=clamp(h and h.id or save.deck or 1,1,6)
  -- Enemy charges never imitate the signature of the active hero.
  if name=='dash' and q.remote then id=1 end
  size=heroVoices[name]
  first=(id-1)*size
  if id==6 and name~='dash' then
   if h and h.blue then first=first+1 end
   step=2 size=size/2
  end
 end
 local nextId=rng:random(1,size)
 if size>1 and first+1+(nextId-1)*step==bank.last then nextId=nextId%size+1 end
 local id
 for _=1,size do
  id=first+1+(nextId-1)*step
  if bank[id] and not bank[id]:isPlaying() then break end
  nextId=nextId%size+1
 end
 local src=bank[id]
 if not src or src:isPlaying() then return false end
 local pan=q.pan
 local pitch=clamp(q.pitch,.74,1.35)
 local gain=q.vol*c[2]
 if name=='gem' then
  gemIndex=(T-lastGem>.46) and 1 or gemIndex%#gemNotes+1
  lastGem=T pitch=2^(gemNotes[gemIndex]/12)
  gain=gain*(gemIndex==1 and 1.12 or .89)
 elseif name=='throw' then
  pitch=1+.43*(pitch-1)
  if not q.remote then pan=(rng:random()-.5)*.19 end
 elseif name=='pop' then
  pitch=1+.63*(pitch-1)
 elseif name=='cash' then
  pitch=1+.5*(pitch-1)
 end
 if priority<3 or name=='dash' or name=='deal' or name=='fan' or name=='tap' then
  gain=gain*(.946+.108*rng:random())
  if name~='gem' then pitch=pitch*(.975+.05*rng:random()) end
 end
 if priority==1 then gain=gain/math.sqrt(1+.13*ambientVoices) end
 local level=gain*save.sound*.102*(priority<3 and ambient or 1)
 src:setVolume(min(.96,level)) src:setPitch(pitch)
 src:setPosition(pan,0,-sqrt(1-pan*pan))
 if not src:play() then return false end
 bank.last=id
 previous[c[4] or name]=T
 live[#live+1]={s=src,p=priority,g=gain,v=level}
 return true
end
local function mixVolume(old,new,dt)
 return old+(new-old)*(1-math.exp(-dt*(new<old and 44 or 7.2)))
end
function mix.update(dt)
 local low=0
 for j=#live,1,-1 do
  local a=live[j]
  if save.sound==0 or not a.s:isPlaying() then
   if save.sound==0 then a.s:stop() end
   live[j]=live[#live] live[#live]=nil
  elseif a.p==1 then low=low+1 end
 end
 hold=max(0,hold-dt)
 local played=0
 for _,n in ipairs(order) do
  local c=cfg[n] local q=queue[c[4] or n]
  if q and q.name==n then
   if save.sound>0 and (c[3]>=3 or played<5) and
    not ((n=='hit' or n=='pop') and T-(previous.crit or -1)<.052) and
    not (n=='tap' and T-max(previous.deal or -1,previous.sigil or -1)<.04) and
    not ((n=='boom' or n=='pop' or n=='crit' or n=='cash') and T-(previous.slam or -1)<.112) then
    if perform(q,c,low) then
     played=played+1
     if c[3]==1 then low=low+1 end
     if c[3]==4 then
      hold=max(hold,(n=='win' or n=='over') and .64 or n=='aces' and .42 or .305)
     end
    end
   end
   q.name=nil
  end
 end
 local target=hold>0 and .60 or 1
 duck=mixVolume(duck,target,dt)
 local bed=(hold>0 and .52 or 1)/math.sqrt(1+max(0,low-3)*.13)
 ambient=mixVolume(ambient,bed,dt)
 for _,a in ipairs(live) do
  local goal=a.g*save.sound*.102*(a.p<3 and ambient or 1)
  local v=mixVolume(a.v,goal,dt)
  if abs(a.v-v)>.00005 then a.s:setVolume(min(.96,v)) a.v=v end
 end
 local quiet=R and (mode=='pause' or mode=='sigils' or mode=='recipes' or mode=='album' or mode=='tableinfo' or mode=='manual' or mode=='options' or mode=='confirm')
 local choosing=mode=='level' or mode=='contract' or mode=='link'
 wet=mixVolume(wet,quiet and .39 or choosing and .73 or 1,dt)
 fade=min(1,fade+dt*1.85)
 local gain=save.music*.055*wet*duck
 if old then
  old:setVolume(gain*oldGain*math.cos(fade*1.5707963))
  if fade>=1 then old:stop() old=nil end
 end
 local song=musicSources[current]
 if song then song:setVolume(gain*tracks[current]*math.sin(fade*1.5707963)) end
end
return mix
