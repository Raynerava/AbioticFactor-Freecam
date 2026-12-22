local B=require("bindings")
local controls=require("controls")
local display=require("display")
local helpers=require("UEHelpers")
local R={}
local tickPath="/Game/Blueprints/Meta/Abiotic_PlayerController.Abiotic_PlayerController_C:ReceiveTick"
local drawPath="/Game/Blueprints/Meta/BP_HUD.BP_HUD_C:ReceiveDrawHUD"
local session,active,status,tickId,drawId
local bound={}
local function log(msg) print("[Freecam] "..tostring(msg).."\n") end
local function valid(o) return o and o:IsValid() end
local function same(a,b) return valid(a) and valid(b) and a:GetAddress()==b:GetAddress() end
local function safe(label,f)
    local ok,err=pcall(f)
    if not ok then log(label.." "..tostring(err)) end
    return ok
end
local function pose(pcm)
    local p=pcm:GetCameraLocation()
    local r=pcm:GetCameraRotation()
    return {position={x=p.X,y=p.Y,z=p.Z},yaw=r.Yaw,pitch=(r.Pitch+180)%360-180,
            roll=r.Roll,fov=pcm:GetFOVAngle()}
end
local function transform(c)
    return {X=c.position.x,Y=c.position.y,Z=c.position.z},{Yaw=c.yaw,Pitch=c.pitch,Roll=c.roll}
end
local function ui(s)
    return s.pc.bShowMouseCursor or s.pc.IsTextChatOpen or s.pawn.IsInventoryOpen or s.gs:IsGamePaused(s.pc)
end
local function unsafe(s)
    if not valid(s.pc) or not valid(s.pawn) or not same(s.pc:K2_GetPawn(),s.pawn)
        or not same(s.pc.PlayerCameraManager,s.pcm) or not same(s.world,s.pc:GetWorld()) then return "travel" end
    if s.pawn.IsDead or s.pawn.IsDBNO or s.pawn.IsSleeping then return "death/sleep" end
    if s.cam and not valid(s.cam) then return "camera removed" end
    if s.cam then
        local current=s.pc:GetViewTarget()
        if not same(current,s.cam) and not same(current,s.pawn) then return "external view" end
        if session.mode=="flying" and not same(current,s.cam) then return "lost view" end
    end
end
local function finish(reason)
    local s=active
    active=nil
    session:finish(reason)
    if not s then return end
    -- Independent cleanup for partially completed setup, map travel and lost targets.
    safe("view restore",function()
        if s.switched and valid(s.pc) and same(s.pc:K2_GetPawn(),s.pawn) then
            local v=s.pc:GetViewTarget()
            if same(v,s.cam) or same(v,s.pawn) then s.pc:SetViewTargetWithBlend(s.pawn,0,0,0,false) end
        end
    end)
    safe("HUD restore",function() display.restore(s) end)
    safe("mesh restore",function() display.closeup(s,false) end)
    safe("input pop",function() if valid(s.cam) and valid(s.pc) then controls.block(s,false) end end)
    safe("look restore",function() if s.look and valid(s.pc) then s.pc:SetIgnoreLookInput(false) end end)
    safe("move restore",function() if s.move and valid(s.pc) then s.pc:SetIgnoreMoveInput(false) end end)
    safe("camera destroy",function() if valid(s.cam) then s.cam:K2_DestroyActor() end end)
    if reason=="toggle" and s.c.ShowStatus then status={pc=s.pc,left=s.c.StatusOffSeconds} else status=nil end
    log("OFF "..tostring(reason))
end
local function guard(f)
    local ok,err=pcall(f)
    if not ok then log("error "..tostring(err)); finish("safety") end
