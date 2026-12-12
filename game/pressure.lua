-- The same strip is used for both the preview and the hit test. A dash flips
-- a strip before it fires, turning a hostile formation against its own side.
Pressure={}
local P=Pressure

local function lane(s,x,y,a,w,t)
 s.lanes[#s.lanes+1]={x=x,y=y,a=a,u=cos(a),v=sin(a),w=w,t=t,total=t}
end
local function inside(h,x,y,pad)
 local dx,dy=x-h.x,y-h.y
 return abs(dx*h.v-dy*h.u)<h.w+pad and abs(dx*h.u+dy*h.v)<720+pad
end
local function counter(r,h,c)
 h.flipped=true h.t=0
 r.parries=(r.parries or 0)+1
 local amount=min(6,60-r.pot)
 r.pot=r.pot+amount
 if r.pot==60 then r.ready=true end
 c.fx("wave",r.x,r.y,.33,mint,114)
 c.fx("text",r.x,r.y-32,.72,mint,amount>0 and "COUNTER +"..amount or "COUNTER")
 sfx("mirror",.69,1.09) c.shake(3)
 for i=#r.bullets,1,-1 do
  local b=r.bullets[i]
  if inside(h,b.x,b.y,b.r+12) then c.remove(r.bullets,i) end
 end
 for i=#r.foes,1,-1 do
  local e=r.foes[i]
  if not e.dead and inside(h,e.x,e.y,e.rad+8) then
   local side=(e.y-h.y)*h.u-(e.x-h.x)*h.v>0 and 1 or -1
   local dmg=e.kind==6 and 160+85*r.stage or 46+23*r.stage
   c.hit(e,dmg,-h.v*side*2,h.u*side*2)
  end
 end
end
local function updateLanes(r,s,dt,c)
 if r.royal>.64 then s.lanes={} return end
 for i=#s.lanes,1,-1 do
  local h=s.lanes[i]
  h.t=h.t-dt
  if h.done then
   if h.t<-.27 then c.remove(s.lanes,i) end
  elseif r.dash>0 and inside(h,r.x,r.y,9) then
   h.done=true counter(r,h,c)
   -- A counter may have just defeated the boss.
   if s.stage~=r.stage or mode~="play" then return end
  elseif h.t<=0 then
   h.done=true
   if inside(h,r.x,r.y,0) then c.hurt(18) end
   sfx("ray",.45,.83,h.x)
  end
 end
end
local function mark(x,y,delay,rad)
 local t=R.mines
 t[#t+1]={x=x,y=y,t=delay,max=delay,r=rad,marked=true}
end
-- A ringed caster changes sides upon defeat. Its ordinary attacks use the
-- usual AI. Only its timed bullet ring and short-lived ally are managed here.
local function gunner(r,s,dt,c)
 local p=s.gunner
 if not p then return end
 if p.enemy then
  local e=p.enemy
  if e.dead then
   p.enemy=nil p.t=0 p.untilTime=r.time+5
   p.x,p.y=e.x,e.y
   c.fx("wave",e.x,e.y,.42,mint,151)
   sfx("cash",.44,1.05)
  else
   if (r.x-e.x)^2+(r.y-e.y)^2<565^2 then
    p.t=p.t-dt
    if p.t<=0 then
     p.t=2.35
     local count=9+min(3,r.stage)+save.hard*3
     local a=math.atan2(r.y-e.y,r.x-e.x)
     for j=1,count do c.bullet(e,a+tau*j/count,191) end
     c.fx("wave",e.x,e.y,.33,red,84)
     sfx("volley",.5,.84,e.x)
    end
   end
   return
  end
 end
 if r.time>=p.untilTime then s.gunner=nil return end
 local k=1-math.exp(-dt*6.4)
 p.x=mix(p.x,r.x+75*cos(r.time*2.13),k)
 p.y=mix(p.y,r.y+75*sin(r.time*2.13),k)
 p.t=p.t-dt
 if p.t<=0 then
  p.t=.129
  local best,range=nil,480^2
  for _,e in ipairs(r.foes) do
   if not e.dead and not e.phased then
    local d=(p.x-e.x)^2+(p.y-e.y)^2
    if d<range then best,range=e,d end
   end
  end
  if best then
   p.t=.43
   c.fx("ray",p.x,p.y,.19,mint,.7,best.x,best.y)
   sfx("ray",.23,1.24,p.x)
   c.hit(best,20+12*r.stage,0,0)
  end
 end
end
local function formation(r,s,c)
 -- One shuffled bag per stage. Each pattern has a different escape route.
 local id=s.order[s.wave]
 s.wave=s.wave+1
 local a=math.atan2(r.dy,r.dx)
 local u,v=cos(a),sin(a)
 local side=rnd(2)==1 and 1 or -1
 local x,y=r.x,r.y
 local function add(k,forward,across)
  if #r.foes>=173 then return end
  local e=c.spawn(k,x+forward*u-across*v,y+forward*v+across*u)
  e.cd=.82+rnd()*1.05
 end
 local t=(r.stage==1 and s.wave==2) and 1.48 or 1.08-.08*save.hard
 if id==1 then
  -- Two staggered flanks, with a long counter down the middle.
  lane(s,x,y,a,52,t)
  for b=-1,1,2 do
   for j=-4,4 do add(j%3==0 and 2 or 1,b*(367+abs(j)*17),j*42+b*16) end
  end
 elseif id==2 then
  -- A front line protects more dangerous ranged enemies.
  lane(s,x+u*156,y+v*156,a+pi*.5,48,t)
  for j=-5,5 do
   add(j%3==0 and 4 or 1,317+abs(j)*12,j*54)
   if j%3==0 then add(r.stage>1 and j==0 and 11 or 3,421,j*69) end
  end
 elseif id==3 then
  -- Leave an opening. Lure the explosive dice into the slow inner ring.
  local n=18+min(r.stage,4)*2
  for j=2,n-2 do
   local b=j*tau/n
   add(j%4==0 and 7 or 1,362*cos(b),362*sin(b))
  end
  lane(s,x,y,a+.42*side,44,t)
 elseif id==4 then
  -- A diagonal cut down the line of travel.
  lane(s,x+u*78,y+v*78,a+side*.73,47,t)
  for j=-4,4 do
   add(j%4==0 and 5 or 2,110+j*51,side*(382+j*23))
   add(j%4==0 and 8 or 1,184+j*53,-side*369)
  end
 else
  -- A wing of quick flankers shadows a small support group.
  lane(s,x+u*54,y+v*54,a+side*1.16,46,t)
  for j=-5,5 do add(j%2==0 and 2 or 1,305+abs(j)*33,j*49) end
  for j=-2,2 do add(j==0 and 9 or 8,-335,j*64) end
 end
 if r.stage>1 or save.hard>=1 then
  for j=-2,2 do add(j==0 and 10 or 2,-246-abs(j)*38,side*206+38*j) end
 end
 if r.stage>1 then lane(s,x+u*284,y+v*284,a+pi*.5,42,t+.43) end
 if (s.wave==3 or s.wave==5) and #r.foes<178 then
  local e=c.spawn(3,x+u*275-v*side*143,y+v*275+u*side*143)
  e.max=e.max*1.85 e.hp=e.max
  s.gunner={enemy=e,t=2.35}
  c.banner("击破金环术士，它会帮你战斗 5 秒",gold,2.04)
 elseif not r.parries and r.stage==1 then
  c.banner("冲刺碰红色箭头带，反击整排敌人",gold,t+.18)
 else
  c.banner(({"两面夹击","盾墙推进","骰子包围","斜线突袭","前后换防"})[id],red,1.05)
 end
 sfx("alert",.49,1.1)
end
local function start(r)
 local order=r.stage==1 and {1,2,3,4} or {1,2,3,4,5}
 for n=#order,2,-1 do
  local j=rnd(n)
  order[n],order[j]=order[j],order[n]
 end
 local s={stage=r.stage,order=order,wave=1,lanes={},pulse=1}
 r.pressure=s
 return s
end
local beats={12,26,40,53}
local marks={19,33,47,57}
local function composition(r)
 local t=r.timer+(r.stage-1)*60
 local k=rnd()
 if k<.08 and t>15 then return 3
 elseif k>=.08 and k<.20 and t>16 then return 4
 elseif k>=.20 and k<.43 and t>5 then return 2
 elseif k>=.43 and k<.53 and t>31 then return 5
 elseif k>=.53 and k<.63 and t>10 then return 7
 elseif k>=.63 and k<.70 and t>28 then return 8
 elseif k>=.70 and k<.75 and t>60 then return 9
 elseif k>=.75 and k<.85 and t>67 then return 10
 elseif k>=.85 and k<.91 and t>81 then return 11 end
 return 1
end
function P.tick(dt,c)
 local r=R
 local s=r.pressure
 if not s or s.stage~=r.stage then s=start(r) end
 updateLanes(r,s,dt,c)
 if s.stage~=r.stage or mode~="play" then return end
 gunner(r,s,dt,c)
 if s.stage~=r.stage or mode~="play" then return end
 if not r.boss then
  r.timer=min(60,r.timer+dt)
  if r.timer>=60 then
   local a=math.atan2(r.dy,r.dx)+(.65+rnd()*.56)*(rnd(2)==1 and 1 or -1)
   local boss=c.spawn(6,r.x+330*cos(a),r.y+255*sin(a))
   boss.cd=.44
   boss.turn=rnd(2)==1 and 1 or -1
  elseif beats[s.wave] and r.timer>=beats[s.wave] then
   formation(r,s,c)
  elseif marks[s.pulse] and r.timer>=marks[s.pulse] then
   s.pulse=s.pulse+1
   local u,v=r.dx,r.dy
   mark(r.x,r.y,1.13,95)
   mark(r.x+193*u,r.y+193*v,1.01,83)
   if r.stage>=2 or save.hard>=1 then
    for j=-1,1,2 do mark(r.x+252*u-142*j*v,r.y+252*v+142*j*u,1.23,67) end
   end
   if r.stage>=3 or save.hard>=1 then
    lane(s,r.x,r.y,math.atan2(v,u),42,1.19)
   end
   sfx("bell",.4,.76)
  end
 end
 r.spawn=r.spawn-dt
 if r.spawn<=0 then
  local rate=(3.1+(r.stage-1)*3.7+r.timer*.064)*(r.boss and .41 or 1)
  r.spawn=r.spawn+1/min(22,rate*(1+.19*save.hard))
  if #r.foes<175 then
   local k=composition(r)
   if rnd()<.35 then
    local a=math.atan2(r.dy,r.dx)+(rnd()-.5)*2.82
    c.spawn(k,c.around(a,674,409))
   else c.spawn(k) end
  end
 end
end

-- A separate rhythm and movement style for each member of the court.
local function circle(c,e,a,count,speed)
 for j=1,count do c.bullet(e,a+tau*j/count,speed,true) end
end
local function petals(r,e,c,angry)
 local count=angry and 10 or 8
 -- Mark the player's position, then leave a broad gap in a surrounding ring.
 mark(r.x,r.y,1.17,81)
 local gap=math.atan2(r.dy,r.dx)+e.turn*1.28
 for j=2,count-2 do
  local b=gap+j*tau/count
  mark(r.x+217*cos(b),r.y+217*sin(b),1.25+.032*j,angry and 69 or 65)
 end
 c.fx("wave",e.x,e.y,.54,red,161)
 sfx("bell",.55,.93)
end
local function rush(e,a)
 e.warn=.78 e.ax=cos(a) e.ay=sin(a)
 sfx("alert",.51,1.13,e.x)
end
local function lattice(r,s,e,angry)
 local a=e.phase*pi*.25
 local u,v=cos(a),sin(a)
 -- First row, then columns. The player can stand in the gaps, or flip a line.
 for j=-1,1 do lane(s,r.x+v*204*j,r.y-u*204*j,a,39,.97) end
 if angry then
  for j=-1,1 do lane(s,r.x+u*204*j,r.y+v*204*j,a+pi*.5,36,1.52) end
 end
 sfx("bell",.62,.81)
end
function P.boss(e,dt,d,dx,dy,c)
 local r=R
 local id=bossId()
 local s=r.pressure
 e.turn=e.turn or 1
 local a=math.atan2(dy,dx)
 local angry=e.hp<e.max*.5
 if angry and not e.enraged then
  e.enraged=true e.cd=min(e.cd,.36)
  e.turn=-e.turn
  c.banner(({"侍卫加速","女王换阵","国王封路"})[id],red,1.16)
  c.fx("wave",e.x,e.y,.53,gold,182) sfx("alert",.5,.9)
 end
 if e.warn then
  e.warn=e.warn-dt
  if e.warn<=0 then e.warn=nil e.charge=.37 sfx("dash",.52,.79,e.x) end
 elseif e.charge then
  e.charge=e.charge-dt
  if e.charge<=0 then
   e.charge=nil e.cd=max(.49,e.cd)
   circle(c,e,a+pi/9,angry and 14 or 9,185)
   sfx("boom",.46,.8,e.x)
  end
 elseif e.petals then
  e.pulse=e.pulse-dt
  if e.pulse<=0 then
   local n=angry and 7 or 6
   circle(c,e,e.origin+e.turn*e.petals*.23,n,angry and 233 or 205)
   e.petals=e.petals-1 e.pulse=.19
   if e.petals==0 then e.petals=nil end
  end
 elseif e.cd<=0 then
  e.phase=e.phase+1
  e.cd=(angry and 1.78 or 2.18)-save.hard*.21
  local step=(e.phase-1)%3
  if id==1 then
   if step==0 then
    rush(e,math.atan2(r.y+r.vy*.29-e.y,r.x+r.vx*.29-e.x))
   elseif step==1 then
    lane(s,r.x,r.y,a+.44*e.turn,52,1.04)
    for j=-2,2 do c.bullet(e,a+j*.25,218) end
    if angry then lane(s,r.x,r.y,a-.75*e.turn,43,1.4) end
   else
    circle(c,e,a,13+3*save.hard,203)
    for j=-1,1 do c.bullet(e,a+j*.2,284) end
    sfx("boom",.47,.8,e.x)
   end
  elseif id==2 then
   if step==0 then petals(r,e,c,angry)
   elseif step==1 then
    e.petals=angry and 5 or 4 e.pulse=.08 e.origin=a
    e.turn=-e.turn sfx("volley",.52,.78,e.x)
   else
    lane(s,r.x,r.y,a,47,1.05)
    for j=-1,1 do mark(r.x+r.vx*.82-r.dy*j*125,r.y+r.vy*.82+r.dx*j*125,1.19,68) end
    circle(c,e,a+.17,12,195)
   end
  elseif step==0 then lattice(r,s,e,angry)
  elseif step==1 then
   rush(e,a)
   for j=-1,1 do c.bullet(e,a+j*.24,230) end
  else
   circle(c,e,a+.135,16+save.hard*4,207)
   mark(r.x+r.vx*.66,r.y+r.vy*.66,1.05,106)
   if angry then
    e.petals=3 e.pulse=.18 e.origin=a+.15
   end
   sfx("boom",.54,.77,e.x)
  end
 end
 if e.warn then return 0,0 end
 if e.charge then return e.ax*1090,e.ay*1090 end
 local v=e.speed*(1-(e.slow>0 and .08*r.lv.ice or 0))*(angry and 1.12 or 1)
 local sideways=0
 if d>435 then v=max(v,354)
 elseif id==2 then
  sideways=e.turn*v*.95 v=v*clamp((d-241)/66,-.76,1)
 elseif id==3 then
  sideways=sin(r.time*2.7)*92
 else sideways=e.turn*65*cos(r.time*2.22) end
 return dx*v-dy*sideways,dy*v+dx*sideways
end

function drawPressure(r)
 local s=r.pressure
 if not s or s.stage~=r.stage then return end
 for _,h in ipairs(s.lanes) do
  g.push()
  g.translate(h.x,h.y) g.rotate(h.a)
  local w=h.w
  if h.done then
   local t=clamp(1+h.t/.27,0,1)
   local color=h.flipped and mint or red
   box(-720,-w,1440,2*w,color,.45*t)
   box(-720,-w*t*.47,1440,w*t*.94,paper,.85*t)
   for j=-9,9 do star(76*j,sin(j*7)*(1-t)*83,13*t,color,t) end
  else
   local t=clamp(1-h.t/h.total,0,1)
   box(-720,-w,1440,2*w,wine,.19+.32*t*t)
   for side=-1,1,2 do
    local y=w*side
    line(-720,y,720,y,3,red,.92)
    line(-720,y*(1-t),720,y*(1-t),1.5,paper,.43+.29*t)
    col(h.t<.21 and paper or red,.74+.22*t)
    for j=0,9 do
     local x=(61+69*j-r.time*86%69)*side
     g.polygon("fill",x+9*side,-11,x+4*side,-11,x-6*side,0,x,0)
     g.polygon("fill",x+9*side,11,x+4*side,11,x-6*side,0,x,0)
    end
   end
   sprite(pips[4],0,0,1.46,0,paper,.86)
  end
  g.pop()
 end
 local p=s.gunner
 if p and p.enemy and not p.enemy.dead then
  local x,y=p.enemy.x,p.enemy.y
  ring(x,y,34,5,ink)
  ring(x,y,34,3,gold)
  for j=1,4 do
   local a=r.time*1.7+j*pi/2
   star(x+34*cos(a),y+34*sin(a),7,gold)
  end
  if p.t<.7 then ring(x,y,34+41*p.t,2,red) end
  box(x-27,y-56,54,16,ink,1,4)
  for j=1,6 do box(x-25+(j-1)*8.5,y-53,7,10,j<=(1-p.t/2.35)*6 and red or gold) end
 elseif p and p.untilTime then
  local alpha=clamp((p.untilTime-r.time)*2,0,1)
  ring(p.x,p.y,26,3,mint,alpha)
  sprite(foes[3],p.x,p.y,1.22,.14*sin(r.time*7),mint,alpha)
  star(p.x,p.y-25,9,mint,alpha)
 end
 for _,e in ipairs(r.foes) do
  if e.aim and not e.dead then
   local x,y=e.x+e.ax*167,e.y+e.ay*167
   line(e.x,e.y,x,y,2.5,red,.77)
   star(e.x+e.ax*22,e.y+e.ay*22,20-29*e.aim,paper,.9)
  end
 end
end
