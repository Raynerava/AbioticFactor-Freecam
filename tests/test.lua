-- Run with Freecam as working directory, e.g. lua tests/test.lua
package.path = "./Scripts/?.lua;" .. package.path
local Session, flight = require("main"), require("flight")
local function read() return dofile("Scripts/config.lua") end
local function near(a,b) assert(math.abs(a-b)<1e-7, tostring(a) .. " ~= " .. tostring(b)) end
local eye = {position={x=0,y=0,z=0},yaw=90,pitch=30,roll=1,fov=87}
local c = read()
for _, hz in ipairs({30,60,144,240}) do
    local s = flight.new(eye,c)
    for _ = 1,hz do flight.step(s,{forward=1},1/hz,c) end
    near(s.position.x,0); near(s.position.z,0)
    near(s.position.y,c.BaseSpeed*(1-c.Damping*(1-math.exp(-1/c.Damping))))
    for _ = 1,hz do flight.step(s,{},1/hz,c) end
    near(s.position.y,c.BaseSpeed*(1-c.Damping*(1-math.exp(-1/c.Damping))*math.exp(-1/c.Damping)))
end
print("PASS 30/60/144/240 Hz analytical positions, acceleration and braking")
c.Damping = 0
local s = flight.new(eye,c)
flight.step(s,{forward=1,right=1,up=1},1,c)
near(s.position.x,-600/math.sqrt(3)); near(s.position.y,600/math.sqrt(3)); near(s.position.z,s.position.y)
flight.step(s,{},1,c); near(s.velocity.y,0)
c.MovementMode = "View"
s = flight.new(eye,c)
flight.step(s,{forward=1,boost=true},1,c); near(s.position.z,750)
flight.step(s,{up=-1,slow=true,boost=true},1,c); near(s.position.z,540)
c.Keys.Slow=false
flight.step(s,{up=-1,slow=true},1,c); near(s.position.z,-60)
c.Sensitivity=0.12 -- fixed test gain independent of the installed default
flight.step(s,{wheel=1000,dy=2000,dx=1000},0.1,c)
near(s.speed,c.MaxSpeed); near(s.pitch,89); near(s.yaw,-150)
flight.step(s,{wheel=-1000,dy=-2000},0.1,c)
near(s.speed,c.MinSpeed); near(s.pitch,-89)
local a,b=flight.new(eye,c),flight.new(eye,c)
a.yaw,b.yaw=179,-179
b.position.z,b.fov=100,97
local mid=flight.blend(a,b,0.5)
near(mid.yaw,180); near(mid.position.z,50); near(mid.fov,92)
print("PASS axes, diagonal cap, speed, pitch, shortest yaw, FOV")
local session = Session.new(read())
local keys=require("bindings")
assert(read().Keys.Toggle=="]" and session.config.Keys.Toggle=="RightBracket")
for _,value in ipairs({"]","RightBracket","rightbracket","OEM_SIX"}) do
    local t=read()
    t.Keys.Toggle=value
    local k=keys.parse(t.Keys).Toggle
    assert(keys.ue[k]=="RightBracket" and keys.vk[k]==0xdd)
end
assert(keys.vk.F8==0x77 and keys.ue.Space=="SpaceBar" and keys.ue.LeftCtrl=="LeftControl")
assert(keys.ue.WheelDown=="MouseScrollDown" and keys.vk.X==88)
for _,k in pairs(keys.names) do assert(keys.ue[k] and (keys.vk[k] or k:match("^Wheel"))) end
print("PASS ] / RightBracket / OEM_SIX, VK and UE key maps")
for _, bad in ipairs({
    function() error("bad file") end,
    function() local t=read(); t.Keys.Up="RightBracket"; return t end,
    function() local t=read(); t.BaseSpeed=0/0; return t end,
    function() local t=read(); t.MaxSpeed=1; return t end,
    function() local t=read(); t.Keys.Boost="WheelUp"; return t end,
    function() local t=read(); t.Invalid=true; return t end
}) do
    local prior = session.config
    assert(not session:reload(bad) and session.config == prior)
end
assert(session:reload(function() local t=read(); t.Keys.Toggle="mouse4"; return t end))
assert(session.config.Keys.Toggle=="Mouse4")
print("PASS atomic config reload and validation")
local start={ready=true,toggle=true,eye=eye}
local ui={ready=true,ui=true,toggle=true,input={forward=1,dx=5,wheel=1}}
assert(session:update(0,ui)==nil)
assert(session:update(0,start)=="begin")
assert(not session:reload(read))
near(session.camera.fov,87); near(session.camera.roll,1)
assert(session:update(0.01,ui)=="pause")
assert(session:update(1,{ready=true})=="resume" and session.mode=="entering")
assert(session:update(0.2,{ready=true})=="flying")
session:update(1,{ready=true,input={forward=1,wheel=1}})
local y=session.camera.position.y
assert(y>0 and session:update(1,ui)=="pause")
session:update(3,ui)
near(session.camera.velocity.y,0); near(session.camera.position.y,y)
near(session.camera.speed,700); near(session.camera.yaw,90)
assert(session:update(0.1,start)=="resume")
assert(session:update(0,start)=="returning")
assert(session:update(0.1,start)=="returning")
assert(session:update(0.2,ui)=="restore" and not session.camera)
eye.position.y=31
assert(session:update(0,start)=="begin")
near(session.camera.position.y,31); near(session.camera.speed,600)
assert(session:update(0,{ready=true,damage=true})=="entering")
assert(session:update(0,{})=="restore")
assert(session:update(0,{})==nil)
c.AutoExitOnDamage,c.EnterSeconds,c.ReturnSeconds=true,0,0
assert(session:reload(function() return c end))
for _,reason in ipairs({"death","disconnect","travel","cutscene","menu"}) do
    session:update(0,start)
    assert(session.mode=="flying")
    session:update(0,ui)
    local action,why=session:update(0,{ready=true,ui=true,unsafe=reason})
    assert(action=="restore" and why==reason and session.mode=="off")
end
session:update(0,start)
assert(session:update(0,{ready=true,damage=true})=="restore")
session:update(0,start)
assert(session:update(0,start)=="restore")
print("PASS transitions, UI suspension, fresh eye, damage and single cleanup signal")
dofile("tests/adapters.lua")
dofile("tests/rebind.lua")
