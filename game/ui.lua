local function titleLogo()
 return stamp(336,107,function()
  local ft=font(81,true)
  g.setFont(ft)
  local s="ACE RIOT"
  local w=ft:getWidth(s)
  g.push() g.translate(168,44) g.shear(-.085,0) g.scale(290/w,1.17)
  local function fill(c,x,y)
   col(c) g.print(s,x-w/2,y-ft:getHeight()/2)
  end
  for j=12,0,-1 do
   for i=0,15 do fill(ink,4*cos(i*pi/8),j+4*sin(i*pi/8)) end
  end
  for j=9,1,-1 do fill(j>6 and wine or j>3 and red or orange,0,j) end
  fill(gold,0,0)
  fill(paper,0,-2)
  g.pop()
 end)
end
local function poster(i)
 return stamp(104,140,function()
 local c=decks[i][3]
 box(0,0,104,140,ink,1,5) box(1,1,102,138,"d8a272",1,5) box(1,1,102,135,paper,1,5)
 box(4,4,96,129,ink,1,4) box(5,5,94,127,gold,1,3) box(6,6,92,125,ink,1,3)
 box(10,10,84,117,"21466a",1,24)
 for j=1,36 do
  local a=j*tau/36
  col(j%2==0 and c or mint,.16)
  g.polygon("fill",52,66,52+42*cos(a),66+54*sin(a),52+42*cos(a+.105),66+54*sin(a+.105))
 end
 ring(52,66,39,1,gold,.6) ring(52,66,36,1,gold,.6)
 for j=1,24 do local a=j*tau/24 circ(52+37.5*cos(a),66+37.5*sin(a),.9,gold) end
 for j=1,2 do
  g.push() if j==2 then g.translate(104,137) g.rotate(pi) end
  box(6,6,15,32,paper,1,3)
  num("A",13,13,18, i==2 and ink or c)
  sprite(pips[decks[i][4]],13.5,28,.87,0,i==2 and ink or c)
  line(23,9,80,9,1,gold) star(52,9,4,gold)
  for k=1,3 do star(96-k*3,5+k*4,1.8,gold) end
  g.pop()
 end
 sprite(portraits[i],52,69,.95)
 box(24,116,56,10,ink)
 line(24,116,80,116,1,gold)
 num("A C E   R I O T",52,121,10,gold)
 end)
end
local function plainCard(i)
 return stamp(84,117,function()
  box(0,0,84,117,ink,1,6) box(1,1,82,115,"ce9b80",1,5) box(1,1,82,112,paper,1,5)
  box(4,4,76,106,ink,1,4) box(5,5,74,104,paper,1,4)
  local c=i==1 and red or ink
  for n=1,2 do
   g.push() if n==2 then g.translate(84,113) g.rotate(pi) end
   num(i==1 and "Q" or "K",14,15,21,c)
   sprite(pips[i],14,30,.9,0,c)
   g.pop()
  end
  sprite(pips[i],42,56,3.7,0,c)
 end)
end
local cards,plains,logo,stars={},{},nil,{}
function initUI()
 for i=1,#decks do cards[i]=poster(i) end
 for i=1,2 do plains[i]=plainCard(i) end
 logo=titleLogo()
 local gen=love.math.newRandomGenerator(88)
 for i=1,78 do stars[i]={gen:random()*1280,gen:random()*720,gen:random()*6,gen:random()*4} end
end
local wobble=0
local function deckTurn(d)
 save.deck=(save.deck+d-1)%#decks+1
 wobble=d sfx("fan",.59) writeProgress()
end
local function floatCard(tex,x,y,z,ang,a)
 sprite(tex,x+7,y+16,z,ang,black,.58)
 sprite(tex,x,y,z,ang)
 if a then
  g.push() g.translate(x,y) g.rotate(ang)
  star(-tex:getWidth()*z*.5+12,-tex:getHeight()*z*.5+18,14+7*sin(T*3),white)
  star(94,127,9+6*sin(T*4),gold) g.pop()
 end
end
local mascot={}
function titleActorUpdate(dt)
 if mascot.deck~=save.deck then mascot={deck=save.deck,vx=100,vy=0,shotX=1,shotY=0} end
 local f=T%4
 mascot.kick=f>.9 and f<1 and .09 or 0
 mascot.heroAction=f>2 and max(0,2.45-f) or 0
 mascot.vx=f<1.75 and 170 or 0
 actorUpdate(mascot,dt)
