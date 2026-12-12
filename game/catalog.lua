local mobInfo={
 {1,"白牌兵","向你直冲，靠走位拉开距离"},
 {2,"飞翼球","结队袭来，横向冲刺脱围"},
 {3,"紫晶术士","远处发射红弹，绕到它侧面"},
 {4,"重金筹码","血厚难推，用穿透收拾后排"},
 {5,"冲锋兵","红线锁定后突进，侧移躲开"},
 {7,"灼热骰子","倒计时结束后爆开，远离红圈"},
 {8,"双生牌","破碎时分裂成两只飞翼球"},
 {9,"翡翠医师","治疗周围同伴，优先贴近它"},
 {10,"幽灵牌","闪现绕后，留意紫色光圈"},
 {11,"监视之眼","红色预警线出现时横向躲避"}
}
local builds={
 {"连环拳","藤蔓 + 重拳","先把小怪拉成一团，再用拳头把它们打飞。配上冲击波，还能扫掉红弹。",26},
 {"养花流","地雷花 + 雷云","边跑边种花，带敌人走回头路。花一炸开，闪电还会跳到旁边的敌人身上。",29},
 {"双重声波","卫星 + 回声波","你和卫星同时发出声波。沿着敌群边缘跑，让两圈声波都扫到它们。",32},
 {"冰上冲刺","踏浪 + 冰锥","冲刺终点先落水球再升起冰柱，冻住追兵。用白兔还能按 E 回到原处。",17},
 {"移动电站","蓄电池 + 水弹","边走边捡宝石，水弹落地后紧跟一道闪电。换黑桃风暴还能拉着电网扫过敌群。",19}
}
function catalog()
 panel(93,43,1094,628,night)
 txt("牌桌图鉴",640,92,36,gold,nil,3)
 if mode=="bestiary" then
  for j,u in ipairs(mobInfo) do
   local x=133+518*floor((j-1)/5)
   local y=136+(j-1)%5*88
   box(x,y,494,78,ink,1,8)
   sprite(foes[u[1]],x+47,y+39+sin(j+T*3)*3,2.06,.1*sin(j+T))
   txt(u[2],x+99,y+21,22,suits[(j-1)%4+1],"l")
   txt(u[3],x+99,y+52,20,paper,"l",nil,nil,381)
  end
 else
  for j,u in ipairs(builds) do
   local x,y=143,136+(j-1)*88
   box(x,y,994,78,ink,1,8)
   if u[4]>=25 then g.push() g.translate(x+51,y+39) g.scale(.68) wildIcon(u[4]) g.pop() else drawSigil(u[4],x+51,y+39,.58) end
   txt(u[1],x+111,y+38,24,u[4]>=25 and suits[upgrades[u[4]][4]] or sigils[u[4]][5],"l")
   txt(u[2],x+254,y+22,21,gold,"l")
   txt(u[3],x+254,y+53,19,paper,"l",nil,nil,719)
  end
 end
 btn("敌人图鉴",367,613,246,47,mode=="bestiary" and teal or nil,function() changeMode("bestiary",1) end,22)
 btn("流派搭配",640,613,246,47,mode=="builds" and teal or nil,function() changeMode("builds",2) end,22)
 btn("返回说明",913,613,246,47,"3c64aa",function() changeMode("help") end,22)
end
