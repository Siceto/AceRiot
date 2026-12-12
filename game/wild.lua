-- Moving hazards and companions. Their state is local to one act.
local cards={
 {"回旋锯","扔出锯盘，飞回来时再割一次","升级后飞得更快，伤害更高",1,"saw",4},
 {"重拳","一拳打飞面前的敌人","升级后出拳更快，打得更重",1,"glove",4},
 {"雷云","落雷能电到目标周围的敌人","升级后落雷更快，伤害更高",2,"cloud",4},
 {"回声波","声波向外扩散，震伤沿途敌人","升级扩大范围并提高伤害",2,"sonar",4},
 {"地雷花","沿路种花，敌人一踩就炸","升级种得更密，爆炸更强",3,"bloom",4},
 {"藤蔓","长出藤蔓，把小怪拉成一团","升级扩大范围并提高伤害",3,"vine",4},
 {"萤火虫","瞄准最耐打的敌人，射出光束","光束能穿透，升级后射得更快",4,"sniper",4},
 {"卫星","绕着你飞，用激光扫过敌群","升级加快旋转并提高伤害",4,"satellite",4}
}
local combos={
 {25,26,"锯齿拳","每次挥拳，顺手再扔出一把回旋锯",red},
 {26,30,"左右开弓","藤蔓收紧时，补上一记重拳",mint},
 {27,29,"雷花","地雷花炸开时再引来一道连锁闪电",blue},
 {28,32,"双声道","卫星同步发出一圈较小的声波",gold},
 {25,32,"切割卫星","卫星长出锯齿，碰到敌人就能割伤它",orange},
 {29,30,"花圃","藤蔓中心立刻长出一朵地雷花",mint},
 {27,31,"引雷针","萤火虫瞄准的地方还会落下一道连锁闪电",gold},
 {28,31,"音爆","萤火虫瞄准的地方还会扩散出一圈声波",blue},
 {25,17,"火花四溅","回旋锯掉头时点燃地面",orange},
 {26,12,"打飞子弹","拳风扫走打击范围内的红弹",red},
 {27,20,"雷阵雨","雷云每劈出第三道雷前，先泼一颗水球",blue},
 {28,8,"寒潮","声波碰到的小怪冻结半秒",mint},
 {29,11,"采蜜","地雷花炸开时吸回附近宝石",gold},
 {30,21,"拔地而起","藤蔓消失时原地升起龙卷风",mint},
 {31,18,"悬赏猎人","萤火虫优先瞄准赏金目标并必定暴击",gold},
 {32,5,"充电卫星","卫星每扫中六个敌人放出连锁闪电",blue}
}
local first=#recipes
for _,v in ipairs(cards) do upgrades[#upgrades+1]=v end
for _,v in ipairs(combos) do recipes[#recipes+1]=v end

local function live(r,w)
 return mode=="play" and r.stage==w.stage
end
local function sq(a,b) return (a.x-b.x)^2+(a.y-b.y)^2 end
local function valid(e) return e and not e.dead and not e.phased end
local function pick(r,p,rad,strong)
 local near,best=rad^2,nil
 for _,e in ipairs(r.foes) do
  if valid(e) then
   local d=sq(p,e)
   if d<near and (not strong or not best or e.max>best.max) then
    best=e
    if not strong then near=d end
   end
  end
 end
 return best
end
local function add(w,id,x,y,life)
 local t={id=id,x=x,y=y,age=0,life=life}
 w.list[#w.list+1]=t
 return t
end
local function saw(w,x,y,a)
 local p=add(w,25,x,y,1.1)
 p.ax,p.ay=cos(a),sin(a)
 p.hits={}
 sfx("split",.37,.82,x)
end
local function wave(w,x,y,q)
 local p=add(w,28,x,y,.71)
 p.q=q p.hits={}
end
local function plant(w,x,y)
 local p=add(w,29,x,y,5.6)
 p.next=.22
end
local function punch(w,x,y,a)
 local p=add(w,26,x,y,.29)
 p.a=a
end
local function direction(p,e)
 return math.atan2(e.y-p.y,e.x-p.x)
end
local function ray(r,w,p,a,length,width,dmg,cd,crit)
 local api=HeroAPI
 local dx,dy=cos(a),sin(a)
 for _,e in ipairs(r.foes) do
  if valid(e) and (not cd or (p.hits[e] or 0)<=r.time) then
   local u,v=e.x-p.x,e.y-p.y
   local along=u*dx+v*dy
   if along>=-e.rad and along<length+e.rad and abs(u*dy-v*dx)<e.rad+width then
    if cd then
     p.hits[e]=r.time+cd
     w.tags=w.tags+1
     if w.tags%6==0 and r.synergy[first+16] then roomSpell(r,4,e.x,e.y,.91) end
    end
    api.hit(e,dmg,dx*.5,dy*.5,false,crit)
    if not live(r,w) then return end
   end
  end
 end
end
-- Companions keep their own clocks and only reacquire when ready to fire.
local function companions(r,w,dt)
 local u,s,t=r.lv,r.synergy,r.time
 local api=HeroAPI
 if u.satellite>0 then
  local l=u.satellite
  local h=w.sat or {a=0,next=0,hits={}}
  w.sat=h
  h.a=h.a+dt*(1.63+l*.29)
  h.x=r.x+cos(h.a)*95 h.y=r.y+sin(h.a)*95
  h.saw=s[first+5]
  if t>=h.next then
   h.next=t+.038
   for e,d in pairs(h.hits) do if d<=t or e.dead then h.hits[e]=nil end end
   ray(r,w,h,h.a,283,14,20+12*l,.49)
   if not live(r,w) then return end
  end
  if h.saw and t>=(h.cut or 0) then
   h.cut=t+.14
   for _,e in ipairs(r.foes) do
    if valid(e) and sq(e,h)<(e.rad+29)^2 then
     api.hit(e,9+5*l,0,0)
     if not live(r,w) then return end
    end
   end
  end
 end
 if u.cloud>0 then
  local l=u.cloud
  local h=w.cloud or {x=r.x,y=r.y,next=0,n=0}
  w.cloud=h
  if h.splash and t>=h.splash.at then
   roomSpell(r,4,h.splash.x,h.splash.y,.67)
   h.splash=nil
  end
  if t>=h.next then
   h.next=t+.13
   local e=pick(r,r,505)
   if e then
    h.next=t+.82-.095*l h.n=h.n+1 h.target=e h.flash=t+.16
    api.fx("arc",h.x,h.y-73,.2,blue,1.2,e.x,e.y)
    api.fx("wave",e.x,e.y,.24,blue,61)
    sfx("zap",.34,.77,e.x)
    if h.n%3==0 and s[first+11] then
     roomSpell(r,2,e.x,e.y,.73)
     h.splash={x=e.x,y=e.y,at=t+.12}
    end
    for _,q in ipairs(r.foes) do
     if valid(q) and sq(e,q)<(q.rad+58)^2 then
      api.hit(q,19+9*l,0,0)
      if not live(r,w) then return end
     end
    end
   end
  end
  local p=valid(h.target) and h.target or r
  h.x=mix(h.x,p.x,dt*6) h.y=mix(h.y,p.y,dt*6)
 end
 if u.sniper>0 then
  local l=u.sniper
  local h=w.fly or {x=r.x,y=r.y,next=0}
  w.fly=h
  h.x=r.x+56*cos(t*1.37) h.y=r.y-43+sin(t*3.72)*17
  if t>=h.next then
   local locked=h.target
   local mark=s[first+15] and valid(r.mark) and sq(r,r.mark)<720^2 and r.mark
   local e=mark or (valid(locked) and sq(r,locked)<795^2 and locked) or pick(r,r,636,true)
   if locked and e then
    local a=direction(h,e)
    h.target=nil h.next=t+2.05-.235*l
    api.fx("ray",h.x,h.y,.22,gold,1.12,h.x+cos(a)*914,h.y+sin(a)*914)
    api.burst(e.x,e.y,gold,7,185) api.shake(4)
    sfx("ray",.51,1.33,h.x)
    if s[first+7] then roomSpell(r,4,e.x,e.y,1) end
    if s[first+8] then wave(w,e.x,e.y,.68) end
    ray(r,w,h,a,914,14,86+37*l,nil,s[first+15] and r.mark==e)
   else
    h.target=e
    h.next=t+(h.target and .32 or .14)
   end
  end
 end
end

local function deploy(r,w)
 local u,s,t=r.lv,r.synergy,r.time
 if u.saw>0 and t>=w.saw then
  local e=pick(r,r,433)
  w.saw=t+(e and 1.97-.19*u.saw or .12)
  if e then saw(w,r.x,r.y,direction(r,e)) end
 end
 if u.glove>0 and t>=w.glove then
  local e=pick(r,r,163)
  w.glove=t+(e and 1.18-.13*u.glove or .085)
  if e then
   local a=direction(r,e)
   local d=min(112,sqrt(sq(r,e)))
   punch(w,r.x+d*cos(a),r.y+d*sin(a),a)
  end
 end
 if u.sonar>0 and t>=w.sonar then
  local e=pick(r,r,480)
  w.sonar=t+(e and 2.78 or .23)
  if e then
   wave(w,r.x,r.y,1)
   if s[first+4] and w.sat then wave(w,w.sat.x,w.sat.y,.74) end
   sfx("echo",.44,.77)
  end
 end
 if u.bloom>0 then
  if not w.planted then w.planted=true plant(w,r.x,r.y) end
  w.distance=w.distance+min(28,dist(r.x-w.x,r.y-w.y))
  w.x,w.y=r.x,r.y
  local space=267-29*u.bloom
  if w.distance>=space then
   w.distance=w.distance-space plant(w,r.x,r.y)
   sfx("tick",.23,.89)
  end
 end
 if u.vine>0 and t>=w.vine then
  local e=pick(r,r,382)
  w.vine=t+(e and 3.55 or .15)
  if e then
   local p=add(w,30,e.x,e.y,1.05)
   p.rad=119+21*u.vine p.next=0
   if s[first+6] then plant(w,p.x,p.y) end
   sfx("warp",.38,.82,e.x)
  end
 end
end
local function tick(r,w,p,dt)
 local api,u,s,t=HeroAPI,r.lv,r.synergy,r.time
 p.age=p.age+dt
 local progress=min(1,p.age/p.life)
 if p.id==25 then
  local l=u.saw
  local speed=746+81*l
  if not p.back and p.age*speed>384 then
   p.back=true
   if s[first+9] then roomSpell(r,1,p.x,p.y,.92) end
  end
  if p.back then
   if sq(r,p)<19^2 then return true end
   p.ax,p.ay=dir(r.x-p.x,r.y-p.y)
   speed=speed*1.44
  end
  p.x=p.x+p.ax*speed*dt p.y=p.y+p.ay*speed*dt
  for _,e in ipairs(r.foes) do
   if valid(e) and (p.hits[e] or 0)<=t and sq(e,p)<(e.rad+31)^2 then
    p.hits[e]=t+.094
    api.hit(e,16+8*l,p.ax*.63,p.ay*.63)
    if not live(r,w) then return true end
   end
  end
 elseif p.id==26 then
  if not p.struck and p.age>.081 then
   p.struck=true
   local dx,dy=cos(p.a),sin(p.a)
   if s[first+1] then saw(w,p.x,p.y,p.a) end
   api.fx("wave",p.x,p.y,.24,orange,102)
   api.burst(p.x,p.y,gold,9,208)
   api.shake(4) sfx("slam",.45,1.21,p.x)
   if s[first+10] then
    for j=#r.bullets,1,-1 do
     if sq(r.bullets[j],p)<148^2 then table.remove(r.bullets,j) end
    end
   end
   for _,e in ipairs(r.foes) do
    if valid(e) and sq(e,p)<(e.rad+102)^2 then
     api.hit(e,34+15*u.glove,dx*3.5,dy*3.5)
     if not live(r,w) then return true end
    end
   end
  end
 elseif p.id==28 then
  local l=u.sonar
  p.rad=progress*(270+39*l)*p.q
  for _,e in ipairs(r.foes) do
   if valid(e) and not p.hits[e] and abs(sqrt(sq(p,e))-p.rad)<e.rad+15 then
    p.hits[e]=true
    if s[first+12] and e.kind~=6 then e.frost=max(e.frost or 0,.5) end
    api.hit(e,(21+11*l)*p.q,dir(e.x-p.x,e.y-p.y))
    if not live(r,w) then return true end
   end
  end
 elseif p.id==29 then
  if p.age>=p.next then
   p.next=p.age+.081
   if pick(r,p,67) then
    if s[first+3] then roomSpell(r,4,p.x,p.y,.82) end
    if s[first+13] then
     for _,v in ipairs(r.gems) do if sq(v,p)<378^2 then v.f=true end end
    end
    api.burst(p.x,p.y,mint,9,175)
    api.explode(p.x,p.y,111,28+16*u.bloom,mint,false,true)
    return true
   end
  end
 elseif p.id==30 then
  local damage=p.age>=p.next
  if damage then p.next=p.next+.3 end
  local k=1-math.exp(-dt*3.5)
  for _,e in ipairs(r.foes) do
   if valid(e) and sq(e,p)<(e.rad+p.rad)^2 then
    if e.kind~=6 then
     e.x=mix(e.x,p.x,k) e.y=mix(e.y,p.y,k)
    end
    if damage then
     api.hit(e,6+4*u.vine,0,0)
     if not live(r,w) then return true end
    end
   end
  end
  if progress==1 then
   if s[first+2] then punch(w,p.x,p.y,direction(r,p)) end
   if s[first+14] then roomSpell(r,6,p.x,p.y,1) end
  end
 end
 return progress==1
end
function wildStep(r,dt)
 local w=r.wild
 if not w or w.stage~=r.stage then
  w={stage=r.stage,list={},saw=0,glove=0,sonar=0,vine=0,tags=0,distance=0,x=r.x,y=r.y}
  r.wild=w
 end
 if not live(r,w) then return end
 companions(r,w,dt)
 if not live(r,w) then return end
 deploy(r,w)
 for j=#w.list,1,-1 do
  local done=tick(r,w,w.list[j],dt)
  if not live(r,w) then return end
  if done then table.remove(w.list,j) end
 end
end

-- Shared miniatures for the upgrade screen and the actual weapons.
local ice="9cfdff"
local lime="d0fa61"
local plum="7649c7"
local function disk(t)
 g.rotate(-t*10)
 circ(0,0,36,ink)
 for k=1,10 do
  g.rotate(tau/10)
  poly(k%2==0 and white or dim,-13,-30,12,-30,15,-41)
  poly(orange,-5,-31,10,-31,12,-38)
 end
 circ(0,0,30,dim) ring(0,0,29,4,paper)
 circ(0,0,22,wine) circ(0,0,17,red)
 for i=1,4 do g.rotate(pi/2) box(-2,-27,4,11,ink) end
 circ(0,0,10,ink) circ(0,0,6,gold)
end
local function glove()
 box(-43,-19,28,40,ink,1,6)
 box(-39,-16,21,34,orange,1,5)
 box(-35,-15,7,32,gold)
 box(-25,-36,66,67,ink,1,22)
 box(-22,-33,59,60,wine,1,20)
 box(-20,-31,55,48,red,1,17)
 box(-10,-23,25,7,"ffb59e",1,4)
 box(-24,3,33,33,ink,1,13)
 box(-21,6,27,26,wine,1,11)
 box(-20,6,24,19,red,1,9)
 star(24,-17,10,white)
end
local function cloud()
 poly(orange,-12,3,15,3,1,21,-21,21)
 poly(gold,-4,13,16,13,-10,43)
 circ(-23,0,18,ink) circ(24,0,18,ink) circ(0,-11,25,ink)
 box(-26,0,53,18,ink)
 circ(-23,-2,15,blue) circ(23,-2,15,blue) circ(0,-12,22,blue)
 box(-25,-3,48,16,blue)
 circ(-7,-20,10,ice) circ(-20,-13,6,ice)
 box(-11,-5,5,11,ink) box(6,-5,5,11,ink)
end
local function flower(t)
 g.rotate(.22*sin(t*3))
 for n=1,6 do
  g.rotate(tau/6)
  circ(0,-28,15,ink) circ(0,-28,12,mint)
  circ(0,-33,6,lime)
 end
 circ(0,0,23,ink) circ(0,0,19,orange)
 circ(0,-3,16,gold) box(-8,-6,5,11,ink) box(3,-6,5,11,ink)
end
local function leaves(t)
 for i=1,3 do
  g.rotate(tau/3)
  local x,y=0,0
  for n=1,5 do
   local a=.26*n+.14*sin(t*3)
   local u,v=cos(a)*8*n,sin(a)*8*n
   line(x,y,u,v,10,teal) line(x,y,u,v,5,mint)
   x,y=u,v
  end
  poly(lime,16,17,37,15,31,26,17,24)
 end
 circ(0,0,11,mint) star(0,0,9,white)
end
local function firefly(t)
 for k=-1,1,2 do
  g.push() g.rotate(k*(.81+.24*sin(t*19)))
  box(-10,-41,20,42,blue,1,10)
  box(-7,-38,14,32,ice,1,7)
  g.pop()
 end
 circ(0,17,25,gold,.25) circ(0,17,19,ink)
 circ(0,18,15,gold) star(0,20,12,white)
 circ(0,-6,20,ink) circ(0,-8,16,plum)
 box(-14,-13,28,12,ink,1,6)
 box(-10,-10,17,5,lime)
end
local function satellite(t)
 box(-6,-32,12,64,dim)
 for i=-1,1,2 do
  local y=i*31
  box(-22,y-12,44,24,ink,1,4)
  box(-19,y-9,38,18,blue)
  for j=-1,1 do line(j*10,y-9,j*10,y+9,2,ice) end
  line(-19,y,19,y,2,ice)
 end
 box(-19,-19,38,38,ink,1,6)
 box(-16,-16,32,32,gold,1,3)
 box(-11,-11,33,22,orange)
 circ(19,0,14,ink) circ(19,0,10,lilac)
 star(23,0,8+3*sin(t*9),white)
end
function wildIcon(i)
 g.push()
 local t=T or 0
 if i==25 then disk(t*.4)
 elseif i==26 then g.rotate(-.38) g.scale(.88) glove()
 elseif i==27 then cloud()
 elseif i==28 then
  for n=1,3 do ring(0,0,9+(11*n+t*27)%32,4,n==1 and blue or ice,.87) end
  circ(0,0,10,blue) star(0,0,8,white)
 elseif i==29 then flower(t)
 elseif i==30 then leaves(t)
 elseif i==31 then firefly(t)
 elseif i==32 then g.rotate(-.53) g.scale(.91) satellite(t) end
 g.pop()
end

function wildGround(r)
 local w=r.wild
 if not w or w.stage~=r.stage then return end
 local t=r.time
 for _,p in ipairs(w.list) do
  local age=p.age/p.life
  if p.id==28 and p.rad then
   local k=1-age^3
   ring(p.x,p.y,p.rad,12,blue,.29*k)
   ring(p.x,p.y,p.rad,3,ice,.88*k)
   if p.rad>15 then ring(p.x,p.y,p.rad-14,2,blue,.61*k) end
  elseif p.id==29 then
   local f=min(1,p.age*6,(p.life-p.age)*6)
   ring(p.x,p.y,32+3*sin(t*5),2,mint,.42*f)
   g.push() g.translate(p.x,p.y) g.scale(.47*f) flower(t) g.pop()
  elseif p.id==30 then
   local size=p.rad*min(1,p.age*8,(p.life-p.age)*7)
   circ(p.x,p.y,size,teal,.16) ring(p.x,p.y,size,2,mint,.51)
   g.push() g.translate(p.x,p.y) g.rotate(t*.5)
   for i=1,7 do
    g.rotate(tau/7)
    local y=sin(t*8+i)*size*.13
    line(0,0,size*.49,y,5,teal,.88)
    line(size*.49,y,size*.94,0,3,mint,.84)
    if size>34 then poly(lime,size*.63,y*.6,size*.65,y*.6-12,size*.73,y*.5) end
   end
   g.scale(.64) leaves(t) g.pop()
  end
 end
 local h=w.sat
 if h then
  local x,y=h.x+283*cos(h.a),h.y+283*sin(h.a)
  line(h.x,h.y,x,y,12,orange,.22) line(h.x,h.y,x,y,3,gold,.84)
  star(x,y,7,white)
 end
 h=w.fly
 if h and valid(h.target) then
  local e=h.target
  local d=e.rad+8+45*max(0,h.next-t)
  line(h.x,h.y,e.x,e.y,2,gold,.52)
  ring(e.x,e.y,d,2,gold)
  for k=1,4 do
   local x,y=cos(k*pi/2),sin(k*pi/2)
   line(e.x+x*(d-5),e.y+y*(d-5),e.x+x*(d+7),e.y+y*(d+7),3,paper)
  end
 end
end
function wildDraw(r)
 local w=r.wild
 if not w or w.stage~=r.stage then return end
 local t=r.time
 for _,p in ipairs(w.list) do
  if p.id==25 then
   line(p.x,p.y,p.x-p.ax*72,p.y-p.ay*72,14,orange,.31)
   g.push() g.translate(p.x,p.y) g.scale(.68) disk(t) g.pop()
  elseif p.id==26 then
   local k=min(1,p.age/.081,(p.life-p.age)/.21)
   g.push() g.translate(p.x,p.y) g.rotate(p.a)
   g.translate(51*(k-1),0)
   for n=-1,1 do line(-88,n*17,-23,n*17,4,orange,.61*k) end
   g.scale(k*.95) glove() g.pop()
  end
 end
 local h=w.sat
 if h then
  g.push() g.translate(h.x,h.y)
  if h.saw then g.push() g.scale(.65) disk(t) g.pop() end
  g.rotate(h.a) g.scale(.4) satellite(t) g.pop()
 end
 h=w.cloud
 if h then
  g.push() g.translate(h.x,h.y-73+3*sin(t*6))
  g.scale(.56)
  if h.flash and h.flash>t then circ(0,0,49,ice,.52) end
  cloud() g.pop()
 end
 h=w.fly
 if h then
  g.push() g.translate(h.x,h.y) g.scale(.42) firefly(t) g.pop()
 end
end
