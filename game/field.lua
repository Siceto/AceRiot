local floorArt,kings,royalCards={},{},{}
local function makeCourt(i)
 local c=({lilac,red,gold})[i]
 return stamp(60,70,function()
  box(3,5,54,64,black,1,6) box(5,7,50,59,c,1,5)
  box(7,9,46,55,night,1,4) box(8,10,44,53,ink,1,4)
  for n=1,2 do
   g.push() if n==2 then g.translate(60,70) g.rotate(pi) end
   num(({"J","Q","K"})[i],14,16,14,paper)
   sprite(pips[i==2 and 1 or i==3 and 2 or 4],14,28,.66,0,c)
   g.pop()
  end
  circ(30,36,17,c) circ(30,36,15,"402650")
  if i==2 then
   circ(21,34,9,red) circ(39,34,9,red) circ(30,40,11,wine)
  elseif i==1 then
   poly(c,16,36,8,23,24,30) poly(c,43,36,53,20,36,30)
  else
   poly(c,17,40,30,60,43,40)
  end
  box(18,26,24,18,black,1,6)
  poly(c,18,30,28,34,27,38,21,37)
  poly(c,42,30,32,34,33,38,39,37)
  box(24,34,3,2,white) box(33,34,3,2,white)
  box(24,41,12,2,paper)
  box(24,43,2,3,paper) box(34,43,2,3,paper)
  poly(gold,15,14,24,23,21,28) poly(gold,45,14,36,23,39,28)
  poly(gold,19,28,30,9,41,28)
  box(20,26,20,3,orange) box(21,26,18,1,white)
  sprite(pips[4],30,21,.73,0,red)
  for j=-1,1 do circ(30+j*15,10+abs(j)*5,2,paper) end
  star(16,51,5,c) star(44,17,4,c)
  num("BOSS",30,58,10,gold)
 end)
end
local function dial(hi,base)
 circ(256,256,128,base)
 for i=1,4 do ring(256,256,132-i*8,i%2+1,hi,.36) end
 for j=1,60 do
  g.push() g.translate(256,256) g.rotate(j*tau/60)
  line(0,-104,0,-(j%5==0 and 122 or 110),j%5==0 and 4 or 2,hi,.58)
  if j%5==0 then
   g.translate(0,-85) g.rotate(-j*tau/60)
   num(j/5,0,0,29,hi,nil,nil,.72)
  end
  g.pop()
 end
 ring(256,256,62,2,hi,.5)
 for j=1,8 do
  local a=j*pi/4
  line(256+cos(a)*60,256+sin(a)*60,256+cos(a+pi*.75)*60,256+sin(a+pi*.75)*60,2,hi,.53)
 end
end
local function roses(hi,base)
 for j=1,8 do
  local a=j*pi/4
  local c,s=cos(a),sin(a)
  local x,y=256+85*c,256+85*s
  circ(x,y,44,base) ring(x,y,44,2,hi,.48)
  g.push() g.translate(x,y) g.rotate(a)
  sprite(pips[4],17,0,2.56,pi/2,hi,.7)
  star(31,0,8,hi,.73)
  g.pop()
 end
 circ(256,256,91,base)
 ring(256,256,90,3,hi,.47) ring(256,256,85,2,hi,.48)
 for j=1,14 do
  local a=j*tau/14
  g.push() g.translate(256,256) g.rotate(a)
  col(hi,.35) g.setLineWidth(2) g.ellipse("line",0,-38,22,39)
  g.pop()
 end
 circ(256,256,36,base) ring(256,256,36,3,hi,.7)
 sprite(pips[1],256,256,3,0,hi,.75)
