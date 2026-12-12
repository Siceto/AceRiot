-- An arena is measured in world pixels. The player always stays near its visual centre.
upgrades={
 {"多重飞牌","飞牌数量 +1","额外飞牌会略微散开",1,"fan",4},
 {"爆炸飞牌","击破时有 25% 几率爆炸","每级扩大范围与伤害",1,"bomb",4},
 {"生命提升","生命上限 +18","立即回复 30 生命",1,"heart",5},
 {"伤害提升","所有伤害 +26%","对所有攻击生效",1,"damage",7},
 {"连锁闪电","每秒释放连锁闪电","每级提升威力与目标数",2,"bolt",5},
 {"快速发牌","发牌速度 +28%","可与狂潮叠加",2,"haste",6},
 {"飞牌穿透","飞牌穿透 +1","飞牌伤害 +12%",2,"pierce",4},
 {"冰冻减速","命中减速 16%","持续 1.2 秒，首领减半",2,"ice",3},
 {"环绕筹码","环绕筹码 +1","多枚筹码提升旋转速度",3,"orbit",5},
 {"轻快脚步","移速 +9%","冲刺冷却缩短 10%",3,"step",4},
 {"宝石磁铁","拾取范围 +48","经验获取 +12%",3,"reach",4},
 {"震退波","周期性震退周围敌人","每级扩大范围与伤害",3,"pulse",5},
 {"暴击提升","暴击几率 +13%","暴击造成双倍伤害",4,"crit",5},
 {"暴伤提升","暴击倍率 +65%","暴击几率 +4%",4,"pay",5},
 {"环形牌雨","向四面八方发射飞牌","每级增加 3 张并加速",4,"nova",5},
 {"护甲","每次受伤减少 2 点","立即回复 15 生命",4,"guard",4}
}
flush={"每击破 28 个敌人回复 1 点生命","飞牌数量 +1，发牌速度 +25%","冲刺末尾清弹并震击敌人","全局伤害 +35%"}
suitNames={"红心","黑桃","梅花","方块"}
bossNames={"J  冲锋侍卫","Q  红心女王","K  黑桃国王"}
function bossId() return (R.stage-1)%3+1 end
local function remove(q,i) q[i]=q[#q] q[#q]=nil end
local function banner(t,c,life)
 R.banner=t R.bannerC=c R.bannerLife=life or 1.65 R.bannerMax=R.bannerLife
end
local function fx(t,x,y,life,c,r,x2,y2)
 local a=R.fx
 if #a>390 and t=="spark" then return end
 a[#a+1]={t=t,x=x,y=y,age=0,life=life,c=c,r=r,x2=x2,y2=y2}
end
local function burst(x,y,c,n,s)
 for i=1,n do
  local a=rnd()*tau local v=(.25+rnd())*s
  fx("spark",x,y,.17+rnd()*.24,i%3==0 and paper or c,2+rnd()*5,v*cos(a),v*sin(a))
 end
end
local function shake(v) R.shake=max(R.shake,v) end
local function drop(x,y,v)
 local a=R.gems
 if #a>=340 and v>0 then
  local g=a[rnd(#a)] if g.v>0 then g.v=g.v+v return end
 end
 a[#a+1]={x=x,y=y,v=v,f=false,age=0}
end
local function heal(n)
 if R.seal and R.seal[10] then n=math.ceil(n*.5) end
 if save.hard>0 and n>1 then n=math.ceil(n*(1-.22*save.hard)) end
 local old=R.hp
 R.hp=min(R.maxhp,R.hp+n)
 if R.hp>old then fx("text",R.x,R.y-27,.6,mint,"+"..(R.hp-old)) end
end
local function addXP(n)
 R.xp=R.xp+n*(1+.12*R.lv.reach)/(1+save.hard*.14)
end
function reward()
 return floor((floor(R.kills/15)+R.crowns*10+(R.seal[9] and 25 or 0))*(1+.5*save.hard)*(R.seal[5] and .7 or 1))
end
function bank()
 if R.banked then return end
 local n=reward()
 save.chips=save.chips+n
 save.kills=save.kills+R.kills
 save.best=max(save.best,R.score)
 if R.crowns>=3 then save.wins=save.wins+1 save["won"..save.deck]=max(save["won"..save.deck] or 0,save.hard+1) end
 R.banked=true
 writeProgress()
end
local function finish(why)
 R.outcome=why
 if why~="win" then bank() end
 changeMode("result")
 music(nil)
 sfx(why=="win" and "win" or "over",.78)
end
function leaveTable()
 if not R.banked then bank() end
 home()
end
function playAgain()
 if not R.banked then bank() end
 startRun()
end
local function stats()
 local r,u=R,R.lv
 r.power=(1+.26*u.damage+.08*save.damage)*(r.suit[4]>=3 and 1.35 or 1)*(r.k[9] and 1.85 or 1)
 r.speed=253*(1+save.speed*.05+.09*u.step+(save.deck==2 and .1 or 0))
 r.radius=132+save.magnet*22+48*u.reach
 r.fan=1+(save.deck==1 and 1 or 0)+u.fan+(r.suit[2]>=3 and 1 or 0)
 r.rate=3.05*(1+.28*u.haste+(r.suit[2]>=3 and .25 or 0))
 r.crit=min(1,.1+.13*u.crit+.04*u.pay+.04*save.luck+(r.k[8] and .15 or 0))
 r.cool=2.1*(1-u.step*.1)
 heroStats(r) foundryStats(r)
end
local function deal()
 local r=R
 local pool={}
 r.special=isSigilLevel(r.level) and #r.order<5
 local cards=r.special and sigils or upgrades
 local best,score=0,-1
 for i,u in ipairs(cards) do
  if (r.special and not r.k[i]) or (not r.special and r.lv[u[5]]<u[6] and (r.slotCount<slotLimit(r) or r.buys[i])) then
   pool[#pool+1]=i
   local bonus=predicted(i) and .56 or 0
   if not r.special then
    if r.buys[i] then bonus=bonus+.26 end
    if r.suit[u[4]]==2 then bonus=bonus+.21 end
   end
   local value=rnd()+bonus
   if value>score then best=#pool score=value end
  end
 end
 local a={}
 if not r.special and #pool==0 then
  heal(14) r.rolls=r.rolls+1 r.pot=min(60,r.pot+18)
  banner("牌组满级   生命与充能补给",mint) r.grace=2 return false
 end
 if not r.special and r.level==2 then
  local init=({1,5,9,15,17,19,20,21,23,24})[rnd(10)]
  for j,id in ipairs(pool) do if id==init then best=j end end
 end
 if best>0 then a[1]=table.remove(pool,best) end
 while #a<3 and #pool>0 do
  a[#a+1]=table.remove(pool,rnd(#pool))
 end
 if #a>1 then local ix=rnd(#a) a[1],a[ix]=a[ix],a[1] end
 r.offer=a
 changeMode("level")
 return true
end
function reroll()
 if not R.special and R.slotCount>=slotLimit(R) then
  local n=0 for i in pairs(R.buys) do local u=upgrades[i] if R.lv[u[5]]<u[6] then n=n+1 end end
  if n<=3 then toast("剩余强化均已显示") return end
 end
 if R.rolls<=0 then toast("本局换牌次数已用完") return end
 R.rolls=R.rolls-1
 local last=R.offer
 for n=1,6 do
  deal()
  local same=false
  for _,i in ipairs(last) do for _,j in ipairs(R.offer) do if i==j then same=true end end end
  if not same then break end
 end
 sfx("fan",.64)
end
function selectCard(i)
 if R.special then
  local r=R local idx=r.offer[i]
  r.k[idx]=true r.order[#r.order+1]=idx
  if idx==5 then r.lv.bolt=max(r.lv.bolt,1) r.lv.ice=max(1,r.lv.ice)
  elseif idx==6 then r.lv.orbit=r.lv.orbit+1
  elseif idx==9 then r.maxhp=math.ceil(r.maxhp*.5) r.hp=min(r.hp,r.maxhp)
  elseif idx==10 then r.shield=-10 end
  stats() checkCombos()
  local c=sigils[idx][5]
  burst(r.x,r.y,c,41,240) fx("wave",r.x,r.y,.55,c,319)
  banner("符文   "..sigils[idx][1],c,1.3)
  r.grace=1.7 r.inv=max(r.inv,.65) r.special=false
  shake(8) sfx("sigil",.76)
  changeMode("play") return
 end
 local pick=R.offer[i]
 if not R.buys[pick] then R.buys[pick]=true R.slotCount=R.slotCount+1 end
 local u=upgrades[pick]
 local k=u[5] local s=u[4]
 R.flying={x=640+314*(i-(#R.offer+1)/2),s=s,age=0}
 R.lv[k]=R.lv[k]+1 R.suit[s]=R.suit[s]+1
 if k=="heart" then R.maxhp=R.maxhp+18 heal(30) elseif k=="guard" then heal(15) end
 stats() checkCombos()
 if R.suit[s]==3 then
  banner(suitNames[s].."同花！ "..flush[s],suits[s],2.8)
  sfx("rush",.7) shake(7)
 else sfx("deal",.61) end
 R.inv=max(R.inv,.52)
 fx("wave",R.x,R.y,.48,suits[s],163)
 burst(R.x,R.y,suits[s],18,185)
 changeMode("play")
 R.grace=1.5
end
local function around(a,w,h)
 local c,s=cos(a),sin(a)
 local d=min(w/max(.001,abs(c)),h/max(.001,abs(s)))
 return R.x+d*c,R.y+d*s
end
local function spawn(kind,x,y)
 local r=R
 if not x then x,y=around(rnd()*tau,674,401) end
 local s=r.stage
 local f=(1+1.41*(s-1)+.74*(s-1)^2+r.timer*.0095)*(1.19^max(0,s-3))
 local health=({11,8,18,39,22,1,18,28,26,14,28})[kind]*f*(1+.38*(save.hard or 0))
 local speed=({83,156,82,63,107,95,141,84,83,133,78})[kind]*(.9+rnd()*.26)*min(1.8,1+.13*(s-1)+r.timer*.0016)
 local e={kind=kind,x=x,y=y,vx=0,vy=0,hp=health,max=health,speed=speed*(1+.32*(save.hard or 0)),
  a=rnd()*tau,flash=0,slow=0,cd=1.5+rnd()*2,spin=0,rad=kind==4 and 20 or kind==2 and 12 or 15}
 r.foes[#r.foes+1]=e
 if kind==6 then
  e.rad=47 e.hp=({6350,17200,34800})[min(s,3)]*1.34^max(0,s-3)*(1+.42*save.hard) e.max=e.hp
  e.speed=min(230,105+10*s+47*(save.hard or 0)) e.cd=1.45 e.phase=0 r.boss=e music("court")
  shake(6) sfx("alert",.85) banner(bossNames[bossId()].."  登场",red)
  fx("wave",x,y,.7,red,145)
 end
 return e
end
function startRun()
 local hp=100+save.hp*10+(save.deck==3 and 30 or 0)
 R={x=0,y=0,vx=0,vy=0,dx=1,dy=0,hp=hp,maxhp=hp,lv={},suit={0,0,0,0},
  stage=1,markAt=22,timer=0,time=0,level=1,xp=0,need=7,pot=0,royal=0,kick=0,rolls=2+save.retry,
  kills=0,crowns=0,score=0,combo=0,comboT=0,record=0,rush=0,streak=0,
  shake=0,flash=0,freeze=0,dash=0,dc=0,inv=1.25,grace=0,attack=0,bolt=.5,pulse=1,nova=1,theta=0,
  synergy={},active={},announcements={},traps={},coals={},souls=0,picked=0,spiral=0,
  nextRecall=0,recalled=0,rains=0,nextSpin=0,wind=0,windTime=0,nextLine=0,nextIce=0,
  k={},order={},shield=-10,crits=0,comets={},volley=0,swarm=0,
  holeTime=0,cometTime=0,zapTime=0,swarmTime=0,luckyTime=0,die={x=0,y=0,start=0,next=0,left=0,face=1},
  foes={},gems={},cards={},bullets={},fx={},mines={},blasts={},spawn=.4,trail=0,burst=14}
 for _,u in ipairs(upgrades) do R.lv[u[5]]=0 end
 if save.deck==2 then R.lv.bolt=1 elseif save.deck==3 then R.lv.orbit=1 end
 foundryStart(R) heroStart(R) stats()
 for j=1,13 do
  local a=j*tau/13 local d=190+rnd()*260
  spawn(1,cos(a)*d,sin(a)*d*.85)
 end
 changeMode("play") music("riot") linkDraft()
end
local function advance()
 R.boss=nil R.timer=0 R.stage=R.stage+1 R.burst=14 R.spawn=.65
 R.inv=2 heal(9)
 R.chest=nil R.mark=nil R.royal=0 R.echoA=nil
 music(({"riot","clock","rose"})[bossId()])
 banner("第 "..R.stage.." 幕   /   生命补给",mint,2.1)
end
function endless()
 advance() R.endless=true changeMode("play")
end
local function sweep()
 for _,e in ipairs(R.foes) do if not e.dead then
  e.dead=true burst(e.x,e.y,gold,3,144) drop(e.x,e.y,1)
 end end
 R.bullets={} R.mines={}
 for _,p in ipairs(R.gems) do p.f=true end
end
local function kill(e)
 local r=R
 e.dead=true
 r.kills=r.kills+1
 heroKill(r,e) foundryKill(r,e)
 if r.k[14] and r.kills%10==0 then r.dc=max(0,r.dc-1) end
 if r.royal<=0 then
  if not r.seal[3] or r.kills%2==0 then r.pot=min(60,r.pot+1) end
  if r.pot==60 and not r.ready then r.ready=true sfx("cash",.65,1.18) end
 end
 r.combo=r.combo+1 r.comboT=2.45 r.record=max(r.record,r.combo)
 r.score=r.score+floor((e.kind==6 and 2500 or e.kind==4 and 35 or 10)*(1+min(4,floor(r.combo/10)*.25)))
 if r.rush<=0 then
  r.streak=r.streak+1
  if r.streak>=20 then
   r.rush=6 r.streak=0
   for _,p in ipairs(r.gems) do if (r.x-p.x)^2+(r.y-p.y)^2<428^2 then p.f=true end end
   sfx("rush",.81) shake(8)
   fx("wave",r.x,r.y,.52,gold,490)
   banner("狂潮！   射速翻倍",gold,1.3)
  end
 end
 if r.suit[1]>=3 and r.kills%28==0 then heal(1) end
 if e.kind==6 then
  r.crowns=r.crowns+1 r.boss=nil
  shake(16) r.freeze=.14 sfx("slam",.93,.92,e.x)
  fx("wave",e.x,e.y,.85,gold,750) burst(e.x,e.y,gold,56,435)
  sweep() addXP(14)
  if r.crowns==3 then finish("win") else advance() end
  return
 end
 local big=e.kind==4 or e.kind==8 or e.kind==11
 if e.kind==8 and #r.foes<195 and r.royal<=0 then
  for j=-1,1,2 do
   local b=spawn(2,e.x+22*j,e.y) b.vx=240*j b.vy=50 b.speed=b.speed*1.16
  end
  sfx("split",.46,.76,e.x)
 end
 drop(e.x,e.y,big and 3 or 1)
 if r.kills%246==0 then drop(e.x+12,e.y,-1) end
 if r.kills%77==0 then drop(e.x-12,e.y,-2) end
 if r.lv.bomb>0 and not e.bombed and rnd()<.25 then
  r.blasts[#r.blasts+1]={x=e.x,y=e.y}
 end
 burst(e.x,e.y,big and gold or e.kind==3 and lilac or red,big and 12 or 6,155)
 sfx("pop",big and .48 or .31,.89+rnd()*.33,e.x)
 if r.combo%25==0 then
  shake(5.8) sfx("cash",.44,1+min(.55,r.combo*.0015))
  fx("wave",e.x,e.y,.33,gold,87)
 end
 if big then shake(3.8) end
end
local function hit(e,n,x,y,bomb,forceCrit)
 if e.dead or mode~="play" then return end
 local r=R local crit=forceCrit or rnd()<r.crit
 n=foundryHit(r,e,n,crit)
 if crit and r.k[8] then r.crits=r.crits+1 end
 if r.k[16] and e.kind==6 and e.hp<e.max*.5 then n=n*2 end
 n=floor(n*r.power*(crit and 2+.65*r.lv.pay or 1)+.5)
 e.hp=e.hp-n e.flash=.075 e.slow=1.2
 local k=e.kind==6 and 5 or e.kind==4 and 38 or 116
 e.vx=e.vx+x*k e.vy=e.vy+y*k
 if (not e.labelT or e.labelT<r.time) and (crit or #r.fx<180) then e.labelT=r.time+.062 fx("text",e.x+rnd(-9,9),e.y-e.rad,.36,crit and gold or paper,n) end
 if crit then shake(2.6) burst(e.x,e.y,gold,4,198) end
 if r.k[16] and e.kind~=6 and e.hp>0 and e.hp<e.max*.22 then
  e.hp=0 if r.synergy[16] then r.souls=r.souls+1 end sfx("bell",.24) fx("wave",e.x,e.y,.28,lilac,54)
 end
 if crit then
  sfx("crit",e.kind==6 and .47 or .36,1,e.x)
 elseif e.hp>0 and not bomb then
  sfx("hit",e.kind==6 and .33 or .255,e.kind==4 and .87 or 1,e.x)
 end
 if e.hp<=0 then e.bombed=bomb kill(e) else burst(e.x,e.y,white,2,119) end
end
local function hurt(n)
 local r=R
 if r.inv>0 or mode~="play" then return end
 if r.k[10] and r.shield<=0 then r.shield=10 r.retort=true r.inv=1 return end
 n=max(4,n+1+5*save.hard+(r.seal[6] and 6 or 0)-2*r.lv.guard)
 r.hp=max(0,r.hp-n) r.inv=.89 r.flash=.32 r.freeze=.045
 foundryHurt(r)
 shake(10) sfx("hurt",.75) r.combo=0 r.streak=0
 fx("wave",r.x,r.y,.24,red,92)
 fx("text",r.x,r.y-26,.72,red,"-"..n)
 if r.hp<=0 and r.synergy[9] and not r.reborn then
  r.reborn=true r.hp=math.ceil(r.maxhp*.5) r.rush=6 r.inv=3 r.bullets={} r.mines={}
  fx("wave",r.x,r.y,.69,red,527) banner("复活！   生命恢复一半",red)
  sfx("win",.7)
 elseif r.hp<=0 then finish("loss") end
end
local function explode(x,y,rad,dmg,c,clean,bomb)
 fx("wave",x,y,.36,c,rad) burst(x,y,c,12,207)
 if clean then
  for j=#R.bullets,1,-1 do
   local p=R.bullets[j] if dist(p.x-x,p.y-y)<rad+18 then remove(R.bullets,j) end
  end
 end
 for _,e in ipairs(R.foes) do
  local dx,dy=e.x-x,e.y-y
  if not e.dead and dx*dx+dy*dy<(rad+e.rad)^2 then
   local a,b=dir(dx,dy) hit(e,dmg,a*2.4,b*2.4,bomb)
  end
 end
 shake(4) sfx("boom",.42,1.12,x)
end
function jackpot()
 local r=R
 if r.pot<60 or r.royal>0 then return end
 r.royal=1.05 r.ready=false r.pot=0 r.inv=1.12
 if not r.k[28] then r.bullets={} end r.mines={}
 for _,g in ipairs(r.gems) do g.f=true end
 r.freeze=.06 r.shake=10
 sfx("aces",.69)
end
local function input()
 local down=love.keyboard.isDown
 local x=(down("d","right") and 1 or 0)-(down("a","left") and 1 or 0)
 local y=(down("s","down") and 1 or 0)-(down("w","up") and 1 or 0)
 if x==0 and y==0 then
  if love.mouse.isDown(1) and dist(mx-640,my-376)>17 then x,y=mx-640,my-376 end
  for _,j in ipairs(love.joystick.getJoysticks()) do
   if j:isGamepad() then
    local a,b=j:getGamepadAxis("leftx"),j:getGamepadAxis("lefty")
    if a*a+b*b>.055 then x,y=a,b end
    if j:isGamepadDown("dpup") then y=-1 elseif j:isGamepadDown("dpdown") then y=1 end
    if j:isGamepadDown("dpleft") then x=-1 elseif j:isGamepadDown("dpright") then x=1 end
   end
  end
 end
 return dir(x,y)
end
function dash()
 local r=R
 if r.dc>0 then return end
 local x,y=input()
 if x==0 and y==0 then x,y=r.dx,r.dy end
 if r.k[3] then r.shadow={x=r.x,y=r.y,age=0,cd=0} sfx("echo",.36) end
 if r.k[4] then r.fire={x=r.x,y=r.y,ax=x,ay=y,t=0,cd=0} sfx("fire",.64) end
 if r.k[14] then r.dashBurst=true end
 r.ax=x r.ay=y r.dc=r.cool r.dash=.156
 if r.synergy[14] then
  if r.freeDash then r.dc=.19 end
  r.freeDash=not r.freeDash
 end r.inv=max(r.inv,.38)
 r.dashId=(r.dashId or 0)+1
 fx("wave",r.x,r.y,.24,mint,60) shake(4) sfx("dash",.75)
 heroDash(r) foundryDash(r)
end
local function move(dt)
 local r=R
 r.dc=max(0,r.dc-dt) r.inv=r.inv-dt r.trail=r.trail-dt
 local x,y=input()
 if x~=0 or y~=0 then r.dx,r.dy=x,y end
 if r.dash>0 then
  r.dash=r.dash-dt
  if r.trail<=0 then fx("ghost",r.x,r.y,.25,mint,r.ax) r.trail=.018 end
  r.x=r.x+r.ax*1150*dt r.y=r.y+r.ay*1150*dt
  if r.dash<=0 and r.synergy[22] then r.twin={x=r.x,y=r.y,next=0,t=3} end
  if r.dash<=0 and r.suit[3]>=3 then explode(r.x,r.y,175,46,mint,true) end
 else
  local m=1-math.exp(-dt*27)
  r.vx=mix(r.vx,x*r.speed,m) r.vy=mix(r.vy,y*r.speed,m)
  r.x=r.x+r.vx*dt r.y=r.y+r.vy*dt
 end
end
local function closest(x,y,range,skip)
 local best,d=nil,range*range
 for _,e in ipairs(R.foes) do
  if not e.dead and (not skip or not skip[e]) then
   local a,b=x-e.x,y-e.y
   local n=a*a+b*b
   if n<d then best=e d=n end
  end
 end
 return best
end
local function fire(a,damage,c)
 local r=R
 local x,y=cos(a),sin(a)
 r.cards[#r.cards+1]={x=r.x+x*13,y=r.y+y*13,vx=x,vy=y,a=a,life=.94,
   hit={},n=r.lv.pierce+1,dmg=damage*(1+.12*r.lv.pierce),c=c}
 heroShot(r,r.cards[#r.cards])
end
function orbit(i)
 local a=R.theta+i*tau/R.lv.orbit
 local v=93+9*sin(R.time*3)+146*R.wind
 return R.x+v*cos(a),R.y+v*sin(a)
end
local function projectile(x,y,a,dmg,c,small,home,target)
 local list=R.cards
 if #list>221 then return end
 list[#list+1]={x=x,y=y,vx=cos(a),vy=sin(a),a=a,life=home and 1.7 or small and .52 or .94,
  hit={},n=small and 1 or 1+R.lv.pierce,dmg=dmg,c=c,small=small,home=home,target=target}
end
local function rain(n,damage,c)
 for j=1,n do fire(R.time+j*tau/n,damage,c) end
end
local function homing(x,y,n,damage,c)
 for j=1,n do projectile(x,y,R.time+j*tau/n,damage,c,true,true) end
end
local function trickShots(dt)
 local r,s=R,R.synergy
 if r.popCombo then
  r.popTimer=r.popTimer-dt
  if r.popTimer<0 then r.popCombo=nil end
 elseif #r.announcements>0 then
  r.popCombo=table.remove(r.announcements,1)
  r.popTimer=2.32 sfx("altar",.67,1.15)
  burst(r.x,r.y,gold,28,218)
 end
 if s[1] and r.recalled>=10 and r.time>r.nextRecall then
  r.nextRecall=r.time+.53 r.recalled=r.recalled-10
  explode(r.x,r.y,138,55,mint,false)
 end
 if s[16] and r.souls>=5 then
  r.souls=r.souls-5 homing(r.x,r.y,8,44,lilac) sfx("bell",.34,1.35)
 end
 if s[20] and r.picked>=60 then
  r.picked=r.picked-60 heal(5) sfx("heal",.46) explode(r.x,r.y,216,18,red,true)
 end
 if r.spiral>0 and r.nextSpin<=r.time then
  r.nextSpin=r.time+.056 r.spiral=r.spiral-1
  fire(r.spiral*.49,24,gold) fire(r.spiral*.49+pi,24,mint)
 end
 if r.windTime>r.time then r.wind=sin((r.windTime-r.time)*pi/1.6) else r.wind=0 end
 if s[6] then
  for n=1,r.lv.orbit do
   local x,y=orbit(n)
   for j=#r.bullets,1,-1 do
    local b=r.bullets[j]
    if (b.x-x)^2+(b.y-y)^2<37^2 then
     remove(r.bullets,j) homing(x,y,2,34,mint) sfx("mirror",.38)
     fx("wave",x,y,.26,mint,49)
    end
   end
  end
 end
 for j=#r.traps,1,-1 do
  local p=r.traps[j]
  p.t=p.t-dt
  if p.t<=0 then
   explode(p.x,p.y,84,39,lilac,false,true)
   remove(r.traps,j)
  end
 end
 for j=#r.coals,1,-1 do
  local p=r.coals[j]
  p.t=p.t-dt p.cd=p.cd-dt
  if p.cd<=0 then
   p.cd=.25
   burst(p.x,p.y,orange,4,175)
   for _,e in ipairs(r.foes) do
    if not e.dead and (e.x-p.x)^2+(e.y-p.y)^2<(93+e.rad)^2 then hit(e,19,0,0) end
   end
  end
  if p.t<0 then remove(r.coals,j) end
 end
 if r.shadow and s[3] and r.nextLine<r.time then
  r.nextLine=r.time+.153
  local a,b=r.shadow.x-r.x,r.shadow.y-r.y
  local l=max(1,dist(a,b)) a,b=a/l,b/l
  for _,e in ipairs(r.foes) do
   local u,v=e.x-r.x,e.y-r.y
   local t=clamp(u*a+v*b,0,l)
   if (u-t*a)^2+(v-t*b)^2<(29+e.rad)^2 then hit(e,32,0,0) end
  end
 end
 if r.twin then
  local p=r.twin p.t=p.t-dt
  if p.t<=0 then r.twin=nil elseif r.time>p.next then
   p.next=r.time+.22
   local e=closest(p.x,p.y,563)
   if e then
    local a=math.atan2(e.y-p.y,e.x-p.x)
    projectile(p.x,p.y,a,28,orange)
   end
  end
 end
end

local function tickPowers(dt)
 trickShots(dt)
 local r,k=R,R.k
 if r.shield<=0 and k[10] and r.shield>-5 then
  fx("wave",r.x,r.y,.36,mint,68) r.shield=-10
 elseif r.shield>0 then r.shield=r.shield-dt end
 if r.retort then
  if r.synergy[10] then homing(r.x,r.y,6,46,mint) end
  r.retort=nil explode(r.x,r.y,242,106,mint,true) sfx("break",.56)
 end
 if r.shadow then
  local p=r.shadow p.cd=p.cd-dt p.age=p.age+dt
  if p.cd<=0 then
   local e=closest(p.x,p.y,565)
   if e then
    local a=math.atan2(e.y-p.y,e.x-p.x)
    for j=1,min(3,r.fan) do projectile(p.x,p.y,a+(j-1)*.12,13,lilac) end
    p.cd=.245 sfx("echo",.19,1.23)
   end
  end
  if p.age>3 then r.shadow=nil end
 end
 if r.fire then
  local p=r.fire p.t=p.t+dt p.cd=p.cd-dt
  if p.cd<=0 then
   p.cd=.21
   if r.synergy[4] and (p.nextFrost or 0)<r.time then
    p.nextFrost=r.time+.83
    local x,y=p.x+p.ax*90,p.y+p.ay*90
    fx("wave",x,y,.49,blue,175) sfx("freeze",.46)
    for _,e in ipairs(r.foes) do
     if e.kind~=6 and (x-e.x)^2+(y-e.y)^2<175^2 then e.frost=.72 end
    end
   end
   for _,e in ipairs(r.foes) do
    local t=clamp((e.x-p.x)*p.ax+(e.y-p.y)*p.ay,0,184)
    if (e.x-p.x-t*p.ax)^2+(e.y-p.y-t*p.ay)^2<(63+e.rad)^2 then
     hit(e,17+4*r.stage,0,0)
    end
   end
   for i=1,4 do local z=rnd()*184 burst(p.x+p.ax*z,p.y+p.ay*z,orange,3,120) end
  end
  if p.t>=3 then r.fire=nil end
 end
 if k[6] and r.time>=r.zapTime then
  r.zapTime=r.time+1.04
  local seen={}
  for j=1,r.lv.orbit do
   local x,y=orbit(j)
   local e=closest(x,y,317,seen)
   if e then
    seen[e]=true fx("arc",x,y,.21,mint,1,e.x,e.y)
    hit(e,24+8*r.lv.bolt,0,0) sfx("zap",.31,.89,e.x)
   end
  end
 end
 if k[7] and r.time>r.holeTime then
  local p=closest(r.x,r.y,555)
  if p then
   r.holeTime=r.time+5 r.hole={x=p.x,y=p.y,t=1.85} sfx("warp",.44)
  end
 end
 if r.hole then
  local p=r.hole p.t=p.t-dt
  for _,e in ipairs(r.foes) do
   local dx,dy=p.x-e.x,p.y-e.y
   if e.kind~=6 and dx*dx+dy*dy<275^2 then
    local q=min(10,378/max(1,dist(dx,dy)))
    e.x=e.x+dt*(dx*q-dy*.85) e.y=e.y+dt*(dy*q+dx*.85)
   end
  end
  if p.t<0 then explode(p.x,p.y,226,122,lilac,true) sfx("thunder",.59) r.hole=nil
   if r.synergy[7] then
    for j=1,32 do local a=j*tau/32 local d=j%2==0 and 42 or 0 projectile(p.x+d*cos(a),p.y+d*sin(a),a,42,j%2==0 and lilac or paper) end
   end
   if r.synergy[23] then r.comets[#r.comets+1]={x=p.x,y=p.y,t=.47,giant=true} end
  end
 end
 if k[8] and r.crits>=12 and r.time>r.luckyTime then
  r.crits=r.crits-12 r.luckyTime=r.time+.32
  rain(12,19,gold) sfx("mirror",.36)
  r.rains=r.rains+1
  if r.synergy[8] and r.rains%3==0 then
   r.pot=min(60,r.pot+30) sfx("cash",.55)
  end
  if r.synergy[24] then
   r.die.left=6 r.die.face=6 r.die.start=r.time+1.6 r.die.next=r.time
  end
 end
 if k[11] and r.swarm>=8 and r.time>r.swarmTime then
  foundryDrop(r,2,r.x,r.y)
  r.swarm=r.swarm-8 r.swarmTime=r.time+.12
  for j=1,3 do projectile(r.x,r.y,r.theta+tau*j/3,29,gold,true,true) end
  if r.synergy[11] and #r.cards<212 then
   projectile(r.x,r.y,r.theta,68,orange,true,true) r.cards[#r.cards].queen=true
  end
  sfx("tick",.28,1.26)
 end
 if k[12] and r.time>=r.cometTime then
  local t=r.boss or closest(r.x,r.y,620)
  if t then
   r.cometTime=r.time+4
   for j=1,3 do
    local a=j*tau/3+r.theta
    r.comets[#r.comets+1]={x=t.x+cos(a)*54,y=t.y+sin(a)*54,t=.42+.16*j}
   end
   sfx("fire",.48,1.4)
  end
 end
 for j=#r.comets,1,-1 do
  local p=r.comets[j] p.t=p.t-dt
  if p.t<0 then
   if r.synergy[12] then r.coals[#r.coals+1]={x=p.x,y=p.y,cd=0,t=2.17} end
   foundryDrop(r,1,p.x,p.y)
   explode(p.x,p.y,p.giant and 283 or 131,p.giant and 312 or 74,orange,false) shake(7) sfx("thunder",.53,.97+j*.08,p.x)
   remove(r.comets,j)
  end
 end
 if k[13] then
  local d=r.die
  d.x=r.x+69*cos(r.time*1.8) d.y=r.y+64*sin(r.time*1.8)
  if d.start<=r.time then
   d.start=r.time+1.6 d.face=rnd(6) d.left=d.face d.next=r.time
   sfx("dice",.36,1,d.x) foundryDrop(r,3,d.x,d.y)
  end
  if d.left>0 and d.next<=r.time then
   local e=closest(d.x,d.y,608)
   if e then
    d.left=d.left-1 d.next=r.time+.109
    fx("ray",d.x,d.y,.17,paper,1,e.x,e.y) hit(e,24+3*d.face,0,0)
    if r.synergy[13] and d.face%3==0 then
     local seen={[e]=true}
     for j=1,2 do
      local q=closest(d.x,d.y,538,seen)
      if q then
       seen[q]=true fx("ray",d.x,d.y,.17,gold,1,q.x,q.y) hit(q,28,0,0)
      end
     end
    end
    sfx("ray",.18,1.48)
   end
  end
 end
end
local function beam(a)
 local r=R
 local x,y=cos(a),sin(a)
 fx("ray",r.x,r.y,.29,red,2,r.x+x*875,r.y+y*875)
 shake(6) sfx("ray",.48,.86)
 for _,e in ipairs(r.foes) do
  local dx,dy=e.x-r.x,e.y-r.y
  if dx*x+dy*y>0 and abs(dx*y-dy*x)<e.rad+31 then
   hit(e,94,x,y)
   if r.synergy[15] then
    local seen={[e]=true}
    for j=1,2 do
     local q=closest(e.x,e.y,228,seen)
     if q then
      seen[q]=true fx("arc",e.x,e.y,.2,blue,1,q.x,q.y) hit(q,39,0,0)
     end
    end
   end
  end
 end
end
local function flyCards(dt)
 local r=R
 for j=#r.cards,1,-1 do
  local c=r.cards[j]
  local v=860
  if r.k[1] and not c.small and not c.back and (c.life<.38 or c.n<=0) then
   if r.synergy[43] and c.hops then c.dmg=c.dmg*2 end
   c.back=true c.hit={} c.n=r.lv.pierce+2 c.life=1.3 c.split=false c.c=mint
  end
  if c.home or c.back then
   local x,y=r.x,r.y
   if c.home then
    if not c.target or c.target.dead then c.target=closest(c.x,c.y,680) end
    if c.target then x=c.target.x y=c.target.y else x=c.x+c.vx y=c.y+c.vy end
    v=560
   elseif dist(x-c.x,y-c.y)<18 then c.life=0 if r.synergy[1] then r.recalled=r.recalled+1 end end
   local dx,dy=dir(x-c.x,y-c.y)
   if c.home then
    c.vx,c.vy=dir(mix(c.vx,dx,dt*16),mix(c.vy,dy,dt*16))
   else c.vx,c.vy=dx,dy end
  end
  c.x=c.x+c.vx*v*dt c.y=c.y+c.vy*v*dt c.life=c.life-dt
  for _,e in ipairs(r.foes) do
   local x,y=e.x-c.x,e.y-c.y
   if not e.dead and not e.phased and x*x+y*y<(e.rad+10)^2 and not c.hit[e] then
    c.hit[e]=true c.n=c.n-1 hit(e,c.dmg,c.vx,c.vy)
    foundryBounce(r,c,e)
    if c.queen then explode(e.x,e.y,96,46,gold,false,true) end
    if r.synergy[2] and c.fragment and #r.traps<13 then
     r.traps[#r.traps+1]={x=c.x,y=c.y,t=.46}
    end
    if r.k[2] and not c.small and not c.split then
     c.split=true
     local a=math.atan2(c.vy,c.vx)
     for sign=-1,1,2 do
      local b=a+sign*.78
      if #r.cards<221 then
       projectile(e.x+(e.rad+14)*cos(b),e.y+(e.rad+14)*sin(b),b,c.dmg*.5,lilac,true,c.back and r.synergy[21])
       r.cards[#r.cards].fragment=true
      end
     end
     sfx("split",.23,1.15)
    end
    if c.n<=0 then break end
   end
  end
  if c.life<=0 or (c.n<=0 and (not r.k[1] or c.back or c.small)) then remove(r.cards,j) end
 end
end

local function auto(dt)
 tickPowers(dt)
 if R.dashBurst then rain(16,21,blue) R.dashBurst=nil end
 local r,u=R,R.lv
 r.attack=r.attack-dt r.bolt=r.bolt-dt r.nova=r.nova-dt r.pulse=r.pulse-dt
 r.theta=r.theta+dt*(3.1+.43*u.orbit)
 if r.attack<=0 then
  local t=closest(r.x,r.y,680)
  if t then
   local a=math.atan2(t.y-r.y,t.x-r.x)
   for i=1,r.fan do
    local j=(i-1)%2==0 and -1 or 1
    local b=a+floor(i/2)*j*.102
    if i%2==0 and r.fan>1 then b=b-.043 end
    fire(b,13,r.rush>0 and gold or paper)
   end
   r.volley=r.volley+1 foundryShot(r,t)
   if r.k[15] and r.volley%5==0 then beam(a) end
   r.attack=1/r.rate*(r.rush>0 and .5 or 1)
   sfx("throw",.28,1+rnd()*.15)
   r.kick=.09
  end
 end
 if u.bolt>0 and r.bolt<=0 then
  local x,y=r.x,r.y local seen={}
  for j=1,2+u.bolt do
   local e=closest(x,y,j==1 and 480 or 255,seen)
   if not e then break end
   if j==1 then sfx("zap",.33,1,e.x) r.bolt=1 foundryBolt(r,e) end
   seen[e]=true
   fx("arc",x,y,.19,blue,1,e.x,e.y)
   local icy=r.k[5] and e.slow>0
   hit(e,11+u.bolt*7,0,0) x=e.x y=e.y
   if icy then
    sfx("freeze",.42)
    fx("wave",x,y,.28,mint,81)
    for z=1,2 do
     local q=closest(x,y,264,seen)
     if q then
      seen[q]=true fx("arc",x,y,.27,mint,1,q.x,q.y)
      hit(q,27+u.bolt*8,0,0)
     end
    end
   end
  end
 end
 if u.pulse>0 and r.pulse<=0 then
  r.pulse=3.05-.22*u.pulse
  local radius=128+u.pulse*26
  explode(r.x,r.y,radius,16+12*u.pulse,mint,true)
  if r.synergy[18] then r.windTime=r.time+1.6 end
  if r.synergy[5] then
   for _,e in ipairs(r.foes) do
    if dist(e.x-r.x,e.y-r.y)<radius+e.rad then e.frost=.62 e.strike=true end
   end
   sfx("freeze",.44)
  end
 end
 if u.nova>0 and r.nova<=0 then
  r.nova=2.55-.21*u.nova
  if r.synergy[19] then r.spiral=18 r.nextSpin=r.time end
  local n=7+u.nova*3
  for j=1,n do fire(r.time+j*tau/n,18+u.nova*3,gold) end
   shake(3) sfx("volley",.44,.96)
 end
 for i=1,u.orbit do
  local x,y=orbit(i)
  for _,e in ipairs(r.foes) do
   if not e.dead and (e.orb or 0)<r.time and (x-e.x)^2+(y-e.y)^2<(e.rad+17)^2 then
    e.orb=r.time+.18 hit(e,(19+u.orbit*4)*(r.wind>0 and 2 or 1),dir(x-r.x,y-r.y))
   end
  end
 end
 flyCards(dt)
 local count=#r.blasts
 for j=count,1,-1 do
  local p=r.blasts[j] r.blasts[j]=nil
  explode(p.x,p.y,73+17*u.bomb,14+11*u.bomb,orange,false,true)
  if r.synergy[17] and r.nextIce<r.time then
   r.nextIce=r.time+.23
   for j=1,8 do projectile(p.x,p.y,j*pi/4,29,blue,true) end
  end
 end
end
local function bullet(e,a,s,big)
 local t=R.bullets
 if #t>220 then return end
 t[#t+1]={x=e.x,y=e.y,vx=cos(a)*s,vy=sin(a)*s,life=5,r=big and 9 or 7}
end
local enemyTools={spawn=spawn,around=around,fx=fx,banner=banner,shake=shake,bullet=bullet,remove=remove,hit=hit,hurt=hurt}
local function director(dt)
 Pressure.tick(dt,enemyTools)
end
-- Bucket neighbouring enemies so crowd separation stays cheap.
local buckets={}
local function enemies(dt)
 if mode~="play" then return end
 local r=R
 for k in pairs(buckets) do buckets[k]=nil end
 for j=#r.foes,1,-1 do
  if mode~="play" or r.stage~=r.lastTier then return end
  local e=r.foes[j]
  if e.dead then remove(r.foes,j)
  else
   local x,y=r.x-e.x,r.y-e.y
   local d=max(.01,sqrt(x*x+y*y))
   local dx,dy=x/d,y/d
   e.cd=e.cd-dt e.flash=e.flash-dt e.slow=e.slow-dt
   local v=e.speed*(1-(e.slow>0 and .16*r.lv.ice or 0))
   local vx,vy=dx*v,dy*v
   if e.kind==6 then
    vx,vy=Pressure.boss(e,dt,d,dx,dy,enemyTools)
   elseif e.frost then vx,vy=0,0
   elseif d>885 then
    local a=math.atan2(r.dy,r.dx)+(rnd()-.5)*3.8
    e.x,e.y=around(a,700,431)
   elseif e.kind==2 then
    -- Flankers lead at range, then commit to their line at close quarters.
    local lead=clamp((d-92)/460,0,.83)
    local nx,ny=dir(x+r.vx*lead,y+r.vy*lead)
    vx,vy=nx*v*1.09,ny*v*1.09
   elseif e.kind==3 then
    local f=clamp((d-260)/70,-.72,1)
    vx,vy=v*(dx*f-dy*.44),v*(dy*f+dx*.44)
    if e.aim then
     e.aim=e.aim-dt vx,vy=0,0
     if e.aim<=0 then
      e.aim=nil
      bullet(e,math.atan2(e.ay,e.ax),234)
      if save.hard>=1 then bullet(e,math.atan2(y,x),201) end
      fx("wave",e.x,e.y,.22,red,24)
     end
    elseif d<538 and e.cd<=0 and abs(y)<337 then
     e.cd=2.4+rnd() e.aim=.39
     local lead=(.36+.23*sin(e.a))*min(1,d/244)
     e.ax,e.ay=dir(x+r.vx*lead,y+r.vy*lead)
    end
   elseif e.kind==7 then
    if e.fuse then
     e.fuse=e.fuse-dt vx,vy=0,0
     if e.fuse<=0 then
      e.dead=true shake(6) burst(e.x,e.y,orange,15,213) sfx("break",.51,.77,e.x)
      fx("wave",e.x,e.y,.32,orange,108)
      if d<108 then hurt(17) end
      -- Bait a fuse under another enemy to turn its blast into a weapon.
      for n=#r.foes,1,-1 do
       local q=r.foes[n]
       if not q.dead and q.kind~=6 and (q.x-e.x)^2+(q.y-e.y)^2<(108+q.rad)^2 then
        local a,b=dir(q.x-e.x,q.y-e.y)
        hit(q,24+24*r.stage,2*a,2*b,true)
       end
      end
      for i=1,6 do bullet(e,e.a+i*tau/6,181) end
     end
    elseif d<125 then
     e.fuse=.78 sfx("bell",.31,1.23,e.x)
    end
   elseif e.kind==9 then
    local f=clamp((d-207)/80,-.7,.95)
    vx,vy=v*(dx*f+dy*.42),v*(dy*f-dx*.42)
    if e.cd<=0 then
     e.cd=2.8
     local count=0
     for _,q in ipairs(r.foes) do
      if q~=e and q.kind~=6 and not q.dead and q.hp<q.max and (q.x-e.x)^2+(q.y-e.y)^2<263^2 then
       q.hp=min(q.max,q.hp+q.max*.38)
       fx("ray",e.x,e.y,.31,mint,.5,q.x,q.y) count=count+1
       if count>=6 then break end
      end
     end
     if count>0 then fx("wave",e.x,e.y,.62,mint,227) sfx("heal",.23,.73) end
    end
   elseif e.kind==10 then
    local k=sin(r.time*4.5+e.a)*1.14
    vx=v*(dx-dy*k) vy=v*(dy+dx*k)
    if e.cd<=0 and d>315 then
     e.cd=3.4
     local a=math.atan2(r.dy,r.dx)+sin(e.a)*.89
     fx("ghost",e.x,e.y,.3,lilac,0)
     e.x=r.x+cos(a)*254 e.y=r.y+sin(a)*254
     e.phased=.4
     fx("wave",e.x,e.y,.42,lilac,51)
    end
    if e.phased then
     e.phased=e.phased-dt vx,vy=0,0
     if e.phased<=0 then e.phased=nil end
    end
   elseif e.kind==11 then
    if e.ray then
     vx,vy=0,0 e.ray=e.ray-dt
     if e.ray<=0 then
      e.ray=nil
      fx("ray",e.x,e.y,.29,red,1.23,e.x+e.ax*1040,e.y+e.ay*1040)
      shake(4) sfx("ray",.55,.69)
      if x*e.ax+y*e.ay>0 and d<1040 and abs(x*e.ay-y*e.ax)<26 then hurt(16) end
     end
    elseif d<493 and e.cd<=0 and abs(y)<338 then
     e.ax,e.ay=dx,dy e.cd=3.2 e.ray=.87
    end
   elseif e.kind==5 then
    if e.charge then
     vx,vy=e.ax*621,e.ay*621 e.charge=e.charge-dt if e.charge<=0 then e.charge=nil end
    elseif e.warn then
     vx,vy=0,0 e.warn=e.warn-dt if e.warn<=0 then e.warn=nil e.charge=.38 end
    elseif d<354 and e.cd<=0 then
     e.ax,e.ay=dir(x+r.vx*.21,y+r.vy*.21) e.warn=.62 e.cd=3.25
    end
   end
   if e.kind~=6 then
    local k=floor(e.x/42)+floor(e.y/42)*10000
    for row=-10000,10000,10000 do
     for id=k+row-1,k+row+1 do
      local p=buckets[id]
      if p then
       local a,b=e.x-p.x,e.y-p.y
       local l=a*a+b*b
       if l<900 and l>0 then
        local m=dt*5*(30/sqrt(l)-1)
        e.x=e.x+a*m e.y=e.y+b*m p.x=p.x-a*m p.y=p.y-b*m
       end
      end
     end
    end
    buckets[k]=e
   end
   if e.frost then
    e.frost=e.frost-dt
    if e.kind~=6 then vx,vy=0,0 end
    if e.frost<=0 then
     e.frost=nil
     if e.strike and not e.dead then
      e.strike=nil fx("arc",e.x-37,e.y-211,.24,blue,1,e.x,e.y)
      hit(e,103,0,0)
     end
    end
   end
   e.x=e.x+dt*(vx+e.vx) e.y=e.y+dt*(vy+e.vy)
   e.vx=e.vx*(1-10*dt) e.vy=e.vy*(1-10*dt)
   if not e.dead and not e.phased and r.dash>0 and d<e.rad+33 and e.dashId~=r.dashId then
    e.dashId=r.dashId hit(e,38+6*r.stage,-dx*2,-dy*2)
   elseif not e.dead and not e.fuse and not e.phased and d<e.rad+11 then hurt(e.kind==6 and 22 or e.kind==4 and 20 or 14) end
  end
 end
 for j=#r.bullets,1,-1 do
  local p=r.bullets[j]
  p.x=p.x+p.vx*dt p.y=p.y+p.vy*dt p.life=p.life-dt
  if (p.x-r.x)^2+(p.y-r.y)^2<(p.r+10)^2 then hurt(13) if r.bullets[j]~=p then return end p.life=0 end
  if p.life<.001 then remove(r.bullets,j) end
 end
 for j=#r.mines,1,-1 do
  local p=r.mines[j] p.t=p.t-dt
  if p.t<=0 then
   if dist(r.x-p.x,r.y-p.y)<p.r then hurt(p.marked and 25 or 17) if r.mines[j]~=p then return end end
   fx("wave",p.x,p.y,.32,red,p.r) burst(p.x,p.y,red,12,135)
   shake(4) sfx("boom",.37,1,p.x) remove(r.mines,j)
  end
 end
end
local function collect(dt)
 local r=R
 for j=#r.gems,1,-1 do
  local p=r.gems[j]
  p.age=p.age+dt
  local dx,dy=r.x-p.x,r.y-p.y local d=max(.01,dist(dx,dy))
  if d<r.radius or p.f then
   p.f=true
   if d<=22 then
    if p.v==-1 then heal(9) sfx("cash",.51)
    elseif p.v==-2 then for _,q in ipairs(r.gems) do q.f=true end sfx("rush",.56)
    else if r.k[11] then r.swarm=r.swarm+1 end if r.synergy[20] then r.picked=r.picked+1 end addXP(p.v) foundryPickup(r) sfx("gem",.235,1,p.x) end
    remove(r.gems,j)
   else
    local v=dt*min(2200,530+d*1.64)/d
    p.x=p.x+dx*v p.y=p.y+dy*v
   end
  elseif d>3200 and p.age>39 then remove(r.gems,j) end
 end
 if r.xp>=r.need and r.grace<=0 and mode=="play" then
  r.xp=r.xp-r.need r.level=r.level+1
  r.need=floor(5+4.61*r.level+.33*r.level^2)
  if deal() then sfx(r.special and "altar" or "level",.72) end
 end
end
function step(dt)
 local r=R
 if r.flying then
  r.flying.age=r.flying.age+dt
  if r.flying.age>.43 then r.flying=nil sfx("tick",.39,1.09) end
 end
 r.shake=r.shake*math.exp(-13*dt) r.flash=max(0,r.flash-dt)
 if r.freeze>0 then r.freeze=r.freeze-dt return end
 if r.royal>0 then
  local prev=r.royal
  r.royal=max(0,r.royal-dt)
  if prev>.64 and r.royal<=.64 then
   for _,e in ipairs(r.foes) do
    if not e.dead and abs(e.x-r.x)<770 and abs(e.y-r.y)<460 then
     local dx,dy=dir(e.x-r.x,e.y-r.y)
     hit(e,(e.kind==6 and 340+130*r.stage or 90*r.stage)*(r.k[28] and .85 or 1),dx*3,dy*3,true)
     fx("wave",e.x,e.y,.31,gold,52)
    end
   end
   if mode~="play" or r.stage~=r.lastTier then return end
   if r.k[28] then r.echoA=r.time+.44 else r.bullets={} end r.mines={} r.freeze=.055
   fx("wave",r.x,r.y,.6,gold,835)
   fx("wave",r.x,r.y,.44,red,680)
   shake(18) sfx("slam",.94,1.04)
  elseif r.royal>.64 then dt=dt*.31 end
 end
 r.time=r.time+dt r.grace=r.grace-dt
 r.rush=max(0,r.rush-dt) r.comboT=r.comboT-dt
 if r.comboT<=0 then r.combo=0 r.streak=0 end
 r.kick=max(0,(r.kick or 0)-dt)
 if r.bannerLife then r.bannerLife=r.bannerLife-dt end
 for j=#r.fx,1,-1 do
  local p=r.fx[j] p.age=p.age+dt
  if p.age>=p.life then remove(r.fx,j) end
 end
 move(dt) heroStep(r,dt)
 if mode~="play" then return end
 foundryStep(r,dt)
 if mode~="play" or r.stage>r.lastTier then return end
 roomTick(r,dt)
 director(dt)
 if mode~="play" or r.stage~=r.lastTier then return end
 enemies(dt)
 if mode~="play" or r.stage~=r.lastTier then return end
 auto(dt)
 if mode=="play" and r.stage==r.lastTier then collect(dt) end
end

HeroAPI={hit=hit,explode=explode,projectile=projectile,closest=closest,heal=heal,fx=fx,burst=burst,shake=shake,banner=banner,stats=stats}
