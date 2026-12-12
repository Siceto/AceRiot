-- A room is tied to the next tile choice. Devices are anchored to world
-- coordinates for an entire wave, even when the player leaves the screen.
rooms={
 {"镜子大厅","穿过镜门就能传送。红弹穿门后会追着敌人打",lilac},
 {"烟花工坊","用普通攻击打中一朵烟花，沿线的烟花都会炸开",orange},
 {"弹球室","冲刺撞桩就能向四周齐射，还能立刻再冲一次",mint},
 {"钟楼","站进钟面，附近的红弹会减速，小怪会冻住",blue},
 {"藏宝室","按顺序捡起三枚金币，立刻打出四条 A",gold}
}
local function sq(p,v) return (p.x-v.x)^2+(p.y-v.y)^2 end
local function within(p,v,rad) return sq(p,v)<rad*rad end
function openRoom(r,id)
 r.room={id=id,stage=r.stage,items={},next=r.time+.65,expires=0,num=0,lock=0}
 r.visited[id]=true
 local d=rooms[id]
 HeroAPI.banner(d[1].."    "..d[2],d[3],2.6)
end
local function row(r,s)
 s.num=s.num+1 s.items={} s.pick=1 s.ignited=nil
 s.expires=r.time+8.8 s.next=s.expires+.66
 local u,v=r.dx,r.dy
 local side=s.num%2==0 and 1 or -1
 local function place(d,b)
  local p={x=r.x+d*u-b*v*side,y=r.y+d*v+b*u*side}
  table.insert(s.items,p) return p
 end
 if s.id==1 then place(175,18) place(-192,122)
 elseif s.id==2 then
  local q=(s.num+2*r.stage)%6
  for j=-2,2 do
   local p=place(181+cos(j*pi)*27,98*j)
   p.element=(q+j+2)%6+1
  end
 elseif s.id==3 then
  for j=1,5 do
   local a=(j-1)*tau/5+.18
   place(188*cos(a),188*sin(a))
  end
 elseif s.id==4 then place(208,-35) place(-229,109)
 else place(177,-26) place(214,174) place(7,202) end
end
local function mirrors(r,s)
 local a=HeroAPI
 for j,p in ipairs(s.items) do
  local q=s.items[3-j]
  if s.lock<r.time and within(p,r,38) then
   r.x,r.y=q.x,q.y
   r.inv=max(.74,r.inv) s.lock=r.time+1.4
   sfx("warp",.62) a.fx("wave",p.x,p.y,.32,lilac,112)
   a.fx("wave",q.x,q.y,.32,blue,112)
   a.fx("ray",p.x,p.y,.24,lilac,.7,q.x,q.y)
   for i=1,5 do a.projectile(q.x,q.y,i*tau/5,26,lilac,true,true) end
  end
  for i=#r.bullets,1,-1 do
   local b=r.bullets[i]
   if within(p,b,53) then
    table.remove(r.bullets,i)
    a.projectile(q.x,q.y,math.atan2(-b.vy,-b.vx),35,lilac,true,true)
    a.fx("arc",p.x,p.y,.2,lilac,.4,q.x,q.y)
    sfx("mirror",.31,1.3)
   end
  end
 end
end
local function fireworks(r,s)
 if not s.ignited then
  for j,p in ipairs(s.items) do
   for _,b in ipairs(r.cards) do
    if within(b,p,34) then
     s.ignited=j
     for k,q in ipairs(s.items) do q.lit=r.time+abs(k-j)*.19 end
     break
    end
   end
   if s.ignited then break end
  end
 end
 for _,p in ipairs(s.items) do
  if p.lit and p.lit<=r.time and not p.done then
   p.done=true
   roomSpell(r,p.element,p.x,p.y,1.14)
   HeroAPI.fx("wave",p.x,p.y,.35,gold,114)
   HeroAPI.burst(p.x,p.y,suits[p.element%4+1],13,256)
   sfx("boom",.46,1.32,p.x)
  end
 end
end
local function pinball(r,s)
 if r.dash<=0 then return end
 for j,p in ipairs(s.items) do
  if not p.done and within(r,p,53) then
   p.done=true r.dc=0
   HeroAPI.fx("text",p.x,p.y-31,.72,mint,"冲刺就绪")
   HeroAPI.fx("wave",p.x,p.y,.42,mint,197)
   for k=1,14 do HeroAPI.projectile(p.x,p.y,r.time+k*tau/14,46,mint,false) end
   HeroAPI.shake(6) sfx("bell",.57,1+j*.06,p.x)
  end
 end