end
local function decor(n,x,y,r)
 if n==2 then
  local t=r.time
  for j=1,2 do
   local a=j==1 and t*.15 or t*1.08
   local l=49+21*j
   line(x,y,x+l*cos(a),y+l*sin(a),4,"91b3fc",.32)
   star(x+l*cos(a),y+l*sin(a),7,paper,.32)
  end
  circ(x,y,8,gold,.43)
  for j=1,4 do
   local a=t*.53+j*pi/2
   star(x+117*cos(a),y+117*sin(a),8,blue,.63)
  end
 elseif n==3 then
  for j=1,8 do
   local a=j*tau/8
   star(x+85*cos(a),y+85*sin(a),7+4*sin(r.time+j),red,.49)
  end
 end
end

local function felt(n)
 return stamp(512,512,function()
  local base=({"103a43","222d51","382041"})[n]
  local hi=({"278890","547fe4","af546e"})[n]
  box(0,0,512,512,base)
  for y=0,7 do
   for x=0,7 do
    local u,v=x*64+32,y*64+32
    local i=(x+2*y)%4+1
    if n==2 then
     star(u,v,4+((x+y)%3)*3,hi,.41)
     if (x+3*y)%3==1 then
      line(u-32,v-32,u+32,v+32,1,hi,.21)
      ring(u,v,15,1,hi,.26)
     end
    elseif n==3 then
     sprite(pips[(x+y)%2==0 and 1 or 4],u,v,1.16,0,hi,.36)
     line(u-32,v-32,u+32,v+32,2,hi,.19)
     line(u-32,v+32,u+32,v-32,2,hi,.19)
    else
     sprite(pips[i],u,v,1.22,0,hi,.29)
    for j=-1,1,2 do
     line(u-32,v,u,v+j*32,1,hi,.2) line(u+32,v,u,v+j*32,1,hi,.2)
    end
    star(u-32,v,3,hi,.32)
    end
   end
  end
  if n==2 then dial(hi,base) elseif n==3 then roses(hi,base) else
  circ(256,256,134,base)
  ring(256,256,133,3,hi,.36) ring(256,256,126,2,hi,.41)
  ring(256,256,103,2,hi,.33)
  for j=1,48 do
   local a=j*tau/48
   if j%3==0 then sprite(pips[(j/3)%4+1],256+114*cos(a),256+114*sin(a),1,a+pi*.5,hi,.5)
   else circ(256+114*cos(a),256+114*sin(a),2,hi,.46) end
  end
  for j=1,16 do
   local a=j*tau/16
   line(256+68*cos(a),256+68*sin(a),256+97*cos(a),256+97*sin(a),2,hi,.35)
  end
  sprite(pips[2],256,250,8,0,hi,.46)
  num("A",256,253,65,base)
  end
  local gen=love.math.newRandomGenerator(63)
  for i=1,3700 do box(gen:random(512),gen:random(512),2,2,i%2==0 and white or black,.034) end
 end)
end
function initField()
 for i=1,3 do floorArt[i]=felt(i) kings[i]=makeCourt(i) end
 for i=1,4 do
  royalCards[i]=stamp(42,58,function()
   box(0,0,42,58,ink,1,4) box(1,1,40,56,gold,1,4)
   box(2,2,38,53,paper,1,4) box(3,3,36,51,ink,1,3)
   num("A",10,11,16,suits[i]) num("A",32,46,16,suits[i])
   sprite(pips[i],21,29,2,0,suits[i])
  end)
 end
end
local function ground(r)
 local n=bossId()
 local c=({mint,blue,lilac})[n]
 col("ffffff")
 for x=floor((r.x-665)/512),floor((r.x+665)/512) do
  for y=floor((r.y-407)/512),floor((r.y+409)/512) do
   col("ffffff") g.draw(floorArt[n],x*512,y*512)
   decor(n,x*512+256,y*512+256,r)
  end
 end
 shine(r.x,r.y,631,c,.158)
 for j=1,44 do
  local a=j*7281.93
  local x=(a-r.x)%1340-670
  local y=(sin(a)*11275-r.time*9-r.y)%780-390
  if n==3 then
   g.push() g.translate(x+r.x+sin(T+j)*35,r.y+390-(y+390+r.time*52)%780)
   g.rotate(sin(j)*2+T*.95) col(j%2==1 and red or "ff9b94",.42)
   g.ellipse("fill",0,0,5,2.25) g.pop()
  elseif n==2 then
   star(x+r.x,y+r.y,3.2+1.9*cos(T+j),white,.53)
  else star(x+r.x,y+r.y,1.8+1.3*cos(T+j),gold,.58) end
 end
