-- hsvr - Half Sword VR Mod
local Player = require("player")
local Overlay = require("overlay")

LoopAsync(100, function()
    if Overlay.IsWanted() and not Overlay.Exists() then
        Overlay.Create()
        return
    end
    if Overlay.Exists() then
        local data = Player.GetData()
        if data then
            Overlay.Update(data)
        end
    end
end)

RegisterKeyBind(Key.F4, Overlay.Toggle)

RegisterHook("/Script/Engine.PlayerController:ClientRestart", function()
    Player.Invalidate()
    if Overlay.Exists() then
        Overlay.Destroy()
    end
end)

print("[hsvr] Loaded. Press F4 for overlay")
