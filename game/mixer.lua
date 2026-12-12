-- Voice management for table sounds and combat. All foley is mono and listener relative.
-- Each row specifies the retrigger interval, gain, priority and optional shared bus.
local mix={}
local cfg={
 tick={.064,.78,2},tap={.055,.94,3},deal={.061,1.07,3},fan={.11,1.05,3},
 throw={.051,1.20,1},split={.158,.87,1},gem={.084,1.03,1},volley={.15,.97,2},
 hit={.090,.94,1,'contact'},pop={.066,1.26,1,'contact'},crit={.11,1.19,2},
 boom={.121,.99,1},thunder={.17,1.04,2},['break']={.132,1,2},
 dash={.125,1.01,3},hurt={.29,1.14,4},alert={.31,1.08,4},bell={.245,.85,2},
 cash={.161,.89,2},level={.4,.96,4},altar={.48,.96,4},sigil={.38,.96,4},
 aces={.42,1.22,4},slam={.42,1.11,4},over={.5,1,4},win={.5,1,4},
 dice={.182,1,2},warp={.28,.98,2},rush={.49,.84,3},heal={.26,.85,3},
 zap={.122,1.08,2},mirror={.157,.95,2},ray={.14,1,2},fire={.19,.93,2},
 echo={.166,.93,1},freeze={.23,.87,2}
}
local banks,live,queue,previous={},{},{},{}
local order={}
local rng
local duck,hold,wet,ambient=1,0,1,1
local gemNotes={-7,-4,-2,0,3,5,3,0}
local gemIndex,lastGem=0,-3
local tracks={lounge=1,clock=1,rose=1,riot=1,court=1}
local musicSources={}
local current,old,fade=nil,nil,1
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
    bank[#bank+1]=src banks[n]=bank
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
end
local function perform(q,c,ambientVoices)
 local name,priority=q.name,c[3]
 local bank=banks[name]
 -- Voices are reused, so there is no native Source allocation during combat.
 if #live>=18 or (priority<3 and #live>=12) or (priority==1 and ambientVoices>=7) then return false end
 local size=#bank
 local nextId=rng:random(1,size)
 if size>1 and nextId==bank.last then nextId=nextId%size+1 end
 local id=nextId
 for _=1,size do
  if not bank[id]:isPlaying() then break end
  id=id%size+1
 end
 local src=bank[id]
 if src:isPlaying() then return false end
 local pan=q.pan
 local pitch=clamp(q.pitch,.74,1.35)
 local gain=q.vol*c[2]
 if name=='gem' then
  gemIndex=(T-lastGem>.46) and 1 or gemIndex%#gemNotes+1
  lastGem=T pitch=2^(gemNotes[gemIndex]/12)
  gain=gain*(gemIndex==1 and 1.12 or .89)
 elseif name=='throw' then
  pitch=1+.43*(pitch-1)
  pan=(rng:random()-.5)*.21
 elseif name=='pop' then
  pitch=1+.63*(pitch-1)
 elseif name=='cash' then
  pitch=1+.5*(pitch-1)
 end
 if priority<3 or name=='dash' or name=='deal' or name=='fan' or name=='tap' then
  gain=gain*(.946+.108*rng:random())
  if name~='gem' then pitch=pitch*(.975+.05*rng:random()) end
 end
 if priority==1 then gain=gain/math.sqrt(1+.145*ambientVoices) end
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
    not (n=='hit' and T-(previous.crit or -1)<.055) and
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
 local quiet=mode=='pause' or mode=='sigils' or mode=='recipes' and R
 wet=mixVolume(wet,quiet and .36 or mode=='level' and .70 or 1,dt)
 fade=min(1,fade+dt*1.85)
 local gain=save.music*.054*wet*duck
 if old then
  old:setVolume(gain*math.cos(fade*1.5707963))
  if fade>=1 then old:stop() old=nil end
 end
 local song=musicSources[current]
 if song then song:setVolume(gain*math.sin(fade*1.5707963)) end
end
return mix