end
local function drawEnemies(r)
 for _,e in ipairs(r.foes) do
  if not e.dead and abs(e.x-r.x)<743 and abs(e.y-r.y)<481 then
   local x,y=e.x,e.y+sin(r.time*6+e.a)*3
   if e.frost then circ(x,y,e.rad+5,blue,.57) ring(x,y,e.rad+5,3,mint) end
   if e.fuse then
    ring(x,y,108,3,orange) circ(x,y,108,red,.17)
    ring(x,y,108*(1-e.fuse/.78),4,paper,.76)
    star(x,y-20,10+sin(T*32)*5,gold)
   elseif e.ray then
    line(x,y,x+1040*e.ax,y+1040*e.ay,22,red,.16)
    line(x,y,x+1040*e.ax,y+1040*e.ay,2+4*(1-e.ray),red,.91)
    star(x,y,28+9*sin(T*22),gold)
   end
   if e.warn then
    local l=e.kind==6 and 410 or 236
    line(x,y,x+e.ax*l,y+e.ay*l,e.rad*1.75,red,.33)
    line(x,y,x+e.ax*l,y+e.ay*l,3,red,.89)
    num("!",x,y-e.rad-18,45,red,nil,3)
   end
   col(black,.49) g.ellipse("fill",x,e.y+e.rad,e.rad+2,e.rad*.41)
   local a=.105*sin(e.a+r.time*(e.kind==2 and 14 or 5))
   local img=e.kind==6 and kings[bossId()] or foes[e.kind]
   local s=e.kind==6 and 2.08 or e.kind==4 and 1.86 or 1.54
   if e.kind==6 then
    shine(x,y,145,red,.6)
    ring(x,y,79+sin(T*5)*3,2,red,.6)
    for j=1,4 do
     local a=j*pi/2+T
     sprite(pips[j],x+cos(a)*80,y+sin(a)*80,1.5,a,red)
    end
   end
   if e.kind==2 then a=a*1.7 end
   if e.flash>0 then s=s*(1+e.flash*2.5) end
   if e.kind==7 then a=sin(T*7+e.a)*.39 end
   if e.kind==10 then shine(x,y,48,lilac,.55) end
   sprite(img,x,y,s,a,e.slow>0 and r.lv.ice>0 and "7adfff" or nil,e.phased and .49 or 1)
   if e.flash>0 then
    g.setBlendMode("add") sprite(img,x,y,s,a,white,e.flash*13) g.setBlendMode("alpha")
   end
   if e.kind==4 and e.hp<e.max then
    box(x-18,y+24,36,5,black)
    box(x-17,y+25,34*e.hp/e.max,3,gold)
   end
  end
 end
