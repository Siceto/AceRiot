-- Positive ingredients are ordinary cards. Negative ingredients are one-off sigils.
recipes={
 {-1,7,"回收冲击","每接回 10 张牌就震退四周敌人",mint},
 {-2,2,"碎片炸弹","命中的碎片会留下一枚延时炸弹",lilac},
 {-3,1,"分身连线","分身与你之间出现持续伤害的光索",blue},
 {-4,8,"冰火陷阱","火焰路径喷出冻雾，定住附近小怪",orange},
 {-5,12,"冰冻落雷","震退波冻结目标，随后落下闪电",blue},
 {-6,6,"筹码反弹","环绕筹码拦下红弹并转为追踪星芒",mint},
 {-7,15,"黑洞牌雨","黑洞消失时向外抛射两圈飞牌",lilac},
 {-8,14,"快速充能","每触发 3 次暴击牌雨，四条 A 充能 30 点",gold},
 {-9,3,"复活一次","每局可复活一次，回复半血并进入狂潮",red},
 {-10,16,"格挡追击","格挡时追加 6 枚追踪反击牌",mint},
 {-11,11,"爆炸星弹","每波星群额外发射一颗爆炸星弹",gold},
 {-12,2,"燃烧地面","陨石落地留下持续灼烧的火海",orange},
 {-13,13,"三重连击","掷出 3 或 6 时，骰子再攻击两个目标",gold},
 {-14,10,"二段冲刺","第一次冲刺结束后，可接第二次冲刺",blue},
 {-15,5,"光束折射","贯穿光束折射，向四周分出电弧",red},
 {-16,4,"幽灵追击","每收割 5 个敌人，放出 8 枚追踪幽魂",lilac},
 {8,2,"冰晶爆破","击破爆炸时，向八方射出冰晶",blue},
 {9,12,"扩张星环","震退波将环绕筹码推远再拉回，途中伤害翻倍",mint},
 {1,15,"螺旋飞牌","环形牌雨后追加两串旋转飞牌",gold},
 {3,11,"拾取回血","每拾取 60 颗经验宝石，回复 5 点并清弹",red},
 {-1,-2,"追踪碎片","回程飞牌的分裂碎片自动追踪敌人",lilac},
 {-3,-4,"双分身","冲刺终点也会出现一名发牌分身",orange},
 {-7,-12,"巨型陨石","黑洞爆发时额外召来一颗巨型陨星",red},
 {-13,-8,"必出六点","暴击牌雨强制骰子掷出 6 点并立刻攻击",gold}
}
function ingredient(i)
 return i<0 and sigils[-i][1] or upgrades[i][1]
end
local function has(i,pick)
 if i==pick then return true end
 if i<0 then return R.k[-i] end
 if pick==-5 and (i==5 or i==8) or pick==-6 and i==9 then return true end
 return R.lv[upgrades[i][5]]>0
end
function predicted(i)
 local nextId=R.special and -i or i
 local hint,missing
 for j,p in ipairs(recipes) do
  if not R.synergy[j] then
   if has(p[1],nextId) and has(p[2],nextId) then return j end
   if p[1]==nextId or p[2]==nextId then
    local other=p[1]==nextId and p[2] or p[1]
    if (other<0 and #R.order<5 or other>0 and (R.slotCount<slotLimit(R) or R.buys[other])) and (not hint or other>0 and missing<0) then hint,missing=j,other end
   end
  end
 end
 return nil,hint,missing
end
function checkCombos()
 local r=R
 for j,p in ipairs(recipes) do
  if not r.synergy[j] and has(p[1]) and has(p[2]) then
   r.synergy[j]=true save["combo"..j]=1
   r.active[#r.active+1]=j
   r.announcements[#r.announcements+1]=j
   if j==14 then r.freeDash=true elseif j==8 then r.rains=0 end
  end
 end
end
function comboTag(i,x,y)
 local j=predicted(i)
 if not j then return end
 box(x-61,y-18,122,36,ink,1,8)
 box(x-58,y-15,116,30,gold,1,7)
 txt("新组合技",x,y,20,ink)
 star(x-54,y,9+3*sin(T*5),white)
end
function forecast()
 local i=R.offer[focus] or R.offer[1]
 local j,hint,other=predicted(i)
 if j then
  local t=recipes[j]
  txt("解锁「"..t[3].."」   "..t[4],640,608,20,gold,nil,2)
 elseif hint then
  txt("搭配「"..ingredient(other).."」  可解锁「"..recipes[hint][3].."」",640,608,19,dim,nil,2)
 end
end
function comboNotice()
 local r=R
 if not r.popCombo or r.royal>.08 then return end
 local d=recipes[r.popCombo]
 local a=r.popTimer
 local v=min(1,a*5)
 local x=640
 local y=192-12*(1-v)
 local w=math.max(365,font(19):getWidth(d[4])+72)
 box(x-w/2,y-41,w,80,ink,.94*v,10)
 line(x-w/2+12,y-41,x+w/2-12,y-41,3,d[5],v)
 txt("组合技  /  "..d[3],x,y-15,27,gold,nil,2,v)
 txt(d[4],x,y+16,19,paper,nil,1,v)
 star(x-w/2+18,y-16,10+4*sin(T*6),d[5],v)
 star(x+w/2-18,y-16,10+4*sin(T*6),d[5],v)
end
function showRecipes()
 local list={}
 local run=R~=nil
 local active=run and #R.active or 0
 if run then for _,n in ipairs(R.active) do list[#list+1]=n end end
 for j=1,#recipes do if not run or not R.synergy[j] then list[#list+1]=j end end
 panel(106,33,1068,651,night)
 txt(run and "组合图鉴    已激活 "..active.." 组" or ("组合图鉴    已发现 "..progressCount().." / 48"),640,80,34,gold,nil,3)
 local page=RPage or 1 local pages=math.ceil(#recipes/8)
 for n=1,8 do
  local id=list[n+(page-1)*8]
  local p=recipes[id]
  local x=137+508*((n-1)%2) local y=113+117*floor((n-1)/2)
  box(x,y,493,107,ink,1,9)
  local a,b=ingredient(p[1]),ingredient(p[2])
  local on=run and R.synergy[id]
  txt(p[3],x+23,y+22,23,on and gold or p[5],"l")
  if not run and save["combo"..id]==1 then star(x+464,y+25,10,gold) end
  if run then
   txt(on and "已激活" or (has(p[1]) or has(p[2])) and "缺一张" or "未激活",x+470,y+23,18,on and mint or dim,"r")
  end
  txt(a,x+23,y+54,20,run and has(p[1]) and mint or paper,"l")
  num("+",x+151,y+52,25,dim)
  txt(b,x+175,y+54,20,run and has(p[2]) and mint or paper,"l")
  txt(p[4],x+23,y+83,18,dim,"l",nil,nil,452)
 end
 btn("上一页",305,625,185,48,teal,function() RPage=(page+pages-2)%pages+1 end,20)
 num(page.." / "..pages,486,625,29,gold)
 btn("下一页",662,625,185,48,teal,function() RPage=page%pages+1 end,20)
 btn("返 回",974,625,224,48,red,function() changeMode(run and "pause" or "help") end,20)
end