end
function drawTitle()
 background()
 for j,s in ipairs(stars) do
  local k=sin(s[3]+T*1.7)
  star(s[1],s[2]+k*10,s[4]*(k+1.1),j%3==0 and gold or white,.65+.29*k)
 end
 local i=save.deck
 local x,y=903,300+sin(T*1.82)*7
 shine(x,y,465,decks[i][3],.43)
 floatCard(plains[1],x-108,y+16,2.8,-.41+sin(T*1.35)*.038)
 floatCard(plains[2],x+110,y+20,2.8,.43+sin(T*1.52)*.035)
 floatCard(cards[i],x+wobble*68,y,3.02-.3*abs(wobble),.086+.044*sin(T*1.7)+wobble*.26,true)
 for n,s in ipairs({{680,121,1.7},{1145,434,2.22},{694,469,1.25},{1157,181,1.13}}) do
  local a=n*5+T*.95
  sprite(chips[({4,1,2,4})[n]],s[1]+sin(a)*9,s[2]+cos(a)*12,s[3],a*.58,nil,1,s[3]*(.8+.2*cos(a)))
 end
 for n,o in ipairs({{722,202},{1070,85},{1131,317},{807,489},{642,366}}) do
  star(o[1],o[2],16+sin(T*3+n*5)*8,n%2==1 and white or gold)
 end
 -- Letterpress wordmark
 local y0=174+sin(T*1.5)*4
 sprite(logo,339,y0,1.84,-.065)
 star(102,y0-56,17,gold) star(560,y0-77,11,white)
 for n=1,4 do
  local c=({"王","牌","狂","潮"})[n]
  txt(c,339+(n-2.5)*57,294,48,paper,nil,4)
 end
 for _,s in ipairs({-1,1}) do
  line(339+s*146,294,339+s*228,294,3,gold)
  sprite(pips[s==-1 and 2 or 1],339+s*133,294,1.56,0,gold)
  star(339+s*230,294,6,gold)
 end
 panel(33,27,151,43,ink,"735465",9)
 sprite(chips[4],57,49,1.07,T*.22)
 num(money(save.chips),89,47,33,gold,"l",2,1,85)
 num("HIGH SCORE",1084,45,24,paper,"r",2)
 num(string.format("%07d",save.best),1246,43,40,gold,"r",2,1,151)
 local d=decks[i]
 panel(672,526,465,116,ink,d[3],12)
 txt(d[1],905,550,26,d[3],nil,2)
 local won=save["won"..i] or 0
 if won>0 then
  star(697,548,11,gold)
  txt(({"标准","高注","极限"})[min(3,won)],716,550,16,gold,"l")
 end
 num(string.format("%02d / %02d",i,#decks),1117,548,23,dim,"r")
 txt(d[6],905,584,20,paper,nil,1,1,439)
 txt("E  "..d[5].."    "..d[7],905,615,19,gold,nil,1,1,439)
 txt("方向键  选择    Enter  确认    Q / E  换角色    Tab  切换难度",40,681,18,paper,"l",2)
 if mascot.deck~=i then titleActorUpdate(.016) end
 actorDraw(mascot,785,678,2.15,1)
 num("ACE RIOT   /   2.1",1241,680,24,paper,"r",2)
end
local old={}
local function hit(b)
 return mx>=b.x-b.w/2 and mx<=b.x+b.w/2 and my>=b.y-b.h/2 and my<=b.y+b.h/2
end
function updateUI(dt)
 wobble=wobble*math.exp(-11*dt)
 local h
 for i,b in ipairs(buttons) do if hit(b) then h=i end end
 if mouseMode and h then
  if hovered~=h then sfx("tick",.29,.94+h*.05) end
  focus=h
 end
 hovered=h
 for i,b in ipairs(buttons) do
  local k=mode..i
  local v=old[k] or 0
  old[k]=mix(v,i==focus and 1 or 0,1-math.exp(-dt*18))
 end
end
function area(x,y,w,h,fn)
 local i=#buttons+1
 buttons[i]={x=x,y=y,w=w,h=h,fn=fn}
 return old[mode..i] or 0,i==focus
end
function btn(label,x,y,w,h,c,fn,size,latin)
 local k,on=area(x,y,w,h,fn)
 local bg=c or "44416a"
 g.push() g.translate(x,y-3*k) g.scale(1+.036*k)
 local r=min(11,h/6)
 box(-w/2-4,-h/2-4,w+8,h+15,black,1,r+3)
 if on then box(-w/2-3,-h/2-3,w+6,h+10,gold,1,r+3) end
 box(-w/2,-h/2+5,w,h,bg,1,r)
 box(-w/2,-h/2+5,w,h,ink,.45,r)
 box(-w/2,-h/2,w,h,bg,1,r)
 box(-w/2+3,-h/2+1,w-6,h-5,white,.09*k,r)
 box(-w/2+7,-h/2+1,w-14,3,white,.23,1)
 if latin then num(label,0,-1,size or 32,white,nil,2)
 else txt(label,0,-1,size or 24,white,nil,2,1,w-14) end
 g.pop()
end
function pauseGame() changeMode("pause") sfx("tap") end
local function resume() changeMode("play") end
local function backMenu()
 if R then changeMode("pause") else home() end
end
local function openOpt() changeMode("options") end
local function toggleStake()
 save.hard=(save.hard+1)%3
 writeProgress() sfx("cash",.52,save.hard==1 and 1 or .88)
end
local function menu()
 btn("开 始 游 戏",339,395,410,74,red,startRun,36)
 btn("永久强化",233,488,198,60,"157e85",function() changeMode("shop") end)
 btn("玩法说明",445,488,198,60,"326cd0",function() changeMode("help") end)
 btn("游戏设置",233,569,198,56,nil,openOpt)
 btn("退出游戏",445,569,198,56,nil,love.event.quit)
 btn("<",621,584,59,58,teal,function() deckTurn(-1) end,46,true)
 btn(">",1188,584,59,58,teal,function() deckTurn(1) end,46,true)
 btn(({"标准  ×1","高注  ×1.5","极限  ×2"})[save.hard+1],279,47,152,40,save.hard>0 and wine or "354267",toggleStake,18)
 btn("练习场   [V]",929,676,193,41,"7554b0",practiceStart,20)
end
local perks={
 {"damage","锋利牌边","全局伤害 +8%",10,1},{"hp","九条命","生命上限 +10",8,2},
 {"speed","轻盈猫步","移动速度 +5%",9,3},{"magnet","招财猫","拾取范围 +22",7,4},
 {"luck","幸运星","暴击几率 +4%",11,4},{"retry","洗牌手","每局换牌 +1",16,2}
}
local notice=""
local untilT=0
function toast(s) notice=s untilT=T+1.6 end
local function shop()
 panel(177,57,926,598)
 txt("永久强化",640,111,36,gold,nil,3)
 sprite(chips[4],926,107,1.2,T*.2)
 num(money(save.chips),957,106,37,gold,"l")
 for i,p in ipairs(perks) do
  local x=427+426*((i-1)%2)
  local y=212+137*floor((i-1)/2)
  local n=save[p[1]]
  local cost=p[4]*(n+1)
  local k,on=area(x,y,394,114,function()
   if n>=5 then toast("此项已满级") elseif save.chips<cost then toast("筹码不足，下一局再来吧")
   else save.chips=save.chips-cost save[p[1]]=n+1 writeProgress() sfx("cash") end
  end)
  g.push() g.translate(x,y-k*4)
  panel(-197,-57,394,114,"322d52",on and gold or "524c73")
  sprite(chips[p[5]],-155,-2,1.64,T*.1)
  txt(p[2],-112,-22,24,paper,"l",2) txt(p[3],-112,11,19,dim,"l")
  for j=1,5 do box(-112+(j-1)*25,31,21,6,j<=n and mint or ink,1,2) end
  if n<5 then
   sprite(chips[4],114,0,.82) num(cost,158,-2,35,cost<=save.chips and gold or dim)
  else txt("满级",137,0,24,mint) end
  g.pop()
 end
 btn("返 回",640,597,258,53,teal,home)
end
local function options()
 panel(300,65,680,590)
 txt("游戏设置",640,122,36,gold,nil,3)
 for i,p in ipairs({{"music","音乐音量"},{"sound","音效音量"},{"fx","显像管滤镜"},{"shake","屏幕震动"},{"full","全屏显示"}}) do
  local y=140+71*i
  txt(p[2],388,y,24,paper,"l",2)
  if i<=2 then
   for j=1,10 do box(626+j*18,y-11,14,22,save[p[1]]>=j and mint or black,1,3) end
   for _,v in ipairs({-1,1}) do btn(v==-1 and "-" or "+",731+v*146,y,54,42,nil,function() save[p[1]]=clamp(save[p[1]]+v,0,10) writeProgress() end,32,true) end
  else
   local on=save[p[1]]==1
   btn(on and "开" or "关",731,y,346,45,on and teal or nil,function()
    if i==5 then fullScreen() else save[p[1]]=1-save[p[1]] writeProgress() end
   end)
  end
 end
 btn("返 回",640,588,245,54,red,backMenu)
end
local function help()
 panel(183,50,914,620)
 txt("玩法说明",640,104,36,gold,nil,3)
 btn("元素图鉴",969,94,172,45,"157e85",function() changeMode("album") end,20)
 for i,row in ipairs({
  {"走位","WASD、方向键或按住鼠标左键移动。自动攻击，空格或右键冲刺。"},
  {"主动","按 E 释放角色技能。想先试试手感，回主菜单按 V 进入练习场。"},
  {"接龙","第一张牌决定何时出招，后面的牌会跟着发动。按 C 把第一张移到最后。"},
  {"反应","把两种元素打在同一处。比如先泼水再放电，就能让水面持续电击敌人。"},
  {"反击","冲进带箭头的红色区域就能反击。打倒戴金环的术士，它会帮你 5 秒。"},
  {"牌桌","在金圈里站一会儿。你可以用一项弱点换取能力，也能直接拿补给。"},
  {"升级","按数字键选技能，R 换一批。第一幕能学 5 种，每过一幕多学 1 种。"},
  {"符文","第 3、6、10、15、20 级各选一枚。按 ESC 可查组合与牌序。"},
  {"狂潮","连击 20 次进入狂潮。击破 60 个敌人，按 F 或中键打出四条 A。"},
  {"过关","每幕 60 秒后迎战首领。击败第三位首领即可通关，也可继续无尽。"},
  {"难度","主菜单按 TAB 切换标准、高注或极限。结算筹码可换永久强化。"}
 }) do
  local y=119+i*39
  txt(row[1],246,y,24,suits[(i-1)%4+1],"l")
  txt(row[2],332,y,22,paper,"l",1,1,728)
 end
 btn("技能手册   Tab",319,94,208,45,"554484",skillbook,19)
 btn("返回主菜单",334,603,184,54,teal,home)
 btn("敌人图鉴",538,603,184,54,"3c64aa",function() changeMode("bestiary") end)
 btn("组合图鉴",742,603,184,54,"af525a",function() changeMode("recipes") end)
 btn("流派搭配",946,603,184,54,"7554b0",function() changeMode("builds",2) end)
end
function drawUI()
 buttons={}
 if mode=="title" then menu() return elseif mode=="play" then return end
 box(0,0,1280,720,black,mode=="level" and .72 or .81)
 if mode=="manual" then drawBook() elseif mode=="album" then drawAlbum() elseif mode=="link" or mode=="contract" then drawOffers() elseif mode=="tableinfo" then drawTableInfo() elseif mode=="recipes" then showRecipes() elseif mode=="bestiary" or mode=="builds" then catalog() elseif mode=="options" then options() elseif mode=="help" then help() elseif mode=="shop" then shop() else runUI() end
 if T<untilT then
  panel(446,20,388,45,ink,gold)
  txt(notice,640,42,20,gold)
 end
end
local function press(i)
 local b=buttons[i]
 if not b or ((mode=="level" or mode=="link" or mode=="contract") and age<.22) or (mode=="result" and age<.52) then return end
 sfx("tap",.53)
 b.fn()
end
function mouseClick(b)
 if b==1 then
  for i,v in ipairs(buttons) do if hit(v) then press(i) return end end
 elseif b==2 then menuKey("escape") end
end
function menuKey(k)
 if k=="tab" and (mode=="pause" or mode=="level" or mode=="help") then skillbook() return end
 if mode=="manual" then
  if k=="escape" or k=="tab" then closeBook() return end
  if k=="q" or k=="pageup" then bookPage(-1) return end
  if k=="e" or k=="pagedown" then bookPage(1) return end
 end
 if mode=="title" and k=="v" then practiceStart() return end
 if mode=="title" and k=="tab" then toggleStake() return end
 if mode=="title" and (k=="q" or k=="e") then deckTurn(k=="q" and -1 or 1) return end
 if k=="escape" or k=="p" and mode=="pause" then
  if mode=="link" and #R.links==0 then home()
  elseif mode=="link" or mode=="contract" then return
  elseif mode=="pause" then resume()
  elseif mode=="title" then focus=5
  elseif mode=="recipes" then changeMode(R and "pause" or "help")
  elseif mode=="album" then changeMode(R and "tableinfo" or "help")
  elseif mode=="bestiary" or mode=="builds" then changeMode("help")
  elseif mode=="result" then if age>.5 then leaveTable() end
  elseif mode~="level" then backMenu() end
  return
 end
 if mode=="tableinfo" and k=="c" then press(1) return end
 if mode=="level" or mode=="link" or mode=="contract" then
  if tonumber(k) and tonumber(k)<=(mode=="level" and #R.offer or 3) then press(tonumber(k)) return end
  if k=="r" and mode=="level" then press(#R.offer+1) return end
 end
 if k=="return" or k=="kpenter" or k=="space" then press(focus) return end
 local m=({up=-1,down=1,left=-1,right=1,w=-1,s=1,a=-1,d=1})[k]
 if m and #buttons>0 then
  local v=k=="up" or k=="w" or k=="down" or k=="s"
  local best,besti=99999,nil
  local b=buttons[focus] or buttons[1]
  for i,a in ipairs(buttons) do
   local dx,dy=a.x-b.x,a.y-b.y
   if v then dx,dy=dy,dx end
   local cost=abs(dx)+abs(dy)*1.7
   if dx*m>1 and cost<best then best=cost besti=i end
  end
  focus=besti or (focus-1+m)%#buttons+1
  sfx("tick",.38,1.05)
 end
end