end
local function drawEffects(r)
 for _,p in ipairs(r.fx) do
  local t=p.age/p.life local v=1-t local x,y=p.x,p.y
  if p.t=="spark" then
   local l=p.life*t*(1-.54*t)
   local d=p.r*v+1
   g.push() g.translate(x+p.x2*l,y+p.y2*l) g.rotate(t*4) box(-d,-d/2,d*1.8,d,p.c,v+.12) g.pop()
  elseif p.t=="wave" then
   local q=p.r*(1-v^3)
   circ(x,y,q,p.c,.24*v*v)
   ring(x,y,q,1+7*v,p.c,v)
   ring(x,y,q*.84,1+3*v,white,v*.8)
  elseif p.t=="text" then
   local render=type(p.r)=="string" and p.r:find("[\128-\255]") and txt or num
   render(p.r,x+sin(x)*t*41,y-42*t,(p.c==paper and 24 or 35)+floor(v*2)*3,p.c,nil,2,min(1,2*v))
  elseif p.t=="ghost" then sprite(cats[save.deck],x,y,2.6,p.r*.16,p.c,v*.56)
  elseif p.t=="ray" then
   line(x,y,p.x2,p.y2,25*v*p.r,p.c,.41*v) line(x,y,p.x2,p.y2,7*v*p.r,white,v)
  elseif p.t=="arc" then
   local a,b=x,y
   for j=1,6 do
    local q,w=mix(x,p.x2,j/6),mix(y,p.y2,j/6)
    if j<6 then q=q+sin(x+j)*13 w=w+sin(y+j*13)*13 end
    line(a,b,q,w,11*v,p.c,.54*v) line(a,b,q,w,4*v,white,v)
    a,b=q,w
   end
  end
 end
end
local function objects(r)
 for _,p in ipairs(r.gems) do
  if abs(p.x-r.x)<660 and abs(p.y-r.y)<395 then
   local big=p.v>1 or p.v<0
   local y=p.y+2*sin(r.time*4+p.x)
   local c=p.v==-1 and red or p.v==-2 and lilac or big and gold or mint
   if big then shine(p.x,y,43,c,.51) end
   if p.v<0 then
    circ(p.x,y,15,ink) ring(p.x,y,14,2,c)
    if p.v==-1 then sprite(pips[1],p.x,y,1.42,0,c) else num("M",p.x,y,26,lilac) end
   else
    sprite(pips[4],p.x,y+1,big and 1.5 or 1.12,0,ink)
    sprite(pips[4],p.x,y,big and 1.24 or .91,0,c)
    box(p.x-2,y-3,3,3,white)
   end
  end
 end
 for _,m in ipairs(r.mines) do
  circ(m.x,m.y,m.r,red,.24)
  ring(m.x,m.y,m.r,3,red,.83)
  ring(m.x,m.y,m.r*(1-m.t/(m.max or 1.28)),3,paper,.82)
  if m.marked then sprite(pips[4],m.x,m.y,3.4,r.time*2,red,.66) end
  num("!",m.x,m.y,44,paper,nil,2)
 end
 drawPressure(r) drawMagic(r)
 drawEnemies(r)
 for _,p in ipairs(r.cards) do
  line(p.x,p.y,p.x-p.vx*54,p.y-p.vy*54,7,p.c,.23)
  line(p.x,p.y,p.x-p.vx*26,p.y-p.vy*26,2,white,.86)
  if p.home then star(p.x,p.y,p.queen and 26 or 12,p.c) star(p.x,p.y,p.queen and 15 or 6,white) else sprite(ace,p.x,p.y,p.small and .51 or .87,p.a+p.life*17,p.c) end
 end
 for i=1,r.lv.orbit do
  local x,y=orbit(i)
  shine(x,y,42,mint,.5) sprite(chips[3],x,y,1.05,T*4)
 end
 drawEffects(r)
 for _,p in ipairs(r.bullets) do
  local x,y=p.x,p.y
  line(x,y,x-p.vx*.075,y-p.vy*.075,8,red,.7)
  circ(x,y,p.r+3,black) circ(x,y,p.r+1,red) circ(x,y,p.r-3,"ffe092")
  box(x-2,y-2,4,4,white)
 end
 local x,y=r.x,r.y
 local c=r.rush>0 and gold or mint
 shine(x,y,95,c,.57)
 col(ink,.66) g.ellipse("fill",x,y+25,26,9)
 if r.inv>0 then ring(x,y,33+2*sin(T*18),2,c,.81) end
 if r.rush>0 then
  for j=1,6 do star(x+40*cos(j*tau/6+T*2),y+40*sin(j*tau/6+T*2),6,gold) end
 end
 local b=sin(r.time*13)*clamp(dist(r.vx,r.vy)/270,0,1)
 local a=r.vx*.00047+r.kick*.54
 local s=2.6+r.kick*1.48
 sprite(cats[save.deck],x,y-abs(b*4)-2,s,a,nil,r.flash>0 and .72 or 1,s+.13*b)
 box(x-26,y+33,52,7,ink,1,2)
 box(x-24,y+35,48*(1-r.dc/r.cool),3,r.dc<=0 and mint or blue)
 if r.synergy[14] and r.freeDash then star(x-24,y+36,6,gold) end
 if r.dc<=0 then star(x+24,y+36,4,mint) end
 if r.boss then
  local dx,dy=r.boss.x-x,r.boss.y-y
  local k=max(abs(dx)/587,abs(dy)/272)
  if k>1 then
   g.push() g.translate(x+dx/k,y+dy/k) g.rotate(math.atan2(dy,dx))
   poly(gold,19,0,-6,-13,-6,13) g.pop()
  end
 end
