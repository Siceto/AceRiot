local function boltIcon(x,y)
 g.push() g.translate(x,y) g.rotate(.24)
 poly(orange,-5,-47,18,-47,2,-6,23,-6,-10,49,-2,9,-23,9)
 poly(gold,-7,-47,14,-47,-1,-7,18,-7,-10,43,-5,5,-23,5)
 line(-4,-45,-16,-2,4,white)
 g.pop()
end
function upgradeIcon(i,c)
 local t=T
 if i>=25 then wildIcon(i) elseif i>=17 then specialIcon(i,false) elseif i==1 then
  for j=-1,1 do sprite(ace,j*27,7+abs(j)*5,2.78,j*.36+.06*sin(t*3)) end
 elseif i==2 then
  for j=1,12 do local a=j*pi/6+t*.5 line(0,0,54*cos(a),54*sin(a),6,gold) end
  circ(0,3,39,ink) circ(0,3,36,"513b65")
  sprite(pips[1],0,5,3.5,0,red) star(29,-31,15,white)
 elseif i==3 then
  sprite(pips[1],0,3,6+sin(t*4)*.3,0,red)
  box(-21,-3,42,11,white) box(-5,-18,11,42,white)
 elseif i==4 then
  for n=-1,1 do sprite(chips[4],n*31,-abs(n)*9,1.75,n*.2) end
  num("x2",0,5,76,paper,nil,5)
 elseif i==5 then
  for j=-1,1,2 do g.push() g.translate(j*40,5) g.scale(.53) boltIcon(0,0) g.pop() end
  boltIcon(0,0)
 elseif i==6 or i==7 then
  for j=-2,2 do line(-61+abs(j)*8,j*10,7,j*10,4,c) end
  if i==7 then
   sprite(chips[1],-10,0,2,T) line(-61,0,65,0,8,gold)
   poly(gold,72,0,53,-14,53,14)
  else sprite(ace,16,0,3,.24+sin(t*2)*.08) end
 elseif i==8 then
  for n=1,6 do g.push() g.rotate(pi*n/3+t*.4) line(0,0,0,46,6,mint)
   line(-10,35,0,25,5,white) line(0,25,10,35,5,white) g.pop() end
  sprite(pips[2],0,0,3,0,blue)
 elseif i==9 or i==11 or i==12 then
  for n=1,3 do
   local a=t*1.5+n*tau/3
   if i==9 then sprite(chips[n],44*cos(a),41*sin(a),1.1,-a)
   elseif i==11 then sprite(pips[4],45*cos(a),40*sin(a),1.45,a,mint)
   else ring(0,0,11+((n*14+t*22)%42),4,mint,.75) end
  end
  if i==11 then sprite(cats[3],0,1,2.45)
  else sprite(chips[3],0,0,1.74,t*.48) end
 elseif i==10 then
  for n=1,3 do line(-66,n*12-15,-10,n*12-15,5,mint) end
  sprite(cats[3],10,sin(t*8)*4,3.55,.17)
 elseif i==13 then
  for j=-1,1 do num("7",j*35,-abs(j)*6,87,j==0 and gold or red,nil,4) end
 elseif i==14 then
  for j=1,7 do sprite(chips[4],(j-4)*16,abs(j-4)*6,1.54,t*.48) end
  star(0,-23,21,white)
 elseif i==15 then
  for j=1,8 do local a=t*.83+j*pi/4 sprite(ace,40*cos(a),40*sin(a),1.27,a,gold) end
  star(0,0,24,white)
 else
  poly(orange,0,-46,40,-29,31,22,0,49,-31,22,-40,-29)
  poly(gold,0,-46,39,-29,30,18,0,42,-30,18,-39,-29)
  poly(ink,0,-36,30,-23,23,15,0,34,-23,15,-30,-23)
  sprite(pips[4],0,-2,3.2,0,gold)
 end
end
local function explain(u,n)
 local key=u[5]
 if key=="bolt" then return "每秒放电，最多击中 "..(n+3).." 个敌人","闪电能跳到下一个目标身上" end
 if key=="nova" then return "每隔 "..string.format("%.1f",2.55-.21*(n+1)).." 秒向四周齐射","一次发射 "..(10+3*n).." 枚，覆盖所有方向" end
 if key=="bounty" then return "标记附近生命上限最高的敌人","对它多打 "..(40+15*n).."% 伤害，击杀后爆炸" end
 if key=="bounce" then return "命中后弹向附近的敌人","最多连续弹射 "..(n+1).." 次" end
 if key=="ice" then return "命中后让敌人减速 "..(16+16*n).."%","持续 1.2 秒，对首领效果减半" end
 if key=="heart" or key=="guard" then
  local m=key=="heart" and 30 or 15
  if R.seal[10] then m=math.ceil(m*.5) end
  return u[2],"立即回复 "..math.ceil(m*(1-.22*save.hard)).." 点生命"
 end
 return u[2],u[3]
