require "gfx"
require "art"
require "ui"
require "battle"
require "field"
require "draft"
require "sigils"
require "catalog"
require "resonance"
require "heroes"
require "pressure"
require "engine"
require "rooms"
require "tableau"
require "album"
require "casts"
require "actor"
require "wild"
require "prose"
require "dojo"
require "manual"
local fs=love.filesystem
local defaults={chips=0,best=0,kills=0,wins=0,music=5,sound=6,shake=1,fx=1,full=0,hard=0,deck=1,damage=0,hp=0,speed=0,magnet=0,luck=0,retry=0}
initAlbum(defaults)
save={}
function loadProgress()
 for k,v in pairs(defaults) do save[k]=v end
 for k,v in (fs.read("profile.dat") or ""):gmatch("(%a+%d*)=(%d+)") do
  if defaults[k] then save[k]=tonumber(v) end
 end
 save.sound=min(save.sound,10) save.music=min(save.music,10)
 for _,k in ipairs({"damage","hp","speed","magnet","luck","retry"}) do save[k]=clamp(save[k],0,5) end
 save.deck=clamp(save.deck,1,#decks) save.hard=clamp(save.hard,0,2)
end
function writeProgress()
 if inPractice() then return end
 local a={}
 for k,v in pairs(save) do a[#a+1]=k.."="..floor(v) end
 fs.write("profile.dat",table.concat(a,"\n"))
end
local audio=require "mixer"
function music(n) audio.music(n) end
function sfx(n,vol,pitch,x)
 audio.queue(n,vol,pitch,x)
end
function changeMode(m,i)
 if m=="recipes" then RPage=1 end
 mode=m age=0 focus=i or 1 buttons={} hovered=nil
end
function home()
 R=nil
 changeMode("title") music("lounge")
end
function fullScreen()
 local ok=love.window.setFullscreen(not love.window.getFullscreen(),"desktop")
 if ok then save.full=love.window.getFullscreen() and 1 or 0 writeProgress() end
end
function love.load(args)
 math.randomseed(os.time())
 T=0 mx=-100 my=-100 mouseMode=false
 loadProgress()
 if save.full==1 then love.window.setFullscreen(true,"desktop") end
 if save.full==0 then
  local w,h=love.window.getDesktopDimensions()
  if w<1360 or h<810 then
   local k=clamp(floor(min(w*.94/16,h*.86/9)),48,80)
   love.window.updateMode(k*16,k*9)
  end
 end
 initGfx() initArt() heroArt() initActors() specialFoes() initUI() initField()
 love.window.setIcon(stamp(64,64,function() box(0,0,64,64,ink,1,10) sprite(cats[1],32,32,3) end):newImageData())
 audio.load()
 home()
end
function love.update(dt)
 dt=min(dt,.075)
 T=T+dt age=age+dt
 if mode=="title" then titleActorUpdate(dt) end
 if mode=="play" then
  local n=max(1,math.ceil(dt*90))
  for j=1,n do if mode=="play" then step(dt/n) end end
 end
 updateUI(dt)
 audio.update(dt)
end
function love.draw()
 g.setCanvas(scene) g.clear(.05,.07,.14) g.origin()
 if R then drawField() else drawTitle() end
 drawUI()
 display()
end
function cursor(x,y)
 local w,h=g.getDimensions()
 local z=min(w/1280,h/720)
 return (x-w/2)/z+640,(y-h/2)/z+360
end
function love.mousemoved(x,y,dx,dy)
 mx,my=cursor(x,y) if abs(dx)+abs(dy)>1 then mouseMode=true end
end
function love.mousepressed(x,y,b)
 mx,my=cursor(x,y) mouseMode=true
 if mode=="play" then
  if R.practice then practiceMouse(b) return end
  if b==1 and mx>1210 and my<78 then pauseGame() elseif b==1 and my>=633 and mx>=270 and mx<=491 then heroUse() elseif b==1 and my>=633 and mx>=789 and mx<=997 then cycleChain() elseif b==1 and mx>=503 and mx<=777 and my>=633 then jackpot() elseif b==2 then dash() elseif b==3 then jackpot() end
 else mouseClick(b) end
end
function love.keypressed(k)
 if k=="f11" then fullScreen() return end
 mouseMode=false
 if mode=="play" then
  if R.practice then practiceKey(k) return end
  if k=="space" or k=="lshift" or k=="rshift" then dash()
  elseif k=="f" then jackpot()
  elseif k=="e" then heroUse()
  elseif k=="c" then cycleChain()
  elseif k=="escape" or k=="p" then pauseGame() end
 else menuKey(k) end
end
function love.gamepadpressed(j,k)
 local map={a=mode=="play" and "space" or "return",b=mode=="play" and "e" or "escape",start=mode=="play" and "escape" or "return",dpup="up",dpdown="down",dpleft="left",dpright="right",x=mode=="play" and "c" or "r",y="f",leftshoulder="q",rightshoulder="e"}
 if mode=="title" and k=="x" then practiceStart() return end
 if map[k] then love.keypressed(map[k]) end
end
function love.focus(f)
 if not f and mode=="play" and not R.practice then pauseGame() end
end
function love.quit()
 if inPractice() then practiceEnd() end
 if R and not R.banked then bank() end
 writeProgress()
end