end
local function clockwork(r,s,dt)
 for _,p in ipairs(s.items) do
  p.on=within(r,p,120)
  if p.on then
   for _,b in ipairs(r.bullets) do if within(p,b,209) then
    b.x=b.x-b.vx*dt*.71 b.y=b.y-b.vy*dt*.71
   end end
   for _,e in ipairs(r.foes) do
    if e.kind~=6 and not e.dead and within(p,e,193) then e.frost=max(.11,e.frost or 0) end
   end
  end
 end
end
local function treasure(r,s)
 local p=s.items[s.pick]
 if p and within(r,p,49) then
  HeroAPI.fx("wave",p.x,p.y,.23,gold,95)
  sfx("cash",.61,.77+s.pick*.18)
  s.pick=s.pick+1 p.done=true
  if s.pick==4 then
   local before=r.pot
   if r.royal<=0 then r.pot=60 jackpot() r.pot=before r.ready=before==60 else r.pot=60 end
   HeroAPI.banner("藏宝室   免费四条 A",gold,1.37)
  end
 end
end
local events={mirrors,fireworks,pinball,clockwork,treasure}
function roomTick(r,dt)
 local s=r.room
 if not s or s.stage~=r.stage then return end
 if r.time>s.next then row(r,s) end
 if r.time<s.expires then events[s.id](r,s,dt) end
end
local function raypath(a,b,c)
 line(a.x,a.y,b.x,b.y,5,ink,.69)
 line(a.x,a.y,b.x,b.y,2,c,.74)
 for j=1,3 do local t=(T*.73+j/3)%1
  star(mix(a.x,b.x,t),mix(a.y,b.y,t),5,c,.8)
 end
end
function drawRoom(r)
 local s=r.room
 if not s or s.stage~=r.stage or s.expires<=r.time then return end
 local d=s.id local c=rooms[d][3]
 if d==2 or d==5 or d==1 then
  for j=2,#s.items do
   local a,b=s.items[j-1],s.items[j]
   if not a.done and not b.done then raypath(a,b,c) end
  end
 end
 for j,p in ipairs(s.items) do if not p.done then
  local x,y=p.x,p.y
  local k=1+sin(T*3+j)*.075
  if d==1 then
   local m=j==1 and lilac or blue
   shine(x,y,106,m,.44)
   circ(x,y,39,ink,.85) ring(x,y,39,3,m)
   for n=1,24 do local a=T*2+j+n*.56 local z=12+1.39*n
    star(x+cos(a)*z,y+sin(a)*z,n*.3,n%2==1 and paper or m,.77)
   end
   if s.lock<r.time then num(">>",x,y,27,paper) end
  elseif d==2 then
   circ(x,y,27,ink,.96) ring(x,y,26,3,p.lit and white or gold)
   tileGlyph(p.element,x,y,.42)
   star(x+21,y-19,p.lit and 19 or 7,gold)
  elseif d==3 then
   shine(x,y,64,mint,.6) circ(x,y,33,ink) ring(x,y,32,3,mint) ring(x,y,26,2,paper)
   sprite(chips[3],x,y,1.72*k,T)
   num("+",x,y-2,31,white,nil,2)
  elseif d==4 then
   circ(x,y,120,p.on and blue or ink,.21)
   ring(x,y,120,3,p.on and mint or blue,.87)
   if p.on then ring(x,y,202,2,mint,.5) end
   for n=1,12 do
    local a=n*pi/6
    line(x+98*cos(a),y+98*sin(a),x+113*cos(a),y+113*sin(a),n%3==0 and 5 or 3,paper,.66)
   end
   local a=T*.89
   line(x,y,x+85*cos(a),y+85*sin(a),3,paper,.64)
   line(x,y,x+55*cos(a/7),y+55*sin(a/7),5,blue,.79)
   circ(x,y,9,paper,.8)
  elseif d==5 then
   local on=j==s.pick
   if on then shine(x,y,110,gold,.62) end
   circ(x,y,30,ink,.92) ring(x,y,28,3,on and gold or dim)
   sprite(chips[4],x,y,k*1.9,T*.6,nil,on and 1 or .36)
   num(j,x,y-2,37,paper,nil,3)
   if on then star(x+18,y-20,11*k,white) end
  end
 end end
end
