g=love.graphics
sin,cos,pi,abs,min,max,sqrt,floor=math.sin,math.cos,math.pi,math.abs,math.min,math.max,math.sqrt,math.floor
tau=pi*2
rnd=math.random
function clamp(x,a,b) return max(a,min(b,x)) end
function mix(a,b,t) return a+(b-a)*t end
function dist(x,y) return sqrt(x*x+y*y) end
function dir(x,y) local l=max(.0001,dist(x,y)) return x/l,y/l end
function clock(s) return string.format("%02d:%02d",floor(s/60),floor(s%60)) end
function money(n) return tostring(floor(n)):reverse():gsub("(%d%d%d)","%1,"):reverse():gsub("^,","") end
local palette={}
function col(c,a)
 local m=palette[c]
 if not m then m={tonumber(c:sub(1,2),16)/255,tonumber(c:sub(3,4),16)/255,tonumber(c:sub(5,6),16)/255} palette[c]=m end
 g.setColor(m[1],m[2],m[3],a or 1)
end
ink="100e29" night="211c3d" paper="fff3d4" white="fffdf3" gold="ffcf53" orange="ff8d39" red="fa4157" wine="a22650" mint="3aebba" teal="168888" blue="4899ff" lilac="bf8bff" dim="afbad4" black="090c1c"
suits={red,blue,mint,gold}
function box(x,y,w,h,c,a,r)
 col(c,a) g.rectangle("fill",x,y,w,h,r or 0,r or 0,4)
end
function circ(x,y,r,c,a) col(c,a) g.circle("fill",x,y,r) end
function ring(x,y,r,width,c,a) col(c,a) g.setLineWidth(width) g.circle("line",x,y,r) end
function line(x,y,X,Y,w,c,a) col(c,a) g.setLineWidth(w) g.line(x,y,X,Y) end
function poly(c,...) col(c) g.polygon('fill',...) end
function star(x,y,r,c,a)
 col(c,a)
 g.polygon('fill',x,y,x,y-r,x+r*.21,y-r*.21,x+r,y,x+r*.21,y+r*.21,x,y+r,x-r*.21,y+r*.21,x-r,y,x-r*.21,y-r*.21,x,y-r)
end
function panel(x,y,w,h,c,edge,r)
 r=r or 12
 box(x-4,y-3,w+8,h+12,black,.86,r+3)
 box(x-2,y-2,w+4,h+4,edge or "595477",1,r+1)
 box(x,y,w,h,c or night,1,r)
end
local fonts={}
function font(sz,latin)
 local name=latin and "Jersey" or "fusion-pixel-12px-proportional-zh_hans"
 local key=name..sz
 if not fonts[key] then
  local ft=g.newFont("fonts/"..name..".ttf",sz,"normal")
  ft:setFilter("nearest","nearest") fonts[key]=ft
 end
 return fonts[key]
end
local function put(s,x,y,size,c,align,shadow,latin,a,limit)
 local ft=font(size,latin)
 g.setFont(ft)
 s=tostring(s)
 local w=ft:getWidth(s)
 local k=limit and min(1,limit/max(1,w)) or 1
 x=floor(.5+x-(align=="l" and 0 or align=="r" and w*k or w*k/2))
 y=floor(.5+y-ft:getHeight()*k*.5)
 if shadow then col(black,(a or 1)*.77) g.print(s,x,y+shadow,0,k,k) end
 col(c or paper,a) g.print(s,x,y,0,k,k)
end
function txt(s,x,y,size,c,align,shadow,a,limit) put(s,x,y,size,c,align,shadow,false,a,limit) end
function num(s,x,y,size,c,align,shadow,a,limit) put(s,x,y,size,c,align,shadow,true,a,limit) end
function sprite(tex,x,y,sc,rot,c,a,sy)
 col(c or "ffffff",a)
 g.draw(tex,x,y,rot or 0,sc or 1,sy or sc or 1,tex:getWidth()/2,tex:getHeight()/2)
end
function stamp(w,h,fn)
 local tex=g.newCanvas(w,h)
 g.push("all") g.setCanvas(tex) g.clear(0,0,0,0) g.origin() g.setLineStyle("rough") fn() g.pop()
 tex:setFilter("nearest","nearest")
 return tex
