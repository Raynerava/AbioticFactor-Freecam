local bindings = require("bindings")
local function validate(input)
    assert(type(input) == "table", "Expected config table")
    local c = { Keys = bindings.parse(input.Keys) }
    for _, k in ipairs({"MinSpeed","MaxSpeed","BaseSpeed","WheelStep","BoostMultiplier",
                        "SlowMultiplier","Damping","Sensitivity","EnterSeconds",
                        "ReturnSeconds","StatusOffSeconds"}) do
        local n = input[k]
        assert(type(n) == "number" and n >= 0 and n < math.huge, "Invalid " .. k)
        c[k] = n
    end
    assert(0 < c.MinSpeed and c.MinSpeed <= c.BaseSpeed and c.BaseSpeed <= c.MaxSpeed,
           "Require 0 < MinSpeed <= BaseSpeed <= MaxSpeed")
    assert(c.WheelStep > 0 and c.Sensitivity > 0, "Invalid step or sensitivity")
    assert(c.BoostMultiplier >= 1 and c.SlowMultiplier > 0 and c.SlowMultiplier <= 1,
           "Invalid multiplier")
    for _, k in ipairs({"InvertY","HealthOnly","ShowStatus","AutoExitOnDamage","DebugLog"}) do
        assert(type(input[k]) == "boolean", "Invalid " .. k)
        c[k] = input[k]
    end
    assert(input.MovementMode == "Horizontal" or input.MovementMode == "View", "Invalid MovementMode")
    c.MovementMode = input.MovementMode
    for k in pairs(input) do assert(c[k] ~= nil, "Unknown setting: " .. tostring(k)) end
    return c
end

-- Read an uncached candidate via an injected loader. Never replace a good config on error.
local function reload(current, read)
    local ok, value = pcall(function() return validate(read()) end)
    if ok then return value end
    return current, tostring(value)
end
return { validate = validate, reload = reload }
