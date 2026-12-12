-- Permanent records use plain integer keys so profiles from v1 still load.
function initAlbum(d)
 for i=1,#decks do d["won"..i]=0 end
 for j=1,#recipes do d["combo"..j]=0 end
 for id in pairs(DeckData.combos) do d["pair"..id]=0 end
end
function progressCount()
 local a,b=0,0
 for i=1,#recipes do if save["combo"..i]==1 then a=a+1 end end
 for id in pairs(DeckData.combos) do if save["pair"..id]==1 then b=b+1 end end
 return a,b
end
function drawAlbum()
 local a,b=progressCount()
 panel(70,31,1140,652,night)
 txt("元素反应",640,80,34,gold,nil,3)
 txt("发现  "..b.." / 15",1136,82,21,mint,"r")
 txt("组合技  "..a.." / "..#recipes,140,82,21,paper,"l")
 local n=0 local data=DeckData
 for i=1,5 do
  for j=i+1,6 do
   local x,y=101+362*(n%3),121+87*floor(n/3)
   local id=data.pair(i,j)
   local v=data.combos[id] local on=save["pair"..id]==1
   box(x,y,353,78,ink,1,9)
   if on then box(x+2,y+10,4,58,mint,1,2) end
   tileGlyph(i,x+29,y+25,.31) tileGlyph(j,x+79,y+25,.31)
   num("+",x+54,y+25,21,dim)
   txt(v[1],x+111,y+25,22,on and gold or paper,"l")
   if on then star(x+326,y+24,8,gold) end
   txt(v[2],x+20,y+55,18,dim,"l",nil,1,318)
   n=n+1
  end
 end
 txt("让两种元素落在同一处。金色星星代表你已经触发过这种反应。",640,575,19,paper)
 btn("返 回",640,622,210,46,teal,function() changeMode(R and "tableinfo" or "help") end,21)
end
