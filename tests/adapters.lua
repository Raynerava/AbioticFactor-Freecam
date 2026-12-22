-- Called by test.lua in a plain Lua environment, no UE runtime or live input.
local controls,display=require("controls"),require("display")
local cfg=require("settings").validate(dofile("Scripts/config.lua"))
local function quiet() end
local function yes() return true end
local function name(k) return {ToString=function() return k end} end
local function mapping(action,k,ctrl)
    return {ActionName=name(action),Key={KeyName=name(k)},bCtrl=ctrl}
end
local function array(rows)
    function rows:ForEach(fn)
        for i,v in ipairs(self) do fn(i,{get=function() return v end}) end
    end
    return rows
end
local rows=array({mapping("DebugCycleCultureBack","RightBracket",true),
    mapping("DebugCycleCultureBack","RightBracket",false), mapping("Inventory","Tab")})
local settings={IsValid=yes,ActionMappings=rows,AxisMappings=array({})}
function settings:RemoveActionMapping(m,rebuild)
    assert(rebuild and not m.bCtrl and m.ActionName:ToString()=="DebugCycleCultureBack")
    assert(m.Key.KeyName:ToString()=="RightBracket")
    table.remove(rows,2)
end
function settings:AddActionMapping(m,rebuild)
    assert(rebuild)
    table.insert(rows,m)
end
FName=name
StaticFindObject=function() return settings end
local s={c=cfg,log=quiet}
controls.reserve(cfg,quiet)
controls.reserve(cfg,quiet)
assert(#rows==2 and rows[1].bCtrl)
controls.inspect(s)
assert(s.menus.Tab[1]=="pawn")
table.insert(rows,mapping("Other","RightBracket"))
assert(not pcall(controls.inspect,s))
table.remove(rows)
controls.reserve(nil,quiet)
controls.reserve(nil,quiet)
assert(#rows==3 and not pcall(controls.inspect,s))
local calls={}
s.cam={InputComponent={IsValid=yes},
    EnableInput=function(self) assert(self.bBlockInput and self.InputPriority>0);calls[#calls+1]="push" end,
    DisableInput=function() calls[#calls+1]="pop" end}
for _,v in ipairs({true,true,false,false,true,false}) do controls.block(s,v) end
assert(table.concat(calls)=="pushpoppushpop")
local held={W=true,LeftShift=true,LeftControl=true}
local values={MouseX=3,MouseY=-5,MouseWheelAxis=2}
s.pc={IsInputKeyDown=function(_,k) return held[k.KeyName:ToString()] end,
      WasInputKeyJustPressed=function(_,k) return k.KeyName:ToString()=="MouseScrollUp" end,
      GetInputAnalogKeyState=function(_,k) return values[k.KeyName:ToString()] end}
s.pc.InputYawScale,s.pc.InputPitchScale=2.5,-2.5
s.pawn={Ctrls_MouseXSensitivity=0.4,Ctrls_MouseYSensitivity=0.4,Ctrls_InvertYAxis=false}
local i=controls.sample(s)
assert(i.forward==1 and i.up==-1 and i.boost and i.dx==3 and i.dy==-5 and i.wheel==2)
assert(cfg.Sensitivity==1)
values.MouseX,values.MouseY=25.578554,-13.687520
local f=require("flight")
local cam=f.new({position={x=0,y=0,z=0},yaw=0,pitch=0,fov=110},cfg)
f.step(cam,controls.sample(s),1/60,cfg)
assert(math.abs(cam.yaw-25.578554)<1e-6 and math.abs(cam.pitch+13.687520)<1e-6)
s.pawn.Ctrls_InvertYAxis=true
s.pawn.Ctrls_MouseXSensitivity=0.2
local x,y=controls.mouse(s)
assert(x==values.MouseX*0.5 and y==-values.MouseY)
print("PASS measured native turn, independent X/Y gains and inverted pitch")
FName,StaticFindObject=nil,nil
print("PASS conflict detection, selective reversible reservation, input pairing and axes")

local function widget(parent,n,v)
    local w={children={},v=v,IsValid=yes,GetAddress=function() return n end,
             GetFullName=function() return "Test"..n end,GetParent=function() return parent end}
    function w:GetVisibility() return self.v end
    function w:SetVisibility(value) self.v=value end
    function w:GetChildrenCount() return #self.children end
    function w:GetChildAt(index) return self.children[index+1] end
    if parent then table.insert(parent.children,w) end
    return w
end
local root=widget(nil,1,0)
root.PrimaryHUDCanvas=widget(nil,2,0)
local branch=widget(root.PrimaryHUDCanvas,3,4)
root.HealthBar=widget(branch,4,3)
root.W_TextChatBox=widget(root.PrimaryHUDCanvas,5,0)
root.W_PlayerHUD_Hotbar=widget(root.PrimaryHUDCanvas,6,4)
local closed,shown=widget(branch,7,1),widget(branch,8,0)
s.pc.PlayerHUDRef=root
display.mask(s)
assert(#s.hidden==3 and root.HealthBar.v==3 and root.W_TextChatBox.v==0 and branch.v==4)
assert(closed.v==1 and shown.v==2 and root.W_PlayerHUD_Hotbar.v==2)
shown.v=3
display.mask(s)
assert(shown.v==2)
display.restore(s)
display.restore(s)
assert(closed.v==1 and shown.v==0 and root.W_PlayerHUD_Hotbar.v==4)
root.HealthBar=nil
display.mask(s)
assert(s.hudFailed and not s.hidden and shown.v==0)
print("PASS nested HUD masking, original Visibility, UI exclusions and fallback")
