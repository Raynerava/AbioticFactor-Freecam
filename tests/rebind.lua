-- Exercise the public config example through the actual key callbacks.
-- UE4SS isn't needed. No character is present, so a toggle just logs a message.
local Session=require("main")
local path="Scripts/config.lua"
local function original() return dofile(path) end
local candidate=original
local hooks,events={},{}
local printLine=print
local oldConfig=package.loaded.config
local oldLoader=package.preload.config
local helpers=package.loaded.UEHelpers
package.loaded.UEHelpers={GetPlayerController=function() return nil end}
package.preload.config=function() return candidate() end
local function record(msg) events[#events+1]=msg end
local function fire(code,expect)
    events={}
    assert(hooks[code],"key not registered")()
    if expect then
        assert(table.concat(events):find(expect,1,true),table.concat(events))
    else
        assert(#events==0,"retired key is still active")
    end
end
Key={OEM_SIX=221,F8=119}
RegisterKeyBind=function(code,f) assert(not hooks[code]); hooks[code]=f end
ExecuteInGameThread=function(f) f() end
LoopAsync=function() end
RegisterHook=function() end
StaticFindObject=function() return nil end
print=record
require("runtime").start(Session)
fire(221,"no local controller")
candidate=function()
    local t=original()
    t.Keys.Toggle,t.Keys.Reload="F9","F10"
    return t
end
fire(119,"config loaded toggle=F9")
fire(221,nil)
fire(119,nil)
fire(120,"no local controller")
candidate=function()
    local t=original()
    t.Keys.Toggle,t.Keys.Reload="F10","F10"
    return t
end
fire(121,"config retained")
fire(120,"no local controller")
candidate=original
fire(121,"config loaded toggle=RightBracket")
fire(120,nil)
fire(121,nil)
fire(221,"no local controller")
print=printLine
package.loaded.runtime=nil
package.loaded.UEHelpers=helpers
package.loaded.config=oldConfig
package.preload.config=oldLoader
Key,RegisterKeyBind,ExecuteInGameThread,LoopAsync,RegisterHook,StaticFindObject=nil,nil,nil,nil,nil,nil
print("PASS F8 -> F9/F10, stale keys, duplicate rollback and return to defaults")
