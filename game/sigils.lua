-- One-off rule changes. The regular four suits remain a separate progression track.
sigils={
 {"回旋飞牌","回旋","飞牌命中或飞出后折返","归途可再次击中目标",mint},
 {"飞牌分裂","分裂","每张飞牌首次命中","分裂两枚半伤碎片",lilac},
 {"冲刺分身","分身","冲刺留下持续 3 秒的分身","它会向附近敌人发牌",blue},
 {"火焰拖尾","灼烧","冲刺路径燃烧 3 秒","灼烧范围内所有敌人",orange},
 {"冰冻闪电","冰雷","获得闪电和减速能力","闪电命中减速敌人会分叉",blue},
 {"筹码放电","环绕","获得一枚环绕筹码","每枚筹码定时放电",mint},
 {"小型黑洞","聚怪","每 5 秒制造一处黑洞","牵引敌人后引爆",lilac},
 {"暴击牌雨","暴击","暴击率增加 15%","每 12 次暴击释放牌雨",gold},
 {"半血增伤","高风险","生命上限减半","全部伤害乘以 1.85",red},
 {"反击护盾","反击","每 10 秒格挡一次伤害","格挡后反击并清弹",mint},
 {"追踪星群","拾取","每拾取 8 颗经验宝石","放出 3 枚追踪星芒",gold},
 {"陨石雨","陨星","每 4 秒召唤 3 颗陨石","优先轰击首领区域",orange},
 {"骰子助手","召唤","骰子每 1.6 秒掷出点数","对最近敌人连击 1 至 6 次",paper},
 {"冲刺发牌","冲刺","冲刺时向四周发牌","每击破 10 个敌人减冷却 1 秒",blue},
 {"穿透光束","光束","每发牌 5 次追加贯穿光束","光束可穿透整条路径",red},
 {"残血收割","收割","直接击破生命低于 22% 的小怪","对半血以下首领伤害翻倍",lilac}
}
function isSigilLevel(n)
 return n==3 or n==6 or n==10 or n==15 or n==20
end
function drawSigil(i,x,y,scale)
 local c=sigils[i][5]
 g.push() g.translate(x,y) g.scale(scale)
 local t=T
 if i>=17 then specialIcon(i,true)
 elseif i==1 or i==2 or i==14 then
  local n=i==1 and 2 or i==14 and 8 or 3
  if i==1 then ring(0,0,38,4,c) end
  for j=1,n do
   local a=t+i+tau*j/n
   local r=i==2 and 24 or 37
   if i==1 then star(r*cos(a-.58),r*sin(a-.58),11,gold) end
   sprite(ace,cos(a)*r,sin(a)*r,n==2 and 1.7 or 1.25,a,c)
  end
  star(0,0,18,gold)
 elseif i==3 then
  sprite(cats[2],-32,0,2.9,-.13,lilac,.66) sprite(cats[1],32,0,2.9,.13,mint,.66)
  sprite(cats[2],0,6,3.38,0,white)
 elseif i==4 or i==12 then
  for j=-2,2 do
   local a=(j+3)*.39+t*3
   local x=j*18
   local y=abs(j)*7
   if i==12 then
    if j%2==0 then
     line(x,y,x+26,y-48,7,red) line(x,y,x+18,y-44,4,gold) circ(x,y,13,orange) circ(x,y,8,gold)
    end
   else
    poly(red,x-19,y+20,x+4*sin(a),y-48+8*sin(a),x+19,y+20)
    poly(gold,x-14,y+20,x+6*cos(a),y-25+9*sin(a),x+14,y+20)
   end
  end
 elseif i==5 or i==6 or i==15 then
  for j=1,5 do
   g.push() g.rotate(i==15 and -.7 or j*tau/5+t*.4)
   if i==15 then line(-66,j*5-15,66,j*5-15,j==3 and 9 or 4,j==3 and white or red)
   else line(0,0,12,-15,5,c) line(12,-15,0,-39,4,white)
    if i==6 then sprite(chips[j],0,-43,.86,-t) else star(0,-42,12,mint) end
   end
   g.pop()
  end
  star(0,0,26,gold)
 elseif i==7 or i==8 then
  for j=1,10 do
   local a=j*tau/10+t
   if i==8 then sprite(pips[(j%4)+1],44*cos(a),43*sin(a),1.22,a,c)
   else ring(10*cos(a),10*sin(a),20+j*2,2,lilac,.64) end
  end
  if i==7 then circ(0,0,24,black) else num("7",0,0,77,gold,nil,4) end
 elseif i==9 or i==10 then
  for j=1,10 do
   g.push() g.rotate(j*tau/10+t*.5) poly(c,-9,-35,0,-53,9,-35) g.pop()
  end
  ring(0,0,35,4,c) sprite(pips[i==9 and 1 or 3],0,1,4,0,c)
  if i==9 then line(8,-27,-4,0,4,ink) line(-4,0,7,24,4,ink) end
 elseif i==11 then
  for j=1,7 do
   local a=t+tau*j/7
   sprite(pips[4],cos(a)*43,sin(a)*36,1.5,a,mint)
  end
  star(0,0,32,gold)
 elseif i==13 then
  g.push() g.rotate(sin(T)*.32) box(-34,-34,68,68,paper,1,9)
  for j=-1,1,2 do for k=-1,1,2 do circ(j*18,k*18,6,ink) end end
  circ(0,0,8,red) g.pop()
 else
  ring(0,0,43,5,gold) ring(0,0,36,2,paper)
  line(0,0,0,-33,5,c) line(0,0,25*cos(T*2),25*sin(T*2),5,red)
  circ(0,0,6,paper)
 end
 g.pop()
