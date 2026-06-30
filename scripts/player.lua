local UEHelpers = require("UEHelpers")
local GetPlayerController = UEHelpers.GetPlayerController

local player = nil

local function Find()
    if player and player:IsValid() then
        return true
    end
    local PC = GetPlayerController()
    if PC and PC:IsValid() and PC.Pawn then
        player = PC.Pawn
        return true
    end
    return false
end

local function safeStr(v)
    local ok, result = pcall(tostring, v)
    return ok and result or "?"
end

local function vecStr(v)
    if not v then return "nil" end
    local ok, result = pcall(string.format, "(%.1f, %.1f, %.1f)", v.X, v.Y, v.Z)
    if ok then return result end
    return safeStr(v)
end

local function GetData()
    if not Find() then
        return nil
    end

    return {
        -- Health
        health = player.Health,
        consciousness = player.Consciousness,
        ded = player.DED,
        armR = player["Arm_R Health"],
        armL = player["Arm_L Health"],
        head = player["Head Health"],
        legR = player["Leg_R Health"],
        legL = player["Leg_L Health"],
        -- Aim
        aimVector = vecStr(player["Aim Vector"]),
        aimSwingSpeed = player["Aim Swing Speed"],
        aimVelocity = vecStr(player["Aim Velocity"]),
        -- Weapons
        weaponR = safeStr(player["Weapon R"]),
        weaponL = safeStr(player["Weapon L"]),
        gripR = safeStr(player["R_GripType_Current"]),
        gripL = safeStr(player["L_GripType_Current"]),
        rvGrip = player["R Hand Reverse Grip"],
        lvGrip = player["L Hand Reverse Grip"],
        -- Hands / VR
        wristDirect = player["Wrist R Direct Control"],
        wristLDirect = player["Wrist L Direct Control"],
        guardingR = player["R_Guarding"],
        guardingL = player["L_Guarding"],
        thrustingR = player["R_Thrusting"],
        thrustingL = player["L_Thrusting"],
        handStuckR = player["R Hand Stuck"],
        handStuckL = player["L Hand Stuck"],
        grabbedR = player["Grabbed R"],
        grabbedL = player["Grabbed L"],
        parryingR = player["Parrying R"],
        parryingL = player["Parrying L"],
        -- Stats
        stamina = player.Stamina,
        staminaBurn = player["Stamina Burn"],
        exhaustion = player.Exhaustion,
        pain = player.Pain,
        painArmR = player["Pain Arm R"],
        painArmL = player["Pain Arm L"],
        -- State
        fallen = player.Fallen,
        downed = player.Downed,
        armBrokenR = player["Arm R Broken"],
        armBrokenL = player["Arm L Broken"],
        beingGrabbed = player["Being Grabbed"],
        dodging = player.Dodging,
        moveInput = vecStr(player["Movement Input Vector"]),
    }
end

local function Invalidate()
    player = nil
end

return {
    Find = Find,
    GetData = GetData,
    Invalidate = Invalidate,
}