end
local function bar(x,y,w,h,n,c)
 box(x,y,w,h,black,1,4)
 if n>0 then
  local v=(w-4)*min(1,n)
  box(x+2,y+2,v,h-4,c,1,3)
  box(x+2,y+2,v,3,white,.25,2)
 end
end
local function showRoyal(r)
 local f=r.royal
 if f<=0 then return end
 local out=max(0,.64-f)
 local t=clamp((1.05-f)*4.25,0,1)
 local k=1-(1-t)^3
 local fade=clamp(1-out*2,0,1)
 if out<=0 then
  box(0,0,1280,720,ink,.34*k)
  shine(640,362,411,gold,k*.76)
 else
  box(0,0,1280,720,paper,.28*max(0,1-out*5))
 end
 for j=1,4 do
  local a=(j-2.5)*1.57
  local x,y=640+(j-2.5)*(73*k+86*out)+sin(a)*out*1610,374-k*135+abs(j-2.5)*8+cos(a)*out*1350
  sprite(royalCards[j],x,y,2.12*k+.08,(j-2.5)*.14+out*18+(1-k)*2,nil,fade)
 end
 if f>.25 then
  local a=clamp((f-.25)*4,0,1)*k
  num("FOUR ACES",640,139,74,gold,nil,5,a)
 end
end
local function flyingCard(f)
 local t=f.age/.43
 local v=1-(1-t)^2
 local q=f.s
 local x=mix(f.x,1046+(q-1)*57,v)
 local y=mix(227,660,v)-124*sin(pi*v)
 local c=suits[q]
 for j=0,7 do
  local p=clamp(v-j*.022,0,1)
  star(mix(f.x,1046+(q-1)*57,p),mix(227,660,p)-124*sin(pi*p),14-1.5*j,c,.8)
 end
 shine(x,y,100,c,.64)
 sprite(royalCards[q],x,y,1.78-1.15*v,(1-v)*tau,nil,.85)
