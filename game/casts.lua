-- Projectile forms are shared by the arena and the practice room.
-- Only the centre shot of each ordinary volley advances a hero's special attack.
local sky="7df4ff"
local grape="ac8aff"
local ember="ff6f36"
local deep="573455"
local aura={red,sky,mint,orange,sky,ember}
function shapeShot(r,c,primary)
 local id=r.hero.id
 c.form=id
 if id>1 then c.c=id==6 and r.hero.blue and sky or aura[id] end
 if not primary then return end
 local tick=r.volley+1
 c.regular=true
 if id==2 then
  c.speed=1110 c.charged=tick%3==0
 elseif id==3 then
  c.guard=true c.speed=776
 elseif id==4 then
  c.speed=758 c.charged=tick%4==0
 elseif id==5 then
  c.speed=985 c.charged=tick%3==0
 end
end
function primaryImpact(r,c,e)
 if not c.regular or c.proc or mode~="play" or r.lastTier~=r.stage then return end
 c.proc=true
 if not c.charged then return end
 local x,y=e.x,e.y local a=HeroAPI
 if c.form==2 then
  local v=a.closest(x,y,260,{[e]=true})
  if v then
   a.fx("arc",x,y,.22,sky,1,v.x,v.y)
   a.hit(v,16+r.stage*3,0,0,true)
   sfx("zap",.34,1.32,x)
  else a.fx("wave",x,y,.18,sky,36) end
 elseif c.form==4 then
  a.burst(x,y,orange,8,142)
  roomSpell(r,1,x,y,.56)
 elseif c.form==5 then
  for _,f in ipairs(r.foes) do
   if f.kind~=6 and not f.dead and (f.x-x)^2+(f.y-y)^2<(69+f.rad)^2 then f.frost=max(f.frost or 0,.49) end
  end
  a.fx("wave",x,y,.27,sky,76)
  a.burst(x,y,sky,6,199) sfx("freeze",.28,1.31,x)
 end
end

local function zig(x,y,vx,vy,k,c)
 local px,py=x,y
 for i=1,4 do
  local off=i==4 and 0 or (i%2==0 and 1 or -1)*k*(7+3*sin(T*46+i+x*.5))
  local a,b=x-vx*i*17-vy*off,y-vy*i*17+vx*off
  line(px,py,a,b,6*k,c,.64) line(px,py,a,b,2.2*k,white,.97)
  px,py=a,b
 end
end
function drawShot(p)
 local x,y=p.x,p.y
 if abs(x-R.x)>720 or abs(y-R.y)>455 then return end
 local id=p.form or 0
 local c=p.c or paper
 local vx,vy=p.vx,p.vy
 local k=(p.small and .63 or 1)*(p.charged and 1.23 or 1)
 if id==0 then
  line(x,y,x-vx*31,y-vy*31,5,c,.41)
  if p.home or p.small then
   star(x,y,p.queen and 26 or 12,c) star(x,y,p.queen and 15 or 6,white)
  else
   local a=math.atan2(vy,vx)
   g.push() g.translate(x,y) g.rotate(a)
   poly(c,-17,0,-5,-7,11,0,-5,7) poly(paper,-6,0,-2,-3,6,0,-2,3)
   g.pop()
  end
  return
 end
 if id==2 then
  zig(x,y,vx,vy,k,blue)
  star(x,y,k*15,sky) star(x,y,k*10,white)
  return
 end
 line(x,y,x-vx*48*k,y-vy*48*k,k*8,c,.23)
 line(x,y,x-vx*26*k,y-vy*26*k,2.4*k,white,.78)
 if id==1 then sprite(ace,x,y,.87*k,p.a+p.life*17,c) return end
 g.push() g.translate(x,y) g.scale(k)
 if id==3 then
  g.rotate(p.life*13)
  circ(0,0,14,ink) ring(0,0,12,3,mint)
  circ(0,0,8,"236e72")
  for n=1,4 do g.rotate(pi*.5) line(-4,-10,3,-10,2,white) end
  poly(gold,0,-8,6,-5,5,3,0,8,-5,3,-6,-5)
  poly(paper,0,-6,4,-4,0,5)
 elseif id==4 then
  g.rotate(p.life*10)
  poly(deep,-13,-4,-6,-12,6,-11,13,0,6,10,-8,9)
  poly(ember,-9,-4,-5,-9,6,-8,10,0,4,8,-6,7)
  poly(gold,-7,-3,-2,-6,4,-2,6,5,-1,6)
  poly(deep,3,-9,7,-5,9,1,4,0,0,-3)
  box(-4,-3,5,5,paper)
  if p.charged then ring(0,0,16,2,gold) end
 elseif id==5 then
  g.rotate(math.atan2(vy,vx))
  poly(blue,-18,0,-6,-9,18,0,-6,9)
  poly(sky,-13,0,-5,-7,15,0,-5,6)
  poly(white,-11,0,-5,-6,12,0)
  if p.charged then star(-8,-5,8,white) end
 else
  g.rotate(math.atan2(vy,vx))
  local blueFire=p.blueFire
  local edge=blueFire and blue or "ed4653"
  local glow=blueFire and sky or gold
  for i=4,0,-1 do
   local w=i*.9+T*23
   circ(-i*6,2*i*sin(w),11-i*1.8,edge,.96-i*.13)
  end
  poly(glow,-17,2,-5,-7,6,-5,10,1,5,7,-5,7)
  circ(3,0,5,paper) star(-11,7,5,glow)
 end
 g.pop()
end
