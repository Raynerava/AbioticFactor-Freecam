-- No Canvas, FText or transient render context is retained after ReceiveDrawHUD.
local M={}
local function valid(o) return o and o:IsValid() end
local function id(o) return o:GetAddress() end
local exempt={"W_EscapeMenu_Main","W_PlayerInventory_Main","W_TextChatBox","W_UIPopupOverlay",
              "FadeInWidget","UIPopupPanel"}
local fallback={"W_PlayerHUD_Hotbar","ConditionBar_Hunger","ConditionBar_Thirst","W_HUD_Crosshair",
                "W_HUD_TemperatureBar","StaminaBar","W_HUD_BuffBar","W_HUD_AmmoCounter"}
local function plan(root)
    local bar=root.HealthBar
    assert(valid(bar),"HealthBar missing")
    local keep,parents={},{}
    local function trace(node,branch)
        for i=1,32 do
            if not valid(node) then break end
            keep[id(node)]=true
            if valid(root.PrimaryHUDCanvas) and id(node)==id(root.PrimaryHUDCanvas) then break end
            node=node:GetParent()
            if branch and valid(node) then parents[#parents+1]=node end
        end
    end
    trace(bar,true)
    for _,k in ipairs(exempt) do trace(root[k],false) end
    assert(#parents>0,"detached HealthBar")
    local out={}
    for _,parent in ipairs(parents) do
        for i=0,parent:GetChildrenCount()-1 do
            local child=parent:GetChildAt(i)
            if valid(child) and not keep[id(child)] then out[id(child)]=child end
        end
    end
    for _,k in ipairs(fallback) do
        local w=root[k]
        if valid(w) and not keep[id(w)] then out[id(w)]=w end
    end
    return out
end
function M.restore(s)
    for _,e in ipairs(s.hidden or {}) do
        local ok,err=pcall(function()
            if valid(e.w) then e.w:SetVisibility(e.v) end
        end)
        if not ok then s.log("HUD restore: "..tostring(err)) end
    end
    s.hidden=nil
end
function M.mask(s)
    if not s.c.HealthOnly or s.hudFailed then return end
    local ok,err=pcall(function()
        local root=s.pc.PlayerHUDRef
        if not valid(root) then return end
        if not s.hidden or id(root)~=s.rootId then
            M.restore(s)
            local nodes=plan(root)
            s.hidden,s.rootId={},id(root)
            for _,w in pairs(nodes) do
                local v=w:GetVisibility()
                assert(type(v)=="number","unexpected ESlateVisibility")
                table.insert(s.hidden,{w=w,v=v})
            end
            s.log("HUD "..root:GetFullName().." HealthBar="..root.HealthBar:GetFullName().." siblings="..#s.hidden)
        end
        for _,e in ipairs(s.hidden) do
            if valid(e.w) then
                local v=e.w:GetVisibility()
                if v~=1 and v~=2 then e.w:SetVisibility(2) end
            end
        end
    end)
    if not ok then
        M.restore(s)
        s.hudFailed=true
        s.log("HUD unchanged: "..tostring(err))
    end
end
-- Suppress the head only when the lens intersects the local character.
function M.closeup(s,hide)
    if hide and not s.meshes then
        s.meshes={}
        for _,name in ipairs({"Mesh","BeardMesh","HairMesh","HeadAccessoryMesh","Armor_Helmet"}) do
            local w=s.pawn[name]
            if valid(w) and not w.bHiddenInGame then
                table.insert(s.meshes,w)
                w:SetHiddenInGame(true,false)
            end
        end
    elseif not hide and s.meshes then
        for _,w in ipairs(s.meshes) do
            if valid(w) then w:SetHiddenInGame(false,false) end
        end
        s.meshes=nil
    end
end
function M.paint(hud,w,h,on)
    local label=on and "Freecam: ON" or "Freecam: OFF"
    local scale=math.max(1.35,h/630)
    local x,y=w/2-#label*3.4*scale,h*(on and 0.91 or 0.855)
    hud:DrawText(label,{R=0,G=0,B=0,A=0.95},x+2,y+2,nil,scale,false)
    hud:DrawText(label,{R=0.6,G=1,B=0.92,A=1},x,y,nil,scale,false)
end
return M