end
local function hud(r)
 local y=22
 panel(25,y,312,76,ink,"665572",10)
 sprite(pips[1],54,45,1.9,0,red)
 bar(79,33,240,25,r.hp/r.maxhp,red)
 num(r.hp.." / "..r.maxhp,199,44,26,white,nil,2)
 bar(102,71,217,13,clamp(r.xp/r.need,0,1),blue)
 num("LV "..r.level,42,75,25,gold,"l",2)
 panel(517,19,246,59,ink,"665572",10)
 num(clock(r.time),640,43,50,white,nil,2)
 num("ACT",556,36,20,dim)
 num(string.format("%02d",r.stage),556,56,26,gold)
 sprite(pips[bossId()],725,46,2.12,0,suits[bossId()])
 bar(535,66,210,7,r.timer/60,gold)
 panel(955,22,238,65,ink,"665572",10)
 num("SCORE",970,41,22,dim,"l")
 num(money(r.score),1176,39,35,gold,"r",1)
 txt("击破",972,68,16,paper,"l")
 num(r.kills,1025,67,24,white,"l")
 sprite(chips[4],1106,68,.64,T)
 num(reward(),1176,67,24,gold,"r")
 panel(1210,23,46,48,ink,"665572",9)
 box(1224,38,6,19,paper) box(1236,38,6,19,paper)
 if save.hard>=1 then
  num(save.hard==2 and "ALL IN" or "HIGH  STAKES",786,47,24,gold,"l",2)
 end
 if r.boss and r.royal<=.1 then
  panel(435,93,410,46,ink,wine)
  txt(bossNames[bossId()],640,108,20,paper)
  bar(451,123,378,10,r.boss.hp/r.boss.max,red)
 elseif r.timer>=55 and r.royal<=.1 then
  txt("首领即将登场",640,107,24,gold,nil,2)
 end
 if r.combo>=3 then
  local c=r.combo>=20 and gold or paper
  num(r.combo.."x",34,571,r.comboT>2.36 and 61 or 56,c,"l",3)
  num("COMBO",37,605,26,c,"l",2)
  bar(37,622,128,7,r.comboT/2.45,c)
 end
 panel(26,645,225,48,ink,"665572",10)
 txt("狂潮",41,668,20,gold,"l",2)
 bar(94,656,143,24,r.rush>0 and r.rush/6 or r.streak/20,r.rush>0 and red or orange)
 num(r.rush>0 and string.format("%.1fs",r.rush) or r.streak.." / 20",165,667,24,white,nil,2)
 panel(1012,643,239,49,ink,"665572",10)
 for i,n in ipairs(r.suit) do
  local x=1046+(i-1)*57
  sprite(pips[i],x,661,1.5,0,suits[i])
  for j=1,3 do box(x-21+(j-1)*15,678,12,5,j<=n and suits[i] or "464368",1,2) end
 end
 if r.time<6 then
  txt("WASD  移动    SPACE  冲刺",640,668,18,paper,nil,2,min(1,6-r.time))
 else
  local ready=r.pot>=60
  panel(512,644,256,48,ink,ready and gold or "665572",10)
  if ready then
   shine(640,666,153,gold,.18+.12*sin(T*6))
   for j=1,4 do sprite(pips[j],524+j*19,667,1.25,0,suits[j]) end
   txt("F  四条 A",682,667,24,gold,nil,2)
   star(749,665,7+sin(T*7)*4,gold)
  else
   num("4 A",547,667,27,paper,nil,2)
   bar(581,655,171,24,r.pot/60,wine)
   num(r.pot.." / 60",667,666,24,white,nil,2)
  end
 end
 handHud(r) comboNotice()
 if not r.popCombo and (r.bannerLife or 0)>0 and r.royal<=.15 then
  local t=clamp((r.bannerMax-r.bannerLife)*7,0,1)
  local z=1+sin(t*pi)*.21
  g.push() g.translate(640,195-28*(1-t)) g.rotate(-.043) g.scale(z)
  local w=font(28):getWidth(r.banner)+60
  box(-w*.5,-26,w,52,ink,.92,9) txt(r.banner,0,0,28,r.bannerC,nil,2) g.pop()
 end
end
function drawField()
 local r=R
 if not floorArt[1] then initField() end
 local sh=save.shake*min(4,r.shake*.32)
 g.push()
 g.translate(640-r.x+sh*sin(T*49),376-r.y+sh*cos(T*41))
 ground(r) drawRoom(r) drawFoundry(r) heroField(r) objects(r)
 g.pop()
 if r.flash>0 then box(0,0,1280,720,red,r.flash*.5) end
 if r.rush>0 then
  for j=1,3 do col(gold,.14*j) g.setLineWidth(3) g.rectangle("line",j*4,j*4,1280-j*8,720-j*8) end
 end
 if mode=="play" then hud(r) showRoyal(r) if r.flying then flyingCard(r.flying) end end
end