end
function sigilDraft()
 local r=R
 num("LEVEL   "..r.level,640,46,36,gold,nil,3)
 txt("选 择 符 文",640,97,40,paper,nil,4)
 for j,i in ipairs(r.offer) do
  local u=sigils[i] local c=u[5]
  local x=640+(j-2)*353
  local k,on=area(x,355,307,384,function() selectCard(j) end)
  local rise=max(0,1-(age-.044*j)*4)
  g.push() g.translate(x,362-k*12+400*rise^3+sin(T*2+j)*4)
  g.rotate((j-2)*.037+rise*.11)
  g.scale(1+.038*k)
  shine(0,0,300,c,.33+.34*k)
  panel(-150,-190,300,380,ink,on and gold or c)
  box(-144,-184,288,368,c,.23,10)
  box(-140,-180,280,360,black,1,8)
  for n=1,3 do
   local a=T*(n%2==0 and -.23 or .19)+j
   local rad=43+n*16
   ring(0,-76,rad,2,c,.18+.06*n)
   for l=1,8 do
    local b=a+l*pi/4
    star(rad*cos(b),-76+rad*sin(b),n==1 and 4 or 7,n%2==1 and gold or c,.7)
   end
  end
  shine(0,-76,161,c,.55) drawSigil(i,0,-76,1.19)
  num(j,-117,-155,32,c)
  txt(u[1],0,40,32,paper,nil,3)
  box(-57,67,114,29,c,1,6)
  txt(u[2],0,81,20,ink)
  txt(u[3],0,121,20,white,nil,1,1,261)
  txt(u[4],0,151,20,c,nil,1,1,263)
  comboTag(i,0,-185)
  local a=(T*.42+j*.14)%1
  star(-148+296*a,-189,10+7*sin(T*4),white)
  star(148-296*a,189,8,gold)
  g.pop()
 end
 txt("本局符文  "..#r.order.." / 5     效果持续至本局结束",640,579,20,paper,nil,2)
 forecast()
 btn("换一批  [R]    "..r.rolls,640,661,250,49,r.rolls>0 and teal or nil,reroll,21)
end
function viewSigils()
 panel(156,50,968,620,night)
 txt("本局符文",640,104,36,gold,nil,3)
 for j,i in ipairs(R.order) do
  local x=336 local y=134+j*76
  local u=sigils[i]
  box(207,y-34,866,69,ink,1,10)
  drawSigil(i,x-74,y,.51)
  txt(u[1],x,y,23,u[5],"l")
  txt(u[3],x+171,y-13,20,paper,"l")
  txt(u[4],x+171,y+13,20,dim,"l")
 end
 if #R.order==0 then txt("达到 3 级时选择第一个符文",640,326,24,dim) end
 btn("返回暂停",640,608,245,48,teal,function() changeMode("pause") end,22)
end
function drawMagic(r)
 local x,y=r.x,r.y
 if r.twin then
  shine(r.twin.x,r.twin.y,88,red,.71)
  sprite(cats[1],r.twin.x,r.twin.y,2.45,-.12,orange,.86)
 end
 if r.shadow and r.synergy[3] then
  line(r.shadow.x,r.shadow.y,x,y,11,lilac,.35)
  line(r.shadow.x,r.shadow.y,x,y,4,mint,.87)
  local v=(r.time*1.69)%1
  star(mix(x,r.shadow.x,v),mix(y,r.shadow.y,v),13,white)
 end
 for _,p in ipairs(r.traps) do
  ring(p.x,p.y,35*p.t+7,3,lilac)
  star(p.x,p.y,9+sin(T*20)*4,paper)
 end
 for _,p in ipairs(r.coals) do
  circ(p.x,p.y,93,red,.13) ring(p.x,p.y,93,3,orange,.48)
  shine(p.x,p.y,131,orange,.55)
  for i=1,17 do
   local y=p.y+sin(i*23)*62-((T+i*.7)%1)*23
   local x=p.x+sin(i*5.3)*62
   poly(orange,x-5,y+7,x+2,y-12,x+6,y+7)
  end
 end
 if r.hole then
  local p=r.hole
  local a=T*3
  shine(p.x,p.y,292,lilac,.64)
  for j=1,14 do
   local t=(j*.072+T*.83)%1
   local d=(1-t)^1.5*246+24
   local w=a+j*4.2
   ring(p.x,p.y,d,1+3*t,lilac,.46*t)
   star(p.x+cos(w)*d,p.y+sin(w)*d,9*t,white)
  end
  circ(p.x,p.y,34,black) ring(p.x,p.y,35,3,lilac)
  g.push() g.translate(p.x,p.y) g.rotate(-.41)
  col(paper) g.setLineWidth(3) g.ellipse("line",0,0,69,10)
  g.pop()
 end
 if r.fire then
  local p=r.fire
  for j=0,10 do
   local x,y=p.x+p.ax*j*18,p.y+p.ay*j*18
   shine(x,y,78,orange,.55)
   local s=sin(T*17+j*5)
   poly(red,x-17,y+12,x+s*9,y-37+s*15,x+15,y+11)
   poly(gold,x-10,y+8,x-s*8,y-21+s*9,x+8,y+7)
  end
 end
 if r.shadow then
  local p=r.shadow
  shine(p.x,p.y,93,lilac,.6)
  sprite(cats[2],p.x,p.y,2.42,.14,lilac,.8)
  ring(p.x,p.y,31,2,lilac,.75)
 end
 for _,p in ipairs(r.comets) do
  ring(p.x,p.y,99,2,gold,.76)
  star(p.x,p.y,19,gold)
  local x,y=p.x+p.t*242,p.y-p.t*504
  line(x,y,x+46,y-96,16,orange,.7) line(x,y,x+24,y-54,9,white)
  if p.giant then shine(x,y,178,orange,.74) circ(x,y,61,orange) circ(x,y,55,ink) end
  circ(x,y,22,red) circ(x+3,y-3,18,orange) circ(x+8,y-8,12,paper)
 end
 if r.k[13] then
  local d=r.die
  g.push() g.translate(d.x,d.y) g.rotate(d.left>0 and T*5 or .18)
  box(-18,-18,36,36,ink,1,6) box(-16,-16,32,32,paper,1,4)
  if d.face%2==1 then circ(0,0,3,red) end
  if d.face>=2 then circ(-9,-9,3,ink) circ(9,9,3,ink) end
  if d.face>=4 then circ(-9,9,3,ink) circ(9,-9,3,ink) end
  if d.face==6 then circ(-9,0,3,ink) circ(9,0,3,ink) end
  g.pop()
 end
 if r.k[10] and r.shield<=0 then
  ring(x,y,43+2*sin(T*4),2,mint)
  for j=1,6 do star(x+43*cos(T+j*tau/6),y+43*sin(T+j*tau/6),7,mint) end
 end
end
