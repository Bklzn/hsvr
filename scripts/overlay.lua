local UEHelpers = require("UEHelpers")

local widget = nil
local textBlock = nil
local overlayWanted = false

local classesReady = false
local cached_UserWidget = nil
local cached_WidgetTree = nil
local cached_CanvasPanel = nil
local cached_Border = nil
local cached_TextBlock = nil

local function FLinearColor(R, G, B, A)
    return {R = R, G = G, B = B, A = A}
end

local function FSlateColor(R, G, B, A)
    return {SpecifiedColor = FLinearColor(R, G, B, A), ColorUseRule = 0}
end

local function AnchorTopLeft(slot)
    slot:SetAnchors({Minimum = {X = 0, Y = 0}, Maximum = {X = 0, Y = 0}})
    slot:SetAlignment({X = 0, Y = 0})
    slot:SetPosition({X = 10, Y = 10})
end

local function fmt(f, v)
    local ok, result = pcall(string.format, f, v)
    return ok and result or tostring(v)
end

local function Exists()
    return widget ~= nil and widget:IsValid()
end

local function InitClasses()
    if classesReady then return true end
    cached_UserWidget = StaticFindObject("/Script/UMG.UserWidget")
    if not cached_UserWidget then return false end
    cached_WidgetTree = StaticFindObject("/Script/UMG.WidgetTree")
    cached_CanvasPanel = StaticFindObject("/Script/UMG.CanvasPanel")
    cached_Border = StaticFindObject("/Script/UMG.Border")
    cached_TextBlock = StaticFindObject("/Script/UMG.TextBlock")
    classesReady = true
    return true
end

local function Create()
    if widget and widget:IsValid() then
        return true
    end
    if not InitClasses() then
        return false
    end

    local gi = UEHelpers.GetGameInstance()
    if not gi or not gi:IsValid() then
        return false
    end

    widget = StaticConstructObject(cached_UserWidget, gi, FName("HSVrOverlay"))
    widget.WidgetTree = StaticConstructObject(cached_WidgetTree, widget, FName("HSVrTree"))

    local canvas = StaticConstructObject(cached_CanvasPanel, widget.WidgetTree, FName("HSVrCanvas"))
    widget.WidgetTree.RootWidget = canvas

    local bg = StaticConstructObject(cached_Border, canvas, FName("HSVrBG"))
    bg:SetBrushColor(FLinearColor(0, 0, 0, 0.35))
    bg:SetPadding({Left = 12, Top = 8, Right = 12, Bottom = 8})

    local slot = canvas:AddChildToCanvas(bg)
    slot:SetAutoSize(true)
    AnchorTopLeft(slot)

    textBlock = StaticConstructObject(cached_TextBlock, bg, FName("HSVrText"))
    textBlock.Font.Size = 18
    textBlock:SetColorAndOpacity(FSlateColor(0, 1, 0.3, 1))
    textBlock:SetShadowOffset({X = 1, Y = 1})
    textBlock:SetShadowColorAndOpacity(FLinearColor(0, 0, 0, 0.7))
    textBlock:SetText(FText(""))

    bg:SetContent(textBlock)
    bg:SetVisibility(4)
    widget:SetVisibility(4)
    widget:AddToViewport(99)

    print("[hsvr] Overlay created")
    return true
end

local function Update(data)
    if not widget or not widget:IsValid() then
        return
    end
    if not widget:IsInViewport() then
        widget:AddToViewport(99)
    end
    if not textBlock or not textBlock:IsValid() then
        return
    end

    local lines = {
        "-- Health --",
        fmt("HP:         %.1f", data.health),
        fmt("Consc:      %.1f", data.consciousness),
        string.format("DED:        %s", tostring(data.ded)),
        fmt("Arm R:      %.1f", data.armR),
        fmt("Arm L:      %.1f", data.armL),
        fmt("Head:       %.1f", data.head),
        fmt("Leg R:      %.1f", data.legR),
        fmt("Leg L:      %.1f", data.legL),
        "",
        "-- Weapons --",
        string.format("Wpn R:      %s", data.weaponR),
        string.format("Wpn L:      %s", data.weaponL),
        string.format("Grip R:     %s", data.gripR),
        string.format("Grip L:     %s", data.gripL),
        string.format("RvGrip R:   %s", tostring(data.rvGrip)),
        string.format("RvGrip L:   %s", tostring(data.lvGrip)),
        "",
        "-- Hands --",
        string.format("Wrist R DC: %s", tostring(data.wristDirect)),
        string.format("Wrist L DC: %s", tostring(data.wristLDirect)),
        string.format("Guard R:    %s", tostring(data.guardingR)),
        string.format("Guard L:    %s", tostring(data.guardingL)),
        string.format("Thrust R:   %s", tostring(data.thrustingR)),
        string.format("Thrust L:   %s", tostring(data.thrustingL)),
        string.format("Stuck R:    %s", tostring(data.handStuckR)),
        string.format("Stuck L:    %s", tostring(data.handStuckL)),
        string.format("Grab R:     %s", tostring(data.grabbedR)),
        string.format("Grab L:     %s", tostring(data.grabbedL)),
        string.format("Parry R:    %s", tostring(data.parryingR)),
        string.format("Parry L:    %s", tostring(data.parryingL)),
        "",
        "-- Stats --",
        fmt("Stamina:    %.1f", data.stamina),
        fmt("Stm Burn:   %.1f", data.staminaBurn),
        fmt("Exhaust:    %.1f", data.exhaustion),
        fmt("Pain:       %.1f", data.pain),
        fmt("Pain Arm R: %.1f", data.painArmR),
        fmt("Pain Arm L: %.1f", data.painArmL),
        "",
        "-- State --",
        string.format("Fallen:     %s", tostring(data.fallen)),
        string.format("Downed:     %s", tostring(data.downed)),
        string.format("Arm Brk R:  %s", tostring(data.armBrokenR)),
        string.format("Arm Brk L:  %s", tostring(data.armBrokenL)),
        string.format("Grabbed:    %s", tostring(data.beingGrabbed)),
        string.format("Dodging:    %s", tostring(data.dodging)),
        "",
        "-- Aim/Move --",
        string.format("Aim Vec:    %s", data.aimVector),
        fmt("Sw Speed:   %.1f", data.aimSwingSpeed),
        string.format("Aim Vel:    %s", data.aimVelocity),
        string.format("Move In:    %s", data.moveInput),
    }
    textBlock:SetText(FText(table.concat(lines, "\n")))
end

local function Destroy()
    if widget and widget:IsValid() then
        widget:RemoveFromViewport()
    end
    widget = nil
    textBlock = nil
    print("[hsvr] Overlay destroyed")
end

local function IsWanted()
    return overlayWanted
end

local function Toggle()
    overlayWanted = not overlayWanted
    if overlayWanted then
        Create()
    else
        Destroy()
    end
end

return {
    Create = Create,
    Destroy = Destroy,
    Update = Update,
    Toggle = Toggle,
    Exists = Exists,
    IsWanted = IsWanted,
}
