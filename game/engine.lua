-- The first tile sets the trigger. Cards resolve in order, at the same target.
local E={
 {"火瓶",orange,"点燃地面，持续灼烧","fire"},
 {"水球","49d3fe","冲退敌人，冲走红弹","splash"},
 {"冰柱","94fff5","冻结周围，刺穿敌群","freeze"},
 {"闪电",gold,"击中目标，跳向近敌","zap"},
 {"铁球","f5badd","震击地面，炸出弹片","break"},
 {"旋风",mint,"持续吸引附近敌人","warp"}
}
local triggers={
 {"发牌 7 轮",7},{"移动 560 步",560},{"冲刺 1 次",1},{"拾取 9 颗",9},{"击破 7 个",7},{"近敌 1 秒",1}
}
-- Every pair is symmetric. Reaction order still matters for triples.
local pairsFX={
 [12]={"蒸汽爆破","大范围震退并清弹"},
 [13]={"冷热开裂","冻结后炸出追踪冰片"},
 [14]={"雷火连爆","沿电弧连续引爆敌人"},
 [15]={"熔炉","向八个方向发射爆弹"},
 [16]={"火龙卷","聚怪并持续喷火"},
 [23]={"冰湖","大范围冻结并减速"},
 [24]={"导电水面","水面反复向外放电"},
 [25]={"水炮","四条高压水柱清弹"},
 [26]={"漩涡","向中心吸引宝石和小怪"},
 [34]={"碎冰雷","冻结目标，追加落雷"},
 [35]={"碎冰锤","对范围内的敌人造成重击"},
 [36]={"暴风雪","冻结并旋转发射冰晶"},
 [45]={"电磁炮","瞄准最强敌人发射贯穿炮"},
 [46]={"雷暴","吸住敌人并连续落雷"},
 [56]={"碎铁风暴","持续射出旋转弹片"}
}
local function pair(a,b) return min(a,b)*10+max(a,b) end
function tileGlyph(id,x,y,s,t)
 local c=E[id][2]
 local a=t or T
 g.push() g.translate(x,y) g.scale(s)
 if id==1 then
  poly(red,-32,12,-23,-26,-12,-12,5,-51,18,-20,24,-26,33,16,18,37,-19,37)
  poly(orange,-24,17,-13,-2,-9,6,3,-30,21,11,18,28,-10,34)
  poly(gold,-13,19,2,-4,13,23,3,35,-9,33)
 elseif id==2 then
  poly(blue,-32,9,1,-48,31,8,17,34,-17,34)
  circ(0,11,31,blue) circ(0,12,24,c) circ(-9,4,7,white)
  ring(0,14,35+sin(a*3)*4,2,white,.55)
 elseif id==3 then
  for j=1,6 do g.rotate(pi/3)
   line(0,0,0,46,6,c) line(-13,21,0,33,5,white) line(0,33,13,21,5,white)
  end
  circ(0,0,11,blue) star(0,0,14,white)
 elseif id==4 then
  poly(orange,0,-40,32,-40,10,-6,28,-6,-22,48,-6,10,-27,10)
  poly(gold,-5,-44,27,-44,4,-11,20,-11,-20,36,-9,4,-31,4)
  star(18,-36,9,white)
 elseif id==5 then
  g.rotate(a*.7)
  for j=1,8 do g.rotate(pi/4) poly(paper,-9,30,0,47,9,30) end
  circ(0,0,35,c) circ(0,0,30,"624479") circ(-6,-6,21,lilac)
  circ(-11,-12,9,white)
 else
  for j=1,4 do
   local ang=j*pi*.5+a*2
   for k=1,11 do
    local d=9+3*k circ(d*cos(ang+.133*k),d*sin(ang+.133*k),8-k*.54,k>7 and white or c)
   end
  end
 end
 g.pop()