end
function shine(x,y,r,c,a)
 g.setBlendMode("add","alphamultiply")
 sprite(glowTex,x,y,r/64,0,c,a)
 g.setBlendMode("alpha")
end
local swirl=[[
extern number time;
vec4 effect(vec4 c,Image tex,vec2 uv,vec2 sc){
 uv=sc/vec2(640.,360.); vec2 p=(uv-vec2(.668,.45))*vec2(1.778,1.);
 float d=length(p);
 float t=time*.19;
 float w=3.7*exp(-d*2.)-.56*sin(d*6.-t*.8);
 p=mat2(cos(w),sin(w),-sin(w),cos(w))*p;
 vec2 q=p*5.;
 for(int i=1;i<=4;i++){
  float k=float(i);
  q+=.81/k*vec2(sin(q.y*k+t+.36*k)+.32*cos(q.x*k-t),cos(q.x*k-t*.71)+.43*sin(q.y*k+t*.6));
 }
 float f=sin(q.x*1.7+q.y*1.65+sin(d*10.-t))+.24*sin(7.*q.y+q.x+t);
 float v=floor((f*.5+.5)*13.)/13.;
 vec3 dark=vec3(.066,.062,.164);
 vec3 cyan=mix(vec3(.055,.18,.31),vec3(.025,.69,.64),smoothstep(.51,1.1,v));
 vec3 coral=mix(vec3(.29,.08,.26),vec3(.96,.225,.29),smoothstep(.45,1.12,1.-v));
 vec3 rgb=mix(coral,cyan,smoothstep(.4,.57,v));
 rgb=mix(dark,rgb,.35+.62*smoothstep(.03,.42,abs(v-.45)));
 rgb+=.043*sin(39.*q.y+q.x+t)*smoothstep(.22,.48,abs(v-.5));
 rgb*=.74+.26*smoothstep(.1,.66,uv.x);
 return vec4(rgb,1.);
}
]]
local crt=[[
extern number time;
extern number power;
extern number hit;
vec4 effect(vec4 c,Image tex,vec2 uv,vec2 xy){
 vec2 v=uv-.5;
 vec2 shift=vec2(.00067+.002*hit,0.)*power;
 vec3 rgb=Texel(tex,uv).rgb;
 rgb.r=mix(rgb.r,Texel(tex,uv+shift).r,.46);
 rgb.b=mix(rgb.b,Texel(tex,uv-shift).b,.53);
 float s=sin(xy.y*2.094395);
 float noise=fract(52.982*fract(dot(floor(xy)+mod(floor(time*18.),99.),vec2(.06711,.00584))));
 rgb=rgb*(1.+power*(.047*s-.66*dot(v,v)*dot(v,v)))+power*.026*(noise-.5);
 return vec4(rgb,1.);
}
]]
function initGfx()
 g.setDefaultFilter("nearest","nearest") g.setLineStyle("rough")
 scene=g.newCanvas(1280,720) scene:setFilter("linear","linear")
 back=g.newCanvas(640,360) back:setFilter("linear","linear")
 local ok
 ok,marble=pcall(g.newShader,swirl) if not ok then print(marble) marble=nil end
 ok,screenFX=pcall(g.newShader,crt) if not ok then print(screenFX) screenFX=nil end
 glowTex=stamp(128,128,function()
  g.setBlendMode("replace")
  for i=64,1,-1 do circ(64,64,i,"ffffff",(1-i/64)^2.7) end
 end)
 glowTex:setFilter("linear","linear")
end
function background()
 if marble then
  g.push("all") g.setCanvas(back) g.origin() g.setShader(marble) marble:send("time",T)
  box(0,0,640,360,white) g.pop() col("ffffff") g.draw(back,0,0,0,2)
 else g.clear(.06,.14,.22) end
end
function display()
 local w,h=g.getDimensions()
 local z=min(w/1280,h/720)
 g.setCanvas() g.clear(.023,.024,.065) col("ffffff")
 if screenFX and save.fx==1 then
  g.setShader(screenFX) screenFX:send("power",1) screenFX:send("time",T) screenFX:send("hit",R and save.shake*min(.55,R.shake*.047) or 0)
 end
 g.draw(scene,(w-1280*z)/2,(h-720*z)/2,0,z)
 g.setShader()
end