end
local function update(s,dt)
    local why=unsafe(s)
    if why then return finish(why) end
    local hp=s.pawn.TotalCombinedHealth
    if s.c.AutoExitOnDamage and hp<s.hp then return finish("damage") end
    s.hp=hp
    local paused=ui(s)
    if not paused and s.blocked then
        if s.pawn.Local_KeyHeld_Fire or s.pawn.Local_KeyHeld_AltFire or s.pawn.Local_KeyHeld_Interact
            or s.pawn.PerformingInteraction or s.pawn.PerformingMeleeAttack then return finish("body action") end
        if not s.cam.InputComponent:IsValid() or not s.pc:IsMoveInputIgnored() or not s.pc:IsLookInputIgnored() then
            return finish("lost input lock")
        end
    end
    if not paused and s.blocked and session.mode~="returning" then
        local open=controls.menu(s)
        if open then
            paused=true
            s.opening=true
            -- Leave the blueprint interpreter before dispatching another blueprint.
            ExecuteInGameThread(function()
                if active~=s then return end
                guard(function()
                    s.opening=false
                    if not unsafe(s) and not ui(s) then open() end
                end)
            end)
        end
    end
    paused=paused or s.opening
    local old=session.mode
    if old~="returning" then
        if paused and old~="paused" then
            display.restore(s)
            controls.block(s,false)
            log("UI pause")
        elseif not paused and old=="paused" then
            controls.block(s,true)
            display.mask(s)
            log("UI resume")
        end
    end
    local input
    if old=="flying" and not paused then input=controls.sample(s) end
    local toggle=s.toggle
    s.toggle=nil
    local action,detail=session:update(dt,{ready=true,ui=paused,toggle=toggle,input=input})
    if action=="restore" then return finish(detail) end
    if action=="returning" and old~="returning" then
        local p=s.pawn:K2_GetActorLocation()
        local r=s.pcm:GetCameraRotation()
        log(("return yaw=%.6f pitch=%.6f body %.1f %.1f %.1f mouse sum %.6f %.6f"):format(r.Yaw,r.Pitch,p.X,p.Y,p.Z,s.mouseX or 0,s.mouseY or 0))
        display.closeup(s,true)
        s.pc:SetViewTargetWithBlend(s.pawn,s.c.ReturnSeconds,2,2,true)
    elseif action=="flying" then
        local loc,rot=transform(session.camera)
        local eye=s.eye
        display.closeup(s,(loc.X-eye.X)^2+(loc.Y-eye.Y)^2+(loc.Z-eye.Z)^2<38^2)
        s.cam:K2_SetActorLocationAndRotation(loc,rot,false,{},true)
        if input and (input.forward~=0 or input.right~=0 or input.up~=0 or input.wheel~=0 or input.dx~=0 or input.dy~=0) then
            if not s.moved or (s.c.DebugLog and s.debugTime<=0) or input.wheel~=0 then
                local p=s.pawn:K2_GetActorLocation()
                log(("flight %.1f %.1f %.1f speed=%g body %.1f %.1f %.1f"):format(loc.X,loc.Y,loc.Z,session.camera.speed,p.X,p.Y,p.Z))
                s.moved,s.debugTime=true,1
            end
        end
        s.debugTime=s.debugTime-dt
        s.refresh=s.refresh-dt
        if s.refresh<=0 then
            local p=s.pawn:K2_GetActorLocation()
            local b=s.body
            if (p.X-b.X)^2+(p.Y-b.Y)^2+(p.Z-b.Z)^2>5^2 then return finish("body displaced") end
            display.mask(s)
            s.refresh=0.25
        end
    end
end
local function tick(ctx,delta)
    if not active and not status then return end
    guard(function()
        local pc=ctx:get()
        if active and same(pc,active.pc) then
            local s=active
            s.heartbeat=true
            if not s.seen then log("tick dt="..tostring(delta:get())); s.seen=true end
            update(s,math.min(delta:get(),0.1))
        elseif status and same(pc,status.pc) then
            status.left=status.left-delta:get()
            if status.left<=0 then status=nil end
        end
    end)
end
local function draw(ctx,x,y)
    local s=active or status
    if not s or s.noDraw or (active and (not s.c.ShowStatus or session.mode=="paused")) then return end
    if not safe("status disabled",function()
        local hud=ctx:get()
        if valid(s.pc) and same(s.pc.MyHUD,hud) then
            display.paint(hud,x:get(),y:get(),active~=nil)
        end
    end) then s.noDraw=true end
