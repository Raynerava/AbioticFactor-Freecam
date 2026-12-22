-- UE world axes in plain numbers: +X forward, +Y right, +Z up. Angles in degrees.
local M = {}
local function clamp(x, lo, hi) return math.max(lo, math.min(hi, x)) end
local function wrap(x) return (x + 180) % 360 - 180 end
local function vec(x, y, z) return {x=x, y=y, z=z} end
local function combine(a, k, b, l)
    return vec(a.x*k + b.x*l, a.y*k + b.y*l, a.z*k + b.z*l)
end

function M.basis(yaw, pitch)
    local y, p = math.rad(yaw), math.rad(pitch)
    local cy, sy, cp = math.cos(y), math.sin(y), math.cos(p)
    return vec(cp*cy, cp*sy, math.sin(p)), vec(-sy, cy, 0)
end

function M.new(eye, c)
    local p = eye.position
    return {
        position = vec(p.x, p.y, p.z), yaw = eye.yaw, pitch = eye.pitch,
        roll = eye.roll or 0, fov = eye.fov, speed = c.BaseSpeed,
        velocity = vec(0,0,0)
    }
end
function M.stop(s) s.velocity = vec(0,0,0) end

-- Exact integral for constant target velocity during dt.
function M.integrate(s, target, dt, tau)
    if tau == 0 then
        s.velocity = target
        s.position = combine(s.position, 1, target, dt)
        return
    end
    local decay = math.exp(-dt / tau)
    local diff = combine(s.velocity, 1, target, -1)
    local delta = combine(target, dt, diff, tau*(1-decay))
    s.position = combine(s.position, 1, delta, 1)
    s.velocity = combine(target, 1, diff, decay)
end

-- Input axes in [-1,1]. dx and dy are accumulated deltas (positive right/up).
-- wheel is a signed number of ticks, not a held state.
function M.step(s, i, dt, c)
    assert(dt >= 0 and dt < math.huge, "Invalid delta time")
    s.speed = clamp(s.speed + (i.wheel or 0)*c.WheelStep, c.MinSpeed, c.MaxSpeed)
    s.yaw = wrap(s.yaw + (i.dx or 0)*c.Sensitivity)
    s.pitch = clamp(s.pitch + (i.dy or 0)*c.Sensitivity*(c.InvertY and -1 or 1), -89, 89)
    local forward, right = M.basis(s.yaw, c.MovementMode == "View" and s.pitch or 0)
    local d = combine(forward, i.forward or 0, right, i.right or 0)
    d.z = d.z + (i.up or 0)
    local speed = s.speed
    if i.slow and c.Keys.Slow then speed = speed*c.SlowMultiplier
    elseif i.boost then speed = speed*c.BoostMultiplier end
    local factor = speed / math.max(1, math.sqrt(d.x*d.x + d.y*d.y + d.z*d.z))
    M.integrate(s, vec(d.x*factor,d.y*factor,d.z*factor), dt, c.Damping)
end

-- Pure interpolation helper. The adapter must sample a live return target.
function M.blend(a, b, progress)
    local t = clamp(progress, 0, 1)
    t = t*t*(3-2*t)
    return {
        position = combine(a.position,1-t,b.position,t),
        yaw = a.yaw + wrap(b.yaw-a.yaw)*t,
        pitch = a.pitch + (b.pitch-a.pitch)*t,
        roll = (a.roll or 0) + wrap((b.roll or 0)-(a.roll or 0))*t,
        fov = a.fov + (b.fov-a.fov)*t
    }
end
return M
