-- Combat puppets. Use initActors after heroArt, actorUpdate once per simulation
-- step and actorDraw at the world position (2.6) or menu position (4.5).
-- Supply r.hero.id (1..6), vx/vy for gait, dash with ax/ay for launch,
-- a rising kick (.09) with shotX/Y for attack and a rising flash for hurt.
-- heroAction counts down from .45, hero.blue selects the fox's element.
-- No random calls: animation cannot advance the combat or deck RNG.
local art={}
local edge="090922"
local ice="8ff6ff"
local steel="787bab"
local shadow="2b2346"
local coat={"343267","3c4caa","3a6575","874531","7a48ab","48346b"}
local inks={red,blue,mint,orange,"cb91ff","ff664c"}
local eyes={gold,ice,mint,gold,"463579",gold}
local glyphs={
 head={
 "....#########....",
 "..##shhhahhhs##..",
 ".#shhbbbabbbhhs#.",
 ".#bbbbbgggbbbbb#.",
 "#bbbb###g###bbbb#",
 "#################",
 ".###############.",
 "########p########",
 "..#####www#####..",
 "....#########...."},
 cap={
 ".....###.....",
 ".##.#wgg#.##.",
 "#wg#ggggg#gg#",
 ".#gggpggggg#.",
 ".#wgprpgggg#.",
 ".#gggpggggg#.",
 "..#ooooooo#..",
 "..#########.."},
 hat={
 ".............#####.",
 "..........###wcc#..",
 ".........#hcgg##...",
 "........#cbb#b#....",
 ".......#cbbbbbb#...",
 "......#cbbgwgbbb#..",
 ".....#gggggggggg#..",
 "..###bccaabbbbbbb##",
 "##ccabbbbbbb#######",
 "###########........"},
 helm={
 "....#########....",
 "..##whhhghhhh##..",
 ".#whhsssgsssssb#.",
 ".#hssssspsssssb#.",
 "#hgggggggggggggb#",
 "########g########",
 "#sh#####g#####hs#",
 ".#sh####g####hs#.",
 "..#shsssgssshs#..",
 "....#########...."},
 crest={
 "......######",
 "...###wwggg#",
 ".##wcaca###.",
 "#caaaa##....",
 "#aab##......",
 ".###........"},
 rack={
 "....#########....",
 "..##hhhoooohh##..",
 ".#hoooohhhooooh#.",
 ".#oooowwwwwoooo#.",
 "#h####wwwww####h#",
 "#######www#######",
 ".##rrr#www#rrr##.",
 ".#wwwww###wwwww#.",
 "..##www#w#www##..",
 "....#########...."},
 lamp={
 "......#####......",
 "...###ggwgg###...",
 "..#gwg#www#ggg#..",
 ".#wgg#wwwww#ggg#.",
 ".#gggg#www#gggo#.",
 "#ggooogggggoooog#",
 "#wwggggggggggggg#",
 ".###############."},
 bunny={
 "....#########....",
 "..##wwwwwwwww##..",
 ".#wwwwwwwwwwwwh#.",
 ".#wwwwwwwwwwwhh#.",
 "#wwwwwwwwgggggwh#",
 "#wwwwwwwgwwwwwgh#",
 "#wwwwwwwgwwwwwgh#",
 ".#wppwwppwggggs#.",
 "..#hhww#w#wwwh#..",
 "....#########...."},
 fox={
 "....####g####....",
 "..##raagwgccc##..",
 ".#aaarrgggccchh#.",
 ".#awwwrrgccwwwh#.",
 "#a###wwwcwww###c#",
 "#r#####www#####b#",
 "##ww##wwwww##ww##",
 ".#aawwww#wwwwcc#.",
 "..##www#w#www##..",
 "....#########...."},
 catEar={"##....","#h##..","#hae#.","#haee#","#hbba#",".#bb#."},
 longEar={".##.","#ww#","#wp#","#wp#","#wp#","#wp#","#wh#",".hh#",".##."},
 foxEar={"##....","#a##..","#aww#.","#awww#","#arww#",".#arr#"},
 cape={"..#######..",".#wwfffff#.",".#ffffffd#.","..#ddddd#..","...#####..."},
 coat={"..#######..",".#hfgggff#.",".#fbwgwbf#.",".#bbwgwbb#.",".#bwgwgbb#.","#fbwwwwbbf#","#ggggagggg#","#bbbbbbsbb#",".#########."},
 foot={".###..","#hbb#.","#bfbb#","#gggg#",".####."},
 paw={".###.","#hff#","#fgg#","#bbb#",".###."},
 shield={".#######.","#ggggggg#","#gaaaabg#","#gbbwbbg#","#gbwwwwg#","#gbwwwbg#",".#gbwag#.",".#gaabg#.","..#ggg#..","...###..."},
 card={"#####","#www#","#waw#","#aaa#","#waw#","#www#","#####"},
 wand={"..#g#..",".#wcwg#","#wcccb#",".#cwb#.","..#g#..","..#s#..","..#g#..","..#s#..","..#g#.."},
 pack={".#####.","#hgooo#","#oaoao#","#oaoao#","#ddddg#","#oooro#",".#####."},
 fur={".####..","#wwww#.","#wwfff#",".#wfff#","..#fff#","...#ff#","....#d#","....##."}
}
local function texture(n,map,alt)
 local palette={["#"]=edge,d=shadow,b=coat[n],s=steel,h="bfbde2",w=white,
  g=gold,p=n==5 and "fc98b4" or red,f=alt or inks[n],a=alt or inks[n],c=ice,r="d54144",o="bc6937",e=red}
 local width=0
 for _,row in ipairs(map) do width=max(width,#row) end
 return stamp(width,#map,function()
  for y,row in ipairs(map) do
   for x=1,#row do
    local c=palette[row:sub(x,x)]
    if c then box(x-1,y-1,1,1,c) end
   end
  end
 end)
end
local face={"head","head","helm","rack","bunny","fox"}
function initActors()
 for i=1,6 do
  local t={}
  art[i]=t
  for _,k in ipairs({"coat","foot","paw","cape",face[i]}) do t[k]=texture(i,glyphs[k]) end
  if i==1 then
   t.cap=texture(i,glyphs.cap) t.card=texture(i,glyphs.card)
  elseif i==2 then
   t.hat=texture(i,glyphs.hat) t.wand=texture(i,glyphs.wand)
  elseif i==3 then
   t.crest=texture(i,glyphs.crest) t.shield=texture(i,glyphs.shield)
  elseif i==4 then
   t.lamp=texture(i,glyphs.lamp) t.pack=texture(i,glyphs.pack)
  elseif i==5 then t.ear=texture(i,glyphs.longEar)
  else
   t.ear=texture(i,glyphs.foxEar) t.farEar=texture(i,glyphs.foxEar,ice)
   t.fur=texture(i,glyphs.fur) t.farFur=texture(i,glyphs.fur,ice)
  end
  if i<=2 then t.ear=texture(i,glyphs.catEar) end
 end
end

local function actor(r)
 local n=(r.hero and r.hero.id) or r.deck or (save and save.deck) or 1
 if not r.actor or r.actor.n~=n then
  r.actor={n=n,t=0,face=1,leg=0,weight=0,run=0,zip=0,
    attack=0,last=0,aim=0,twist=0,tilt=0,turn=0,side=1,wound=0}
 end
 return r.actor
end
function actorUpdate(r,dt)
 local p=actor(r)
 local vx,vy=r.vx or 0,r.vy or 0
 local speed=dist(vx,vy)
 local z=(r.dash or 0)>0
 local kick=r.kick or 0
 local flash=r.flash or 0
 p.t=p.t+dt
 p.leg=(p.leg+dt*min(25,speed*.071))%tau
 p.run=mix(p.run,min(1,speed/163),1-math.exp(-dt*24))
 p.zip=mix(p.zip,z and 1 or 0,1-math.exp(-dt*(z and 41 or 20)))
 p.attack=max(0,p.attack-dt)
 p.wound=max(0,p.wound-dt)
 if flash>p.last+.012 then p.wound=.255 end
 p.last=flash
 if kick>p.weight+.0001 then
  p.attack=.157
  p.side=-p.side
  p.aim=clamp(r.shotY or 0,-.84,.84)
 end
 p.weight=kick
 -- Keep looking at the target until the casting hand has returned.
 -- This prevents a one-frame turn between shots while backpedalling.
 if p.attack>=.157 then p.look=.32 end
 p.look=max(0,(p.look or 0)-dt)
 local d=(z and (r.ax or 0)) or (p.look>0 and (r.shotX or 0)) or vx/183
 if abs(d)>.18 then
  local sign=d>0 and 1 or -1
  if sign~=p.face then p.turn=.085 end
  p.face=sign
 end
 p.turn=max(0,p.turn-dt)
 local lean=clamp(vx/270,-1,1)*p.face*.11+p.zip*(.37+.19*(r.ay or 0))
 p.twist=mix(p.twist,lean,1-math.exp(-dt*27))
 p.tilt=mix(p.tilt,p.twist,1-math.exp(-dt*14))
end

-- Head, gaze and accessories are independent of the gait and torso.
local function head(p,t,h,a,hit,push,cast)
 local n=p.n
 local nod=sin(p.t*3.77)*.026+p.tilt*.37+push*p.aim*.14-hit*.22-cast*.11
 local drag=sin(p.leg*2-.84)*p.run*.09+p.tilt*.71
 local twitch=max(0,sin(p.t*2+n))^14*.32
 g.push()
 g.translate(.1+push*.46,-3.2+sin(p.t*3.77)*.23)
 g.rotate(nod)
 if t.ear then
  for s=-1,1,2 do
   local bunny=n==5
   local angle=drag+s*(.11+twitch+.34*cast+.24*hit)+p.zip*.35
   if not bunny then angle=angle*.62 end
   local l=bunny and 4 or 2
   sprite(s==1 and t.farEar or t.ear,s*(bunny and 3.25 or 5.2)+sin(angle)*l,-3.5-cos(angle)*l,-s,angle,nil,a,1)
  end
 end
 sprite(t[face[n]],0,0,1,0,nil,a)
 local blink=(p.t+n*.3)%3.51
 local closed=hit>.52 or (blink<.115 and cast<.15)
 for s=-1,1,2 do
  local x=s*(n==4 and 4.65 or 3.75)
  local y=.97+p.aim*.43*push
  local color=n==6 and ((s==1)~=(h.blue==true) and ice or gold) or eyes[n]
  if closed then
   line(x-s*1.3,y-.5,x+s*1.1,y+.42,1,color,a)
  else
   local z=2.84-p.zip*.9+cast*.46
   box(x-1.46,y-z/2,2.92,z,color,a)
   if n~=5 then box(x-.18+push*.34,y-.81,.88,1.84,edge,a) end
   box(x-.85,y-z*.5,.87,.9,white,a)
  end
 end
 local bounce=sin(p.t*3.77-.8)*.24-.74*cast
 if n==1 then sprite(t.cap,-1,-6.6+bounce,1,-.12+drag*.55,nil,a)
 elseif n==2 then sprite(t.hat,-.15,-6.55+bounce,1,.06+drag*.44,nil,a)
 elseif n==3 then sprite(t.crest,-1,-6.45+bounce,1,drag*.88,nil,a)
 elseif n==4 then
  sprite(t.lamp,0,-5.44,1,0,nil,a)
  star(0,-6,1.75+cast*5+push*2+sin(p.t*6)*.56,white,a)
 elseif n==6 then
  star(0,-2.89,1.25+cast*2,h.blue and ice or gold,a)
 end
 g.pop()
end

local function trail(p,t,h,a,cast)
 local n=p.n
 local flow=sin(p.t*5)+sin(p.leg-.62)*p.run
 local z=p.zip+p.run*.5
 if n==6 then
  for i=1,3 do
   local k=i-2
   local angle=k*(.68+cast*.38)+.28*sin(p.t*4+i)+z*.3
   local len=5+cast*2
   local fur=(i==2)~=(h.blue==true) and t.farFur or t.fur
   sprite(fur,-5-cos(angle)*len,4+sin(angle)*len,1.2,-angle-.54,nil,a)
  end
 elseif n==5 then
  circ(-5,6,2.93,edge,a) circ(-5,5.7,2.3,white,a)
 else
  local x,y=-3,6
  for j=1,5 do
   local angle=.74-j*.46+flow*.27+z*.18
   x,y=x-2*cos(angle),y+2*sin(angle)
   local c=n==4 and (j%2==1 and orange or shadow) or (j==5 and inks[n] or coat[n])
   local w=n==4 and 5 or 3
   box(x-w/2-.67,y-w/2-.67,w+1.34,w+1.34,edge,a)
   box(x-w/2,y-w/2,w,w,c,a)
  end
 end
 local x,y=-3,1.2
 for j=1,3 do
  local xx=x-2.35-z*.82
  local yy=y+sin(p.t*7-j+p.run*2)*.94+.91-z
  line(x,y,xx,yy,3.1,edge,a) line(x,y,xx,yy,1.9,inks[n],a)
  x,y=xx,yy
 end
end

local function prop(p,t,h,a,u,v,push,cast)
 local n=p.n
 local spin=sin(p.t*6)
 if n==1 then
  local m=cast>.03 and 2 or 0
  for i=-m,m do
   local angle=i*.41*cast+.39+push*.96
   sprite(t.card,u+sin(angle)*3,v-cos(angle)*3,1,angle,nil,a)
  end
 elseif n==2 then
  local angle=.22+push*.91-cast*.46
  local dx,dy=sin(angle),-cos(angle)
  sprite(t.wand,u+dx*3,v+dy*3,1,angle,nil,a)
  local x,y=u+dx*5,v+dy*5
  star(x,y,1.6+cast*3+spin*.56,white,a)
  if cast+push>.23 then
   for i=1,4 do
    local xx=x+dx*2+dy*(-1)^i*1.7
    local yy=y+dy*2-dx*(-1)^i*1.7
    line(x,y,xx,yy,1.45,blue,a) line(x,y,xx,yy,.68,white,a)
    x,y=xx,yy
   end
  end
 elseif n==3 then
  sprite(t.shield,u+.65,v,1+cast*.43,.17-push*.7+cast*.43,nil,a)
  if cast>.05 then ring(u+.65,v,5+cast*4,1,mint,cast*a) end
 elseif n==4 then
  sprite(t.pack,u,v,.96,.18+push*.85,nil,a)
  local fuse=4+2*cast
  line(u,v-2,u+1,v-fuse,1,edge,a)
  star(u+1,v-fuse,2+spin*.75+cast*3,gold,a)
 elseif n==5 then
  local x,y=u+1,v-2
  local rad=2.8+cast*3
  circ(x,y,rad,shadow,a) ring(x,y,rad,1,gold,a)
  for i=0,1 do
   local k=p.t*(1+i*4)-cast*6
   line(x,y,x+sin(k)*rad*(.58+i*.26),y-cos(k)*rad*(.58+i*.26),.84,ice,a)
  end
  if cast>.01 or push>.01 then
   for i=0,3 do
    local k=p.t*5+i*pi*.5
    star(x+sin(k)*(rad+1.25),y-cos(k)*(rad+1.25),1.86*max(push,cast),ice,a)
   end
  end
 else
  for i=0,1 do
   local x,y=u+2+sin(p.t*4+i*pi)*cast*4,v-2+spin*.5-i*3
   local c=(i==1)==(h.blue==true) and red or ice
   local z=2+push+i*.45+cast
   circ(x,y,z,c,a) star(x,y-.78,z*1.75,c,a) star(x,y,z*.92,white,a)
  end
 end
end

-- x,y is the hit centre. Timers kick, flash and heroAction belong to the caller.
function actorDraw(r,x,y,scale,alpha)
 local p=actor(r)
 if not art[p.n] then initActors() end
 local n,h,a=p.n,r.hero or {},alpha or 1
 local t=art[n]
 local k=(scale or 2.6)*.94
 local cast=sin(pi*clamp((r.heroAction or 0)/.45,0,1))
 local hit=(p.wound/.255)^2
 local f=1-p.attack/.157
 local push=f<.15 and f/.15 or ((1-f)/.85)^2
 local gait=p.run*(1-p.zip)
 local jump=cast*(n==3 and -.85 or n==4 and .56 or 2.4)
 local bounce=n==5 and 1.84 or n==3 and .74 or 1.24
 local bob=sin(p.t*3.77)*.38-(.38+bounce*sin(p.leg)^2)*gait-jump+hit*.78+p.zip*.9
 bob=bob+.52*sin(pi*p.turn/.085)
 local recoil=push*.8-hit*1.9+p.zip*1.1
 g.push("all")
 g.translate(x,y)
 g.scale(k*p.face,k)
 g.setLineStyle("rough")
 for s=-1,1,2 do
  local stride=s*sin(p.leg)*gait
  local lift=max(0,s*cos(p.leg))*gait
  local tx=s*2.58*(1-gait)+stride*5.74+p.zip*(s*2.76-5.4)-hit
  local ty=9.21-lift*3.2-p.zip*(s==-1 and 3 or -.48)-max(0,jump)*(1-s*.48)
  ty=ty-min(1,gait+p.zip)*s*.28-sin(p.leg)^2*gait*.48
  line(s*2+recoil,bob+5,tx,ty,3.4,edge,a)
  sprite(t.foot,tx,ty,1,-.43*stride+.73*lift-p.zip*.47,s==-1 and "c7c4ec" or nil,a)
 end
 g.translate(recoil,bob)
 g.rotate(p.twist-hit*.26+push*.09)
 trail(p,t,h,a,cast)
 sprite(t.coat,0,4.53,1,0,nil,a)
 sprite(t.cape,0,1.88,1,.05*sin(p.t*4),nil,a)
 head(p,t,h,a,hit,push,cast)
 for s=-1,1,2 do
  local swing=-s*sin(p.leg-.28)*gait
  local front=s==1
  local u=s*5.3+swing*2.95+push*(front and 5.2 or -1.14)-p.zip*(front and -1.25 or 3.8)+cast*s*2.56
  local v=4.55+sin(p.t*3.77-1)*.54-abs(swing)*1.47-p.zip*1.47-hit*3.1
  if front then
   v=v+push*(p.aim*6-2+p.side*.77)-cast*(n==4 and -2 or n==3 and 1 or 5)
  else
   v=v-cast*(n==4 and 5 or n==1 and 1.5 or 3.7)
  end
  line(s*3.88,3.22,u,v,3.94,edge,a)
  line(s*3.88,3.22,u,v,2.35,coat[n],a)
  sprite(t.paw,u,v,1,s*.35+swing*.52,nil,a)
  if front then prop(p,t,h,a,u,v,push,cast) end
 end
 g.pop()
end