end
local function append(list,values) for _,v in ipairs(values) do list[#list+1]=v end end
append(upgrades,{
 {"火焰瓶","朝敌群抛出火瓶","升级提高伤害与频率",1,"flask",4},
 {"赏金标记","标记最强敌人，增伤 40%","每级再加 15%，击杀爆开",1,"bounty",4},
 {"冰锥","冻结一片敌人","升级提高伤害与频率",2,"icicle",4},
 {"水炮","水浪推开敌人和红弹","升级提高伤害与频率",2,"water",4},
 {"龙卷风","聚拢敌人，持续造成伤害","升级提高伤害与频率",3,"tornado",4},
 {"弹簧板","冲刺起点留下弹簧板","踩上去触发扇形连射",3,"spring",4},
 {"流星锤","砸出一圈飞散的铁片","升级提高伤害与频率",4,"mallet",4},
 {"弹射飞牌","直射飞牌命中后弹向近敌","每级增加一次弹射",4,"bounce",3}
})
append(sigils,{
 {"水上漂","水路","每次冲刺在终点轰出水球","同时推开敌人和红弹",blue},
 {"火柴盒","引燃","每 5 次暴击点燃目标脚下","火焰可触发元素反应",orange},
 {"蓄电池","放电","拾取 12 颗宝石","在近敌身上释放闪电",gold},
 {"碎铁甲","受击","受伤时砸下两颗铁球","震开围攻并反击",lilac},
 {"冰鞋","滑行","每移动 710 步","在追兵脚下升起冰柱","94fff5"},
 {"风眼","卷入","狂潮开始时呼出旋风","额外吸附附近宝石",mint},
 {"回头客","接龙","接龙打完后追加一次首牌","追加伤害为 55%",gold},
 {"空手套牌","擦弹","贴近红弹后躲开可收走它","四条 A 充能 3 点",mint},
 {"复印机","复印","每发牌 5 轮","原地留下短暂的自动炮台",orange},
 {"背后偷袭","夹击","每次冲刺后 2 秒内","从敌人背后追加飞牌",blue},
 {"紧急出口","保险","每幕首次生命低于 35%","清弹并回复 22 点生命",red},
 {"双倍押注","高风险","四条 A 不再清除红弹","改为连发两次，伤害各 85%",lilac}
})
append(recipes,{
 {-17,19,"冰面滑行","冲刺的水球会接一根冰柱",mint},
 {-18,17,"野火","火柴盒会在另一处敌群补点一次火",orange},
 {-19,20,"漏电","蓄电池放电前先泼水",blue},
 {-20,16,"钢盔","碎铁甲触发后额外无敌 1 秒",gold},
 {-21,10,"冰刀","冰鞋每移动 420 步就发动",mint},
 {-22,21,"双风眼","进入狂潮时同时制造两个旋风",mint},
 {-23,6,"三连发","首牌追加两次",gold},
 {-24,11,"偷天换日","收走红弹时额外获得经验",mint},
 {-25,1,"双联炮","复印机的炮台同时发射两张牌",orange},
 {-26,7,"前后夹击","背后的飞牌增加两次穿透",blue},
 {-27,3,"救护车","紧急出口改为恢复半血",red},
 {-28,13,"四条暴击","第二次清场的伤害必定暴击",lilac},
 {17,21,"引火风","龙卷风起手点火，直接形成火龙卷",orange},
 {18,24,"定向弹射","弹射会优先飞向赏金目标并加倍伤害",gold},
 {19,23,"砸冰","流星锤砸落前先冻结目标",blue},
 {20,5,"带电水炮","水炮落地时追加闪电",gold},
 {22,15,"弹簧花火","弹簧板同时发射一圈星芒",lilac},
 {-3,22,"分身弹跳","分身也能压下弹簧板",mint},
 {-1,24,"回程加速","弹射后返程的飞牌伤害翻倍",gold},
 {-7,18,"重力标记","黑洞总跟着赏金目标移动",lilac},
 {-12,17,"火雨","陨石落地留下可反应的火焰",orange},
 {-2,23,"碎铁弹","流星锤改为发射追踪碎片",mint},
 {-11,20,"泡泡星","每波星群追加一颗水球",blue},
 {-13,22,"幸运弹簧","掷出 5 或 6 时在原地自动弹射",gold}
})
local autoElements={[17]=1,[19]=3,[20]=2,[21]=6,[23]=5}
function specialIcon(index,sigil)
 local n=sigil and index-16 or index
 local e=sigil and ({2,1,4,5,3,6})[n] or not sigil and autoElements[n]
 if e then tileGlyph(e,0,0,1) return end
 local c=sigil and sigils[index][5] or suits[upgrades[index][4]]
 if n==7 then
  for j=-1,1 do sprite(ace,j*27,4,2.48,.29*j,gold) end
  line(-42,-30,27,-30,4,mint) poly(mint,-47,-30,-30,-43,-30,-17)
 elseif n==8 then
  ring(0,0,35,3,c) sprite(cats[1],0,0,2.45)
  circ(39*cos(T*3),39*sin(T*3),10,red)
 elseif n==9 then
  for j=-1,1 do sprite(ace,26*j,-11*j,2.6,.14*j,c) end
 elseif n==10 then
  sprite(foes[1],0,0,2.4) for _,j in ipairs({-1,1}) do sprite(ace,j*(45+6*sin(T*4)),0,1.9,j*1.57,c) end
 elseif n==11 then
  box(-36,-45,72,90,mint,1,6) box(-30,-38,60,76,ink) sprite(pips[1],0,0,5,0,red)
 elseif n==12 then
  num("2x",0,0,72,gold,nil,3) star(38,-27,13,white)
 elseif n==18 then
  sprite(foes[4],0,0,2.5) ring(0,0,39,4,red)
  for j=1,4 do g.rotate(pi*.5) line(0,26,0,49,5,paper) end
 elseif n==22 then
  for j=1,4 do line(-23,12*j-33,23,12*j-28,5,c) end
  box(-34,-27,68,9,paper) box(-32,24,64,9,paper) sprite(ace,0,-39,1.34,-.18)
 else
  line(-53,30,-11,-33,5,gold) line(-11,-33,39,15,5,gold)
  for j,p in ipairs({{-53,30},{-11,-33},{39,15}}) do sprite(ace,p[1],p[2],1.5,T*.55) end
 end
end
function slotLimit(r) return min(7,r.stage+4) end
function foundryStart(r)
 r.visited={}
 r.queue={} r.links={} r.pools={} r.pads={} r.units={} r.nextCast=0 r.charged=0 r.cycle=0 r.chainHits=0
 r.cooldown={} r.buys={} r.slotCount=0 r.treasure=0 r.reactCount=0 r.seal={} r.seals={}
 r.prevX=r.x r.prevY=r.y r.travel=0 r.stroke=0 r.volts=0 r.onFire=0 r.bypass=0 r.lastTier=0
 r.boost=0 r.risk=0 r.chainTurns=0 r.excursion=0
end
local function enqueue(r,i,x,y,p,delay)
 if #r.queue<54 then r.queue[#r.queue+1]={i=i,x=x,y=y,p=p or 1,at=r.time+(delay or .001)} end
end
function roomSpell(r,id,x,y,p) enqueue(r,id,x,y,p) end
function foundryBolt(r,e)
 if r.time<(r.cooldown.arc or 0) then return end
 for _,f in ipairs(r.pools) do
  if f.id<7 and f.id~=4 and not f.used and (f.x-e.x)^2+(f.y-e.y)^2<(f.rad+36)^2 then
   r.cooldown.arc=r.time+2.4 enqueue(r,4,f.x,f.y,.51) return
  end
 end
end
local function target(r) return HeroAPI.closest(r.x,r.y,640) or r end
local function addCharge(r,trigger,n)
 local a=r.links[1]
 if a and a.tr==trigger then r.charged=min(triggers[a.tr][2],r.charged+n) end
end
function cycleChain()
 local r=R
 if #r.links<2 or r.time<r.cycle then return end
 table.insert(r.links,table.remove(r.links,1))
 r.charged=0 r.cycle=r.time+.35
 sfx("fan",.55) HeroAPI.banner("起手   "..triggers[r.links[1].tr][1],E[r.links[1].id][2],.85)
end
local function fireChain(r,free)
 if #r.links==0 then return end
 local b=target(r)
 if b==r then r.freeChain=free return end
 r.freeChain=nil
 if not free then
  r.charged=0 r.nextCast=r.time+(r.seal[1] and 1.35 or 2.05)
 end
 r.chainHits=r.chainHits+1
 r.pulseAt=r.time
 local gain=(1+.14*min(r.stage-1,4))*(r.seal[1] and 1.26 or 1)
 for j,card in ipairs(r.links) do enqueue(r,card.id,b.x,b.y,gain,.19*(j-1)) end
 if r.k[23] then
  for j=1,(r.synergy[31] and 2 or 1) do enqueue(r,r.links[1].id,b.x,b.y,gain*.55,.19*(#r.links+j-1)) end
 end
end
function linkDraft()
 local r=R
 r.lastTier=r.stage r.choose={} r.charged=0
 local routes={}
 if r.stage>1 then
  for i=1,#rooms do if not r.visited[i] then routes[#routes+1]=i end end
 end
 local tags,els={1,2,3,4,5,6},{1,2,3,4,5,6}
 for _,a in ipairs(r.links) do
  for i,v in ipairs(els) do if v==a.id then table.remove(els,i) break end end
  for i,v in ipairs(tags) do if v==a.tr then table.remove(tags,i) break end end
 end
 for i=1,3 do
  r.choose[i]={id=table.remove(els,rnd(#els)),tr=table.remove(tags,rnd(#tags)),room=#routes>0 and table.remove(routes,rnd(#routes)) or nil}
 end
 changeMode("link") sfx("fan",.65)
end
function takeLink(i)
 local r=R
 local a=r.choose[i] if not a or mode~="link" then return end
 r.links[#r.links+1]=a
 if a.room then openRoom(r,a.room) end
 r.grace=1.05 r.inv=max(.86,r.inv) r.charged=0
 changeMode("play") sfx("deal",.72)
 fireChain(r,true)
end
local function inrange(v,x,y,rad)
 return (v.x-x)^2+(v.y-y)^2<(rad+(v.rad or 0))^2
end
local function strike(r,x,y,rad,dmg,ice,push)
 local a=HeroAPI
 for _,e in ipairs(r.foes) do
  if not e.dead and inrange(e,x,y,rad) then
   if ice and e.kind~=6 then e.frost=max(ice,e.frost or 0) end
   local dx,dy=dir(e.x-x,e.y-y)
   a.hit(e,dmg,dx*(push or .4),dy*(push or .4),true)
  end
 end
end
local function clean(r,x,y,rad)
 for j=#r.bullets,1,-1 do if inrange(r.bullets[j],x,y,rad) then table.remove(r.bullets,j) end end
end
local function shoot(r,x,y,n,p,c,home,queen)
 for k=1,n do
  if #r.cards>=220 then break end
  HeroAPI.projectile(x,y,tau*k/n+r.time*2,p,c,true,home)
  if queen then r.cards[#r.cards].queen=true end
 end
end
local function spark(r,x,y,damage,repeats,blast)
 local a=HeroAPI local seen={}
 for j=1,repeats do
  local b=a.closest(x,y,j==1 and 290 or 205,seen)
  if not b then break end
  seen[b]=true
  a.fx("arc",x,y,.19,gold,1,b.x,b.y) x,y=b.x,b.y
  if blast then a.fx("wave",x,y,.25,orange,61) strike(r,x,y,61,damage*.6) end
  a.hit(b,damage,0,0,true)
 end
end
local function beam(r,x,y,p,cross)
 local a=HeroAPI local v=math.atan2(r.dy,r.dx)
 if not cross then
  local best
  for _,e in ipairs(r.foes) do
   if not e.dead and inrange(e,x,y,710) and (not best or e.hp>best.hp) then best=e end
  end
  if best then v=math.atan2(best.y-y,best.x-x) end
 end
 for j=1,(cross and 2 or 1) do
  v=v+(j==2 and pi/2 or 0)
  local dx,dy=cos(v),sin(v)
  local d=cross and 348 or 706
  a.fx("ray",x-d*dx,y-d*dy,.32,cross and mint or gold,1.8,x+d*dx,y+d*dy)
  for _,e in ipairs(r.foes) do
   if not e.dead and abs((e.x-x)*dy-(e.y-y)*dx)<e.rad+23 and inrange(e,x,y,d) then a.hit(e,p,dx,dy,true) end
  end
  if cross then
   for k=#r.bullets,1,-1 do local b=r.bullets[k]
    if inrange(b,x,y,d) and abs((b.x-x)*dy-(b.y-y)*dx)<35 then table.remove(r.bullets,k) end
   end
  end
 end
end
local function pool(r,x,y,id,c,p,rad,life)
 if #r.pools>=15 then table.remove(r.pools,1) end
 local b={x=x,y=y,id=id,c=c,p=p,rad=rad,start=r.time,untilT=r.time+life,next=r.time+.16}
 r.pools[#r.pools+1]=b return b
end
local function cast(r,b)
 local a=HeroAPI local id,x,y,p=b.i,b.x,b.y,b.p
 local c=E[id][2] local other
 for j=#r.pools,1,-1 do
  local old=r.pools[j]
  if old.id<7 and old.id~=id and not old.used and old.untilT>r.time and inrange(old,x,y,min(119,old.rad+34)) then
   other=old.id old.used=true break
  end
 end
 local radius=({86,128,95,68,89,144})[id]
 local mark=pool(r,x,y,id,c,p,radius,id==1 and 2.2 or id==6 and 1.93 or 1.51)
 a.fx("wave",x,y,.35,c,radius) a.burst(x,y,c,6,162)
 sfx(E[id][4],.34,1,x)
 if id==1 then strike(r,x,y,89,22*p)
 elseif id==2 then strike(r,x,y,128,27*p,nil,2.5) clean(r,x,y,122)
 elseif id==3 then strike(r,x,y,97,29*p,.82)
 elseif id==4 then spark(r,x,y,p*30,4)
 elseif id==5 then
  strike(r,x,y,90,36*p) shoot(r,x,y,7,13*p,c,r.synergy[46])
 else strike(r,x,y,113,16*p) end
 if not other then return end
 local key=pair(id,other)
 local desc=pairsFX[key]
 r.reactCount=r.reactCount+1 save["pair"..key]=1
 r.reaction=desc[1] r.reactUntil=r.time+1.24 r.reactColor=c
 if r.seal[3] then r.pot=min(60,r.pot+4) end
 a.fx("wave",x,y,.43,gold,166) a.shake(3.5)
 a.fx("text",x,y-21,.74,gold,desc[1])
 sfx("mirror",.44,1,x)
 if key==12 then clean(r,x,y,221) strike(r,x,y,221,p*51,nil,4)
 elseif key==13 then strike(r,x,y,160,30*p,.82) shoot(r,x,y,7,p*18,mint,true)
 elseif key==14 then spark(r,x,y,29*p,6,true)
 elseif key==15 then shoot(r,x,y,8,p*14,orange,false,true)
 elseif key==23 then strike(r,x,y,232,39*p,1.66) pool(r,x,y,key,blue,p,196,2.7)
 elseif key==24 then pool(r,x,y,key,gold,p,145,1.54)
 elseif key==25 then beam(r,x,y,p*80,true)
 elseif key==34 then
  strike(r,x,y,154,40*p,.96)
  for _,e in ipairs(r.foes) do if e.frost and inrange(e,x,y,154) then e.strike=true end end
  spark(r,x,y,p*22,4)
 elseif key==35 then strike(r,x,y,167,136*p,nil,2.8) a.shake(6) sfx("thunder",.43,1,x)
 elseif key==45 then beam(r,x,y,p*141,false)
 else
  mark.used=false
  pool(r,x,y,key,E[key<20 and 1 or floor(key/10)][2],p,167,1.77)
  if key==26 then for _,v in ipairs(r.gems) do if inrange(v,x,y,495) then v.f=true end end end
 end
end
local function pools(r,dt)
 local a=HeroAPI
 for j=#r.pools,1,-1 do
  if mode~="play" or r.stage~=r.lastTier then return end
  local f=r.pools[j] local id,x,y=f.id,f.x,f.y
  if r.time>f.untilT then table.remove(r.pools,j)
  elseif r.time>=f.next then
   f.next=r.time+.32
   if id==1 or id==16 then strike(r,x,y,f.rad,(id==16 and 18 or 8)*f.p) a.burst(x,y,orange,3,134)
   elseif id==24 or id==46 then spark(r,x,y,f.p*18,3)
   elseif id==23 or id==36 then strike(r,x,y,f.rad,f.p*6,.38)
   elseif id==26 then strike(r,x,y,f.rad,f.p*14)
   elseif id==6 then strike(r,x,y,f.rad,f.p*5) end
   if id==56 or id==36 then shoot(r,x,y,4,16*f.p,f.c,false) end
  end
  if id==6 or (id>10 and id%10==6) then
   for _,e in ipairs(r.foes) do
    if not e.dead and e.kind~=6 and inrange(e,x,y,f.rad) then
     local k=min(.16,dt*(id==26 and 4.9 or 2.52))
     e.x=e.x+(x-e.x)*k e.y=e.y+(y-e.y)*k
    end
   end
  end
 end
end

local offers={
 {"急速接龙","接龙加快且伤害提高 26%","普通发牌慢 20%",lilac},
 {"双面胶","每轮额外投两张飞牌","最大生命减少 24%",red},
 {"备用电源","每次元素反应给四条 A 充能 4 点","击破只提供一半充能",gold},
 {"贴身生意","160 步内伤害提高 75%","远处伤害降低 25%",orange},
 {"买命钱","每 16 次击破回 3 点生命","结算少拿 30% 筹码",mint},
 {"超轻装","冲刺冷却缩短 40%","受伤时多扣 6 点生命",blue},
 {"孤注一掷","半血及以下伤害翻倍","签下立刻失去当前一半生命",red},
 {"慢动作","敌方红弹飞行速度降低 36%","移动速度降低 12%",blue},
 {"赌场常客","额外获得 3 次换牌和 25 枚筹码","失去 16 点生命上限",gold},
 {"玻璃弹珠","暴击率额外提升 28%","受到的治疗减半",lilac}
}
local function treasure(r,dt)
 if r.treasure~=r.stage and r.timer>=16 and not r.boss then
  local a=math.atan2(r.dy,r.dx)+(rnd()-.5)*1.94
  r.treasure=r.stage
  r.chest={x=r.x+360*cos(a),y=r.y+242*sin(a),v=0,endT=r.time+18}
  HeroAPI.banner("金色牌桌   圈内停留可选奖励",gold,1.75)
 end
 local h=r.chest if not h then return end
 if r.time>=h.endT or r.boss then r.chest=nil return end
 h.v=clamp(h.v+(inrange(r,h.x,h.y,91) and dt or -dt*.31),0,1.56)
 if h.v>=1.55 then
  local options={}
  for i=1,#offers do if not r.seal[i] then options[#options+1]=i end end
  r.chest=nil
  if #options<2 then HeroAPI.heal(19) return end
  r.options={table.remove(options,rnd(#options))}
  r.options[2]=table.remove(options,rnd(#options))
  changeMode("contract") sfx("cash",.66)
 end
end
function takePrize(i)
 local r=R
 if mode~="contract" then return end
 if i==3 then HeroAPI.heal(19) r.rolls=r.rolls+1 sfx("heal",.56)
 else
  local id=r.options[i] r.seal[id]=true r.seals[#r.seals+1]=id
  if id==2 then r.maxhp=max(1,floor(r.maxhp*.76))
  elseif id==7 then r.hp=math.ceil(r.hp*.5)
  elseif id==9 then r.rolls=r.rolls+3 r.maxhp=max(1,r.maxhp-16) end
  r.hp=min(r.maxhp,r.hp)
  HeroAPI.stats() sfx("sigil",.72)
 end
 r.inv=max(1,r.inv) r.grace=1.35 changeMode("play")
end
function foundryStats(r)
 local s=r.seal
 if s[1] then r.rate=r.rate*.8 end
 if s[2] then r.fan=r.fan+2 end
 if s[6] then r.cool=r.cool*.6 end
 if s[8] then r.speed=r.speed*.88 end
 if s[10] then r.crit=min(1,r.crit+.28) end
end
function foundryHit(r,e,n,crit)
 if crit and r.k[18] then
  r.onFire=r.onFire+1
  if r.onFire>=5 and (r.cooldown.matches or 0)<r.time then
   r.onFire=0 r.cooldown.matches=r.time+.63
   enqueue(r,1,e.x,e.y,.91)
   if r.synergy[26] then local b=HeroAPI.closest(e.x,e.y,510,{[e]=true})
    if b then enqueue(r,1,b.x,b.y,.83,.13) end
   end
  end
 end
 if e==r.mark then n=n*(1.25+.15*r.lv.bounty) end
 if r.seal[4] then n=n*(inrange(e,r.x,r.y,160) and 1.75 or .75) end
 if r.seal[7] and r.hp*2<=r.maxhp then n=n*2 end
 return n
end
function foundryKill(r,e)
 addCharge(r,5,1)
 if r.seal[5] and r.kills%16==0 then HeroAPI.heal(3) end
 if e==r.mark then r.buried={x=e.x,y=e.y} r.mark=nil end
end
function foundryDash(r)
 addCharge(r,3,1)
 if r.lv.spring>0 then r.pads[#r.pads+1]={x=r.x,y=r.y,at=r.time+.25,exp=r.time+6} end
 if r.k[26] then r.rear=r.time+2 end
 if r.k[17] then
  local x,y=r.x+r.ax*175,r.y+r.ay*175
  enqueue(r,2,x,y,1,.14)
  if r.synergy[25] then enqueue(r,3,x,y,1,.28) end
 end
end
function foundryHurt(r)
 if r.k[20] then
  enqueue(r,5,r.x,r.y,1.2) enqueue(r,5,r.x,r.y,1.1,.31)
  if r.synergy[28] then r.inv=r.inv+1 end
 end
end
function foundryPickup(r)
 addCharge(r,4,1)
 if r.k[19] then
  r.volts=r.volts+1
  if r.volts>=12 then
   r.volts=0 local b=target(r)
   if r.synergy[27] then enqueue(r,2,b.x,b.y,.81) end
   enqueue(r,4,b.x,b.y,1,.1)
  end
 end
end
function foundryShot(r,t)
 addCharge(r,1,1)
 if r.k[25] and r.volley%5==0 and #r.units<4 then
  r.units[#r.units+1]={x=r.x,y=r.y,exp=r.time+2.52,at=r.time}
 end
 if r.rear and r.time<r.rear then
  local dx,dy=dir(t.x-r.x,t.y-r.y)
  if #r.cards<217 then
   HeroAPI.projectile(t.x+dx*60,t.y+dy*60,math.atan2(-dy,-dx),24,blue)
   if r.synergy[34] then r.cards[#r.cards].n=r.cards[#r.cards].n+2 end
  end
 end
end
function foundryBounce(r,c,e)
 if r.lv.bounce<=0 or c.back or c.small or c.home or (c.hops or 0)>=r.lv.bounce then return end
 local m=r.synergy[38] and r.mark
 local b=m and not m.dead and not c.hit[m] and m or HeroAPI.closest(c.x,c.y,274,c.hit)
 if not b then return end
 c.hops=(c.hops or 0)+1 c.n=c.n+1 c.life=max(.33,c.life)
 c.vx,c.vy=dir(b.x-c.x,b.y-c.y) c.a=math.atan2(c.vy,c.vx)
 c.c=gold
 if b==m then c.dmg=c.dmg*2 end
 HeroAPI.fx("wave",e.x,e.y,.18,gold,24)
end
function foundryDrop(r,idx,x,y)
 if idx==1 and r.synergy[45] then enqueue(r,1,x,y,.82)
 elseif idx==2 and r.synergy[47] then enqueue(r,2,x,y,.84)
 elseif idx==3 and r.synergy[48] and r.die.face>=5 then shoot(r,x,y,9,20,mint,false) end
end
local function devices(r)
 local a=HeroAPI
 for j=#r.pads,1,-1 do
  local v=r.pads[j]
  if r.time>v.exp then table.remove(r.pads,j)
  elseif r.time>=v.at then
   local b=a.closest(v.x,v.y,74)
   if b or inrange(r,v.x,v.y,44) or r.synergy[42] and r.shadow and inrange(r.shadow,v.x,v.y,60) then
    local aim=b or a.closest(v.x,v.y,550) or r
    local angle=math.atan2(aim.y-v.y,aim.x-v.x)
    for k=-2-r.lv.spring,2+r.lv.spring do a.projectile(v.x,v.y,angle+k*.23,22+7*r.lv.spring,mint,true,k%2==0) end
    if r.synergy[41] then shoot(r,v.x,v.y,12,17,gold,true) end
    a.fx("wave",v.x,v.y,.26,mint,117) sfx("split",.48) table.remove(r.pads,j)
   end
  end
 end
 for j=#r.units,1,-1 do
  local v=r.units[j]
  if r.time>=v.exp then table.remove(r.units,j)
  elseif r.time>=v.at then
   v.at=r.time+.36
   local t=a.closest(v.x,v.y,499)
   if t then for n=1,(r.synergy[33] and 2 or 1) do
    a.projectile(v.x,v.y,math.atan2(t.y-v.y,t.x-v.x)+(n-1)*.108,17,orange,true)
   end end
  end
 end
end
function foundryStep(r,dt)
 local a=HeroAPI local k=r.k
 if r.stage>r.lastTier then
  r.pools={} r.queue={} r.mark=nil r.buried=nil r.pads={} r.units={}
  if r.stage<=3 then linkDraft() return end
  r.lastTier=r.stage openRoom(r,rnd(#rooms))
 end
 if r.buried then
  local b=r.buried r.buried=nil a.explode(b.x,b.y,99,35+10*r.lv.bounty,gold,false,true)
 end
 if r.lv.bounty>0 and (r.cooldown.mark or 0)<=r.time then
  r.cooldown.mark=r.time+.37
  local top
  for _,e in ipairs(r.foes) do if not e.dead and inrange(e,r.x,r.y,570) and (not top or e.max>top.max) then top=e end end
  r.mark=top
 end
 if r.hole and r.synergy[44] and r.mark then r.hole.x,r.hole.y=r.mark.x,r.mark.y end
 if k[27] and r.hp<=r.maxhp*.35 and r.usedExit~=r.stage then
  r.usedExit=r.stage r.bullets={} r.inv=max(1.21,r.inv)
  a.heal(r.synergy[35] and math.ceil(r.maxhp*.5) or 22) a.fx("wave",r.x,r.y,.4,mint,360) sfx("heal",.61)
 end
 if r.seal[8] or k[24] then
  for j=#r.bullets,1,-1 do local p=r.bullets[j]
   if r.seal[8] and not p.weighted then p.vx=p.vx*.64 p.vy=p.vy*.64 p.weighted=true end
   if k[24] then
    local d=dist(p.x-r.x,p.y-r.y)
    if d<p.r+37 and d>p.r+11 then p.grazed=true end
    if p.grazed and d>p.r+39 then
     table.remove(r.bullets,j) r.pot=min(60,r.pot+3)
     if r.synergy[32] then r.xp=r.xp+2 end
     a.fx("arc",p.x,p.y,.19,mint,.72,r.x,r.y) sfx("gem",.31)
    end
   end
  end
 end
 local walked=dist(r.x-r.prevX,r.y-r.prevY)
 r.prevX,r.prevY=r.x,r.y
 addCharge(r,2,walked)
 if r.links[1] and r.links[1].tr==6 and a.closest(r.x,r.y,214) then addCharge(r,6,dt) end
 if k[21] then
  r.travel=r.travel+walked
  if r.travel>(r.synergy[29] and 420 or 710) then r.travel=0 enqueue(r,3,r.x-52*r.dx,r.y-52*r.dy,1) end
 end
 if k[22] and r.rush>0 and not r.windOn then
  enqueue(r,6,r.x,r.y,1.45)
  if r.synergy[30] then local t=target(r) enqueue(r,6,t.x,t.y,1.26) end
  for _,v in ipairs(r.gems) do if inrange(v,r.x,r.y,610) then v.f=true end end
 end
 r.windOn=r.rush>0
 if r.freeChain then fireChain(r,true) end
 if r.links[1] and r.charged>=triggers[r.links[1].tr][2] and r.time>=r.nextCast then fireChain(r) end
 for _,index in ipairs({17,19,20,21,23}) do
  local u=r.lv[upgrades[index][5]]
  if u>0 and r.time>=(r.cooldown[index] or 0) then
   local v=target(r)
   if v~=r then
    r.cooldown[index]=r.time+(index==21 and 5.32 or 4.48)-.49*u
    if index==21 and r.synergy[37] then enqueue(r,1,v.x,v.y,.86) end
    if index==23 and r.synergy[39] then enqueue(r,3,v.x,v.y,.74) end
    enqueue(r,autoElements[index],v.x,v.y,.8+.33*u,.07)
    if index==20 and r.synergy[40] then enqueue(r,4,v.x,v.y,.91,.16) end
   end
  end
 end
 if r.echoA and r.time>r.echoA then
  r.echoA=nil
  for _,e in ipairs(r.foes) do
   if not e.dead and inrange(e,r.x,r.y,722) then
    local dx,dy=dir(e.x-r.x,e.y-r.y)
    a.hit(e,(e.kind==6 and 340+130*r.stage or 90*r.stage)*.85,dx,dy,true,r.synergy[36])
   end
  end
  a.fx("wave",r.x,r.y,.51,lilac,830) sfx("slam",.74,1.22)
 end
 for j=#r.queue,1,-1 do
  if mode~="play" or r.stage~=r.lastTier then return end
  if r.time>=r.queue[j].at then cast(r,table.remove(r.queue,j)) end
 end
 pools(r,dt)
 if mode~="play" or r.stage~=r.lastTier then return end
 devices(r)
 if mode=="play" and r.stage==r.lastTier then treasure(r,dt) end
end
DeckData={spells=E,combos=pairsFX,triggers=triggers,pair=pair,offers=offers}

