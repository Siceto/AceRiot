-- Hero powers use simulation time and run-local state; they never consume a draft slot.
local ice="7ff4ff"
local coral="ff7861"
local violet="d6aeff"
decks={
 {"红心戏法师","多发一张牌  ·  E 影子重演",red,1,"重演","每轮多发一张牌，出牌蓄力。","分身重演近 3 秒走位和出牌。"},
 {"黑桃风暴","移动蓄电  ·  E 接通电网",blue,2,"电网","自带闪电，移速 +10%，冲刺留电桩。","连通自己与电桩，沿线持续放电。"},
 {"梅花守卫","近身蓄力  ·  E 反弹护罩",mint,3,"反弹","生命 +30，自带筹码，近敌加快蓄力。","撑开反弹护罩，结束时震退敌人。"},
 {"方块矿工","移动埋雷  ·  E 连环引爆",gold,4,"起爆","走动和冲刺埋雷，最多留 5 枚。","沿路引爆，雷越多，爆炸范围越大。"},
 {"白兔钟表匠","冲刺更快冷却  ·  E 回到过去",violet,2,"回溯","冲刺快 18% 并发射冰片，击破蓄力。","退回 3 秒前，补回最多 22 血并冻敌。"},
 {"双面狐狸","红牌散射  ·  E 切换蓝牌",coral,1,"变色","红牌散射蓄热，蓝牌增伤并穿透。","切蓝发射牌雨，热量用完转回红牌。"}
}

