-- Read the combat data directly. The pause and draft screens return to their
-- previous selection without changing rolls, skill ownership, or battle time.
local from,idx,list,page,runes
local function owned(i)
 if not R then return 0 end
 if runes then return R.k[i] and 1 or 0 end
 return R.lv[upgrades[i][5]]
end
local function populate(isRune)
 runes=isRune
 list={} page=1
 local info=runes and sigils or upgrades
 for i=1,#info do if owned(i)>0 then list[#list+1]=i end end
 for i=1,#info do if owned(i)==0 then list[#list+1]=i end end
 if from=="level" and R.special==runes then
  local selected=R.offer[idx] or R.offer[1]
  for j,v in ipairs(list) do if v==selected then page=math.ceil(j/8) break end end
 end
end
function skillbook()
 from=mode idx=focus
 populate((R and from=="level" and R.special) or false)
 changeMode("manual")
end
function closeBook() changeMode(from,idx) if from=="level" then age=.7 end end
function bookPage(dir)
 page=(page+dir-1)%math.ceil(#list/8)+1
 sfx("fan",.46)
end
function drawBook()
 local pages=math.ceil(#list/8)
 panel(83,31,1114,654,night,"73618d")
 txt(runes and "符文手册" or "技能手册",133,80,33,gold,"l",3)
 txt(R and "本局已有的排在前面" or "挑一项想试的能力，看看它怎么发动",1157,81,19,dim,"r")
 for j=1,8 do
  local i=list[(page-1)*8+j]
  if i then
   local u=(runes and sigils or upgrades)[i]
   local x,y=110+(j-1)%2*537,122+floor((j-1)/2)*114
   local l=owned(i)
   local c=runes and u[5] or suits[u[4]]
   local selected=from=="level" and R.special==runes and (R.offer[idx] or R.offer[1])==i
   if selected then box(x-3,y-3,529,108,gold,1,10) end
   box(x,y,523,102,ink,1,9)
   g.push() g.translate(x+53,y+50) g.scale(.59)
   if runes then drawSigil(i,0,0,1) else upgradeIcon(i,c) end
   g.pop()
   txt(u[1],x+107,y+23,22,c,"l")
   local status=runes and (l>0 and "已获得" or "每局限一枚") or (l>0 and "已学  "..l.." / "..u[6].." 级" or suitNames[u[4]].."    最高 "..u[6].." 级")
   txt(status,x+504,y+23,17,l>0 and mint or dim,"r")
   txt(u[runes and 3 or 2],x+107,y+53,19,paper,"l",nil,1,395)
   txt(u[runes and 4 or 3],x+107,y+79,18,dim,"l",nil,1,395)
  end
 end
 btn("上一页",226,621,169,49,teal,function() bookPage(-1) end,21)
 num(page.." / "..pages,390,619,31,gold)
 btn("下一页",550,621,169,49,teal,function() bookPage(1) end,21)
 btn(runes and "看技能" or "看符文",797,621,179,49,"7656b2",function() populate(not runes) end,21)
 btn("返回",1034,621,179,49,red,closeBook,21)
end
