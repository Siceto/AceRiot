-- UI shared between the draft, the pause screen, and the play field.
local E,P,tr,pair,bets=DeckData.spells,DeckData.combos,DeckData.triggers,DeckData.pair,DeckData.offers
local function mask(i,x,y,s,c)
 g.push() g.translate(x,y) g.scale(s)
 if i==1 then
  for d=-1,1 do sprite(chips[4],d*36,8-abs(d)*10,2,d*.28+T*.12) end
  star(24,-28,13,white)
 elseif i==2 then
  sprite(ace,0,0,3.36,T*.1,c)
  for _,d in ipairs({-1,1}) do sprite(chips[1],47*d,14*d,1.45,T*d) end
 else
  sprite(pips[1],0,2,5,0,red)
  box(-21,-5,42,12,white) box(-6,-20,12,43,white)
 end
 g.pop()
end
local function chainName(r)
 local s={}
 for _,card in ipairs(r.links) do s[#s+1]=E[card.id][1] end
 return table.concat(s,"  >  ")
end
local function reaction(r,idx)
 local a,b=r.links[idx],r.links[idx+1]
 return a and b and P[pair(a.id,b.id)]
end
function drawOffers()
 local r=R local link=mode=="link"
 local first=#r.links==0
 local d=decks[save.deck]
 local u=math.min(1,age*6)
 num(link and ("A C T    0 "..r.stage.."    /    C H A I N") or "B O N U S    /    D E A L",640,49,28,gold,nil,2)
 txt(link and (first and "选择你的起手牌" or "选场地，接上下一张牌") or "金色牌桌",640,99,44,paper,nil,4)
 if link then
  if first then
   txt("每幕选一张。满足首牌条件时，整列依次发动。",640,153,23,white,nil,2)
  else
   txt("当前   "..chainName(r).."     /     "..tr[r.links[1].tr][1].." 触发整列",640,154,21,mint,nil,2)
  end
 else txt("前两项附带代价，效果持续整局。第三项可直接补给。",640,155,21,paper,nil,2) end
 for j=1,3 do
  local a=link and r.choose[j] or r.options[j]
  local b=link and E[a.id] or bets[a] or {"补给包","回复 19 点生命","再获得一次换牌机会",mint}
  local c=link and b[2] or b[4]
  local x=640+356*(j-2)
  local k,on=area(x,370,316,357,function() if link then takeLink(j) else takePrize(j) end end)
  local w=1-clamp((age-.045*(j-1))*3.45,0,1)
  g.push() g.translate(x,379+265*w*w-12*k+sin(T*1.85+j)*2) g.rotate((j-2)*.021*(1-k)) g.scale(.98+.047*k)
  shine(0,-8,300,c,.24+.38*k)
  panel(-153,-173,306,346,ink,on and gold or c,16)
  box(-145,-165,290,330,c,.12,11)
  box(-140,-161,280,148,ink,1,9)
  for q=1,24 do
   local z=q*pi/12+T*.22
   col(c,.112) g.polygon("fill",0,-86,129*cos(z),-86+68*sin(z),129*cos(z+.123),-86+68*sin(z+.123))
  end
  ring(0,-87,60,1,c,.42)
  shine(0,-87,117,c,.36)
  if link then tileGlyph(a.id,0,-86,1.17) else mask(j,0,-86,1.03,c) end
  num(j,-118,-139,28,c,nil,2)
  star(112,-131,8+sin(T*4+j)*3,paper)
  txt(b[1],0,16,33,paper,nil,2)
  if link then
   txt(b[3],0,56,20,white,nil,1,1,281)
   box(-127,83,254,2,c,.5)
   if first then
    txt("发动条件",0,104,17,dim)
    txt(tr[a.tr][1],0,137,23,c,nil,2)
   else
    txt("首位触发    "..tr[a.tr][1],0,103,18,c,nil,1)
    txt(rooms[a.room][1],0,137,23,rooms[a.room][3],nil,2)
   end
  else
   txt(j==3 and "直接领取" or "立即生效",0,49,17,c)
   txt(b[2],0,87,20,mint,nil,1,1,275)
   line(-104,111,104,111,1,c,.47)
   txt(b[3],0,138,20,j==3 and gold or "ff9285",nil,1,1,275)
  end
  if on then star(-148,164,11+sin(4*T)*4,gold) star(143,-167,13,white) end
  g.pop()
 end
 if link and first then
  txt(d[1].."    /    "..d[6],640,590,21,d[3],nil,2)
  txt("E  "..d[5].."    "..d[7],640,624,20,paper,nil,2)
 elseif link then
  local a=r.choose[focus] or r.choose[1]
  local last=r.links[#r.links]
  local react=P[pair(last.id,a.id)]
  txt(E[last.id][1].." + "..E[a.id][1].."    "..react[1].."  ·  "..react[2],640,592,22,gold,nil,2)
  local room=rooms[a.room]
  txt(room[1].."    "..room[2],640,628,20,room[3],nil,2)
 else txt("当前生命  "..r.hp.." / "..r.maxhp.."      剩余换牌  "..r.rolls,640,604,22,mint,nil,2) end
 txt(link and not first and "1 / 2 / 3  选牌     ·     战斗中按 C 轮换首牌并重置进度" or "1 / 2 / 3  选牌     ·     方向键切换     ·     Enter 确认",640,678,19,dim,nil,2,u)
end
function drawTableInfo()
 local r=R
 local d=decks[save.deck]
 panel(116,42,1048,627,night)
 txt("本局牌桌",640,86,35,gold,nil,3)
 txt(d[1].."     "..d[6].."    E  "..d[5].."  "..d[7],640,135,20,paper,nil,1,1,975)
 for j=1,3 do
  local x=315+(j-1)*325 local a=r.links[j]
  box(x-151,169,302,130,ink,1,10)
  if a then
   local b=E[a.id]
   tileGlyph(a.id,x-94,234,.83)
   txt(b[1],x+43,203,25,b[2],nil,2)
   txt(tr[a.tr][1].." 触发",x+42,239,18,paper)
   txt(j==1 and "当前首牌" or "第 "..j.." 张",x+43,269,17,j==1 and gold or dim)
  else txt("第 "..j.." 幕抽取",x,235,22,dim) end
 end
 for i=1,2 do
  local v=reaction(r,i)
  if v then txt(v[1].."    "..v[2],640,319+i*30,20,mint) end
 end
 if #r.links==1 then txt("不同元素落在同一处就会反应。第二幕起，按 C 可轮换首牌。",640,354,20,mint) end
 txt("接龙 "..r.chainHits.." 次      元素反应 "..r.reactCount.." 次      冲刺反击 "..(r.parries or 0).." 次",640,418,21,gold)
 for i=1,3 do
  local b=bets[r.seals[i]]
  if b then
   local x=315+(i-1)*325
   box(x-151,455,302,103,ink,1,10)
   txt(b[1],x,475,21,b[4]) txt(b[2],x,507,17,paper,nil,nil,1,287) txt(b[3],x,535,17,"ff9285")
  end
 end
 if r.room and #r.seals==0 then local m=rooms[r.room.id] txt(m[1].."    "..m[2],640,505,20,m[3])
 elseif #r.seals==0 then txt("在金色牌桌内停留片刻，可以换取附带代价的能力或补给。",640,505,20,dim) end
 btn("轮换首牌  C",375,605,228,47,#r.links>1 and teal or nil,function()
  if #r.links>1 then r.cycle=0 cycleChain() end
 end,21)
 btn("元素图鉴",640,605,228,47,"326cd0",function() changeMode("album") end,21)
 btn("返回暂停",905,605,228,47,red,function() changeMode("pause") end,21)
end
function drawFoundry(r)
 local t=r.time
 for _,v in ipairs(r.pools) do
  local x,y,c=v.x,v.y,v.c
  local m=min(1,(v.untilT-t)*3) local sz=v.rad*(.9+.1*min(1,8*(t-v.start)))
  local id=v.id
  circ(x,y,sz,c,.076*m)
  ring(x,y,sz,1.6,c,.42*m)
  local count=(id==1 or id==16) and 15 or 8
  for j=1,count do
   local a=j*tau/count+t*(id%10==6 and 3.15 or .54)
   local d=sz*(.76+.16*sin(j*6.53+t*3))
   local X,Y=x+cos(a)*d,y+sin(a)*d
   if id==1 or id==16 then
    g.push() g.translate(X,Y) g.rotate(.2*sin(t+j))
    box(-3,-(t*37+9*j)%18,6,12,orange,.67*m)
    box(-2,1,4,7,gold,.85*m) g.pop()
   elseif id==4 or id==46 or id==24 then star(X,Y,8+sin(T*9+j)*3,c,.76*m)
   elseif id==3 or id==23 or id==36 then
    g.push() g.translate(X,Y) g.rotate(a) col(c,m*.76) g.polygon("fill",0,-12,4,0,0,12,-4,0) g.pop()
   elseif id==2 then ring(X,Y,4,2,c,.83*m)
   elseif id==5 then box(X-3,Y-3,6,6,c,.8*m)
   else
    line(X,Y,x+cos(a+.4)*d*.84,y+sin(a+.4)*d*.84,3,c,m*.57)
   end
  end
 end
 for _,p in ipairs(r.pads) do
  box(p.x-23,p.y-9,46,18,ink,.95,6)
  for j=-1,1 do line(p.x+j*12-6,p.y+4,p.x+j*12,p.y-5,3,mint) line(p.x+j*12,p.y-5,p.x+j*12+6,p.y+4,3,mint) end
 end
 for _,p in ipairs(r.units) do sprite(chips[4],p.x,p.y,1.78,T) sprite(ace,p.x,p.y,1.16,.13) end
 if r.mark and not r.mark.dead then
  local v=r.mark
  ring(v.x,v.y,v.rad+13+2*sin(T*6),3,gold)
  sprite(chips[4],v.x,v.y-v.rad-20,.89,T)
 end
 local b=r.chest
 if b then
  local x,y=b.x,b.y
  circ(x,y,91,gold,.114) ring(x,y,91,3,gold,.72)
  for j=1,42 do
   local a=j*tau/42-1.57
   circ(x+91*cos(a),y+91*sin(a),j<=42*b.v/1.55 and 5 or 2,j<=42*b.v/1.55 and mint or paper)
  end
  shine(x,y,108,gold,.52)
  sprite(chips[4],x,y,2.68+sin(T*6)*.15,T*.6)
  for j=-1,1 do sprite(ace,x+j*11,y-7,1.45,j*.35) end
  box(x-60,y+33,120,28,ink,.97,7)
  txt(b.v>0 and "留在圈内" or "金色牌桌",x,y+47,18,gold)
 end
end
function handHud(r)
 local m,str,c,ready=heroMeter(r)
 panel(273,645,215,48,ink,ready and c or "665572",10)
 box(280,652,32,33,c,1,5) num("E",296,667,28,ink)
 txt(str,397,663,19,ready and c or white,nil,1,1,156)
 box(322,679,154,5,night) if m>0 then box(322,679,m*154,5,c) end
 if r.links[1] then
  local a=r.links[1] local spec=tr[a.tr] local sh=E[a.id][2]
  panel(790,645,201,48,ink,sh,10)
  num("C",809,665,24,#r.links>1 and gold or dim)
  txt(spec[1],866,664,16,paper,nil,nil,1,89)
  for j,v in ipairs(r.links) do
   local d=r.time-(r.pulseAt or -9)-(j-1)*.19
   local x=903+21*j
   if d>0 and d<.3 then shine(x,664,34,E[v.id][2],1-d/.3) end
   tileGlyph(v.id,x,665,.207)
  end
  box(801,680,178,4,night)
  local p=r.charged/spec[2]
  if p>0 then box(801,680,178*p,4,sh) end
 end
 if r.reactUntil and r.reactUntil>r.time then
  local z=clamp((r.reactUntil-r.time)*4,0,1)
  txt(r.reaction,891,620,21,r.reactColor,nil,2,z)
 end
 local h=r.chest
 if r.room and r.room.stage==r.stage then
  local d=rooms[r.room.id]
  box(35,109,111,32,ink,.9,7)
  txt(d[1],90,124,18,d[3])
 end
 if h then
  local dx,dy=h.x-r.x,h.y-r.y
  local x,y=640+dx,376+dy
  local s=max(1,abs(dx)/540,abs(dy)/220)
  if s>1 then
   x,y=640+dx/s,376+dy/s
   g.push() g.translate(x,y) g.rotate(math.atan2(dy,dx)) poly(gold,33,0,15,-9,15,9) g.pop()
   sprite(chips[4],x,y,1.12,T)
  end
  local yy=r.room and 164 or 131
  box(35,yy-16,174,34,ink,.9,7) txt("金色牌桌   "..math.ceil(h.endT-r.time).." 秒",122,yy,18,gold)
 end
end
