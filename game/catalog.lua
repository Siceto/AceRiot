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
 {"回旋分裂","回旋飞牌 + 飞牌分裂","飞牌来回各分裂一次，回程碎片自动追踪敌人。",1,2},
 {"分身纵火","冲刺分身 + 火焰拖尾","冲刺起点和终点各留下一个分身。将追兵引到两个分身之间。",3,4},
 {"环绕放电","筹码放电 + 环绕筹码","每多一枚筹码，就多一个放电点。升级连锁闪电增加放电伤害。",6,5},
 {"黑洞陨石","小型黑洞 + 陨石雨","黑洞先把敌人聚在一起，消失时额外召来一颗巨型陨石。",7,12},
 {"暴击连发","暴击牌雨 + 暴击提升","提高暴击率，触发密集牌雨。用飞牌穿透让牌雨扫到后排。",8,15}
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
   drawSigil(u[4],x+51,y+39,.58)
   txt(u[1],x+111,y+38,24,sigils[u[4]][5],"l")
   txt(u[2],x+254,y+22,21,gold,"l")
   txt(u[3],x+254,y+53,19,paper,"l",nil,nil,719)
  end
 end
 btn("敌人图鉴",367,613,246,47,mode=="bestiary" and teal or nil,function() changeMode("bestiary",1) end,22)
 btn("流派搭配",640,613,246,47,mode=="builds" and teal or nil,function() changeMode("builds",2) end,22)
 btn("返回说明",913,613,246,47,"3c64aa",function() changeMode("help") end,22)
end
