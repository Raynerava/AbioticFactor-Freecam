-- The state machine is also usable in a plain Lua interpreter.
local flight = require("flight")
local settings = require("settings")
local Session = {}
Session.__index = Session

function Session.new(config)
    return setmetatable({mode="off", config=settings.validate(config)}, Session)
end

function Session:reload(read)
    -- Rebind only while off, so an active session cannot lose its exit key.
    if self.mode ~= "off" then return false, "Exit freecam before reloading" end
    local nextConfig, err = settings.reload(self.config, read)
    if err then return false, err end
    self.config = nextConfig
    return true
end

function Session:finish(reason)
    if self.mode == "off" then return end
    self.mode, self.camera, self.previous, self.elapsed = "off", nil, nil, nil
    self.duration = nil
    return "restore", reason
end

-- One update per frame. toggle and damage are edges. Require explicit readiness
-- from the adapter. Missing context always wins over UI and transitions.
function Session:update(dt, event)
    assert(dt >= 0 and dt < math.huge, "Invalid delta time")
    local c = self.config
    if not event.ready or event.unsafe then return self:finish(event.unsafe or "invalid") end
    if self.mode == "off" then
        if not event.toggle or event.ui or not event.eye then return end
        self.camera = flight.new(event.eye, c)
        self.mode = c.EnterSeconds > 0 and "entering" or "flying"
        self.elapsed, self.duration = 0, c.EnterSeconds
        return "begin", self.camera
    end
    if event.damage and c.AutoExitOnDamage then return self:finish("damage") end
    if event.ui and self.mode ~= "returning" then
        if self.mode ~= "paused" then
            self.previous, self.mode = self.mode, "paused"
            flight.stop(self.camera)
            return "pause"
        end
        return
    end
    if self.mode == "paused" then
        self.mode, self.previous = self.previous, nil
        return "resume" -- discard stale deltas and UI keystrokes
    end
    if event.toggle and self.mode ~= "returning" then
        flight.stop(self.camera)
        if c.ReturnSeconds == 0 then return self:finish("toggle") end
        self.mode, self.elapsed, self.duration = "returning", 0, c.ReturnSeconds
        return "returning", 0
    end
    if self.mode == "entering" or self.mode == "returning" then
        self.elapsed = math.min(self.duration, self.elapsed + dt)
        if self.elapsed < self.duration then return self.mode, self.elapsed / self.duration end
        if self.mode == "returning" then return self:finish("toggle") end
        self.mode = "flying"
        return "flying", self.camera
    end
    flight.step(self.camera, event.input or {}, dt, c)
    return "flying", self.camera
end
if type(RegisterKeyBind)=="function" then
    require("runtime").start(Session)
end
return Session