end
local function card(j,index)
 local u=upgrades[index]
 local s=u[4] local c=suits[s]
 local cx=640+314*(j-(#R.offer+1)/2)
 local k,on=area(cx,358,277,369,function() selectCard(j) end)
 local a=clamp((age-.05*(j-1))*4.9,0,1)
 local t=1-(1-a)^3
 local x,y=cx,367-17*k+390*(1-t)+3*sin(T*2+j)
 local tilt=mouseMode and on and clamp((mx-cx)*.00048,-.067,.067) or 0
 g.push() g.translate(x,y) g.rotate((j-2)*.024*(1-k)+tilt) g.scale(.915+t*.085+k*.055,.94+t*.06+k*.055)
 if on then shine(0,0,289,c,.44) end
 panel(-133,-184,266,368,paper,on and gold or ink,15)
 box(-127,-178,254,356,ink,1,11) box(-124,-175,248,350,paper,1,9)
 local b=R.suit[s]==2
 box(-114,-165,228,142,ink,1,6)
 g.push() g.translate(0,-94)
 for q=1,20 do
  local f=q*pi*.1+T*.18
  col(c,.18) g.polygon("fill",0,0,106*cos(f),70*sin(f),106*cos(f+.19),70*sin(f+.19))
 end
 shine(0,0,120,c,.45)
 star(-83,-8,10,gold) star(80,-31,6,white) star(86,32,10,gold)
 upgradeIcon(index,c) g.pop()
 box(-115,-165,35,48,paper,1,4)
 num(j,-98,-153,28,ink)
 sprite(pips[s],-98,-130,1.45,0,c)
 txt(u[1],0,6,31,ink)
 local n=R.lv[u[5]]
 box(-97,32,194,28,ink,1,6)
 txt(suitNames[s],-61,46,19,c)
 txt(n==0 and "新技能" or n+1>=u[6] and "升到满级" or "升至 "..(n+1).." 级",37,46,18,gold)
 local line1,line2=explain(u,n)
 txt(line1,0,84,20,ink,nil,nil,1,234)
 txt(line2,0,113,18,"524766",nil,nil,1,234)
 line(-95,137,95,137,2,"d6b7a2")
 if b then txt("激活同花",0,155,20,wine)
 elseif R.suit[s]>=3 then txt("同花已生效",0,155,18,teal)
 else
  for q=1,3 do sprite(pips[s],(q-2)*29,155,1.37,0,q<=R.suit[s] and c or q==R.suit[s]+1 and ink or "ccafa0") end
 end
 comboTag(index,0,-178)
 if on then star(127,-163,12+sin(T*3)*7,white) star(-127,129,9+sin(T*4)*4,gold) end
 g.pop()
end
local function choose()
 txt("已学技能  "..R.slotCount.." / "..slotLimit(R).."      符文  "..#R.order.." / 5",52,54,20,dim,"l",2)
 if R.stage<3 then txt("下一幕能多学 1 种技能",52,87,17,mint,"l") end
 if R.special then
  sigilDraft()
  btn("技能手册   Tab",1114,58,200,42,"554484",skillbook,19)
  return
 end
 num("LEVEL   "..R.level,640,57,40,gold,nil,3)
 txt(R.slotCount>=slotLimit(R) and "技能栏已满，选一项升级" or "选择一项技能",640,111,36,paper,nil,3)
 for j,i in ipairs(R.offer) do card(j,i) end
 local s=upgrades[R.offer[focus] or R.offer[1]][4]
 txt(suitNames[s].."同花   "..min(3,R.suit[s]).."/3     "..flush[s],640,579,20,suits[s],nil,2)
 forecast()
 btn("换一批  [R]    "..R.rolls,640,660,244,49,R.rolls>0 and teal or nil,reroll,21)
 btn("技能手册   Tab",1114,58,200,42,"554484",skillbook,19)
 txt("按 1 / 2 / 3 选择",48,670,18,dim,"l",1)
end
local function pause()
 panel(199,26,882,669,night)
 txt("暂停",555,74,36,gold,nil,3)
 num("LV "..R.level.."   /   "..clock(R.time),248,78,30,paper,"l")
 txt(decks[save.deck][1],788,78,20,paper,"r")
 for s=1,4 do
  local x=328+(s-1)*208
  box(x-96,118,192,320,ink,1,10)
  sprite(pips[s],x-49,145,2,0,suits[s])
  num(min(3,R.suit[s]).." / 3",x+19,143,31,suits[s])
  for i=1,8 do
   local u=upgrades[i<=4 and (s-1)*4+i or i<=6 and 17+2*(s-1)+i-5 or 25+2*(s-1)+i-7] local n=R.lv[u[5]]
   txt(u[1],x-78,156+28*i,18,n>0 and paper or "847da1","l")
   num(n,x+74,155+28*i,24,n>0 and gold or dim,"r")
  end
  txt(R.suit[s]>=3 and "同花生效" or "尚未同花",x,409,18,R.suit[s]>=3 and mint or dim)
 end
 txt(string.format("伤害 %d%%      暴击 %d%%      每次普攻 %d 发      移速 %d",floor(R.power*100+.5),floor(R.crit*100+.5),R.fan,floor(R.speed)),640,472,20,paper)
 btn("继续游戏",434,538,188,54,red,function() changeMode("play") end)
 btn("符文  "..#R.order,640,538,188,54,"7152ae",function() changeMode("sigils") end,23)
 btn("组合技  "..#R.active,846,538,188,54,"b44c51",function() changeMode("recipes") end,23)
 btn("接龙与交易",434,620,188,48,"326cd0",function() changeMode("tableinfo") end,22)
 btn("游戏设置",640,620,188,48,teal,function() changeMode("options") end,22)
 btn("结算离场",846,620,188,48,nil,function() changeMode("confirm",2) end,22)
 btn("技能手册   Tab",928,76,204,42,"554484",skillbook,19)
end
local function result()
 local r=R local win=r.outcome=="win"
 if win then
  shine(640,258,670,gold,.58)
  for i=1,68 do
   local x=640+sin(i*93.1)*(360+312*min(1,age*1.5))
   local y=((i*151+age*(93+43*sin(i)))%820)-50
   if i%4==0 then sprite(chips[4],x,y,.86+.3*sin(i),age*2+i)
   else star(x,y,6+cos(i+T*6)*5,suits[i%4+1],.8) end
  end
 end
 g.push() g.translate(0,-110*max(0,1-age*3)^3)
 panel(335,62,610,598,night,win and gold or wine)
 local c=win and gold or red
 txt(win and "王牌登顶" or r.endless and "无尽终局" or "本局结束",640,132,48,c,nil,4)
 num(money(floor(r.score*min(1,age*1.5))),640,211,77,white,nil,3)
 num("S C O R E",640,263,21,gold)
 for i,a in ipairs({{"生存时间",clock(r.time)},{"击破总数",r.kills},{"最高连击",r.record},{"击败首领",r.crowns}}) do
  local x=389+253*((i-1)%2) local y=306+52*floor((i-1)/2)
  txt(a[1],x,y,21,dim,"l") num(a[2],x+209,y,31,paper,"r")
 end
 box(418,398,444,64,ink,1,10)
 sprite(chips[4],474,429,1.2,T)
 txt("本局筹码",573,429,24,paper)
 num("+"..reward(),789,427,45,gold,"r")
 txt("反击  "..(r.parries or 0).."       接龙  "..r.chainHits.."       元素反应  "..r.reactCount,640,475,17,mint)
 btn(win and "继续无尽" or "再来一局",640,519,361,58,red,win and endless or playAgain,26)
 btn("结算并返回",640,600,361,50,teal,leaveTable,22)
 g.pop()
end
function runUI()
 if mode=="level" then choose()
 elseif mode=="pause" then pause()
 elseif mode=="sigils" then viewSigils()
 elseif mode=="result" then result()
 elseif mode=="confirm" then
  panel(363,218,554,284)
  txt("提前离场？",640,278,36,paper)
  txt("保留本局 "..reward().." 枚筹码，结束本次挑战",640,345,21,gold)
  btn("确认结算",521,423,203,54,red,leaveTable)
  btn("继续游戏",759,423,203,54,teal,function() changeMode("play") end)
 end
end
