-- 左侧为配置键名。vk 用于 UE4SS 的按键回调，ue 用于 PlayerController 的 FKey。
local names = {}
local function add(name) names[name:lower()] = name end
for i = 65, 90 do add(string.char(i)) end
for i = 0, 9 do add(tostring(i)); add("Num" .. i) end
for i = 1, 24 do add("F" .. i) end
for key in ([[
    Space Backspace Tab Enter Escape CapsLock Insert Delete Home End PageUp PageDown
    Left Right Up Down LeftCtrl RightCtrl LeftShift RightShift LeftAlt RightAlt
    MouseLeft MouseRight MouseMiddle Mouse4 Mouse5 WheelUp WheelDown
]]):gmatch("%S+") do add(key) end

add("RightBracket")
names["]"], names.oem_six = "RightBracket", "RightBracket"
local vk = {RightBracket=0xdd, Space=32, Backspace=8, Tab=9, Enter=13, Escape=27,
    CapsLock=20, Insert=45, Delete=46, Home=36, End=35, PageUp=33, PageDown=34,
    Left=37, Up=38, Right=39, Down=40, LeftCtrl=162, RightCtrl=163, LeftShift=160,
    RightShift=161, LeftAlt=164, RightAlt=165, MouseLeft=1, MouseRight=2, MouseMiddle=4,
    Mouse4=5, Mouse5=6}
local ue = {Space="SpaceBar", LeftCtrl="LeftControl", RightCtrl="RightControl",
    MouseLeft="LeftMouseButton", MouseRight="RightMouseButton", MouseMiddle="MiddleMouseButton",
    Mouse4="ThumbMouseButton", Mouse5="ThumbMouseButton2",
    WheelUp="MouseScrollUp", WheelDown="MouseScrollDown",RightBracket="RightBracket"}
for i=65,90 do vk[string.char(i)]=i end
for i=1,24 do vk["F"..i]=111+i end
for i,word in ipairs({"Zero","One","Two","Three","Four","Five","Six","Seven","Eight","Nine"}) do
    vk[tostring(i-1)], vk["Num"..(i-1)] = 47+i,95+i
    ue[tostring(i-1)], ue["Num"..(i-1)] = word,"NumPad"..word
end
for _,key in pairs(names) do ue[key]=ue[key] or key end
local actions = {
    "Toggle", "Reload", "Forward", "Back", "Left", "Right",
    "Up", "Down", "Boost", "Slow", "Faster", "Slower"
}
local function parse(keys)
    assert(type(keys) == "table", "Keys missing")
    local result, used = {}, {}
    for _, action in ipairs(actions) do
        local value = keys[action]
        if action == "Slow" and value == false then
            result.Slow = false
        else
            local key = type(value) == "string" and names[value:lower()]
            assert(key, "Invalid key for " .. action)
            assert(not used[key], "Duplicate key: " .. key)
            if key == "WheelUp" or key == "WheelDown" then
                assert(action == "Faster" or action == "Slower", "Wheel is a pulse")
            end
            result[action], used[key] = key, true
        end
    end
    for action in pairs(keys) do assert(result[action] ~= nil, "Unknown key action: " .. tostring(action)) end
    return result
end
return { names = names, parse = parse, vk = vk, ue = ue }
