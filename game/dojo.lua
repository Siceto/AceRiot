-- An isolated, no-stakes session using the normal combat update and renderer.
local original
local slotA,slotB=0,0
local shades={"ffd479","ff8c77","6fc7ff","8de9ff","92e778","57e9ae","ffdc65","ffbc68"}
local function trial(n)
 local r=R
 if n==0 then slotA,slotB=0,0
 elseif n then
  if n==slotA then slotA=0
  elseif n==slotB then slotB=slotA slotA=0
  else slotA,slotB=slotB,n end
 end
 r.demo=slotB r.comboLabel=nil
 r.wild=nil
 for j=1,8 do r.lv[upgrades[j+24][5]]=(slotA==j or slotB==j) and 2 or 0 end
 for j=49,#recipes do
  local p=recipes[j]
  local on=slotA~=0 and ((p[1]==24+slotA and p[2]==24+slotB) or (p[2]==24+slotA and p[1]==24+slotB))
  r.synergy[j]=on
  if on then r.comboLabel=p end
 end
 r.comboT=0 r.grace=1 r.bannerLife=0
end
function practiceStart()
 if not original then
  original=save
  save={}
  for k,v in pairs(original) do save[k]=v end
  for _,key in ipairs({"hp","damage","luck","speed","magnet","hard","retry"}) do save[key]=0 end
 end
 startRun(true)
 R.practice=true R.need=1e9 R.maxhp=999 R.hp=999 R.inv=0
 R.hero.charge=1
 R.nextGroup=0
 trial()
 changeMode("play")
end
function practiceEnd()
 if not original then return end
 local screen=save.full
 save=original original=nil save.full=screen
 home()
end
function inPractice() return original~=nil end
function practiceWave(r,dt,spawn)
 r.hp=r.maxhp r.streak=0 r.rush=0
 local h=r.hero
 if h.id~=4 and h.id~=6 and h.span<=0 then h.charge=min(1,h.charge+dt*.33) end
 if h.id==6 and not h.blue then h.charge=min(1,h.charge+dt*.24) end
 if r.time<r.nextGroup then return end
 r.nextGroup=r.time+.66
 for _,e in ipairs(r.foes) do
  if (r.x-e.x)^2+(r.y-e.y)^2>603^2 then e.dead=true end
 end
 if #r.foes<16 then
  local a=r.time*1.72
  for j=-1,1 do
   local e=spawn(j==0 and 4 or 1,r.x+cos(a+.27*j)*346,r.y+sin(a+.27*j)*199)
   e.hp=j==0 and 114 or 52 e.max=e.hp e.speed=66
  end
 end
 if h.id==3 then
  for j=-1,1 do
   local ang=(r.time*1.76+j*.22)
   table.insert(r.bullets,{x=r.x+346*cos(ang),y=r.y+346*sin(ang),vx=-184*cos(ang),vy=-184*sin(ang),life=3.6,r=7})
  end
 end
end
function practiceKey(k)
 if k=="escape" or k=="p" then practiceEnd()
 elseif k=="tab" or k=="q" then save.deck=save.deck%6+1 practiceStart() sfx("fan",.48)
 elseif k=="c" then local i=R.demo%8+1 trial(0) trial(i) sfx("tap",.45)
 elseif tonumber(k) and tonumber(k)<=8 then trial(tonumber(k)) sfx("tap",.45)
 elseif k=="e" then heroUse()
 elseif k=="space" or k=="lshift" or k=="rshift" then dash() end
end
function practiceMouse(b)
 if b==2 then dash() return end
 if b~=1 then return end
 if my<118 then
  if mx>1080 then practiceEnd()
  elseif mx<422 then practiceKey("q") else heroUse() end
 elseif my>579 then
  for j=0,8 do if abs(mx-(112+j*132))<63 then practiceKey(tostring(j)) return end end
 end
end
function drawPractice(r)
 local id=r.hero.id
 local d=decks[id]
 local meter,label,c,ready=heroMeter(r)
 panel(23,18,398,90,ink,d[3])
 txt(d[1],43,44,23,d[3],"l",2)
 txt("Q 换角色",402,44,17,dim,"r")
 txt(d[6],43,81,19,paper,"l",1,1,362)
 panel(435,18,629,90,ink,ready and c or "665572")
 txt("E  "..label,458,44,21,ready and c or white,"l",2)
 txt(d[7],458,81,20,paper,"l",1,1,583)
 box(727,41,311,7,night,1,2)
 if meter>0 then box(727,41,311*meter,7,c,1,2) end
 panel(1078,18,180,90,ink,teal)
 txt("练习场",1168,44,23,mint,nil,1)
 txt("Esc 退出",1168,80,18,paper)
 local u=r.demo>0 and upgrades[24+r.demo]
 local help={"配合重拳，挥拳时多甩一把锯子。","试试藤蔓，把敌人拉到拳头底下。","再种上地雷花，爆炸时还能引雷。","装上卫星，两个地方同时发出声波。","用藤蔓把敌人拉到花丛里。","和重拳一起用，抓住了就补一拳。","加上雷云，光束命中时能引雷。","装上回旋锯，卫星也能切割敌人。"}
 local line1="按 1 到 8 试用技能。可以同时选两项，再按同一个数字就能卸下。"
 if r.comboLabel then
  line1=r.comboLabel[3].."    "..r.comboLabel[4]
 elseif u then
  line1=u[1].."    "..u[2].."。"..help[r.demo]
 end
 panel(127,543,1026,45,ink,r.comboLabel and gold or "514b70",9)
 txt(line1,640,565,20,r.comboLabel and gold or u and shades[r.demo] or paper,nil,1,1,992)
 for j=0,8 do
  local on=r.demo==j or j>0 and slotA==j local x=112+j*132
  local colr=shades[j] or d[3]
  local k=j>0 and upgrades[j+24]
  local y=on and 593 or 600
  panel(x-59,y,118,77,on and "38345d" or ink,on and colr or "524768",9)
  num(j,x-42,y+16,23,on and gold or dim)
  if k then
   g.push() g.translate(x+4,y+24) g.scale(.375) wildIcon(24+j) g.pop()
  else star(x,y+24,15,colr) end
  txt(k and k[1] or "只用普攻",x,y+58,18,on and colr or paper,nil,nil,1,109)
 end
 txt("WASD  移动      空格  冲刺      E  角色技能      1 到 8  选两项搭配      0  清空      练习不计入战绩",640,702,16,dim,nil,1)
end