end
local function begin()
    local pc=helpers.GetPlayerController()
    if not valid(pc) or not pc:IsLocalPlayerController() then return log("no local controller") end
    local pawn=pc:K2_GetPawn()
    if not valid(pawn) or not pawn:IsA("/Game/Blueprints/Characters/Abiotic_PlayerCharacter.Abiotic_PlayerCharacter_C") then return log("no local player character") end
    local s={pc=pc,pawn=pawn,pcm=pc.PlayerCameraManager,world=pc:GetWorld(),gs=helpers.GetGameplayStatics(),
        log=log,c=session.config,refresh=0.25,debugTime=0,heartbeat=true}
    if not valid(s.pcm) or unsafe(s) or ui(s) or not same(pc:GetViewTarget(),pawn) then return log("not in player view") end
    if pc:IsMoveInputIgnored() or pc:IsLookInputIgnored() or pawn.PerformingInteraction or pawn.Local_KeyHeld_Fire
        or pawn.Local_KeyHeld_AltFire or pawn.Local_KeyHeld_Interact or pawn.PerformingMeleeAttack then return log("action in progress") end
    local v=pawn:GetVelocity()
    if v.X*v.X+v.Y*v.Y+v.Z*v.Z>4 or controls.held(s) then return log("stand still and release controls first") end
    controls.inspect(s)
    if not tickId then tickId=RegisterHook(tickPath,tick) end
    if not drawId and s.c.ShowStatus then safe("draw hook",function() drawId=RegisterHook(drawPath,draw) end) end
    local eye=pose(s.pcm)
    s.eye={X=eye.position.x,Y=eye.position.y,Z=eye.position.z}
    assert(eye.fov>0 and eye.fov<180,"invalid camera FOV")
    active,status=s,nil
    s.hp=pawn.TotalCombinedHealth
    assert(session:update(0,{ready=true,toggle=true,eye=eye})=="begin")
    local cls=StaticFindObject("/Script/Engine.CameraActor")
    assert(valid(cls),"CameraActor unavailable")
    local loc,rot=transform(eye)
    s.cam=s.world:SpawnActor(cls,loc,rot)
    assert(valid(s.cam) and not s.cam.bReplicates,"no local camera")
    s.cam:SetActorEnableCollision(false)
    assert(not s.cam:GetActorEnableCollision(),"collision enabled")
    local lens=s.cam.CameraComponent
    lens.bConstrainAspectRatio=false
    lens:SetFieldOfView(eye.fov)
    pc:SetIgnoreMoveInput(true)
    s.move=true
    pc:SetIgnoreLookInput(true)
    s.look=true
    controls.block(s,true)
    assert(pc:IsMoveInputIgnored() and pc:IsLookInputIgnored(),"input lock failed")
    s.switched=true
    display.closeup(s,true)
    pc:SetViewTargetWithBlend(s.cam,s.c.EnterSeconds,2,2,false)
    display.mask(s)
    local p=pawn:K2_GetActorLocation()
    s.body={X=p.X,Y=p.Y,Z=p.Z}
    log(("ON eye %.1f %.1f %.1f FOV %.1f body %.1f %.1f %.1f yaw=%.6f pitch=%.6f"):format(loc.X,loc.Y,loc.Z,eye.fov,p.X,p.Y,p.Z,eye.yaw,eye.pitch))
end
local function toggle()
    if active then
        if not ui(active) then active.toggle=true end
    else begin() end
end
local function read()
    package.loaded.config=nil
    return require("config")
end
local reload
local function bind(c)
    for _,action in ipairs({"Toggle","Reload"}) do
        local code=assert(B.vk[c.Keys[action]])
        if not bound[code] then
            RegisterKeyBind(code,function()
                ExecuteInGameThread(function()
                    guard(function()
                        local k=session.config.Keys
                        if B.vk[k.Toggle]==code then toggle()
                        elseif B.vk[k.Reload]==code then reload() end
                    end)
                end)
            end)
            bound[code]=true
        end
    end
end
reload=function()
    local ok,err=session:reload(function()
        local cfg=require("settings").validate(read())
        bind(cfg)
        return cfg
    end)
    if ok then
        safe("key reservation",function() controls.reserve(session.config,log) end)
        log("config loaded toggle="..session.config.Keys.Toggle)
    else log("config retained: "..tostring(err)) end
end
function R.start(Session)
    session=Session.new(read())
    bind(session.config)
    local function reserve() safe("key reservation",function() controls.reserve(session.config,log) end) end
    ExecuteInGameThread(reserve)
    RegisterHook("/Script/Engine.PlayerController:ClientRestart",function() ExecuteInGameThread(reserve) end)
    if RegisterLoadMapPreHook then
        RegisterLoadMapPreHook(function()
            status=nil
            if active then finish("map change") end
            safe("key release",function() controls.reserve(nil,log) end)
        end)
    end
    if RegisterLoadMapPostHook then RegisterLoadMapPostHook(function() ExecuteInGameThread(reserve) end) end
    LoopAsync(500,function()
        if active then
            ExecuteInGameThread(function()
                guard(function()
                    if not active then return end
                    if not active.heartbeat and (unsafe(active) or not ui(active)) then finish("tick stalled")
                    elseif active then active.heartbeat=false end
                end)
            end)
        end
        return false
    end)
    log("v0.1 ready toggle="..session.config.Keys.Toggle.." OEM_SIX="..tostring(Key.OEM_SIX).." F8="..tostring(Key.F8).." sensitivity="..session.config.Sensitivity)
end
return R