local function pushPoint(r,h)
 local q=h.history
 q[#q+1]={t=r.time,x=r.x,y=r.y,hp=r.hp}
 if #q>63 or (#q>1 and q[2].t<=r.time-3) then table.remove(q,1) end
end
function heroStart(r)
 local id=save.deck
 local h={id=id,charge=({.52,.44,.52,0,.54,0})[id],lock=0,span=0,
          path=0,x=r.x,y=r.y,tick=0,next=0,history={},nodes={},mines={},heatTime=-1}
 r.hero=h
 if id==1 or id==5 then pushPoint(r,h) end
end
function heroStats(r)
 if save.deck==5 then r.cool=r.cool*.82 end
end
local function charge(h,q)
 h.charge=clamp(h.charge+q,0,1)
end
function heroKill(r,e)
 local h=r.hero
 if not h or h.span>0 then return end
 if h.id==5 then charge(h,.0016)
 elseif h.id==3 and (r.x-e.x)^2+(r.y-e.y)^2<148^2 then charge(h,.012) end
end
local function flip(r,h)
 h.blue=not h.blue h.lock=1
 if not h.blue then h.charge=0 end
 local c=h.blue and ice or coral
 HeroAPI.fx("wave",r.x,r.y,.28,c,114)
 HeroAPI.burst(r.x,r.y,c,11,139)
end
function heroShot(r,c)
 local h=r.hero
 if not h or not c then return end
 if h.id==1 then
  local p=h.history[#h.history]
  p.shots=p.shots or {}
  if #p.shots<22 then p.shots[#p.shots+1]={a=c.a,n=c.n,d=c.dmg} end
  if h.span<=0 and h.heatTime<r.time then
   charge(h,.028) h.heatTime=r.time+.019
  end
 elseif h.id==6 then
  local first=h.heatTime<r.time
  if first then h.heatTime=r.time+.019 end
  if h.blue then
   c.c=ice c.n=c.n+2 c.dmg=c.dmg*1.85+6
   if first then charge(h,-.084) end
  else
   c.c=coral
   if first then
    for sign=-1,1,2 do
     HeroAPI.projectile(r.x,r.y,c.a+sign*(.24+.14*h.charge),c.dmg*.68,coral,true)
    end
    charge(h,.061)
   end
  end
 end
end

local function mine(r,h)
 local m=h.mines
 local last=m[#m]
 if last and (last.x-r.x)^2+(last.y-r.y)^2<64^2 then return end
 if #m==5 then
  local old=table.remove(m,1)
  HeroAPI.explode(old.x,old.y,84,21+4*r.stage,gold,false,true)
 end
 m[#m+1]={x=r.x,y=r.y,start=r.time}
 h.path=0
 HeroAPI.fx("wave",r.x,r.y,.23,gold,35)
 sfx("tick",.26,1+.04*#m)
end
function heroDash(r)
 local h=r.hero
 if not h then return end
 if h.id==2 then
  h.nodes={{x=r.x,y=r.y},{x=r.x+r.ax*180,y=r.y+r.ay*180}}
  charge(h,.07)
  HeroAPI.fx("arc",r.x,r.y,.18,blue,.6,h.nodes[2].x,h.nodes[2].y)
 elseif h.id==5 then
  local v=HeroAPI.closest(r.x,r.y,620)
  if v then
   HeroAPI.projectile(r.x,r.y,math.atan2(v.y-r.y,v.x-r.x),52+9*r.stage,ice,true,true,v)
   HeroAPI.fx("wave",r.x,r.y,.35,ice,79)
  end
 elseif h.id==4 then
  mine(r,h)
 end
end
local function isReady(h)
 if h.lock>0 or h.span>0 then return false end
 if h.id==4 then return #h.mines>0 and not h.chain end
 if h.id==6 then return h.blue or h.charge>=.25 end
 return h.charge>=1
end
function heroMeter(r)
 local h=r.hero
 if not h then return 0,"",paper,false end
 local d=decks[h.id]
 local n,c,b=h.charge,d[3],d[5]
 local ok=isReady(h)
 if h.id==4 then
  local text=h.chain and "引爆中" or "起爆 "..#h.mines.."/5"
  if h.lock>0 and not h.chain then text=string.format("起爆 %.1fs",h.lock) end
  return #h.mines/5,text,c,ok
 elseif h.id==6 then
  b=h.blue and "转红" or "转蓝"
  c=h.blue and ice or coral
 elseif h.span>0 then
  return h.span/h.duration,b..string.format(" %.1fs",h.span),c,false
 end
 return n,b.." "..(ok and h.id~=6 and "就绪" or floor(n*100).."%"),c,ok
end
local function cast(h,duration)
 h.span=duration h.duration=duration h.tick=0
end
local function echo(r,h)
 h.copy={} h.index=1
 -- Only the last sample is still mutable when a key is pressed.
 for j,p in ipairs(h.history) do h.copy[j]=p end
 pushPoint(r,h)
 local p=h.copy[1]
 h.cx,h.cy=p.x,p.y
 h.origin=r.time-p.t
 cast(h,max(.1,h.origin))
 HeroAPI.fx("wave",p.x,p.y,.31,red,89)
end
local function rewind(r,h)
 local p=h.history[1]
 local x,y=r.x,r.y
 h.cx,h.cy=x,y
 r.x,r.y=p.x,p.y
 r.dash=0 r.vx,r.vy=0,0 r.inv=max(.62,r.inv)
 if r.hp<p.hp then HeroAPI.heal(min(22,p.hp-r.hp)) sfx("heal",.36) end
 for k=1,#h.history,6 do
  local pt=h.history[k]
  HeroAPI.fx("ghost",pt.x,pt.y,.39,lilac,0)
 end
 h.history={} pushPoint(r,h)
 cast(h,1.9)
 HeroAPI.explode(x,y,167,39+8*r.stage,lilac,false)
 HeroAPI.fx("wave",r.x,r.y,.34,ice,72)
end
function heroUse()
 local r=R
 if not r or mode~="play" or r.royal>0 then return end
 local h=r.hero
 if not h or not isReady(h) then return end
 if r.freeze>0 then h.buffered=true return end
 sfx("skill",.65)
 if h.id~=6 then h.charge=0 end
 if h.id==1 then echo(r,h)
 elseif h.id==2 then
  if #h.nodes==0 then
   local vx,vy=r.dx*120,r.dy*120
   h.nodes={{x=r.x-vy,y=r.y+vx},{x=r.x+vy,y=r.y-vx}}
  end
  cast(h,2.8)
  HeroAPI.fx("wave",r.x,r.y,.31,ice,136)
 elseif h.id==3 then
  cast(h,2.6) h.reflected=0
  r.inv=max(r.inv,.28)
  HeroAPI.fx("wave",r.x,r.y,.33,mint,143)
 elseif h.id==4 then
  h.chain=h.mines h.mines={} h.tick=0 h.count=#h.chain h.lock=2.65
 elseif h.id==5 then rewind(r,h)
 else
  flip(r,h)
  if h.blue then
   local count=4+floor(h.charge*10)
   for i=1,count do HeroAPI.projectile(r.x,r.y,r.theta+tau*i/count,22+2*r.stage,ice) end
  end
 end
end
local function echoStep(r,h)
 if not h.copy then return end
 local t=r.time-h.origin
 while h.copy[h.index] and h.copy[h.index].t<=t do
  local p=h.copy[h.index]
  h.index=h.index+1
  h.cx,h.cy=p.x,p.y
  if p.shots then
   local e=HeroAPI.closest(p.x,p.y,660)
   local shift=e and math.atan2(e.y-p.y,e.x-p.x)-p.shots[1].a or 0
   for _,s in ipairs(p.shots) do
    HeroAPI.projectile(p.x,p.y,s.a+shift,s.d*.74,red)
   end
   sfx("throw",.21,1.17,p.x)
  end
 end
 local a,b=h.copy[h.index-1],h.copy[h.index]
 if a and b and b.t>a.t then
  local k=clamp((t-a.t)/(b.t-a.t),0,1)
  h.cx,h.cy=mix(a.x,b.x,k),mix(a.y,b.y,k)
 end
 if h.span==0 then
  HeroAPI.burst(h.cx,h.cy,red,14,184)
  h.copy=nil
 end
end
local function nearLine(e,a,b)
 local dx,dy=b.x-a.x,b.y-a.y
 local t=clamp(((e.x-a.x)*dx+(e.y-a.y)*dy)/max(1,dx*dx+dy*dy),0,1)
 return (e.x-a.x-t*dx)^2+(e.y-a.y-t*dy)^2<(e.rad+43)^2
end
local function discharge(r,h)
 local a,b=h.nodes[1],h.nodes[2]
 HeroAPI.fx("arc",a.x,a.y,.18,ice,.77,b.x,b.y)
 HeroAPI.fx("arc",a.x,a.y,.18,blue,.77,r.x,r.y)
 HeroAPI.fx("arc",b.x,b.y,.18,blue,.77,r.x,r.y)
 local active=false
 for _,e in ipairs(r.foes) do
  if not e.dead and not e.phased and (nearLine(e,r,a) or nearLine(e,r,b) or nearLine(e,a,b)) then
   active=true
   HeroAPI.hit(e,14+r.stage*3+r.lv.bolt*3,0,0)
   if mode~="play" then return end
  end
 end
 if active then sfx("zap",.33,1.25) end
end
local function reflect(r,h)
 local radius=100+min(r.lv.orbit,4)*8
 for i=#r.bullets,1,-1 do
  local p=r.bullets[i]
  if (p.x-r.x)^2+(p.y-r.y)^2<radius*radius then
   r.bullets[i]=r.bullets[#r.bullets] r.bullets[#r.bullets]=nil
   if h.reflected<15 then
    local a=math.atan2(-p.vy,-p.vx)
    HeroAPI.projectile(p.x,p.y,a,24+4*r.stage,mint,true,true)
    h.reflected=h.reflected+1
   end
   HeroAPI.fx("wave",p.x,p.y,.21,mint,31)
   sfx("mirror",.32,1.09,p.x)
  end
 end
 if h.tick<=0 then
  h.tick=.27
  for _,e in ipairs(r.foes) do
   if not e.dead and not e.phased and (e.x-r.x)^2+(e.y-r.y)^2<(radius+e.rad)^2 then
    local dx,dy=dir(e.x-r.x,e.y-r.y)
    HeroAPI.hit(e,10+2*r.lv.orbit,dx*2.8,dy*2.8)
    if mode~="play" then return end
   end
  end
 end
 if h.span==0 then
  HeroAPI.explode(r.x,r.y,174,49+3*h.reflected,mint,true)
 end
end
function heroStep(r,dt)
 local h=r.hero
 if not h then return end
 if h.buffered then
  h.buffered=nil heroUse()
  if mode~="play" then return end
 end
 local l=dist(r.x-h.x,r.y-h.y)
 h.x,h.y=r.x,r.y
 h.lock=max(0,h.lock-dt) h.tick=h.tick-dt
 local active=h.span>0
 if active then h.span=max(0,h.span-dt) end
 if h.id==1 or h.id==5 then
  if r.time-h.history[#h.history].t>=.05 then pushPoint(r,h) end
 end
 if h.id==1 then
  if active then echoStep(r,h) else charge(h,.029*dt) end
 elseif h.id==2 then
  if active then
   if h.tick<=0 then h.tick=.37 discharge(r,h) end
   if h.span==0 then h.nodes={} end
  else
   charge(h,.017*dt+min(32,l)/2950)
   local a=h.nodes[1]
   if a and (a.x-r.x)^2+(a.y-r.y)^2>700^2 then h.nodes={} end
  end
 elseif h.id==3 then
  if active then reflect(r,h)
  elseif h.charge<1 then
   charge(h,dt*(HeroAPI.closest(r.x,r.y,165) and .119 or .062))
  end
 elseif h.id==4 then
  h.path=h.path+min(32,l)
  if h.path>=246 then mine(r,h) end
  if h.chain and h.tick<=0 then
   local p=table.remove(h.chain,1)
   local q=h.chain[1] or r
   h.tick=.083
   HeroAPI.fx("ray",p.x,p.y,.147,gold,.55,q.x,q.y)
   HeroAPI.explode(p.x,p.y,91+6*h.count+min(30,6*r.lv.bomb),35+4*r.stage+2*h.count,orange,false,true)
   if #h.chain==0 then h.chain=nil end
  end
 elseif h.id==5 then
  if active and h.tick<=0 then
   h.tick=.145
   for _,e in ipairs(r.foes) do
    if not e.dead and e.kind~=6 and (e.x-h.cx)^2+(e.y-h.cy)^2<167^2 then
     e.frost=max(e.frost or 0,.29)
    end
   end
  elseif not active then charge(h,.068*dt) end
 elseif h.id==6 and h.blue and h.charge<=0 then flip(r,h) end
end

local function beam(a,b,c,f)
 line(a.x,a.y,b.x,b.y,5,c,f*.2) line(a.x,a.y,b.x,b.y,1.5,c,f*.69)
end
local function rowOfMines(h,q,lit)
 for i,p in ipairs(q) do
  local x,y=p.x,p.y
  local k=min(1,(R.time-p.start)*5)
  local a=lit and 1 or .52+.33*sin(T*7+i)
  if i>1 then beam(q[i-1],p,gold,.43) end
  if lit then ring(x,y,94+h.count*8,2,gold,.41) end
  shine(x,y,49,orange,.25+a*.5)
  circ(x,y,16*k,ink)
  sprite(chips[4],x,y,.88*k,T*.8)
  circ(x,y-1,8*k,ink)
  sprite(pips[4],x,y-1,.83*k,0,lit and white or orange)
  star(x+8,y-12,k*(3+4*a),gold)
 end
end
local function dial(x,y,s,k,c,a)
 ring(x,y,s,2.25,c,.8*a)
 ring(x,y,s-5,1,c,.3*a)
 for i=1,12 do
  local j=i*tau/12
  local dx,dy=cos(j),sin(j)
  local l=(i%3==0 and .76 or .85)*s
  line(x+l*dx,y+l*dy,x+(s-3)*dx,y+(s-3)*dy,i%3==0 and 2 or 1,c,.8*a)
 end
 local j=k*tau-pi*.5
 line(x,y,x+.69*s*cos(j),y+.69*s*sin(j),2,paper,a)
 line(x,y,x+.41*s*cos(j*.27),y+.41*s*sin(j*.27),3,c,a)
 circ(x,y,3,gold,a)
end
function heroField(r)
 local h=r.hero
 if not h then return end
 local x,y,t=r.x,r.y,r.time
 if h.id==1 then
  if h.copy then
   local x0,y0=h.cx,h.cy
   local f=min(1,h.span*5)
   for i=max(1,h.index-8),h.index-1 do
    local p=h.copy[i]
    if p then
     local a=1-(h.index-i)/9
     sprite(pips[1],p.x,p.y+9,.35+a*.6,i*.48,red,f*a*.69)
    end
   end
   shine(x0,y0,73,red,.49*f)
   ring(x0,y0,33+2*sin(t*12),1.5,red,.74*f)
   sprite(cats[1],x0,y0-3,2.3,.11,red,.81*f)
   star(x0+18,y0-19,8,paper,f)
  end
 elseif h.id==2 and h.nodes[1] then
  local a,b=h.nodes[1],h.nodes[2]
  local live=h.span>0
  local k=live and 1 or .38
  beam(a,b,ice,k)
  if live then beam(a,r,ice,k) beam(r,b,ice,k) end
  for j,p in ipairs(h.nodes) do
   local u,v=p.x,p.y
   local y0=v+sin(6*t+j)*3
   shine(u,y0,52,blue,k)
   ring(u,v,14,2,blue,k)
   ring(u,v,18,1,ice,k*.72)
   box(u-3,y0-14,6,16,ink) box(u-1,y0-12,2,15,ice,k)
   sprite(pips[2],u,y0-13,1.3,0,ink)
   sprite(pips[2],u,y0-13,1,0,live and white or blue)
   if live then star(u+6,y0-19,6+2*sin(t*18),ice) end
  end
 elseif h.id==3 and h.span>0 then
  local radius=(100+min(r.lv.orbit,4)*8)*min(1,(h.duration-h.span)*9)
  circ(x,y,radius,mint,.09)
  for i=0,11 do
   local a=i*pi/6+t*.9
   local b=a+.45
   local x1,y1=x+radius*cos(a),y+radius*sin(a)
   local x2,y2=x+radius*cos(b),y+radius*sin(b)
   line(x1,y1,x2,y2,9,mint,.17)
   line(x1,y1,x2,y2,2.6,mint,.78)
   star(x1,y1,4+2*sin(i+t*8),paper)
  end
  ring(x,y,radius*.9,1,mint,.52)
 elseif h.id==4 then
  if h.chain then rowOfMines(h,h.chain,true) end
  rowOfMines(h,h.mines,false)
 elseif h.id==5 then
  if h.span>0 then
   local k=h.span/h.duration
   circ(h.cx,h.cy,167,blue,.053)
   dial(h.cx,h.cy,167,k*2,ice,min(k*3,1)*.72)
  end
  if h.charge>.68 then
   local p=h.history[1]
   local f=clamp((h.charge-.68)/.32,0,1)
   for j=2,#h.history,3 do
    local q=h.history[j]
    circ(q.x,q.y,1.7,lilac,.11+.41*f)
   end
   shine(p.x,p.y,66,lilac,.29*f)
   dial(p.x,p.y,30,-t*.4,lilac,.18+.75*f)
   if p.hp>r.hp then sprite(pips[1],p.x,p.y-35,1,0,red,f) end
  end
 elseif h.id==6 then
  local c=h.blue and ice or coral
  for j=0,7 do
   local a=pi*.5+tau*j/8+t*.42
   local d=38+3*sin(4*t+.77*j)
   if j<math.ceil(h.charge*8) then
    sprite(pips[4],x+d*cos(a),y+d*sin(a),.58,a,c)
   end
  end
  shine(x,y,68,c,.22)
 end
end

-- Hand-placed pixel silhouettes for the playfield, separately drawn card portraits.
local figures={
 [2]={
 "..............kkkk.....",
 "............kkwwck.....",
 "..........kkbciokk.....",
 ".........kbcbbik.......",
 ".......kkcbbbiik.......",
 "......kcbbbiiccck......",
 ".....kkiccgggccikkk....",
 "...kkbbbbiiiiibbbcck...",
 ".kkcbbbbiiiiiiikkkk....",
 ".kkkkkkkkkkkkkkkkk.....",
 "....kkccckkkccckk......",
 ".cikkkcwckkkcwckkkic...",
 "....kkkckkpkknkk.......",
 "....kkikkwwwkibkk......",
 ".....kkccbbgcccckk.c...",
 "...kkikbgcwggbiikkwkc..",
 "...kbbiiggggibik.cwk...",
 "....kbibggigbiik..c....",
 "...kbbikgkiibiibk......",
 "..kcbiiigkibbiibck.....",
 ".kccbbiiikiiibbccck....",
 ".kkkkkkkkkkkkkkkkkk....",
 "......kkk....kkk......."},
 [3]={
 ".......kkk..kkk........",
 "......kwwckkccik.......",
 "......kccccccbbk.......",
 "...kkkkggggggggkkkk....",
 "...kwcggggcgggggcwk....",
 "....kbbbbcwcbbbbbk.....",
 "...kwwbbbcccbbbbbbk....",
 "...kwsggggggggggssk....",
 "..kwwkkkkkkkkkkkkssk...",
 "..ksskcwckkkkcwcksbk...",
 "..ksbkkckkkkkkckksbk...",
 "..ksbsskkkgkkksssbsk...",
 "..kbsksskkgkkssskbbk...",
 ".kkkkbsggggggsgggkkkk..",
 "kswwskbsssgsskgcccgggk.",
 "ksbbskccgcwckgcbwbcigk.",
 ".kkkksbbgggskgcwwwcigk.",
 "..kbsbbbsgbbkgccwcibgk.",
 "..kkkbbssgbbkbgcccigk..",
 "...kcgggbgggkkbgccgk...",
 "..kcckkkkkkkkkkbggk....",
 "..kkksbbk...ksbkkk.....",
 ".....kkk.....kkk......."},
 [4]={
 ".........kkkkk.........",
 "......kkkgwwwgkkk......",
 ".....kgggwgggwpggk.....",
 "...kkgggkwgggwkgggkk...",
 "..kkggggkwwwwwkggggkk..",
 "..kppppppkkkkkppppppk..",
 "..kgggggggggggggggggk..",
 ".kbskkkkkkkkkkkkkksbk..",
 ".kbwkbbssssssbbbkkwbk..",
 "..kbkkkgbbwwwbbgkkbk...",
 "...kkkggkkkwkkkggkk....",
 "...kskgwkkwkwkkwgksk...",
 "..kswkkkwwkkkwwkkwsk...",
 "..kkbwwwkwpppwkwwbkk...",
 "....kkbwwwwwwwbbkk.....",
 ".kk..kkpppgppppkkpkk...",
 ".kskkkbbpgwgpgbkpppgk..",
 ".kkbbkbbbpgpgbkgrkgpk..",
 "..kkkkibbbggbbkppppgk..",
 "....kkggggggggkkpgkk...",
 ".....kbbkkkkbbkk.......",
 "....kkbbk..kbbkk.......",
 "....kkkk....kkkk......."},
 [5]={
 ".....kk.......kk.......",
 "....kwwk.....kwwk......",
 "....kwrwk...kwrwk......",
 "....kwrrk...kwrwk......",
 "....kwwrk..kwrwk.......",
 ".....kwwkkkkwwk........",
 ".....kwwwwwwwwkk.......",
 "....kwwwwwwwwwwwk......",
 "...kwwswwwwwwsswwk.....",
 "...kwkkkwwwwggggwk.....",
 "..kwwkbkwwwwgkbgwk.....",
 "..kswkkkwwwwggggsk.....",
 "...kwwwwwppwwwwsgk.....",
 "....kswwswwswwsgk......",
 "...kkkbssssssbbkk......",
 "..kbwkkbbggbbbkkgkk....",
 "..kswksgbggbgkgwwwgk...",
 "...kksibbbbbikgkwkgk...",
 "..kbbibbgssgbkgwwsgk...",
 "..kbiibbgwwgbikgggk....",
 "..kkkbbgkkkggbbkkk.....",
 ".....kwwk..kwwk........",
 ".....kkkk..kkkk........"},
 [6]={
 "..kk.............kk....",
 "..krkk.........kkck....",
 "..krrrkk.....kkccck....",
 "..krwrrrkkkkkcccwck....",
 "..krwwrrrrgccccwwck....",
 "..krwrrrrgwgccccwck....",
 "...krrrrrrgcccccck.....",
 "...kwwwwrrrccwwwwk.....",
 "..krkkkwwrrcwwkkkck....",
 ".krrwkgkkwrwkkgkwcck...",
 "..krrwgggwwwgggwcck....",
 ".kwwrwwwwwwwwwwwcwwk...",
 "..kkwwwwwkkkwwwwwkk....",
 "k...kkwwwwkwwwwkk....k.",
 "kwk...kggwwwwggk...kwk.",
 "krwk.krrgggggccc.kwwck.",
 "krrkkrrkbgwgbkcckkccck.",
 ".krkrrkkbbgbbkkcckcck..",
 ".krkkkwkgggggkwkkkck...",
 "..krrrkrbbkbbckccck....",
 "....kkrrrkkkccckkk.....",
 "....kkrrkk.kcckk.......",
 ".....kkk....kkk........"}
}
local dark,navy,slate,edge="080a20","242548","4e5280","b7bcde"
local ember="c53634"
local brass="ad5425"
local sky="3e60b2"
local fur="b37a55"
local sepia="562e3b"
local function mini(n)
 local rows=figures[n]
 local pal={k=dark,b=({navy,sky,slate,sepia,"945bd5",navy})[n],s=({edge,edge,edge,fur,"c4c2ff",edge})[n],
  c=n==3 and mint or ice,g=gold,w=white,p=n==4 and orange or red,i=navy,n=ice,r=n==5 and "ffb4c9" or coral}
 return stamp(23,23,function()
  for y,row in ipairs(rows) do
   for x=1,#row do local c=pal[row:sub(x,x)] if c then box(x-1,y-1,1,1,c) end end
  end
 end)
end
-- Scan-convert the concave parts into single-pixel rows on the portrait canvas.
local function poly(c,...)
 local p={...}
 local y0,y1=108,0
 for i=2,#p,2 do y0=min(y0,p[i]) y1=max(y1,p[i]) end
 for y=y0,y1-1 do
  local fill={}
  for i=1,#p,2 do
   local j=i+2
   if j>#p then j=1 end
   local a,b=p[i+1],p[j+1]
   if (a<=y)~=(b<=y) then
    fill[#fill+1]=floor(p[i]+.5+(p[j]-p[i])*(y+.5-a)/(b-a))
   end
  end
  table.sort(fill)
  for j=1,#fill,2 do box(fill[j],y,fill[j+1]-fill[j],1,c) end
 end
end
local function badge(x,y,c)
 circ(x,y,8,dark) circ(x,y,6,brass) circ(x,y-1,5,gold)
 circ(x,y-1,3,c) box(x-2,y-4,3,2,white)
end
local function base(n)
 local q=g.newQuad(0,30,100,78,100,108)
 col("ffffff") g.draw(portraits[n],q,0,30)
end
local function sorcerer()
 base(2)
 poly(dark,12,35,32,13,42,8,77,1,61,15,60,23,70,34)
 poly(sky,17,34,33,15,42,11,69,5,58,14,57,22,65,32)
 poly(blue,19,32,34,15,43,12,63,7,45,17,40,28)
 poly(navy,45,28,56,13,55,21,61,29)
 poly(gold,24,26,42,28,60,22,62,27,41,33,19,30)
 poly(dark,0,38,19,28,37,31,65,24,93,25,86,31,43,42,8,43)
 poly(blue,4,37,20,30,36,33,63,26,87,27,45,37,27,39)
 poly(navy,6,39,33,36,63,27,83,28,44,40,19,41)
 poly(ice,4,36,19,30,29,32,19,32)
 badge(44,28,ice)
 for _,q in ipairs({{63,9,6},{33,21,3},{52,16,2},{16,35,2}}) do star(q[1],q[2],q[3],paper) end
 poly(ice,18,46,36,50,37,57,30,60,23,56)
 poly(ice,49,50,69,42,64,55,56,59,49,58)
 box(26,48,5,7,navy) box(55,47,5,8,navy)
 box(24,47,4,3,white) box(53,48,4,3,white)
 poly(dark,76,46,92,30,87,46,98,42,80,66,83,50)
 poly(ice,78,45,90,34,85,48,94,45,82,62,85,48)
 star(76,48,5,white)
end
local function knight()
 base(3)
 poly(dark,25,30,24,19,31,7,47,4,58,1,74,3,64,10,73,11,55,22,46,31)
 poly(teal,28,26,28,17,35,8,57,5,68,4,57,11,66,12,48,21,43,29)
 poly(mint,30,20,35,10,60,5,44,12,50,12)
 poly(dark,7,47,11,28,20,20,37,14,52,15,69,18,80,27,84,48,78,57,73,68,46,77,21,70,9,61)
 poly(slate,10,47,13,29,25,21,39,16,55,18,69,21,78,29,80,49,68,64,43,71,21,64)
 poly(edge,12,46,16,29,34,20,44,18,27,31,23,43)
 poly(navy,50,17,69,24,75,31,77,43,62,36)
 poly(gold,39,18,49,17,54,41,38,42)
 poly(white,40,19,44,18,44,36,41,39)
 poly(dark,9,39,43,43,81,36,79,55,60,61,45,65,18,59)
 poly(gold,10,37,43,41,82,34,80,39,42,46,10,42)
 poly(mint,17,46,36,50,36,55,23,53)
 poly(mint,52,49,74,43,68,52,53,55)
 box(23,48,6,2,white) box(62,47,6,2,white)
 poly(edge,16,54,45,59,77,52,68,64,44,74,23,66)
 poly(slate,44,59,75,53,67,64,44,73)
 poly(gold,42,46,48,45,47,71,44,73,41,70)
 for j=-1,1,2 do for k=1,3 do
  box(43+j*(6+k*5),60-k,3,10-k*2,navy)
 end end
 badge(44,38,mint)
end
local function suit(c,lo)
 poly(dark,8,106,14,85,32,68,66,68,83,81,94,106)
 poly(navy,12,104,19,85,32,77,67,71,82,85,89,104)
 poly(lo,14,103,20,84,36,76,27,106)
 poly(c,16,98,22,84,33,79,26,87)
 poly(slate,53,104,68,77,78,85,62,104)
 poly(paper,32,78,57,80,44,105)
 poly(c,18,71,53,77,75,65,71,80,45,91,25,82)
 poly(lo,20,76,46,83,73,74,70,82,45,92,24,83)
 badge(44,86,c)
 box(43,96,3,3,navy)
end
local function miner()
 suit(gold,brass)
 for j=0,1 do
  local x=13+j*59
  circ(x,40,12,dark) circ(x,40,9,fur) circ(x,40,6,sepia)
 end
 poly(dark,11,37,74,34,83,59,77,57,84,65,71,70,53,82,31,80,6,65,11,61,4,56)
 poly(fur,13,37,71,36,78,55,72,55,79,63,66,69,50,78,33,77,11,64,17,61,10,56)
 poly("e6ac6b",15,44,64,38,71,45,54,52,28,58,13,51)
 poly(paper,8,57,32,55,43,48,53,54,78,52,69,60,77,62,51,75,33,74,12,65,17,64)
 poly(sepia,9,47,27,41,43,51,31,63,21,60)
 poly(sepia,45,51,61,39,77,43,65,60,55,62)
 for j=0,1 do
  local x=27+32*j local y=53-2*j
  circ(x,y,8,dark) circ(x,y,6,gold)
  box(x-2,y-4,5,9,dark) box(x-4,y-4,4,3,white)
 end
 poly(dark,34,59,52,59,48,65,43,67,37,65)
 box(37,59,7,2,slate)
 box(42,65,2,5,sepia) box(37,69,6,1,sepia) box(44,69,6,1,sepia)
 poly(dark,8,35,11,18,21,9,35,5,59,5,73,12,79,25,79,34,86,39,66,42,10,46,2,41)
 poly(brass,10,35,13,20,22,12,39,7,59,8,71,14,76,26,76,35,81,38,10,43,5,40)
 poly(gold,12,32,15,19,26,11,52,8,65,13,70,28)
 poly(white,18,20,29,12,35,12,24,19)
 poly(orange,61,15,69,17,74,29,66,29)
 poly(gold,5,39,12,35,75,31,81,37,10,41)
 line(10,37,41,34,1.5,paper)
 circ(44,25,17,dark) circ(44,25,14,slate) circ(44,24,11,gold)
 circ(43,23,8,white) star(45,23,15,paper)
 for i=1,3 do
  local x=65+9*i
  box(x-3,76-i*4,12,35,dark,1,4)
  box(x-1,78-i*4,8,31,red,1,3) box(x,82-i*4,2,18,orange)
  box(x-1,86,8,5,brass)
 end
 line(87,66,91,52,3,ink) star(92,52,7,gold) star(92,52,4,white)
 poly(dark,61,100,70,90,78,93,83,90,93,94,94,101,79,107,65,107)
 poly(fur,64,101,71,93,78,96,84,92,91,96,90,100,77,105,66,105)
end

local function rabbit()
 suit(violet,"7447b9")
 local pink="ff92af"
 poly(dark,28,47,14,19,14,6,20,0,28,1,35,9,42,39)
 poly("acc5ea",29,43,17,18,17,7,22,3,27,3,33,11,39,39)
 poly(white,29,41,18,17,18,7,22,3,26,4,30,11,36,40)
 poly(pink,32,35,22,14,22,7,26,9,32,21)
 poly(dark,45,40,55,11,65,2,79,1,88,12,87,24,79,27,73,15,60,43)
 poly("b7c9ff",48,38,57,13,67,5,77,4,84,13,85,22,80,24,74,13,70,13,59,39)
 poly(white,49,36,57,14,68,5,78,4,83,14,81,19,74,11,69,11,57,36)
 poly(pink,53,37,61,17,70,9,64,21,58,37)
 poly(dark,15,52,20,39,32,32,42,33,48,27,48,33,68,35,78,52,79,62,85,65,72,75,48,83,22,76,7,66,15,63)
 poly("bcc9ec",17,52,22,40,33,34,45,36,46,34,65,37,75,51,75,62,79,66,69,74,49,79,23,74,13,67,18,64)
 poly(white,18,56,25,40,35,35,52,38,65,38,72,54,64,68,44,76,26,73,18,63)
 for j=0,1 do
  local x,y=31+j*30,55-j*2
  circ(x,y,8,navy) box(x-4,y-4,5,4,white) circ(x,y+4,2,blue)
  box(x-8,y+9,9,3,pink)
 end
 poly(dark,41,60,51,60,46,65)
 box(43,60,6,2,pink)
 box(41,66,4,2,navy) box(47,66,4,2,navy) box(44,64,4,2,navy)
 ring(61,54,13,4,brass) ring(61,53,13,2,gold)
 line(52,46,60,42,2,white)
 for i=1,6 do circ(72+i,57+i*4,2,gold) end
 for j=-1,1,2 do
  poly(dark,44,86,44+j*17,79,45+j*18,95)
  poly(violet,44+j*4,86,44+j*15,82,44+j*15,91)
 end
 badge(45,86,blue)
 circ(80,75,6,brass) circ(80,75,3,gold)
 circ(79,90,18,dark) circ(79,90,16,brass) circ(79,89,15,gold)
 dial(79,89,13,.11,navy,1)
 star(92,79,6,white)
 box(72,99,9,4,white,1,2)
end
local function fox()
 suit(coral,sky)
 -- Split mask and opposing tails
 for sign=-1,1,2 do
  local c=sign<0 and coral or ice
  local lo=sign<0 and ember or sky
  g.push() g.translate(48,0) g.scale(sign,1)
  poly(dark,18,99,33,88,45,64,50,78,48,97,41,104,18,107)
  poly(lo,21,100,34,90,45,71,48,80,45,96,39,102,21,105)
  poly(c,29,101,43,84,40,97)
  poly(paper,35,88,45,70,47,82,43,80,39,87,39,83)
  poly(dark,0,21,13,24,41,1,39,43,47,55,39,55,45,62,22,69,0,83)
  poly(lo,0,23,14,27,38,7,35,43,42,52,35,52,40,60,19,66,0,79)
  poly(c,0,24,15,29,28,16,26,43,37,52,27,51,33,57,0,74)
  poly(paper,20,31,35,13,31,37)
  poly(lo,24,29,34,19,30,32)
  poly(white,0,24,8,32,9,43,27,35,35,35,19,55,38,55,12,72,0,79)
  poly(dark,5,54,11,46,31,41,23,55,12,59)
  poly(gold,9,53,14,48,26,45,20,53,12,56)
  box(15,46,3,7,dark) box(20,45,4,2,white)
  poly(c,6,61,30,54,17,62)
  poly(lo,10,65,23,60,17,65)
  g.pop()
 end
 poly(dark,40,65,56,65,48,71)
 box(44,65,5,2,slate)
 poly(dark,41,72,48,73,55,71,52,75,45,76)
 box(50,73,2,2,white)
 poly(dark,48,8,59,25,48,40,37,25)
 poly(gold,48,12,56,25,48,37,40,25)
 poly(coral,48,16,48,32,43,25)
 poly(blue,48,16,53,25,48,32)
 star(48,25,6,white)
 for d=-1,1,2 do
  g.push() g.translate(48+d*18,92) g.rotate(.44*d)
  local c=d<0 and red or blue
  box(-9,-14,18,28,dark,1,3)
  box(-7,-12,14,24,paper,1,2)
  sprite(pips[d<0 and 1 or 2],0,-2,.84,0,c)
  box(-7,7,13,6,c,1,2)
  g.pop()
 end
end
function heroArt()
 local paint={sorcerer,knight,miner,rabbit,fox}
 for n=2,#decks do
  cats[n]=mini(n)
  portraits[n]=stamp(100,108,paint[n-1])
 end
end
