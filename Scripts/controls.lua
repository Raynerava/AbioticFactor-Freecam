local B=require("bindings")
local M={}
local key=setmetatable({}, {__index=function(t,k)
    local f={KeyName=FName(B.ue[k] or k)}
    rawset(t,k,f)
    return f
end})
local function down(pc,k) return k and pc:IsInputKeyDown(key[k]) end
local function pressed(pc,k) return pc:WasInputKeyJustPressed(key[k]) end
local function axis(pc,a,b)
    return ((down(pc,a) or pressed(pc,a)) and 1 or 0)-((down(pc,b) or pressed(pc,b)) and 1 or 0)
end
-- MouseY is already positive up. The game's LookUp axis negates the pitch scale.
-- In normal first person 0.4 * 2.5 = one degree per analog input unit on both axes.
function M.mouse(s)
    local pc,p=s.pc,s.pawn
    local dx,dy=pc:GetInputAnalogKeyState(key.MouseX),pc:GetInputAnalogKeyState(key.MouseY)
    if dx==0 and dy==0 then return 0,0 end
    local x=p.Ctrls_MouseXSensitivity*pc.InputYawScale
    local y=p.Ctrls_MouseYSensitivity*(-pc.InputPitchScale)*(p.Ctrls_InvertYAxis and -1 or 1)
    s.mouseX,s.mouseY=(s.mouseX or 0)+dx,(s.mouseY or 0)+dy
    if not s.mouseSeen or (s.c.DebugLog and s.mouseCount<10) then
        s.log(("mouse raw %.6f %.6f gain %.6f %.6f"):format(dx,dy,x*s.c.Sensitivity,y*s.c.Sensitivity))
        s.mouseSeen=true
        s.mouseCount=(s.mouseCount or 0)+1
    end
    return dx*x,dy*y
end
function M.sample(s)
    local pc,k=s.pc,s.c.Keys
    local wheel=(pressed(pc,k.Faster) and 1 or 0)-(pressed(pc,k.Slower) and 1 or 0)
    if k.Faster=="WheelUp" and k.Slower=="WheelDown" then
        local amount=pc:GetInputAnalogKeyState(key.MouseWheelAxis)
        if amount~=0 then wheel=amount end
    end
    if wheel~=0 and s.c.DebugLog then s.log("wheel="..wheel) end
    local dx,dy=M.mouse(s)
    return {forward=axis(pc,k.Forward,k.Back), right=axis(pc,k.Right,k.Left),
            up=axis(pc,k.Up,k.Down),boost=down(pc,k.Boost),slow=down(pc,k.Slow),
            dx=dx,dy=dy,wheel=wheel}
end
function M.held(s)
    for _,k in ipairs({"MouseLeft","MouseRight","E","Space","W","A","S","D","LeftCtrl","LeftShift","LeftAlt"}) do
        if k~=s.c.Keys.Toggle and down(s.pc,k) then return k end
    end
end
function M.block(s,value)
    if value and not s.blocked then
        -- AActor::EnableInput copies bBlockInput and InputPriority on initial creation.
        s.cam.bBlockInput=true
        s.cam.InputPriority=100000
        assert(s.cam.bBlockInput,"input blocker rejected")
        s.cam:EnableInput(s.pc)
        s.blocked=true
        assert(s.cam.InputComponent:IsValid(),"no camera input component")
    elseif not value and s.blocked then
        s.cam:DisableInput(s.pc)
        s.blocked=false
    end
end
local menus={
    EscapeMenu={"pc","InpActEvt_EscapeMenu_K2Node_InputActionEvent_23","Escape"},
    Inventory={"pawn","InpActEvt_Inventory_K2Node_InputActionEvent_0","Tab"},
    TextChat={"pc","InpActEvt_TextChat_K2Node_InputActionEvent_24","Enter"},
    Journal={"pawn","InpActEvt_Journal_K2Node_InputActionEvent_12","J"}
}
-- Only touch this session's debug action. Never save the input settings.
local reserved
function M.reserve(c,log)
    local settings=StaticFindObject("/Script/Engine.Default__InputSettings")
    if not settings or not settings:IsValid() then return end
    if c and c.Keys.Toggle=="RightBracket" then
        local found=false
        settings.ActionMappings:ForEach(function(_,v)
            local m=v:get()
            if m.ActionName:ToString()=="DebugCycleCultureBack" and m.Key.KeyName:ToString()=="RightBracket"
                and not (m.bCtrl or m.bAlt or m.bShift or m.bCmd) then found=true end
        end)
        if found then
            reserved={ActionName=FName("DebugCycleCultureBack"),Key=key.RightBracket,
                      bShift=false,bCtrl=false,bAlt=false,bCmd=false}
            settings:RemoveActionMapping(reserved,true)
            log("reserved RightBracket from DebugCycleCultureBack (memory only)")
        end
    elseif reserved then
        settings:AddActionMapping(reserved,true)
        reserved=nil
        log("released RightBracket")
    end
end
function M.inspect(s)
    s.menus={}
    local matches,count={},0
    local ok,err=pcall(function()
        local settings=StaticFindObject("/Script/Engine.Default__InputSettings")
        for _,a in ipairs({"Action","Axis"}) do
            settings[a.."Mappings"]:ForEach(function(_,v)
                local m=v:get()
                local name=m[a.."Name"]:ToString()
                local k=m.Key.KeyName:ToString()
                count=count+1
                if k==B.ue[s.c.Keys.Toggle] then
                    local chord=a=="Action" and (m.bCtrl or m.bShift or m.bAlt or m.bCmd)
                    if not chord then table.insert(matches,name) end
                end
                if a=="Action" and menus[name] and not k:find("Gamepad") and k~="None" then
                    s.menus[k]=menus[name]
                end
            end)
        end
    end)
    if not ok then s.log("mapping check limited: "..tostring(err)) end
    if not next(s.menus) then for _,m in pairs(menus) do s.menus[m[3]]=m end end
    s.log("UE key="..B.ue[s.c.Keys.Toggle].." checked="..count.." mapped="..table.concat(matches,","))
    assert(#matches==0,"native key conflict, rebind Toggle")
end
function M.menu(s)
    for k,m in pairs(s.menus) do
        if pressed(s.pc,k) then
            return function()
                local owner=s[m[1]]
                s.log("forward UI "..k)
                owner[m[2]](owner,key[k])
                s.log("UI forwarded")
            end
        end
    end
end
return M
