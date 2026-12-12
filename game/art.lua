-- All pixel art is drawn once into small canvases. Rows are filled at pixel centres.
local function shape(c,...)
 local p={...}
 local low,high=999,-999
 for i=2,#p,2 do low=min(low,p[i]) high=max(high,p[i]) end
 for j=floor(low),high do
  local y,xs=j+.5,{}
  for i=1,#p,2 do
   local n=i%#p+2 if n>#p then n=1 end
   local a,b=p[i+1],p[n+1]
   if (a<=y and b>y) or (a>y and b<=y) then xs[#xs+1]=floor(.5+p[i]+(p[n]-p[i])*(y-a)/(b-a)) end
  end
  table.sort(xs)
  for i=1,#xs,2 do box(xs[i],j,xs[i+1]-xs[i],1,c) end
 end
end
local function pixelMap(rows,p)
 return stamp(#rows[1],#rows,function()
  for j,s in ipairs(rows) do for i=1,#s do local c=p[s:sub(i,i)] if c then box(i-1,j-1,1,1,c) end end end
 end)
end
local navy,slate,light,shadow,ochre="242548","454676","7576b4","080a20","bd532c"
local function portrait(s,accent,lo)
 return stamp(100,108,function()
 local a=shape
 -- tails of a long silk scarf
 a(shadow,52,70,75,60,87,43,97,40,93,54,99,55,88,68,60,77,77,76,98,69,94,80,100,85,74,88,44,79)
 a(lo,55,70,77,61,88,46,94,44,90,56,95,57,86,66,61,73,56,78,80,79,94,73,91,81,94,83,78,85,52,79)
 a(accent,60,70,79,62,89,48,91,48,88,58,92,58,84,64)
 a(accent,63,79,80,81,93,75,89,82,71,83)
 -- tuxedo
 a(shadow,8,98,15,82,30,71,62,68,81,80,89,98,84,103,58,108,24,106)
 a(navy,11,97,18,83,32,75,67,74,79,83,85,98,78,101,54,105,25,103)
 a(slate,17,94,19,83,34,76,24,92,18,99)
 a(shadow,34,82,49,105,76,78,66,98,68,104,49,106,24,94)
 a(paper,30,78,61,76,47,101)
 a(white,35,81,51,86,48,94)
 a(slate,49,102,65,77,76,81,65,87,70,88)
 a(light,51,100,65,79,73,81,63,84)
 a(gold,60,97,78,90,78,92)
 box(46,91,3,3,ink)
 -- ears & cheeks
 a(shadow,13,51,11,16,16,14,37,29,54,28,76,13,82,15,80,45,86,53,80,54,86,60,77,61,73,68,55,76,28,76,12,66,6,65,11,60,5,59)
 a(slate,16,49,14,18,34,32,57,30,78,17,77,44,82,51,76,52,81,58,72,59,67,66,53,71,29,72,13,63,9,58)
 a(light,15,20,19,37,17,45)
 a(light,56,32,77,18,76,24,72,22)
 a(navy,18,49,17,22,35,34,53,32,76,21,74,46,78,50,73,53,78,57,68,61,67,66,52,72,30,72,13,63,13,54)
 a(lo,19,29,29,36,20,44)
 a(accent,20,30,26,34,21,40)
 a(lo,61,34,74,25,71,44)
 a(accent,65,34,73,27,70,39)
 a(shadow,17,48,28,40,43,50,62,38,75,46,71,55,76,57,69,58,65,64,50,71,31,70,14,62,20,60,13,55,17,55)
 a(slate,30,37,44,33,55,35,46,37,41,43,41,39)
 a(gold,43,35,46,39,43,43,40,39)
 -- angular eyes
 a(ochre,18,47,36,51,38,59,31,62,22,59)
 a(gold,18,46,36,50,37,58,30,60,23,57)
 a("fff085",18,46,36,50,37,54,20,51)
 a(ochre,49,51,69,43,65,57,56,61,49,59)
 a(gold,49,50,69,42,64,55,56,59,49,58)
 a("ffef87",49,50,69,42,66,49,49,54)
 a(ink,26,47,31,49,31,55,29,58,26,55)
 a(ink,55,47,61,44,60,54,57,57,55,54)
 box(24,48,4,3,white) box(53,47,4,3,white)
 box(40,57,5,2,"ff8690") box(41,59,3,1,red)
 a(paper,34,62,41,64,45,62,49,64,56,61,52,68,50,65,46,65,43,64,39,66)
 a(light,3,53,16,56,15,57,3,55)
 a(light,2,62,18,59,14,62)
 a(light,67,56,92,48,88,52)
 a(light,67,59,94,59,91,62)
 -- collar
 a(shadow,17,68,43,73,70,64,74,69,72,78,48,89,22,81)
 a(lo,19,69,44,75,69,67,72,71,70,77,45,86,23,79)
 a(accent,19,69,41,73,69,66,70,71,40,80,22,76)
 a("ffdc94",23,70,42,74,66,68,41,76)
 a(accent,54,81,70,73,69,76)
 circ(44,82,9,shadow) circ(44,82,7,ochre) circ(44,81,7,gold) circ(44,81,5,ink)
 sprite(pips[s],44,81,.5,0,accent)
 box(39,76,3,2,white)
 -- crown
 a(shadow,25,32,18,10,23,8,34,15,40,2,45,1,53,13,64,6,68,9,62,30)
 a(ochre,27,30,21,12,36,19,42,4,52,16,65,9,60,28)
 a(gold,27,27,21,11,36,18,42,4,52,16,65,9,58,26)
 a("fff49a",28,26,24,14,31,17,33,26)
 a("fff49a",35,22,42,4,47,12,40,25)
 a(orange,53,25,62,13,58,25)
 a(ochre,26,25,60,23,59,26,28,29)
 a(gold,26,27,61,25,60,28,27,30)
 a(ink,44,12,51,19,45,26,38,20)
 a(accent,44,14,49,19,45,24,40,20)
 box(43,16,2,3,white)
 for _,pt in ipairs({{21,10},{42,4},{65,8}}) do circ(pt[1],pt[2],4,shadow) circ(pt[1],pt[2],2.5,gold) box(pt[1]-1,pt[2]-2,2,2,white) end
 -- paw tipping a hand of cards
 for i=1,3 do
  g.push() g.translate(70+i*5,91) g.rotate((i-2)*.36+.02) g.translate(-8,-24)
  box(-2,-2,20,27,ink,1,2) box(0,0,16,24,paper,1,1)
  box(2,2,2,3,i==2 and ink or red)
  sprite(pips[i],8,11,.8,0,i==2 and ink or red)
  g.pop()
 end
 a(shadow,61,105,62,94,69,90,71,86,78,85,80,82,86,82,88,85,94,86,95,92,85,102,76,106)
 a(slate,63,102,65,95,71,92,73,88,80,88,82,85,85,85,88,88,92,88,92,91,82,101,73,103)
 a(navy,64,102,72,92,79,90,82,87,85,87,81,94,88,89,92,90,82,100,73,103)
 box(82,85,3,2,light) box(74,88,3,2,light)
 end)
end
local function kitten(i,c)
 return pixelMap({
 "..........k..........",
 "......kk.kgk.kk......",
 "......kgkgggkgk......",
 "...kk.kggrrrggk.kk...",
 "...kskkggggggkkssk...",
 "...ksrskkkkkksrrsk...",
 "...ksskssssssskssk...",
 "...kbbbbsgsbbbbbbk...",
 "..kbbkkkkbkkkkkbbbk..",
 "..kkkgggkkkggggkkk...",
 "...kkgwggkgggwgkk....",
 "...kkkgkkpkkkgkkk....",
 ".ssskkkkwkwkkkksssk..",
 "....kkrkkkkkkrrkk....",
 "kk....krrrgrrrk..krkk",
 "ksk..kbsrgggrbkkrrrk.",
 ".kkskkbbkwkwkbk.kk...",
 "..kkkbbkwgkwkbbk.....",
 "....kkksbkwkbskk.....",
 "......kbbkkbbk.......",
 "......kkk..kkk.......",
 },{k=shadow,b=navy,s="747ac2",g=gold,r=c,w=white,p=red})
end
local function foe(i)
 return stamp(24,26,function()
  local colr=({paper,"ff7379","be99ff","ffbc59","66e1d9",paper})[i]
  local shade=({"baa6be","ba284f","7647b7","cf6547","2c768f","c89c7b"})[i]
  if i==2 then
   shape(ink,1,7,9,12,19,11,23,6,22,16,16,21,8,21,1,15)
   shape(shade,2,9,9,14,17,14,22,9,21,15,12,20,3,15)
   circ(12,14,8,shadow) circ(12,14,6,colr)
   box(10,6,4,4,colr) box(9,8,5,2,white)
  elseif i==4 then
   circ(12,14,12,shadow) circ(12,14,10,shade) circ(12,13,10,colr)
   for j=0,7 do local a=j*pi/4 box(11+floor(8*cos(a)),12+floor(8*sin(a)),2,2,paper) end
   circ(12,13,7,shade)
  else
   box(2,1,20,24,shadow,1,3) box(4,3,16,20,shade,1,2) box(4,3,16,17,colr,1,2)
   box(6,4,12,1,white,.8)
   sprite(pips[i==1 and 1 or i==3 and 4 or 3],12,8,.56,0,i==1 and red or ink)
   if i==5 then box(0,6,24,3,ink) box(11,5,2,5,gold) end
  end
  box(5,12,14,6,shadow,1,2)
  box(7,13,3,3,red) box(14,13,3,3,red)
  box(7,13,2,1,white) box(15,13,2,1,white)
  if i==3 then box(10,17,4,3,shadow) box(11,17,2,2,gold) end
 end)
end
function initArt()
 pips={}
 for i=1,4 do
  pips[i]=stamp(14,14,function()
   local c="ffffff"
   if i==1 then
    circ(4,5,3.5,c) circ(10,5,3.5,c) shape(c,1,6,13,6,7,13)
   elseif i==4 then shape(c,7,0,13,7,7,14,1,7)
   elseif i==2 then
    shape(c,7,0,13,7,1,7) circ(4,8,3.5,c) circ(10,8,3.5,c) shape(c,7,5,10,14,4,14)
   else
    circ(7,4,3.5,c) circ(4,8,3.5,c) circ(10,8,3.5,c) shape(c,7,6,10,14,4,14)
   end
  end)
 end
 portraits={} cats={} foes={} chips={}
 for i,c in ipairs({red,blue,mint}) do portraits[i]=portrait(i,c,({wine,"3655ab","177781"})[i]) cats[i]=kitten(i,c) end
 for i=1,6 do foes[i]=foe(i) end
 for i,c in ipairs({red,blue,mint,gold,lilac}) do
  chips[i]=stamp(36,36,function()
   circ(18,19,17,ink) circ(18,18,15,c) circ(18,19,14,black,.35) circ(18,16,14,c)
   for j=0,7 do g.push() g.translate(18,16) g.rotate(j*pi/4) box(-2,-14,4,5,white) g.pop() end
   circ(18,16,10,ink) circ(18,16,9,c) circ(18,16,7,ink)
   sprite(pips[i%4+1],18,16,.78,0,c)
  end)
 end
 ace=stamp(20,26,function()
  box(0,0,20,26,ink,1,3) box(1,1,18,24,paper,1,2)
  sprite(pips[1],10,13,1,0,red)
  box(3,3,3,3,red) box(14,20,3,3,red)
 end)
end
-- Dice, twin cards, a wandering medic, a wisp and the sentinel.
function specialFoes()
 foes[7]=stamp(26,28,function()
  box(2,5,22,22,black,1,4) box(4,6,18,19,wine,1,3) box(4,6,18,16,orange,1,3)
  for i=-1,1 do for j=-1,1 do if i~=0 and j~=0 or i==0 and j==0 then
   circ(13+5*i,14+4*j,2,ink)
  end end end
  line(13,7,15,2,2,ink) star(17,3,4,gold)
 end)
 foes[8]=stamp(32,28,function()
  for j=-1,1,2 do
   g.push() g.translate(16+j*5,14) g.rotate(j*.22)
   box(-10,-12,19,25,black,1,3) box(-8,-10,15,20,"9953b7",1,2)
   box(-7,-10,14,17,lilac,1,2)
   sprite(pips[4],0,-5,.6,0,paper)
   box(-5,0,10,5,ink) box(-4,1,2,2,red) box(2,1,2,2,red) g.pop()
  end
 end)
 foes[9]=stamp(30,30,function()
  poly(ink,1,11,29,11,15,29)
  poly(mint,4,13,26,13,15,25)
  circ(15,13,12,black) circ(15,13,10,teal)
  circ(15,13,8,mint)
  box(13,6,4,12,paper) box(9,10,12,4,paper)
  box(8,16,14,6,ink,1,2) box(10,17,3,3,red) box(17,17,3,3,red)
  col(gold) g.setLineWidth(1) g.ellipse("line",15,3,9,2)
 end)
 foes[10]=stamp(26,28,function()
  shape(ink,2,26,3,11,8,4,18,4,23,10,25,26,17,23,13,27,8,22)
  shape("b3bbff",4,23,5,10,10,6,17,6,21,11,23,23,17,20,14,25,9,20)
  box(6,10,14,8,night,1,3) box(8,12,3,4,red) box(15,12,3,4,red)
  box(9,7,6,2,paper)
 end)
 foes[11]=stamp(32,30,function()
  for j=0,3 do
   g.push() g.translate(16,15) g.rotate(pi/2*j)
   poly(ink,0,-15,-8,-5,8,-5) poly(gold,0,-13,-5,-5,5,-5)
   g.pop()
  end
  circ(16,15,11,ink) circ(16,15,9,wine)
  circ(16,15,7,red) circ(16,15,5,black) box(14,10,4,10,gold) box(14,11,3,3,white)
 end)
end
