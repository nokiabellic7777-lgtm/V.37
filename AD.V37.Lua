-- ═══════════════════════════════════════════════════════════════
--  AD HUB V.37 — FLY CAR V4 + HITBOX V13
-- ═══════════════════════════════════════════════════════════════

-- [0] SERVICES
local svc = {}
for _, s in ipairs({"TweenService","UserInputService","RunService","Players","Lighting",
    "Workspace","VirtualUser","TeleportService","Stats","VirtualInputManager"}) do
    pcall(function() svc[s] = game:GetService(s) end)
end
local TS, UIS, RS = svc.TweenService, svc.UserInputService, svc.RunService
local P, LG, WS, VU, ST = svc.Players, svc.Lighting, svc.Workspace, svc.VirtualUser, svc.Stats
local VIM = svc.VirtualInputManager
local LP = P.LocalPlayer
local PG = LP:WaitForChild("PlayerGui")

pcall(function() UIS.MouseIconEnabled = false end)
UIS:GetPropertyChangedSignal("MouseIconEnabled"):Connect(function()
    pcall(function() UIS.MouseIconEnabled = false end)
end)

-- [1] CONFIG
local CFG = {
    ESP = false, ESPBox = true, ESPName = true, ESPHealth = true, ESPDist = true,
    ESPChams = true, ESPMaxDist = 500,
    Aimbot = false, AimAlwaysOn = true, AimActive = false, AimKey = Enum.KeyCode.E, AimHold = true,
    AimTarget = "Head", AimPriority = "Crosshair",
    AimFOV = 120, AimSmooth = 0.15, AimPredict = true, AimWall = false,
    AimTeam = true, AimFOVVis = true, AimMaxDist = 500,
    AimHasTarget = false,
    HitboxApplyToAll = true,
    TriggerBot = false, TriggerDelay = 0.05,
    AutoShootWithAim = false, AutoShootDelay = 0.08, AutoShootCount = 0,
    AutoFire = false, AutoFireDelay = 0.1,
    AutoReload = false, NoRecoil = false,
    FastReload = false, FastReloadMult = 2.0, AntiAFKWeapon = false,
    Fly = false, FlySpeed = 60, Speed = false, SpeedValue = 40,
    FlyCar = false, FlyCarSpeed = 60,
    FlyStealth = true, FlyStealthStep = 0.6,
    Noclip = false, InfJump = false, AntiVoid = false, AntiFling = false, AntiRagdoll = false,
    AntiAFK = true, AutoSteal = false,
    Fullbright = false, FPSBoost = false, Invisible = false,
    origFog = LG.FogEnd, origBright = LG.Brightness,
}
local savedPos, savedPosActive = nil, false

-- [2] THEME
local T = {
    Bg = Color3.fromRGB(14,14,18), Bg2 = Color3.fromRGB(20,20,28),
    Side = Color3.fromRGB(22,22,30), Card = Color3.fromRGB(28,28,38),
    Text = Color3.fromRGB(245,245,250), Sub = Color3.fromRGB(140,140,160),
    Acc = Color3.fromRGB(130,110,250), Green = Color3.fromRGB(110,200,100),
    Red = Color3.fromRGB(230,90,90), Gold = Color3.fromRGB(230,180,90),
    Blue = Color3.fromRGB(100,160,240), Line = Color3.fromRGB(45,45,60),
}

-- [3] LOADING
do
    local g = Instance.new("ScreenGui", PG)
    g.ResetOnSpawn = false; g.DisplayOrder = 999999; g.IgnoreGuiInset = true
    local bg = Instance.new("Frame", g)
    bg.Size = UDim2.fromScale(1,1); bg.BackgroundColor3 = Color3.fromRGB(10,10,14); bg.BorderSizePixel = 0
    local tl = Instance.new("TextLabel", bg)
    tl.Size = UDim2.new(1,0,0,40); tl.Position = UDim2.new(0,0,0.5,-30)
    tl.BackgroundTransparency = 1; tl.Text = "V.37"; tl.TextColor3 = T.Acc
    tl.Font = Enum.Font.GothamBold; tl.TextSize = 26
    task.spawn(function()
        task.wait(0.5)
        TS:Create(bg, TweenInfo.new(0.35), {BackgroundTransparency=1}):Play()
        TS:Create(tl, TweenInfo.new(0.35), {TextTransparency=1}):Play()
        task.wait(0.4); g:Destroy()
    end)
end

-- [4] NOTIFICATIONS
local noteGui = Instance.new("ScreenGui", PG)
noteGui.ResetOnSpawn = false; noteGui.DisplayOrder = 1000; noteGui.IgnoreGuiInset = true
local noteHolder = Instance.new("Frame", noteGui)
noteHolder.Size = UDim2.new(0, 270, 1, 0); noteHolder.Position = UDim2.new(1, -280, 0, 0)
noteHolder.BackgroundTransparency = 1
local nlist = Instance.new("UIListLayout", noteHolder)
nlist.VerticalAlignment = Enum.VerticalAlignment.Bottom; nlist.Padding = UDim.new(0, 5)
local noteQueue, noteBusy = {}, false

local function processQueue()
    if noteBusy or #noteQueue == 0 then return end
    noteBusy = true
    local item = table.remove(noteQueue, 1)
    local f = Instance.new("Frame", noteHolder)
    f.Size = UDim2.new(1,0,0,52); f.BackgroundColor3 = T.Card; f.BackgroundTransparency = 1
    f.BorderSizePixel = 0; f.ClipsDescendants = true
    Instance.new("UICorner", f).CornerRadius = UDim.new(0, 10)
    local st = Instance.new("UIStroke", f); st.Color = item.color; st.Thickness = 1.2; st.Transparency = 0.4
    local t = Instance.new("TextLabel", f)
    t.Size = UDim2.new(1,-20,0,13); t.Position = UDim2.new(0,10,0,5)
    t.BackgroundTransparency = 1; t.Text = item.title; t.TextColor3 = item.color
    t.Font = Enum.Font.GothamBold; t.TextSize = 10; t.TextXAlignment = Enum.TextXAlignment.Left
    local d = Instance.new("TextLabel", f)
    d.Size = UDim2.new(1,-20,0,28); d.Position = UDim2.new(0,10,0,20)
    d.BackgroundTransparency = 1; d.Text = item.text; d.TextColor3 = T.Text
    d.Font = Enum.Font.Gotham; d.TextSize = 9; d.TextWrapped = true
    d.TextXAlignment = Enum.TextXAlignment.Left
    TS:Create(f, TweenInfo.new(0.22), {BackgroundTransparency=0}):Play()
    TS:Create(t, TweenInfo.new(0.22), {TextTransparency=0}):Play()
    TS:Create(d, TweenInfo.new(0.22), {TextTransparency=0}):Play()
    task.delay(2.6, function()
        TS:Create(f, TweenInfo.new(0.3), {BackgroundTransparency=1}):Play()
        for _, c in ipairs(f:GetDescendants()) do
            if c:IsA("TextLabel") then TS:Create(c, TweenInfo.new(0.3), {TextTransparency=1}):Play() end
            if c:IsA("UIStroke") then TS:Create(c, TweenInfo.new(0.3), {Transparency=1}):Play() end
        end
        task.wait(0.35); f:Destroy()
        noteBusy = false; processQueue()
    end)
end
local function Notify(title, text, color)
    if #noteQueue >= 5 then table.remove(noteQueue, 1) end
    table.insert(noteQueue, {title=title, text=text, color=color or T.Acc})
    processQueue()
end

-- [5] MAIN GUI
local GUI = Instance.new("ScreenGui", PG)
GUI.ResetOnSpawn = false; GUI.IgnoreGuiInset = true; GUI.DisplayOrder = 999

local main = Instance.new("Frame", GUI)
main.Size = UDim2.new(0, 480, 0, 380); main.Position = UDim2.new(0.5, 0, 0.5, 0)
main.AnchorPoint = Vector2.new(0.5, 0.5); main.BackgroundColor3 = T.Bg
main.BorderSizePixel = 0; main.ClipsDescendants = true
Instance.new("UICorner", main).CornerRadius = UDim.new(0, 12)
local _ms = Instance.new("UIStroke", main); _ms.Color = T.Acc; _ms.Thickness = 1.2; _ms.Transparency = 0.5

local side = Instance.new("Frame", main)
side.Size = UDim2.new(0, 116, 1, 0); side.BackgroundColor3 = T.Side; side.BorderSizePixel = 0
Instance.new("UICorner", side).CornerRadius = UDim.new(0, 12)

local logo = Instance.new("TextLabel", side)
logo.Text = "◆ V.37"; logo.Size = UDim2.new(1,0,0,34)
logo.BackgroundTransparency = 1; logo.TextColor3 = T.Acc
logo.Font = Enum.Font.GothamBold; logo.TextSize = 10

local close = Instance.new("TextButton", main)
close.Size = UDim2.new(0,20,0,20); close.Position = UDim2.new(1,-26,0,6)
close.BackgroundColor3 = T.Red; close.Text = "×"; close.TextColor3 = Color3.new(1,1,1)
close.Font = Enum.Font.GothamBold; close.TextSize = 14; close.BorderSizePixel = 0
close.AutoButtonColor = false
Instance.new("UICorner", close).CornerRadius = UDim.new(0,5)

local content = Instance.new("Frame", main)
content.Size = UDim2.new(1,-126,1,-42); content.Position = UDim2.new(0,122,0,34)
content.BackgroundTransparency = 1

local dragging, dragStart, startPos = false, nil, nil
main.InputBegan:Connect(function(i)
    if i.UserInputType == Enum.UserInputType.MouseButton1 or i.UserInputType == Enum.UserInputType.Touch then
        dragging = true; dragStart = i.Position; startPos = main.Position
    end
end)
UIS.InputChanged:Connect(function(i)
    if dragging and (i.UserInputType == Enum.UserInputType.MouseMovement or i.UserInputType == Enum.UserInputType.Touch) then
        local d = i.Position - dragStart
        main.Position = UDim2.new(startPos.X.Scale, startPos.X.Offset + d.X, startPos.Y.Scale, startPos.Y.Offset + d.Y)
    end
end)
UIS.InputEnded:Connect(function(i)
    if i.UserInputType == Enum.UserInputType.MouseButton1 or i.UserInputType == Enum.UserInputType.Touch then dragging = false end
end)

local resizeHandle = Instance.new("TextButton", main)
resizeHandle.Size = UDim2.new(0,12,0,12); resizeHandle.Position = UDim2.new(1,-16,1,-16)
resizeHandle.BackgroundColor3 = T.Acc; resizeHandle.Text = ""; resizeHandle.AutoButtonColor = false
Instance.new("UICorner", resizeHandle).CornerRadius = UDim.new(0,3)
local resizing, resizeStart, resizeOrig = false, nil, nil
resizeHandle.InputBegan:Connect(function(i)
    if i.UserInputType == Enum.UserInputType.MouseButton1 then
        resizing = true; resizeStart = i.Position; resizeOrig = main.AbsoluteSize
    end
end)
UIS.InputChanged:Connect(function(i)
    if resizing and i.UserInputType == Enum.UserInputType.MouseMovement then
        local d = i.Position - resizeStart
        main.Size = UDim2.new(0, math.max(420, resizeOrig.X + d.X), 0, math.max(340, resizeOrig.Y + d.Y))
    end
end)
UIS.InputEnded:Connect(function(i)
    if i.UserInputType == Enum.UserInputType.MouseButton1 then resizing = false end
end)

-- [6] PAGES + TABS
local Pages, Tabs = {}, {}
local function createPage(name)
    local p = Instance.new("ScrollingFrame", content)
    p.Size = UDim2.fromScale(1,1); p.BackgroundTransparency = 1; p.Visible = false
    p.ScrollBarThickness = 4; p.ScrollBarImageColor3 = T.Acc; p.ScrollBarImageTransparency = 0.3
    p.CanvasSize = UDim2.new(0,0,0,0); p.AutomaticCanvasSize = Enum.AutomaticSize.Y
    p.ScrollingDirection = Enum.ScrollingDirection.Y
    p.ElasticBehavior = Enum.ElasticBehavior.Never
    local layout = Instance.new("UIListLayout", p)
    layout.Padding = UDim.new(0, 3); layout.SortOrder = Enum.SortOrder.LayoutOrder
    local pad = Instance.new("UIPadding", p)
    pad.PaddingTop = UDim.new(0, 4); pad.PaddingBottom = UDim.new(0, 60)
    pad.PaddingLeft = UDim.new(0, 4); pad.PaddingRight = UDim.new(0, 4)
    Pages[name] = p
    return p
end

local indicator = Instance.new("Frame", side)
indicator.Size = UDim2.new(0,3,0,16); indicator.Position = UDim2.new(0,0,0,38)
indicator.BackgroundColor3 = T.Acc; indicator.BorderSizePixel = 0
Instance.new("UICorner", indicator).CornerRadius = UDim.new(0,2)

local function addTab(name, text, order)
    local b = Instance.new("TextButton", side)
    b.Size = UDim2.new(0.9,0,0,24); b.Position = UDim2.new(0.05,0,0, 34 + (order-1)*27)
    b.BackgroundTransparency = 1; b.Text = text; b.Font = Enum.Font.GothamBold
    b.TextColor3 = T.Sub; b.TextSize = 9; b.AutoButtonColor = false
    Tabs[name] = b
    b.MouseButton1Click:Connect(function()
        for _, pg in pairs(Pages) do pg.Visible = false end
        Pages[name].Visible = true
        for n, btn in pairs(Tabs) do
            TS:Create(btn, TweenInfo.new(0.15), {TextColor3 = (n == name) and T.Acc or T.Sub}):Play()
        end
        local ty = 34 + (order-1)*27 + 4
        TS:Create(indicator, TweenInfo.new(0.25, Enum.EasingStyle.Quint), {Position = UDim2.new(0,0,0,ty)}):Play()
    end)
end

-- [7] WIDGET HELPERS + FORWARD DECLARES
local FOVFRAME
local refreshAllESP, StartAim, StopAim, ToggleFly, ToggleTriggerBot
local restoreAllHitboxes, refreshAllHitboxes, applyHitboxToChar
local UpdateSpeed, ToggleSpeed, joyFrame
local flyStatus, speedStatus
local flyMode = "cframe"
local currentEmoteTrack = nil
local fastReloadConn = nil
local fireWeapon = nil
local EMOTE_IDS
local playEmote
local ToggleFlyCar
local flyCarState = {
    active=false, seat=nil, root=nil,
    bv=nil, gyro=nil,
    model=nil,
    savedAnchors={},
    savedMovers={},
    startedAt=0,
}
local flyCarMode = "anchor"

HB = false; Sz = 4
hitboxConns = {}; hitboxOriginal = {}
HB_IncludeNPCs = false; HB_ShowVisual = true; HB_DistComp = false
HB_KeepCanCollide = false

local AF = {
    Enabled = false, Prompts = true, Clicks = true, Touches = true, Collect = true,
    Radius = 25, Delay = 0.3, LastAction = 0, Count = 0,
}

local FB_SAVED = nil
local FB_EFFECTS = {}
local FB_Disabled = {}
local FB_DescendantConn = nil
local FB_EffectStates = {}
local FB_GlobalShadowsSaved = nil
local applyFullbright, applyFPSBoost

local function widgetBase(parent, h)
    local card = Instance.new("Frame", parent)
    card.Size = UDim2.new(1,0,0,h); card.BackgroundColor3 = T.Card
    card.BorderSizePixel = 0
    Instance.new("UICorner", card).CornerRadius = UDim.new(0, 7)
    Instance.new("UIStroke", card).Color = T.Line
    return card
end

local function addSection(parent, title, color, defaultOpen)
    color = color or T.Acc
    defaultOpen = defaultOpen ~= false
    local wrapper = Instance.new("Frame", parent)
    wrapper.Size = UDim2.new(1,0,0,0); wrapper.BackgroundTransparency = 1
    wrapper.AutomaticSize = Enum.AutomaticSize.Y
    local wl = Instance.new("UIListLayout", wrapper)
    wl.Padding = UDim.new(0,3); wl.SortOrder = Enum.SortOrder.LayoutOrder
    local header = Instance.new("TextButton", wrapper)
    header.Size = UDim2.new(1,0,0,24); header.BackgroundColor3 = T.Card
    header.BorderSizePixel = 0; header.Text = ""; header.AutoButtonColor = false
    Instance.new("UICorner", header).CornerRadius = UDim.new(0, 6)
    local hs = Instance.new("UIStroke", header)
    hs.Color = color; hs.Transparency = 0.4; hs.Thickness = 1
    local arrow = Instance.new("TextLabel", header)
    arrow.Size = UDim2.new(0,16,1,0); arrow.Position = UDim2.new(0,6,0,0)
    arrow.BackgroundTransparency = 1; arrow.Text = defaultOpen and "▼" or "▶"
    arrow.TextColor3 = color; arrow.Font = Enum.Font.GothamBold; arrow.TextSize = 9
    local lbl = Instance.new("TextLabel", header)
    lbl.Size = UDim2.new(1,-30,1,0); lbl.Position = UDim2.new(0,22,0,0)
    lbl.BackgroundTransparency = 1; lbl.Text = title
    lbl.TextColor3 = color; lbl.Font = Enum.Font.GothamBold; lbl.TextSize = 9
    lbl.TextXAlignment = Enum.TextXAlignment.Left
    local body = Instance.new("Frame", wrapper)
    body.Size = UDim2.new(1,0,0,0); body.BackgroundTransparency = 1
    body.AutomaticSize = Enum.AutomaticSize.Y; body.Visible = defaultOpen
    local bl = Instance.new("UIListLayout", body)
    bl.Padding = UDim.new(0,3); bl.SortOrder = Enum.SortOrder.LayoutOrder
    local open = defaultOpen
    header.MouseButton1Click:Connect(function()
        open = not open; body.Visible = open
        arrow.Text = open and "▼" or "▶"
    end)
    return body
end

local function addToggle(parent, title, sub, color, cb, initialState)
    color = color or T.Acc
    local card = widgetBase(parent, 44)
    local t = Instance.new("TextLabel", card)
    t.Size = UDim2.new(1,-70,0,13); t.Position = UDim2.new(0,9,0,7)
    t.BackgroundTransparency = 1; t.Text = title; t.TextColor3 = T.Text
    t.Font = Enum.Font.GothamBold; t.TextSize = 9; t.TextXAlignment = Enum.TextXAlignment.Left
    local s = Instance.new("TextLabel", card)
    s.Size = UDim2.new(1,-70,0,10); s.Position = UDim2.new(0,9,0,22)
    s.BackgroundTransparency = 1; s.Text = sub; s.TextColor3 = T.Sub
    s.Font = Enum.Font.Gotham; s.TextSize = 7; s.TextXAlignment = Enum.TextXAlignment.Left
    local pill = Instance.new("Frame", card)
    pill.Size = UDim2.new(0,36,0,18); pill.Position = UDim2.new(1,-46,0.5,-9)
    pill.BackgroundColor3 = T.Bg; pill.BorderSizePixel = 0
    Instance.new("UICorner", pill).CornerRadius = UDim.new(1,0)
    local ps = Instance.new("UIStroke", pill)
    ps.Color = color; ps.Transparency = 0.6; ps.Thickness = 1.1
    local knob = Instance.new("Frame", pill)
    knob.Size = UDim2.new(0,12,0,12); knob.Position = UDim2.new(0,3,0.5,-6)
    knob.BackgroundColor3 = T.Sub; knob.BorderSizePixel = 0
    Instance.new("UICorner", knob).CornerRadius = UDim.new(1,0)
    local btn = Instance.new("TextButton", pill)
    btn.Size = UDim2.fromScale(1,1); btn.BackgroundTransparency = 1; btn.Text = ""
    local active = initialState == true
    if active then
        knob.Position = UDim2.new(1,-15,0.5,-6); knob.BackgroundColor3 = color
        pill.BackgroundColor3 = color:Lerp(T.Bg, 0.78); ps.Transparency = 0
    end
    btn.MouseButton1Click:Connect(function()
        active = not active
        if active then
            TS:Create(knob, TweenInfo.new(0.2), {Position = UDim2.new(1,-15,0.5,-6), BackgroundColor3 = color}):Play()
            TS:Create(pill, TweenInfo.new(0.2), {BackgroundColor3 = color:Lerp(T.Bg, 0.78)}):Play()
            TS:Create(ps, TweenInfo.new(0.2), {Transparency = 0}):Play()
        else
            TS:Create(knob, TweenInfo.new(0.2), {Position = UDim2.new(0,3,0.5,-6), BackgroundColor3 = T.Sub}):Play()
            TS:Create(pill, TweenInfo.new(0.2), {BackgroundColor3 = T.Bg}):Play()
            TS:Create(ps, TweenInfo.new(0.2), {Transparency = 0.6}):Play()
        end
        if cb then cb(active) end
    end)
    return card
end

local function addSlider(parent, title, min, max, init, color, cb)
    color = color or T.Acc
    local card = widgetBase(parent, 44)
    local lbl = Instance.new("TextLabel", card)
    lbl.Size = UDim2.new(1,-20,0,12); lbl.Position = UDim2.new(0,9,0,4)
    lbl.BackgroundTransparency = 1
    lbl.Text = title..": "..string.format("%.2f", init)
    lbl.TextColor3 = color; lbl.Font = Enum.Font.GothamBold; lbl.TextSize = 8
    lbl.TextXAlignment = Enum.TextXAlignment.Left
    local bar = Instance.new("Frame", card)
    bar.Size = UDim2.new(1,-18,0,6); bar.Position = UDim2.new(0,9,0,27)
    bar.BackgroundColor3 = T.Bg; bar.BorderSizePixel = 0
    Instance.new("UICorner", bar).CornerRadius = UDim.new(1,0)
    Instance.new("UIStroke", bar).Color = T.Line
    local fill = Instance.new("Frame", bar)
    fill.Size = UDim2.new((init-min)/(max-min),0,1,0)
    fill.BackgroundColor3 = color; fill.BorderSizePixel = 0
    Instance.new("UICorner", fill).CornerRadius = UDim.new(1,0)
    local knob = Instance.new("Frame", bar)
    knob.Size = UDim2.new(0,14,0,14); knob.Position = UDim2.new((init-min)/(max-min),-7,0.5,-7)
    knob.BackgroundColor3 = color; knob.BorderSizePixel = 0
    Instance.new("UICorner", knob).CornerRadius = UDim.new(1,0)
    Instance.new("UIStroke", knob).Color = Color3.new(1,1,1)
    local btn = Instance.new("TextButton", bar)
    btn.Size = UDim2.fromScale(1,1); btn.BackgroundTransparency = 1; btn.Text = ""
    local drag = false
    local function update(i)
        local p = math.clamp((i.Position.X - bar.AbsolutePosition.X) / bar.AbsoluteSize.X, 0, 1)
        fill.Size = UDim2.new(p,0,1,0); knob.Position = UDim2.new(p,-7,0.5,-7)
        local v = min + p * (max - min)
        lbl.Text = title..": "..string.format("%.2f", v)
        if cb then cb(v) end
    end
    btn.InputBegan:Connect(function(i)
        if i.UserInputType.Name:find("Mouse") or i.UserInputType == Enum.UserInputType.Touch then
            drag = true; update(i)
        end
    end)
    btn.InputEnded:Connect(function(i)
        if i.UserInputType.Name:find("Mouse") or i.UserInputType == Enum.UserInputType.Touch then drag = false end
    end)
    UIS.InputChanged:Connect(function(i) if drag then update(i) end end)
    return card
end

local function addButton(parent, text, color, cb)
    color = color or T.Acc
    local b = Instance.new("TextButton", parent)
    b.Size = UDim2.new(1,0,0,30); b.BackgroundColor3 = T.Card
    b.Text = text; b.TextColor3 = color; b.Font = Enum.Font.GothamBold
    b.TextSize = 9; b.AutoButtonColor = false
    Instance.new("UICorner", b).CornerRadius = UDim.new(0, 7)
    Instance.new("UIStroke", b).Color = color
    b.MouseEnter:Connect(function()
        TS:Create(b, TweenInfo.new(0.15), {BackgroundColor3 = color:Lerp(T.Card, 0.85)}):Play()
    end)
    b.MouseLeave:Connect(function()
        TS:Create(b, TweenInfo.new(0.15), {BackgroundColor3 = T.Card}):Play()
    end)
    b.MouseButton1Click:Connect(function() if cb then cb() end end)
    return b
end

local function addDropdown(parent, title, options, initial, color, cb)
    color = color or T.Acc
    local card = widgetBase(parent, 40)
    card.ClipsDescendants = true
    local t = Instance.new("TextLabel", card)
    t.Size = UDim2.new(1,-100,0,12); t.Position = UDim2.new(0,9,0,7)
    t.BackgroundTransparency = 1; t.Text = title; t.TextColor3 = T.Text
    t.Font = Enum.Font.GothamBold; t.TextSize = 9; t.TextXAlignment = Enum.TextXAlignment.Left
    local cur = Instance.new("TextButton", card)
    cur.Size = UDim2.new(0,80,0,22); cur.Position = UDim2.new(1,-88,0,5)
    cur.BackgroundColor3 = T.Bg; cur.Text = initial; cur.TextColor3 = color
    cur.Font = Enum.Font.GothamBold; cur.TextSize = 8; cur.AutoButtonColor = false
    Instance.new("UICorner", cur).CornerRadius = UDim.new(0,5)
    Instance.new("UIStroke", cur).Color = color
    local list = Instance.new("Frame", card)
    list.Size = UDim2.new(1,-12,0,0); list.Position = UDim2.new(0,6,0,31)
    list.BackgroundTransparency = 1
    local ll = Instance.new("UIListLayout", list); ll.Padding = UDim.new(0,2)
    local baseH = 40; local open = false
    for _, opt in ipairs(options) do
        local ob = Instance.new("TextButton", list)
        ob.Size = UDim2.new(1,0,0,20); ob.BackgroundColor3 = T.Bg
        ob.Text = opt; ob.TextColor3 = T.Sub; ob.Font = Enum.Font.Gotham
        ob.TextSize = 8; ob.AutoButtonColor = false; ob.BorderSizePixel = 0
        Instance.new("UICorner", ob).CornerRadius = UDim.new(0,4)
        ob.MouseButton1Click:Connect(function()
            cur.Text = opt; open = false
            card.Size = UDim2.new(1,0,0, baseH)
            list.Size = UDim2.new(1,-12,0, 0)
            if cb then cb(opt) end
        end)
    end
    cur.MouseButton1Click:Connect(function()
        open = not open
        if open then
            list.Size = UDim2.new(1,-12,0, #options*22)
            card.Size = UDim2.new(1,0,0, baseH + #options*22 + 4)
        else
            list.Size = UDim2.new(1,-12,0, 0)
            card.Size = UDim2.new(1,0,0, baseH)
        end
    end)
    return card
end

local function addKeybind(parent, title, initial, color, cb)
    color = color or T.Acc
    local card = widgetBase(parent, 36)
    local t = Instance.new("TextLabel", card)
    t.Size = UDim2.new(1,-100,1,0); t.Position = UDim2.new(0,9,0,0)
    t.BackgroundTransparency = 1; t.Text = title; t.TextColor3 = T.Text
    t.Font = Enum.Font.GothamBold; t.TextSize = 9; t.TextXAlignment = Enum.TextXAlignment.Left
    local btn = Instance.new("TextButton", card)
    btn.Size = UDim2.new(0,80,0,22); btn.Position = UDim2.new(1,-88,0.5,-11)
    btn.BackgroundColor3 = T.Bg; btn.Text = initial.Name; btn.TextColor3 = color
    btn.Font = Enum.Font.GothamBold; btn.TextSize = 8; btn.AutoButtonColor = false
    Instance.new("UICorner", btn).CornerRadius = UDim.new(0,5)
    Instance.new("UIStroke", btn).Color = color
    local listening, key, conn = false, initial, nil
    btn.MouseButton1Click:Connect(function()
        if listening then return end
        listening = true; btn.Text = "..."; btn.TextColor3 = T.Gold
        conn = UIS.InputBegan:Connect(function(i, gp)
            if gp then return end
            if i.UserInputType == Enum.UserInputType.Keyboard then
                if i.KeyCode == Enum.KeyCode.Escape then
                    listening = false; btn.Text = key.Name; btn.TextColor3 = color
                    if conn then conn:Disconnect() end; return
                end
                key = i.KeyCode; btn.Text = i.KeyCode.Name; btn.TextColor3 = color
                listening = false
                if conn then conn:Disconnect() end
                if cb then cb(key) end
            end
        end)
    end)
    return card
end

-- [7.5] JOYSTICK
local joyGui = Instance.new("ScreenGui", PG)
joyGui.ResetOnSpawn = false; joyGui.DisplayOrder = 997; joyGui.IgnoreGuiInset = true
joyFrame = Instance.new("Frame", joyGui)
joyFrame.Size = UDim2.new(0, 120, 0, 120)
joyFrame.Position = UDim2.new(0, 25, 1, -150)
joyFrame.BackgroundColor3 = T.Card; joyFrame.BackgroundTransparency = 0.35
joyFrame.BorderSizePixel = 0; joyFrame.Visible = false
Instance.new("UICorner", joyFrame).CornerRadius = UDim.new(1, 0)
local jfs = Instance.new("UIStroke", joyFrame)
jfs.Color = T.Acc; jfs.Thickness = 2; jfs.Transparency = 0.3

local joyKnob = Instance.new("Frame", joyFrame)
joyKnob.Size = UDim2.new(0, 50, 0, 50)
joyKnob.Position = UDim2.new(0.5, -25, 0.5, -25)
joyKnob.BackgroundColor3 = T.Acc; joyKnob.BackgroundTransparency = 0.15
joyKnob.BorderSizePixel = 0
Instance.new("UICorner", joyKnob).CornerRadius = UDim.new(1, 0)

local joyVec = Vector2.zero
local joyDragging = false
local joyCenter = Vector2.zero
local joyMaxRadius = 36

local function joySetKnob(dx, dy)
    joyKnob.Position = UDim2.new(0.5, -25 + dx, 0.5, -25 + dy)
end
joyFrame.InputBegan:Connect(function(i)
    if i.UserInputType == Enum.UserInputType.Touch or i.UserInputType == Enum.UserInputType.MouseButton1 then
        joyDragging = true
        joyCenter = joyFrame.AbsolutePosition + (joyFrame.AbsoluteSize / 2)
    end
end)
UIS.InputEnded:Connect(function(i)
    if joyDragging and (i.UserInputType == Enum.UserInputType.Touch or i.UserInputType == Enum.UserInputType.MouseButton1) then
        joyDragging = false; joyVec = Vector2.zero; joySetKnob(0, 0)
    end
end)
UIS.InputChanged:Connect(function(i)
    if not joyDragging then return end
    if i.UserInputType ~= Enum.UserInputType.Touch and i.UserInputType ~= Enum.UserInputType.MouseMovement then return end
    local pos = Vector2.new(i.Position.X, i.Position.Y)
    local delta = pos - joyCenter
    if delta.Magnitude > joyMaxRadius then delta = delta.Unit * joyMaxRadius end
    joyVec = delta / joyMaxRadius
    joySetKnob(delta.X, delta.Y)
end)

-- [8] PAGES
local visuals = createPage("visuals")
local combat = createPage("combat")
local hitboxPage = createPage("hitbox")
local weapons = createPage("weapons")
local movement = createPage("movement")
local teleport = createPage("teleport")
local misc = createPage("misc")
local emotesPage = createPage("emotes")
visuals.Visible = true
addTab("visuals", "🌲 VISUALES", 1)
addTab("combat", "⚔️ COMBATE", 2)
addTab("hitbox", "⬛ HITBOX", 3)
addTab("weapons", "🔫 ARMAS", 4)
addTab("movement", "🏃 MOVIMIENTO", 5)
addTab("teleport", "🌐 TELEPORT", 6)
addTab("misc", "⚙️ MISC", 7)
addTab("emotes", "🎭 EMOTES", 8)
Tabs.visuals.TextColor3 = T.Acc

-- [9] VISUALS
local vSec = addSection(visuals, "▸ ESP", T.Acc, true)
addToggle(vSec, "ESP AVANZADO", "Sistema completo", T.Acc, function(v) CFG.ESP = v; refreshAllESP() end)
addToggle(vSec, "CAJA 3D", "Contorno", T.Acc, function(v) CFG.ESPBox = v; refreshAllESP() end)
addToggle(vSec, "NOMBRE", "Nombre", T.Acc, function(v) CFG.ESPName = v; refreshAllESP() end)
addToggle(vSec, "VIDA", "Barra", T.Acc, function(v) CFG.ESPHealth = v; refreshAllESP() end)
addToggle(vSec, "DISTANCIA", "Metros", T.Acc, function(v) CFG.ESPDist = v; refreshAllESP() end)
addToggle(vSec, "CHAMS", "Highlight", T.Acc, function(v) CFG.ESPChams = v; refreshAllESP() end)
addSlider(vSec, "DIST. MÁX", 50, 1500, CFG.ESPMaxDist, T.Acc, function(v) CFG.ESPMaxDist = v; refreshAllESP() end)

applyFullbright = function(on)
    if on then
        if not FB_SAVED then
            FB_SAVED = {
                Brightness = LG.Brightness, FogEnd = LG.FogEnd, FogStart = LG.FogStart,
                FogColor = LG.FogColor, Ambient = LG.Ambient, OutdoorAmbient = LG.OutdoorAmbient,
                ClockTime = LG.ClockTime, GeographicLatitude = LG.GeographicLatitude,
                ColorShift_Top = LG.ColorShift_Top, ColorShift_Bottom = LG.ColorShift_Bottom,
                GlobalShadows = LG.GlobalShadows, EnvironmentDiffuseScale = LG.EnvironmentDiffuseScale,
                EnvironmentSpecularScale = LG.EnvironmentSpecularScale,
                ExposureCompensation = LG.ExposureCompensation,
            }
        end
        pcall(function()
            LG.Brightness = 3; LG.FogEnd = 1e6; LG.FogStart = 1e6
            LG.FogColor = Color3.fromRGB(255,255,255)
            LG.Ambient = Color3.fromRGB(255,255,255)
            LG.OutdoorAmbient = Color3.fromRGB(255,255,255)
            LG.ClockTime = 14; LG.GeographicLatitude = 0
            LG.ColorShift_Top = Color3.fromRGB(0,0,0); LG.ColorShift_Bottom = Color3.fromRGB(0,0,0)
            LG.GlobalShadows = false; LG.EnvironmentDiffuseScale = 0
            LG.EnvironmentSpecularScale = 0; LG.ExposureCompensation = 0
        end)
        for _, obj in ipairs(LG:GetChildren()) do
            if obj:IsA("BlurEffect") then
                if not FB_EFFECTS[obj] then FB_EFFECTS[obj] = {type="blur", size=obj.Size} end
                pcall(function() obj.Size = 0 end)
            elseif obj:IsA("ColorCorrectionEffect") then
                if not FB_EFFECTS[obj] then
                    FB_EFFECTS[obj] = {type="cc", brightness=obj.Brightness, contrast=obj.Contrast,
                        saturation=obj.Saturation, tint=obj.TintColor}
                end
                pcall(function()
                    obj.Brightness = 0; obj.Contrast = 0; obj.Saturation = 0
                    obj.TintColor = Color3.fromRGB(255,255,255)
                end)
            elseif obj:IsA("Atmosphere") then
                if not FB_EFFECTS[obj] then
                    FB_EFFECTS[obj] = {type="atmo", density=obj.Density, haze=obj.Haze, glare=obj.Glare}
                end
                pcall(function() obj.Density = 0; obj.Haze = 0; obj.Glare = 0 end)
            end
        end
    else
        if FB_SAVED then
            pcall(function()
                LG.Brightness = FB_SAVED.Brightness; LG.FogEnd = FB_SAVED.FogEnd
                LG.FogStart = FB_SAVED.FogStart; LG.FogColor = FB_SAVED.FogColor
                LG.Ambient = FB_SAVED.Ambient; LG.OutdoorAmbient = FB_SAVED.OutdoorAmbient
                LG.ClockTime = FB_SAVED.ClockTime; LG.GeographicLatitude = FB_SAVED.GeographicLatitude
                LG.ColorShift_Top = FB_SAVED.ColorShift_Top; LG.ColorShift_Bottom = FB_SAVED.ColorShift_Bottom
                LG.GlobalShadows = FB_SAVED.GlobalShadows
                LG.EnvironmentDiffuseScale = FB_SAVED.EnvironmentDiffuseScale
                LG.EnvironmentSpecularScale = FB_SAVED.EnvironmentSpecularScale
                LG.ExposureCompensation = FB_SAVED.ExposureCompensation
            end)
            FB_SAVED = nil
        end
        for obj, state in pairs(FB_EFFECTS) do
            if obj and obj.Parent then
                pcall(function()
                    if state.type == "blur" then obj.Size = state.size
                    elseif state.type == "cc" then
                        obj.Brightness = state.brightness; obj.Contrast = state.contrast
                        obj.Saturation = state.saturation; obj.TintColor = state.tint
                    elseif state.type == "atmo" then
                        obj.Density = state.density; obj.Haze = state.haze; obj.Glare = state.glare
                    end
                end)
            end
        end
        FB_EFFECTS = {}
    end
end

local function fbDisableObject(obj)
    if not obj or not obj.Parent or FB_Disabled[obj] ~= nil then return end
    pcall(function()
        if obj:IsA("ParticleEmitter") or obj:IsA("Smoke") or obj:IsA("Fire")
            or obj:IsA("Sparkles") or obj:IsA("Beam") or obj:IsA("Trail") then
            FB_Disabled[obj] = { type = "enabled", val = obj.Enabled }
            obj.Enabled = false
        elseif obj:IsA("Decal") or obj:IsA("Texture") then
            FB_Disabled[obj] = { type = "trans", val = obj.Transparency }
            obj.Transparency = 1
        elseif obj:IsA("PointLight") or obj:IsA("SpotLight") or obj:IsA("SurfaceLight") then
            FB_Disabled[obj] = { type = "enabled", val = obj.Enabled }
            obj.Enabled = false
        end
    end)
end

applyFPSBoost = function(on)
    if on then
        if FB_GlobalShadowsSaved == nil then FB_GlobalShadowsSaved = LG.GlobalShadows end
        for _, o in ipairs(WS:GetDescendants()) do fbDisableObject(o) end
        for _, obj in ipairs(LG:GetChildren()) do
            if obj:IsA("BloomEffect") or obj:IsA("BlurEffect") or obj:IsA("SunRaysEffect")
                or obj:IsA("DepthOfFieldEffect") or obj:IsA("ColorCorrectionEffect") then
                if FB_EffectStates[obj] == nil then FB_EffectStates[obj] = obj.Enabled end
                pcall(function() obj.Enabled = false end)
            end
        end
        LG.GlobalShadows = false
        if not FB_DescendantConn then
            FB_DescendantConn = WS.DescendantAdded:Connect(function(obj)
                if CFG.FPSBoost then task.defer(function() fbDisableObject(obj) end) end
            end)
        end
    else
        for obj, state in pairs(FB_Disabled) do
            if obj and obj.Parent then
                pcall(function()
                    if state.type == "enabled" then obj.Enabled = state.val
                    elseif state.type == "trans" then obj.Transparency = state.val
                    end
                end)
            end
        end
        FB_Disabled = {}
        for obj, state in pairs(FB_EffectStates) do
            if obj and obj.Parent then pcall(function() obj.Enabled = state end) end
        end
        FB_EffectStates = {}
        if FB_GlobalShadowsSaved ~= nil then
            pcall(function() LG.GlobalShadows = FB_GlobalShadowsSaved end)
            FB_GlobalShadowsSaved = nil
        end
        if FB_DescendantConn then
            pcall(function() FB_DescendantConn:Disconnect() end)
            FB_DescendantConn = nil
        end
    end
end

local envSec = addSection(visuals, "▸ ENTORNO", T.Acc, true)
addToggle(envSec, "FULLBRIGHT", "Ilumina todo el mapa", T.Acc, function(v)
    CFG.Fullbright = v
    applyFullbright(v)
    Notify("Fullbright", v and "Activado" or "Desactivado", v and T.Green or T.Gold)
end)
addToggle(envSec, "FPS BOOST", "Quita partículas + efectos", T.Acc, function(v)
    CFG.FPSBoost = v
    applyFPSBoost(v)
    local count = 0
    for _ in pairs(FB_Disabled) do count = count + 1 end
    if v then Notify("FPS Boost", "Activado · "..count.." objetos", T.Green)
    else Notify("FPS Boost", "Desactivado", T.Gold) end
end)
addToggle(envSec, "INVISIBLE LOCAL", "Solo lo ves tú", T.Acc, function(v)
    CFG.Invisible = v
    local c = LP.Character
    if c then
        for _, p in ipairs(c:GetDescendants()) do
            if p:IsA("BasePart") then pcall(function() p.LocalTransparencyModifier = v and 1 or 0 end) end
        end
    end
end)

-- [10] COMBAT
local aimSec = addSection(combat, "▸ AIMBOT V4 (CAM-SWITCH)", T.Red, true)
addToggle(aimSec, "AIMBOT PHOENIX", "Lock-on + switch fluido", T.Red, function(v)
    CFG.Aimbot = v
    if v then
        if CFG.AimAlwaysOn then StartAim() end
        if CFG.AimFOVVis and FOVFRAME then FOVFRAME.Visible = true end
    else
        StopAim()
        if FOVFRAME then FOVFRAME.Visible = false end
    end
end)
addToggle(aimSec, "  └ SIEMPRE ACTIVO", "Sin tecla (default)", T.Red, function(v)
    CFG.AimAlwaysOn = v
    if CFG.Aimbot then
        if v then StartAim()
        elseif CFG.AimHold then StopAim() end
    end
end, CFG.AimAlwaysOn)
addKeybind(aimSec, "  └ BIND (manual)", CFG.AimKey, T.Red, function(k) CFG.AimKey = k end)
addDropdown(aimSec, "PARTE", {"Head","Torso","Random"}, CFG.AimTarget, T.Red, function(v) CFG.AimTarget = v end)
addSlider(aimSec, "FOV", 30, 400, CFG.AimFOV, T.Red, function(v)
    CFG.AimFOV = v
    if FOVFRAME then
        FOVFRAME.Size = UDim2.new(0, v*2, 0, v*2)
        FOVFRAME.Position = UDim2.new(0.5, -v, 0.5, -v)
    end
end)
addSlider(aimSec, "SMOOTH", 0, 1, CFG.AimSmooth, T.Red, function(v) CFG.AimSmooth = v end)
addSlider(aimSec, "DIST. MÁX", 50, 1500, CFG.AimMaxDist, T.Red, function(v) CFG.AimMaxDist = v end)

local aimAdv = addSection(combat, "▸ AVANZADO", T.Red, false)
addDropdown(aimAdv, "PRIORIDAD", {"Crosshair","Distance","Lowest HP"}, CFG.AimPriority, T.Red, function(v) CFG.AimPriority = v end)
addToggle(aimAdv, "PREDICCIÓN", "Ping + balística", T.Red, function(v) CFG.AimPredict = v end, true)
addToggle(aimAdv, "WALLCHECK", "Ignora tras paredes", T.Red, function(v) CFG.AimWall = v end)
addToggle(aimAdv, "TEAM CHECK", "Ignora aliados", T.Red, function(v) CFG.AimTeam = v end)
addToggle(aimAdv, "CÍRCULO FOV", "Dibuja FOV", T.Red, function(v)
    CFG.AimFOVVis = v
    if FOVFRAME then FOVFRAME.Visible = v and CFG.Aimbot end
end)

-- [11] HITBOX V13
local hbMain = addSection(hitboxPage, "▸ HITBOX EXPANDER", T.Red, true)
addToggle(hbMain, "ACTIVAR HITBOX", "HRP + body parts", T.Red, function(v)
    HB = v
    if v then refreshAllHitboxes(); Notify("Hitbox", "Activado", T.Red)
    else restoreAllHitboxes(); Notify("Hitbox", "Desactivado", T.Gold) end
end)
addSlider(hbMain, "TAMAÑO", 2, 15, Sz, T.Red, function(v) Sz = math.floor(v) end)
addToggle(hbMain, "MOSTRAR VISUAL", "Neón rojo", T.Red, function(v) HB_ShowVisual = v end, true)
addToggle(hbMain, "APLICA A TODOS", "No solo enemigos", T.Red, function(v)
    CFG.HitboxApplyToAll = v; if HB then refreshAllHitboxes() end
end, true)
addToggle(hbMain, "INCLUIR NPCs", "También NPCs", T.Blue, function(v)
    HB_IncludeNPCs = v; if HB then refreshAllHitboxes() end
end)
addToggle(hbMain, "COMPENSAR DISTANCIA", "Reduce cerca", T.Gold, function(v) HB_DistComp = v end)
addToggle(hbMain, "MANTENER CANCOLLIDE", "Si el juego usa Touched", T.Gold, function(v)
    HB_KeepCanCollide = v
end)

local hbTools = addSection(hitboxPage, "▸ HERRAMIENTAS", T.Red, true)
addButton(hbTools, "🔍 VERIFICAR (F9)", T.Blue, function()
    if not HB then Notify("Hitbox", "Activa expander", T.Gold); return end
    if _G.HitboxDebug then
        local info = _G.HitboxDebug(); print(info); Notify("Hitbox", info, T.Blue)
    end
end)
addButton(hbTools, "🧪 DIAGNÓSTICO POR JUGADOR", T.Blue, function()
    print("══════ HITBOX DIAGNOSTIC ══════")
    for _, pl in ipairs(P:GetPlayers()) do
        if pl ~= LP and pl.Character then
            local char = pl.Character
            local parts = {}
            for _, p in ipairs(char:GetDescendants()) do
                if p:IsA("BasePart") and not p:FindFirstAncestorOfClass("Tool") then
                    local anc = p:FindFirstAncestorOfClass("Accessory") and " [ACC]" or ""
                    local inData = hitboxOriginal[char] and hitboxOriginal[char].parts[p]
                    table.insert(parts, string.format("  %s%s Size=%.1f orig=%.1f",
                        p.Name, anc, p.Size.X,
                        inData and inData.size.X or -1))
                end
            end
            print(pl.Name, "—", #parts, "parts:")
            print(table.concat(parts, "\n"))
        end
    end
    Notify("Hitbox", "Diagnóstico en consola (F9)", T.Blue)
end)
addButton(hbTools, "⚠ RESET HITBOXES", T.Red, function()
    restoreAllHitboxes(); HB = false; Notify("Hitbox", "Restaurado", T.Gold)
end)

-- [12] WEAPONS
local wSec = addSection(weapons, "▸ MODIFICADORES", T.Gold, true)
addToggle(wSec, "TRIGGER BOT", "Dispara al apuntar (manual)", T.Gold, function(v)
    CFG.TriggerBot = v; ToggleTriggerBot(v)
end)
addSlider(wSec, "TRIGGER DELAY", 0.01, 0.3, CFG.TriggerDelay, T.Gold, function(v) CFG.TriggerDelay = v end)
addToggle(wSec, "AUTO-FIRE", "Semi→auto", T.Gold, function(v) CFG.AutoFire = v end)
addSlider(wSec, "AUTO-FIRE DELAY", 0.03, 0.5, CFG.AutoFireDelay, T.Gold, function(v) CFG.AutoFireDelay = v end)
addToggle(wSec, "NO RECOIL", "Cancela retroceso", T.Gold, function(v) CFG.NoRecoil = v end)

local wAdv = addSection(weapons, "▸ AVANZADO", T.Gold, false)
addToggle(wAdv, "AUTO-RELOAD", "Recarga auto", T.Gold, function(v) CFG.AutoReload = v end)
addToggle(wAdv, "FAST RELOAD", "AnimationPlayed (real)", T.Gold, function(v)
    CFG.FastReload = v
    if v and setupFastReload then pcall(setupFastReload)
    elseif fastReloadConn then pcall(function() fastReloadConn:Disconnect() end); fastReloadConn = nil end
end)
addSlider(wAdv, "RELOAD MULT", 1.0, 3.0, CFG.FastReloadMult, T.Gold, function(v) CFG.FastReloadMult = v end)
addToggle(wAdv, "ANTI-AFK ARMA", "Mantiene tool", T.Gold, function(v) CFG.AntiAFKWeapon = v end)

local wsAuto = addSection(weapons, "▸ AUTO-SHOOT", T.Red, true)
addToggle(wsAuto, "AUTO-SHOOT", "Dispara cuando aimbot tiene target", T.Red, function(v)
    CFG.AutoShootWithAim = v
    CFG.AutoShootCount = 0
    if v then Notify("Auto-Shoot", "Activado · VIM + Activate", T.Red)
    else Notify("Auto-Shoot", "Desactivado", T.Gold) end
end)
addSlider(wsAuto, "SHOOT DELAY", 0.02, 0.5, CFG.AutoShootDelay, T.Red, function(v)
    CFG.AutoShootDelay = v
end)

-- [12.7] FLY CAR V4
local function getVehicleSeat()
    local char = LP.Character
    if not char then return nil end
    local hum = char:FindFirstChildOfClass("Humanoid")
    return hum and hum.SeatPart or nil
end

local function collectVehicleParts(seat)
    local seen, parts = {}, {}
    local function add(p)
        if p and p:IsA("BasePart") and not seen[p] then
            seen[p] = true
            table.insert(parts, p)
        end
    end

    add(seat)
    if seat.AssemblyRootPart then add(seat.AssemblyRootPart) end

    local ok, conn = pcall(function() return seat:GetConnectedParts(true) end)
    if ok and conn then
        for _, p in ipairs(conn) do add(p) end
    end

    local m = seat:FindFirstAncestorOfClass("Model")
    local depth = 0
    while m and depth < 3 do
        for _, d in ipairs(m:GetDescendants()) do
            if d:IsA("BasePart") then add(d) end
            if #parts > 400 then break end
        end
        m = m:FindFirstAncestorOfClass("Model")
        depth = depth + 1
    end

    return parts
end

local function restoreAnchors()
    for part, state in pairs(flyCarState.savedAnchors) do
        if part and part.Parent then
            pcall(function() part.Anchored = state end)
        end
    end
    flyCarState.savedAnchors = {}
end

local function restoreMovers()
    for mover, enabled in pairs(flyCarState.savedMovers) do
        if mover and mover.Parent then
            pcall(function() mover.Enabled = enabled end)
        end
    end
    flyCarState.savedMovers = {}
end

local function cleanupFlyCar()
    if flyCarState.bv   then pcall(function() flyCarState.bv:Destroy()   end); flyCarState.bv   = nil end
    if flyCarState.gyro then pcall(function() flyCarState.gyro:Destroy() end); flyCarState.gyro = nil end
    restoreAnchors()
    restoreMovers()
    if flyCarState.root and flyCarState.root.Parent then
        pcall(function() flyCarState.root:SetNetworkOwnershipAuto() end)
    end
    flyCarState.active = false
    flyCarState.seat   = nil
    flyCarState.root   = nil
    flyCarState.model  = nil
    flyCarState.startedAt = 0
end

ToggleFlyCar = function(on)
    cleanupFlyCar()
    if not on then return end

    if CFG.Fly then
        CFG.Fly = false
        ToggleFly(false)
        joyFrame.Visible = false
    end

    local seat = getVehicleSeat()
    if not seat then
        Notify("Fly Car", "Sube a un vehículo primero", T.Red)
        CFG.FlyCar = false
        return
    end

    local char = LP.Character
    local hum = char and char:FindFirstChildOfClass("Humanoid")
    if not hum then
        Notify("Fly Car", "Sin humanoid", T.Red)
        CFG.FlyCar = false
        return
    end

    local root = seat
    pcall(function()
        if seat.AssemblyRootPart then root = seat.AssemblyRootPart end
    end)

    flyCarState.seat = seat
    flyCarState.root = root
    flyCarState.active = true
    flyCarState.startedAt = os.clock()

    if flyCarMode == "anchor" then
        local parts = collectVehicleParts(seat)
        flyCarState.model = seat:FindFirstAncestorOfClass("Model")

        local anchored = 0
        for _, p in ipairs(parts) do
            if flyCarState.savedAnchors[p] == nil then
                flyCarState.savedAnchors[p] = p.Anchored
            end
            if not p.Anchored then
                pcall(function() p.Anchored = true end)
                anchored = anchored + 1
            end
        end

        Notify("Fly Car", "Anchor · "..anchored.."/"..#parts.." parts", T.Green)
        print("[FlyCar] Parts:", #parts, "Anchored:", anchored)

    else
        pcall(function() root:SetNetworkOwner(LP) end)
        task.wait(0.05)
        pcall(function() root:SetNetworkOwner(LP) end)

        for _, d in ipairs(root:GetDescendants()) do
            if d:IsA("BodyMover") or d:IsA("AlignPosition") or d:IsA("AlignOrientation")
                or d:IsA("LinearVelocity") or d:IsA("AngularVelocity") then
                pcall(function()
                    flyCarState.savedMovers[d] = d.Enabled
                    d.Enabled = false
                end)
            end
        end

        flyCarState.bv = Instance.new("BodyVelocity")
        flyCarState.bv.MaxForce = Vector3.new(1e6, 1e6, 1e6)
        flyCarState.bv.Velocity = Vector3.zero
        flyCarState.bv.P        = 12500
        flyCarState.bv.Parent   = root

        flyCarState.gyro = Instance.new("BodyGyro")
        flyCarState.gyro.MaxTorque = Vector3.new(1e6, 1e6, 1e6)
        flyCarState.gyro.P = 10000
        flyCarState.gyro.D = 500
        flyCarState.gyro.CFrame = root.CFrame
        flyCarState.gyro.Parent = root

        Notify("Fly Car", "Physics (BV) · activo", T.Green)
    end
end

task.spawn(function()
    while task.wait(0.4) do
        if CFG.FlyCar and not flyCarState.active then
            if getVehicleSeat() then ToggleFlyCar(true) end
        end
    end
end)

RS.RenderStepped:Connect(function(dt)
    if not flyCarState.active then return end
    local seat, root = flyCarState.seat, flyCarState.root
    if not seat or not seat.Parent or not root or not root.Parent
        or not root:IsDescendantOf(WS) then
        cleanupFlyCar(); CFG.FlyCar = false; return
    end

    local char = LP.Character
    local hum = char and char:FindFirstChildOfClass("Humanoid")
    if not hum then cleanupFlyCar(); CFG.FlyCar = false; return end

    if os.clock() - flyCarState.startedAt > 0.5 and hum.SeatPart ~= seat then
        cleanupFlyCar(); CFG.FlyCar = false; return
    end

    local cam = WS.CurrentCamera
    if not cam then return end

    local v = Vector3.zero
    if UIS:IsKeyDown(Enum.KeyCode.W) then v += cam.CFrame.LookVector end
    if UIS:IsKeyDown(Enum.KeyCode.S) then v -= cam.CFrame.LookVector end
    if UIS:IsKeyDown(Enum.KeyCode.A) then v -= cam.CFrame.RightVector end
    if UIS:IsKeyDown(Enum.KeyCode.D) then v += cam.CFrame.RightVector end
    if UIS:IsKeyDown(Enum.KeyCode.Space) then v += Vector3.yAxis end
    if UIS:IsKeyDown(Enum.KeyCode.LeftControl) then v -= Vector3.yAxis end
    if joyVec.Magnitude > 0.05 then
        v += cam.CFrame.LookVector * (-joyVec.Y)
        v += cam.CFrame.RightVector * joyVec.X
    end

    if flyCarMode == "anchor" then
        for part in pairs(flyCarState.savedAnchors) do
            if part and part.Parent and not part.Anchored then
                pcall(function() part.Anchored = true end)
            end
        end

        if v.Magnitude > 0.01 then
            local moveDelta = v.Unit * CFG.FlyCarSpeed * dt
            for part in pairs(flyCarState.savedAnchors) do
                if part and part.Parent then
                    pcall(function() part.CFrame = part.CFrame + moveDelta end)
                end
            end
            local hrp = char:FindFirstChild("HumanoidRootPart")
            if hrp then
                pcall(function() hrp.CFrame = hrp.CFrame + moveDelta end)
            end
        end
    else
        if flyCarState.bv then
            flyCarState.bv.Velocity = v.Magnitude > 0 and (v.Unit * CFG.FlyCarSpeed) or Vector3.zero
        end
        if flyCarState.gyro then
            flyCarState.gyro.CFrame = cam.CFrame
        end
    end
end)

-- [13] MOVEMENT
local mvSec = addSection(movement, "▸ VUELO", T.Acc, true)
addToggle(mvSec, "FLY", "CFrame Stealth (anti-rubber-band)", T.Acc, function(v)
    CFG.Fly = v; ToggleFly(v); joyFrame.Visible = v
    if v and CFG.FlyCar then
        CFG.FlyCar = false; ToggleFlyCar(false)
    end
end)
addSlider(mvSec, "FLY SPEED", 20, 200, CFG.FlySpeed, T.Acc, function(v) CFG.FlySpeed = v end)
addDropdown(mvSec, "MODO FLY", {"CFrame (default)","Physics"}, "CFrame (default)", T.Acc, function(v)
    flyMode = (v == "Physics") and "physics" or "cframe"
    if CFG.Fly then ToggleFly(true) end
end)
addToggle(mvSec, "STEALTH (anti-rubber-band)", "Limita paso al server", T.Green, function(v)
    CFG.FlyStealth = v
    if CFG.Fly then ToggleFly(true) end
end, true)
addSlider(mvSec, "STEP MAX", 0.3, 2.0, CFG.FlyStealthStep, T.Green, function(v)
    CFG.FlyStealthStep = v
    if CFG.Fly then ToggleFly(true) end
end)

local flyStatusCard = widgetBase(mvSec, 20)
flyStatus = Instance.new("TextLabel", flyStatusCard)
flyStatus.Size = UDim2.fromScale(1,1); flyStatus.BackgroundTransparency = 1
flyStatus.Text = "Modo: standby"; flyStatus.TextColor3 = T.Sub
flyStatus.Font = Enum.Font.GothamBold; flyStatus.TextSize = 8
flyStatus.TextXAlignment = Enum.TextXAlignment.Center

local carSec = addSection(movement, "▸ FLY CAR", T.Green, true)
addToggle(carSec, "FLY CAR", "Vuela el vehículo en el que estés sentado", T.Green, function(v)
    CFG.FlyCar = v
    ToggleFlyCar(v)
end)
addDropdown(carSec, "MODO CAR", {"CFrame (anchor)","Physics (BV)"}, "CFrame (anchor)", T.Green, function(v)
    flyCarMode = v:find("Physics") and "physics" or "anchor"
    if CFG.FlyCar then
        ToggleFlyCar(false)
        task.wait(0.15)
        ToggleFlyCar(true)
    end
end)
addSlider(carSec, "CAR SPEED", 20, 300, CFG.FlyCarSpeed, T.Green, function(v) CFG.FlyCarSpeed = v end)
addButton(carSec, "🔄 RE-DETECTAR VEHÍCULO", T.Blue, function()
    if CFG.FlyCar then ToggleFlyCar(false); task.wait(0.15); ToggleFlyCar(true) end
end)
addButton(carSec, "🚪 SALIR DEL VEHÍCULO + APAGAR", T.Red, function()
    CFG.FlyCar = false; ToggleFlyCar(false)
    local char = LP.Character
    local hum = char and char:FindFirstChildOfClass("Humanoid")
    if hum then pcall(function() hum.Sit = false end) end
    Notify("Fly Car", "Apagado + saliste", T.Gold)
end)

local spSec = addSection(movement, "▸ VELOCIDAD", T.Gold, true)
addToggle(spSec, "SPEED HACK", "Auto: WS→BV→CFrame", T.Gold, function(v)
    CFG.Speed = v; ToggleSpeed(v)
end)
addSlider(spSec, "SPEED VALUE", 16, 200, CFG.SpeedValue, T.Gold, function(v)
    CFG.SpeedValue = v; UpdateSpeed()
end)
local spStatusCard = widgetBase(spSec, 20)
speedStatus = Instance.new("TextLabel", spStatusCard)
speedStatus.Size = UDim2.fromScale(1,1); speedStatus.BackgroundTransparency = 1
speedStatus.Text = "Modo: standby"; speedStatus.TextColor3 = T.Sub
speedStatus.Font = Enum.Font.GothamBold; speedStatus.TextSize = 8
speedStatus.TextXAlignment = Enum.TextXAlignment.Center

local pSec = addSection(movement, "▸ PROTECCIONES", T.Blue, false)
addToggle(pSec, "NOCLIP", "Atraviesa paredes", T.Blue, function(v) CFG.Noclip = v end)
addToggle(pSec, "INFINITE JUMP", "Salta en el aire", T.Blue, function(v) CFG.InfJump = v end)
addToggle(pSec, "ANTI-VOID", "No caes al vacío", T.Blue, function(v) CFG.AntiVoid = v end)
addToggle(pSec, "ANTI-FLING", "No te lanzan", T.Blue, function(v) CFG.AntiFling = v end)
addToggle(pSec, "ANTI-RAGDOLL", "No te tumban", T.Blue, function(v) CFG.AntiRagdoll = v end)

-- [14] TELEPORT
local tpSec = addSection(teleport, "▸ JUGADORES", T.Acc, true)
local tpList = Instance.new("ScrollingFrame", tpSec)
tpList.Size = UDim2.new(1,0,0,170); tpList.BackgroundColor3 = T.Card
tpList.BorderSizePixel = 0
tpList.ScrollBarThickness = 4; tpList.ScrollBarImageColor3 = T.Acc
tpList.AutomaticCanvasSize = Enum.AutomaticSize.Y
Instance.new("UICorner", tpList).CornerRadius = UDim.new(0, 7)
local tpL = Instance.new("UIListLayout", tpList); tpL.Padding = UDim.new(0, 3)
local tpP = Instance.new("UIPadding", tpList)
tpP.PaddingTop = UDim.new(0,4); tpP.PaddingLeft = UDim.new(0,4); tpP.PaddingRight = UDim.new(0,4)

local function refreshTPList()
    for _, c in ipairs(tpList:GetChildren()) do
        if c:IsA("TextButton") then c:Destroy() end
    end
    for i, pl in ipairs(P:GetPlayers()) do
        if pl ~= LP then
            local b = Instance.new("TextButton", tpList)
            b.Size = UDim2.new(1, -8, 0, 24); b.BackgroundColor3 = T.Bg
            b.BorderSizePixel = 0; b.Text = "→ "..pl.Name; b.TextColor3 = T.Acc
            b.Font = Enum.Font.GothamBold; b.TextSize = 8
            b.TextXAlignment = Enum.TextXAlignment.Left; b.LayoutOrder = i; b.AutoButtonColor = false
            Instance.new("UICorner", b).CornerRadius = UDim.new(0, 5)
            b.MouseButton1Click:Connect(function()
                if pl.Character and LP.Character then
                    local th = pl.Character:FindFirstChild("HumanoidRootPart")
                    local mh = LP.Character:FindFirstChild("HumanoidRootPart")
                    if th and mh then
                        mh.CFrame = th.CFrame * CFrame.new(0, 3, -3)
                        Notify("TP", "→ "..pl.Name, T.Acc)
                    end
                end
            end)
        end
    end
end
refreshTPList()
P.PlayerAdded:Connect(function() task.wait(0.5); refreshTPList() end)
P.PlayerRemoving:Connect(function() task.wait(0.3); refreshTPList() end)

local spawnSec = addSection(teleport, "▸ SPAWN POINTS", T.Gold, true)
addButton(spawnSec, "🔄 REFRESCAR LISTA", T.Acc, refreshTPList)
addButton(spawnSec, "⛺ GUARDAR POSICIÓN", T.Gold, function()
    local h = LP.Character and LP.Character:FindFirstChild("HumanoidRootPart")
    if h then savedPos = h.CFrame; savedPosActive = true; Notify("Spawn", "Guardada", T.Gold) end
end)
addButton(spawnSec, "🏠 IR A POSICIÓN", T.Gold, function()
    local h = LP.Character and LP.Character:FindFirstChild("HumanoidRootPart")
    if h and savedPosActive and savedPos then
        task.spawn(function()
            local cur = h.CFrame
            for s = 1, 10 do
                if not h.Parent then break end
                h.CFrame = cur:Lerp(savedPos, s/10); task.wait(0.02)
            end
        end)
        Notify("Spawn", "TP aplicado", T.Gold)
    end
end)
addButton(spawnSec, "🗑️ BORRAR POSICIÓN", T.Red, function()
    savedPos = nil; savedPosActive = false; Notify("Spawn", "Borrada", T.Red)
end)

-- [14.5] AUTOFARM
local function scanProximity()
    local myHRP = LP.Character and LP.Character:FindFirstChild("HumanoidRootPart")
    if not myHRP then return end
    for _, o in ipairs(WS:GetDescendants()) do
        if o:IsA("ProximityPrompt") and o.Enabled and o.Parent and o.Parent:IsA("BasePart")
            and (o.Parent.Position - myHRP.Position).Magnitude <= AF.Radius then
            pcall(function() fireproximityprompt(o) end); AF.Count = AF.Count + 1
        end
    end
end
local function scanClickDetectors()
    local myHRP = LP.Character and LP.Character:FindFirstChild("HumanoidRootPart")
    if not myHRP then return end
    for _, o in ipairs(WS:GetDescendants()) do
        if o:IsA("ClickDetector") and o.Parent and o.Parent:IsA("BasePart")
            and (o.Parent.Position - myHRP.Position).Magnitude <= AF.Radius then
            pcall(function() fireclickdetector(o) end); AF.Count = AF.Count + 1
        end
    end
end
local function scanTouchParts()
    local myHRP = LP.Character and LP.Character:FindFirstChild("HumanoidRootPart")
    if not myHRP then return end
    local keywords = {"coin","cash","item","pickup","collect","drop","money","gem","loot"}
    for _, o in ipairs(WS:GetDescendants()) do
        if o:IsA("BasePart") and o.CanTouch ~= false then
            local n = o.Name:lower()
            local match = false
            for _, kw in ipairs(keywords) do if n:find(kw) then match = true; break end end
            if match and (o.Position - myHRP.Position).Magnitude <= AF.Radius then
                pcall(function()
                    local oldCF = myHRP.CFrame
                    myHRP.CFrame = o.CFrame + Vector3.new(0, 3, 0)
                    task.wait(0.03); myHRP.CFrame = oldCF
                end)
                AF.Count = AF.Count + 1
            end
        end
    end
end
local function scanCollectibles()
    local myHRP = LP.Character and LP.Character:FindFirstChild("HumanoidRootPart")
    if not myHRP then return end
    for _, m in ipairs(WS:GetDescendants()) do
        if (m:IsA("Model") or m:IsA("BasePart")) then
            local n = m.Name:lower()
            if n:find("collect") or n:find("pickup") or n:find("reward") or n:find("chest") then
                local prim = m:IsA("BasePart") and m or m:FindFirstChildWhichIsA("BasePart")
                if prim and (prim.Position - myHRP.Position).Magnitude <= AF.Radius then
                    pcall(function()
                        local oldCF = myHRP.CFrame
                        myHRP.CFrame = prim.CFrame + Vector3.new(0, 3, 0)
                        task.wait(0.03); myHRP.CFrame = oldCF
                    end)
                    AF.Count = AF.Count + 1
                end
            end
        end
    end
end
task.spawn(function()
    while task.wait(0.3) do
        if not AF.Enabled then continue end
        local now = os.clock()
        if now - AF.LastAction < AF.Delay then continue end
        AF.LastAction = now
        if AF.Prompts then pcall(scanProximity) end
        if AF.Clicks then pcall(scanClickDetectors) end
        if AF.Touches then pcall(scanTouchParts) end
        if AF.Collect then pcall(scanCollectibles) end
    end
end)

-- [14.7] EMOTES
EMOTE_IDS = {
    Wave      = 507770239,
    Point     = 507770453,
    Dance     = 507771019,
    Dance2    = 507776043,
    Dance3    = 507777826,
    Laugh     = 507770818,
    Cheer     = 507770677,
    Salute    = 507770385,
    Clap      = 507770794,
    Stomp     = 507770997,
    Shrug     = 507770840,
    Victory   = 507771266,
    Facepalm  = 507770932,
    Fall      = 507770974,
    Shark     = 5918726674,
}

playEmote = function(animId, name)
    local char = LP.Character
    if not char then Notify("Emote", "Sin personaje", T.Red); return end
    local hum = char:FindFirstChildOfClass("Humanoid")
    if not hum then Notify("Emote", "Sin humanoid", T.Red); return end
    local animator = hum:FindFirstChildOfClass("Animator")
    if not animator then animator = Instance.new("Animator", hum) end

    if currentEmoteTrack then
        pcall(function() currentEmoteTrack:Stop(0.1) end)
        currentEmoteTrack = nil
    end

    local anim = Instance.new("Animation")
    anim.AnimationId = "rbxassetid://"..tostring(animId)
    local track
    local ok, res = pcall(function() return animator:LoadAnimation(anim) end)
    anim:Destroy()
    if ok and res then track = res end

    if not track then
        local anim2 = Instance.new("Animation")
        anim2.AnimationId = "rbxassetid://"..tostring(animId)
        local ok2, res2 = pcall(function() return hum:LoadAnimation(anim2) end)
        anim2:Destroy()
        if ok2 and res2 then track = res2 end
    end
    if not track then Notify("Emote", name.." — no carga", T.Red); return end

    track.Priority = Enum.AnimationPriority.Action4
    track.Looped = false
    local ok3 = pcall(function() track:Play(0.1) end)
    if not ok3 then Notify("Emote", name.." — play falló", T.Red); return end

    task.wait(0.05)
    if not track.IsPlaying then
        Notify("Emote", name.." — bloqueado por el juego", T.Red); return
    end
    currentEmoteTrack = track
    Notify("Emote", "▶ "..(name or "Reproduciendo"), T.Green)
end

-- [15] MISC
local afSec = addSection(misc, "▸ AUTOFARM", T.Green, true)
addToggle(afSec, "AUTOFARM", "Prompts + clicks + items", T.Green, function(v)
    AF.Enabled = v
    Notify("AutoFarm", v and "Activado" or "Desactivado", v and T.Green or T.Gold)
end)
addToggle(afSec, "  └ PROMPTS", "ProximityPrompt", T.Green, function(v) AF.Prompts = v end, true)
addToggle(afSec, "  └ CLICKS", "ClickDetectors", T.Green, function(v) AF.Clicks = v end, true)
addToggle(afSec, "  └ ITEMS", "Touch / Collectibles", T.Green, function(v) AF.Touches = v end, true)
addSlider(afSec, "RADIO", 10, 100, AF.Radius, T.Green, function(v) AF.Radius = v end)
addSlider(afSec, "DELAY", 0.1, 3, AF.Delay, T.Green, function(v) AF.Delay = v end)

local utilSec = addSection(misc, "▸ UTILIDADES", T.Acc, true)
addToggle(utilSec, "ANTI-AFK", "Evita kick", T.Acc, function(v) CFG.AntiAFK = v end, true)
addToggle(utilSec, "AUTO-STEAL", "Abre cofres", T.Gold, function(v) CFG.AutoSteal = v end)
addButton(utilSec, "🌐 SERVER HOP", T.Acc, function()
    pcall(function()
        if svc.TeleportService then svc.TeleportService:Teleport(game.PlaceId) end
    end)
end)
addButton(utilSec, "♻️ RECARGAR GUI", T.Blue, function()
    local url = (getgenv and getgenv().ADHubURL) or ""
    if url == "" then
        Notify("Sistema", "Define getgenv().ADHubURL", T.Gold)
        return
    end
    pcall(function() if _G.ADHubCleanup then _G.ADHubCleanup() end end)
    task.wait(0.3)
    pcall(function() loadstring(game:HttpGet(url))() end)
end)

local emSec = addSection(misc, "▸ EMERGENCIA", T.Red, true)
addButton(emSec, "🚨 PANIC RESET", T.Red, function()
    CFG.Aimbot = false; StopAim()
    HB = false; restoreAllHitboxes()
    CFG.Fly = false; ToggleFly(false); joyFrame.Visible = false
    CFG.FlyCar = false; ToggleFlyCar(false)
    CFG.Noclip = false; CFG.ESP = false
    CFG.TriggerBot = false; ToggleTriggerBot(false)
    CFG.AutoFire = false; CFG.NoRecoil = false
    CFG.FastReload = false; CFG.AutoReload = false
    CFG.AutoShootWithAim = false
    CFG.Speed = false; ToggleSpeed(false)
    AF.Enabled = false
    if CFG.Fullbright then applyFullbright(false); CFG.Fullbright = false end
    if CFG.FPSBoost then applyFPSBoost(false); CFG.FPSBoost = false end
    if currentEmoteTrack then pcall(function() currentEmoteTrack:Stop(0.1) end); currentEmoteTrack = nil end
    refreshAllESP()
    Notify("PANIC", "Todo desactivado", T.Red)
end)

-- [15.5] TAB EMOTES
local emSec_main = addSection(emotesPage, "▸ RÁPIDOS", T.Acc, true)
addButton(emSec_main, "👋 Saludar", T.Acc, function() playEmote(EMOTE_IDS.Wave, "Saludo") end)
addButton(emSec_main, "💃 Bailar", T.Acc, function() playEmote(EMOTE_IDS.Dance, "Bailando") end)
addButton(emSec_main, "😂 Reír", T.Acc, function() playEmote(EMOTE_IDS.Laugh, "Riendo") end)
addButton(emSec_main, "🎉 Celebrar", T.Acc, function() playEmote(EMOTE_IDS.Cheer, "Celebrando") end)
addButton(emSec_main, "🏆 Victoria", T.Acc, function() playEmote(EMOTE_IDS.Victory, "Victoria") end)
addButton(emSec_main, "⏹ DETENER EMOTE", T.Red, function()
    if currentEmoteTrack then
        pcall(function() currentEmoteTrack:Stop(0.1) end)
        currentEmoteTrack = nil
        Notify("Emote", "Detenido", T.Red)
    end
end)

local emSec_gestures = addSection(emotesPage, "▸ GESTOS", T.Acc, true)
addButton(emSec_gestures, "👉 Señalar", T.Acc, function() playEmote(EMOTE_IDS.Point, "Señalando") end)
addButton(emSec_gestures, "👏 Aplaudir", T.Acc, function() playEmote(EMOTE_IDS.Clap, "Aplaudiendo") end)
addButton(emSec_gestures, "🫡 Saludo militar", T.Acc, function() playEmote(EMOTE_IDS.Salute, "Saludo militar") end)
addButton(emSec_gestures, "🤦 Facepalm", T.Acc, function() playEmote(EMOTE_IDS.Facepalm, "Facepalm") end)
addButton(emSec_gestures, "🤷 Encogerse", T.Acc, function() playEmote(EMOTE_IDS.Shrug, "Encogimiento") end)
addButton(emSec_gestures, "🦶 Pisotear", T.Acc, function() playEmote(EMOTE_IDS.Stomp, "Pisoteando") end)

local emSec_dance = addSection(emotesPage, "▸ BAILES", T.Gold, true)
addButton(emSec_dance, "🕺 Baile 1", T.Gold, function() playEmote(EMOTE_IDS.Dance, "Baile 1") end)
addButton(emSec_dance, "💃 Baile 2", T.Gold, function() playEmote(EMOTE_IDS.Dance2, "Baile 2") end)
addButton(emSec_dance, "🕺 Baile 3", T.Gold, function() playEmote(EMOTE_IDS.Dance3, "Baile 3") end)
addButton(emSec_dance, "🦈 Tiburón", T.Gold, function() playEmote(EMOTE_IDS.Shark, "Tiburón") end)

local emSec_fun = addSection(emotesPage, "▸ DIVERSIÓN", T.Blue, true)
addButton(emSec_fun, "🦘 Caer", T.Blue, function() playEmote(EMOTE_IDS.Fall, "Cayendo") end)
addButton(emSec_fun, "🎭 Baile extra", T.Blue, function() playEmote(EMOTE_IDS.Dance3, "Baile extra") end)

local emSec_info = addSection(emotesPage, "▸ INFO", T.Sub, false)
local emoteInfo = Instance.new("TextLabel", emSec_info)
emoteInfo.Size = UDim2.new(1,0,0,90)
emoteInfo.BackgroundTransparency = 1
emoteInfo.Text = "✅ Emotes R15 Default (507xxx): funcionan\n   en el 99% de juegos de Roblox.\n✅ Tiburón (5918726674): confirmado.\n✅ Fall corregido (507770974).\n\n❌ Los IDs viejos (128xxx, 129xxx) están\ndeprecados por Roblox y ya no cargan."
emoteInfo.TextColor3 = T.Sub; emoteInfo.Font = Enum.Font.Gotham
emoteInfo.TextSize = 8; emoteInfo.TextWrapped = true
emoteInfo.TextXAlignment = Enum.TextXAlignment.Left; emoteInfo.TextYAlignment = Enum.TextYAlignment.Top

-- [16] FOV
FOVFRAME = Instance.new("Frame", GUI)
FOVFRAME.Size = UDim2.new(0, CFG.AimFOV*2, 0, CFG.AimFOV*2)
FOVFRAME.Position = UDim2.new(0.5, -CFG.AimFOV, 0.5, -CFG.AimFOV)
FOVFRAME.BackgroundTransparency = 1; FOVFRAME.Visible = false
Instance.new("UICorner", FOVFRAME).CornerRadius = UDim.new(1, 0)
local fovStroke = Instance.new("UIStroke", FOVFRAME)
fovStroke.Color = T.Red; fovStroke.Thickness = 1.5; fovStroke.Transparency = 0.3

-- [17] AIMBOT V4
local AIM_BIND = "aim_v37_"..math.random(1000,9999)
local velBuffer = {}
local lastTarget = nil
local lastTargetTime = 0
local LOCK_DURATION = 0.35
local lastUserMouseMove = 0

local function getPing()
    local ping = 0.05
    pcall(function()
        local stat = ST.Network.ServerStatsItem["Data Ping"]
        if stat then ping = stat:GetValue() / 1000 end
    end)
    return math.clamp(ping, 0.02, 0.5)
end

local function isEnemy(pl)
    if not pl or pl == LP then return false end
    if not CFG.AimTeam then return true end
    local mt = LP.Team
    if not mt then return true end
    return pl.Team ~= mt
end

local function smoothedVelocity(part)
    if not velBuffer[part] then velBuffer[part] = {} end
    local buf = velBuffer[part]
    local v
    local ok = pcall(function()
        local alv = part.AssemblyLinearVelocity
        if alv.Magnitude > 0.5 then v = alv else v = part.Velocity end
    end)
    if not ok or not v then v = Vector3.zero end
    table.insert(buf, v)
    while #buf > 8 do table.remove(buf, 1) end
    local sum = Vector3.zero
    for _, x in ipairs(buf) do sum = sum + x end
    return sum / #buf
end

local function predictedPosition(part, camPos)
    local pos = part.Position
    if not CFG.AimPredict then return pos end
    local vel = smoothedVelocity(part)
    if vel.Magnitude < 1 then return pos end
    local dist = (pos - camPos).Magnitude
    local ping = getPing()
    return pos + vel * (ping + (dist / 2000))
end

local function getAimPart(pl)
    local char = pl.Character
    if not char then return nil end
    local head = char:FindFirstChild("Head")
    local torso = char:FindFirstChild("UpperTorso") or char:FindFirstChild("Torso")
    local hrp = char:FindFirstChild("HumanoidRootPart")
    if CFG.AimTarget == "Head" then return head or torso or hrp end
    if CFG.AimTarget == "Torso" then return torso or head or hrp end
    if CFG.AimTarget == "Random" then
        local opts = {head, torso, hrp}
        local valid = {}
        for _, p in ipairs(opts) do if p and p:IsA("BasePart") then table.insert(valid, p) end end
        return #valid > 0 and valid[math.random(1, #valid)] or nil
    end
    return hrp
end

local function getTarget()
    local cam = WS.CurrentCamera
    if not cam then return nil, nil end
    local vp = cam.ViewportSize
    local center = Vector2.new(vp.X/2, vp.Y/2)
    local myHRP = LP.Character and LP.Character:FindFirstChild("HumanoidRootPart")
    if not myHRP then return nil, nil end
    local camPos = cam.CFrame.Position

    if lastTarget and os.clock() - lastTargetTime < LOCK_DURATION then
        if lastTarget.Parent and lastTarget.Parent.Parent then
            local hum = lastTarget.Parent:FindFirstChildOfClass("Humanoid")
            if hum and hum.Health > 0 then
                local predPos = predictedPosition(lastTarget, camPos)
                local sp, os_ = cam:WorldToViewportPoint(predPos)
                if os_ and sp.Z > 0 then
                    local sd = (Vector2.new(sp.X, sp.Y) - center).Magnitude
                    if sd < CFG.AimFOV * 1.6 then return lastTarget, predPos end
                end
            end
        end
    end

    local best, bestScore, bestPos = nil, math.huge, nil
    for _, pl in ipairs(P:GetPlayers()) do
        if pl ~= LP and pl.Character and isEnemy(pl) then
            local tp = getAimPart(pl)
            local hum = pl.Character:FindFirstChildOfClass("Humanoid")
            if tp and hum and hum.Health > 0 then
                local predPos = predictedPosition(tp, camPos)
                local dist = (predPos - myHRP.Position).Magnitude
                if dist <= CFG.AimMaxDist then
                    local sp, os_ = cam:WorldToViewportPoint(predPos)
                    if os_ and sp.Z > 0 then
                        local sd = (Vector2.new(sp.X, sp.Y) - center).Magnitude
                        if sd < CFG.AimFOV then
                            local vis = true
                            if CFG.AimWall then
                                local rp = RaycastParams.new()
                                rp.FilterType = Enum.RaycastFilterType.Exclude
                                rp.FilterDescendantsInstances = {LP.Character, pl.Character, cam}
                                rp.IgnoreWater = true
                                if WS:Raycast(camPos, predPos - camPos, rp) then vis = false end
                            end
                            if vis then
                                local score
                                if CFG.AimPriority == "Crosshair" then score = sd
                                elseif CFG.AimPriority == "Lowest HP" then score = hum.Health + sd * 0.5
                                else score = dist + sd * 0.3 end
                                if score < bestScore then
                                    bestScore = score; best = tp; bestPos = predPos
                                end
                            end
                        end
                    end
                end
            end
        end
    end
    if best then
        if best ~= lastTarget then lastTargetTime = os.clock() end
        lastTarget = best
    end
    return best, bestPos
end

UIS.InputChanged:Connect(function(i)
    if i.UserInputType == Enum.UserInputType.MouseMovement then
        local mag = i.Delta.Magnitude
        if mag > 0.3 then
            lastUserMouseMove = os.clock()
            if CFG.AimActive and CFG.AimHasTarget and mag > 1.2 then
                lastTarget = nil
                lastTargetTime = 0
            end
        end
    end
end)

local function aimLoop(dt)
    if not CFG.AimActive then CFG.AimHasTarget = false; return end
    local cam = WS.CurrentCamera
    if not cam or not LP.Character then CFG.AimHasTarget = false; return end
    local target, predPos = getTarget()
    if not target or not predPos then CFG.AimHasTarget = false; return end
    CFG.AimHasTarget = true

    local tk = os.clock()
    local jitter = Vector3.new(
        math.sin(tk*6)*0.003, math.cos(tk*5)*0.003, math.sin(tk*4)*0.002)
    local aimPos = predPos + jitter
    local camPos = cam.CFrame.Position
    local targetCF = CFrame.new(camPos, aimPos)
    local dot = math.clamp(cam.CFrame.LookVector:Dot((aimPos - camPos).Unit), -1, 1)
    local angularDist = math.acos(dot)
    local baseResp = math.max(2, (1 - CFG.AimSmooth) * 30)
    local angleBoost = math.clamp(angularDist * 5, 0, 3)
    local resp = baseResp * (1 + angleBoost)
    local alpha = math.clamp(1 - math.exp(-resp * dt), 0.02, 1)
    if angularDist < 0.03 then alpha = math.max(alpha, 0.4) end

    local timeSinceMove = tk - lastUserMouseMove
    if timeSinceMove < 0.20 then
        local blend = 1 - (timeSinceMove / 0.20)
        alpha = alpha * (1 - blend * 0.85)
    elseif lastTargetTime > 0 and (tk - lastTargetTime) < 0.12 then
        alpha = math.min(1, alpha * 1.6)
    end

    if lastTargetTime > 0 and (tk - lastTargetTime) < 0.10 then
        local cleanCF = CFrame.new(camPos, predPos)
        cam.CFrame = cam.CFrame:Lerp(cleanCF, math.min(1, alpha * 1.8))
        return
    end
    cam.CFrame = cam.CFrame:Lerp(targetCF, alpha)
end

function StartAim()
    CFG.AimActive = true
    pcall(function() RS:UnbindFromRenderStep(AIM_BIND) end)
    pcall(function() RS:BindToRenderStep(AIM_BIND, Enum.RenderPriority.Camera.Value + 1, aimLoop) end)
end
function StopAim()
    CFG.AimActive = false
    pcall(function() RS:UnbindFromRenderStep(AIM_BIND) end)
    CFG.AimHasTarget = false
end

UIS.InputBegan:Connect(function(i, gp)
    if gp then return end
    if not CFG.Aimbot or CFG.AimAlwaysOn then return end
    if i.KeyCode ~= CFG.AimKey then return end
    if CFG.AimHold then
        if not CFG.AimActive then StartAim() end
    else
        if CFG.AimActive then StopAim() else StartAim() end
    end
end)
UIS.InputEnded:Connect(function(i)
    if CFG.AimAlwaysOn or not CFG.AimHold then return end
    if i.KeyCode == CFG.AimKey and CFG.AimActive then StopAim() end
end)

-- [17.5] FIRE WEAPON
fireWeapon = function()
    local now = os.clock()
    if fireWeapon._last and now - fireWeapon._last < 0.035 then return false end
    fireWeapon._last = now

    local char = LP.Character
    if not char then return false end
    local tool = char:FindFirstChildWhichIsA("Tool")
    if not tool then return false end
    local fired = false

    pcall(function() tool:Activate() end)
    fired = true

    if VIM then
        local cam = WS.CurrentCamera
        if cam then
            local vp = cam.ViewportSize
            local cx, cy = math.floor(vp.X/2), math.floor(vp.Y/2)
            pcall(function()
                VIM:SendMouseButtonEvent(cx, cy, 0, true, game, 0)
            end)
            task.delay(0.01, function()
                pcall(function()
                    VIM:SendMouseButtonEvent(cx, cy, 0, false, game, 0)
                end)
            end)
            fired = true
        end
    end

    pcall(function()
        if type(mouse1click) == "function" then
            mouse1click()
        elseif type(mouse1press) == "function" and type(mouse1release) == "function" then
            mouse1press()
            task.delay(0.01, function() pcall(mouse1release) end)
        end
    end)

    pcall(function()
        VU:Button1Down(Vector2.new())
        VU:Button1Up(Vector2.new())
    end)

    return fired
end

-- [18] ESP
local espData = {}
local function clearESP(pl)
    if espData[pl] then
        pcall(function()
            if espData[pl].hl then espData[pl].hl:Destroy() end
            if espData[pl].bb then espData[pl].bb:Destroy() end
        end)
        espData[pl] = nil
    end
end

local function applyESP(pl)
    clearESP(pl)
    if pl == LP or not pl.Character or not CFG.ESP then return end
    if not isEnemy(pl) and CFG.AimTeam then return end
    local char = pl.Character
    local hrp = char:FindFirstChild("HumanoidRootPart")
    local hum = char:FindFirstChildOfClass("Humanoid")
    if not hrp or not hum then return end
    local e = {}
    if CFG.ESPChams then
        local h = Instance.new("Highlight", char)
        h.FillColor = T.Red; h.OutlineColor = T.Red
        h.FillTransparency = 0.55; h.OutlineTransparency = 0
        h.DepthMode = Enum.HighlightDepthMode.AlwaysOnTop
        e.hl = h
    end
    if CFG.ESPBox or CFG.ESPName or CFG.ESPHealth or CFG.ESPDist then
        local bb = Instance.new("BillboardGui", hrp)
        bb.Size = UDim2.new(0, 120, 0, 45); bb.StudsOffset = Vector3.new(0, 3.5, 0)
        bb.AlwaysOnTop = true; bb.MaxDistance = CFG.ESPMaxDist
        local box = Instance.new("Frame", bb)
        box.Size = UDim2.fromScale(1,1); box.BackgroundTransparency = 1
        if CFG.ESPBox then
            local bs = Instance.new("UIStroke", box); bs.Color = T.Red; bs.Thickness = 1.5
        end
        local lbl = Instance.new("TextLabel", box)
        lbl.Size = UDim2.fromScale(1,1); lbl.BackgroundTransparency = 1
        lbl.TextColor3 = T.Red; lbl.Font = Enum.Font.GothamBold
        lbl.TextSize = 10; lbl.TextStrokeTransparency = 0
        lbl.TextYAlignment = Enum.TextYAlignment.Top
        e.bb = bb; e.lbl = lbl
        local hpBg = Instance.new("Frame", box)
        hpBg.Size = UDim2.new(0, 3, 0.7, 0); hpBg.Position = UDim2.new(1, 3, 0.15, 0)
        hpBg.BackgroundColor3 = Color3.fromRGB(30,30,30); hpBg.BorderSizePixel = 0
        local hpFill = Instance.new("Frame", hpBg)
        hpFill.Size = UDim2.new(1,0,1,0); hpFill.BackgroundColor3 = T.Green
        hpFill.BorderSizePixel = 0; hpFill.AnchorPoint = Vector2.new(0,1)
        hpFill.Position = UDim2.new(0,0,1,0)
        e.hpFill = hpFill
    end
    espData[pl] = e
end

function refreshAllESP()
    for pl in pairs(espData) do clearESP(pl) end
    for _, pl in ipairs(P:GetPlayers()) do applyESP(pl) end
end

-- [19] HITBOX V13
local function savePartData(part)
    return {
        size = part.Size, transparency = part.Transparency,
        material = part.Material, color = part.Color, cancollide = part.CanCollide,
    }
end

local function isBodyPart(part)
    if not part:IsA("BasePart") then return false end
    if part.Name == "HumanoidRootPart" then return false end
    if part:FindFirstAncestorOfClass("Accessory") then return false end
    if part:FindFirstAncestorOfClass("Tool") then return false end
    return true
end

local function guardarOriginal(char)
    if hitboxOriginal[char] then return end
    local data = {parts = {}, hrp = nil}
    for _, part in ipairs(char:GetDescendants()) do
        if isBodyPart(part) then
            data.parts[part] = savePartData(part)
        end
    end
    local hrp = char:FindFirstChild("HumanoidRootPart")
    if hrp then data.hrp = {size = hrp.Size, cancollide = hrp.CanCollide} end
    hitboxOriginal[char] = data
end

local function scanNewParts(char, data)
    if not data then return end
    for _, part in ipairs(char:GetDescendants()) do
        if isBodyPart(part) and not data.parts[part] then
            data.parts[part] = savePartData(part)
        end
    end
end

local function restaurarHitbox(char)
    local data = hitboxOriginal[char]
    if not data then return end
    for part, info in pairs(data.parts) do
        if part and part.Parent then
            pcall(function()
                part.Size = info.size; part.Transparency = info.transparency
                part.Material = info.material; part.Color = info.color
                part.CanCollide = info.cancollide
            end)
        end
    end
    local hrp = char:FindFirstChild("HumanoidRootPart")
    if hrp and data.hrp then
        pcall(function()
            hrp.Size = data.hrp.size; hrp.CanCollide = data.hrp.cancollide
        end)
    end
    hitboxOriginal[char] = nil
end

applyHitboxToChar = function(char)
    if not char or char == LP.Character then return end
    local hrp = char:FindFirstChild("HumanoidRootPart")
    if not hrp then return end
    if hitboxConns[char] and hitboxConns[char].conn then
        hitboxConns[char].conn:Disconnect(); hitboxConns[char] = nil
    end
    if not HB then return end

    guardarOriginal(char)
    local data = hitboxOriginal[char]
    if not data then return end

    local conn
    conn = RS.Heartbeat:Connect(function()
        if not char.Parent or not hrp.Parent then
            conn:Disconnect()
            if hitboxConns[char] and hitboxConns[char].conn == conn then
                hitboxConns[char] = nil
            end
            restaurarHitbox(char); return
        end
        if not HB then
            if hitboxOriginal[char] then restaurarHitbox(char) end
            return
        end

        scanNewParts(char, data)

        local myHRP = LP.Character and LP.Character:FindFirstChild("HumanoidRootPart")
        local dist = 1000
        if myHRP then dist = (myHRP.Position - hrp.Position).Magnitude end
        local factor = Sz / 2
        if HB_DistComp and dist < 25 then factor = math.max(1.5, factor * (dist / 25)) end

        for part, orig in pairs(data.parts) do
            if part and part.Parent then
                local newSize = Vector3.new(orig.size.X*factor, orig.size.Y*factor, orig.size.Z*factor)
                if (part.Size - newSize).Magnitude > 0.02 then part.Size = newSize end
                if not HB_KeepCanCollide and part.CanCollide then part.CanCollide = false end
                if HB_ShowVisual and orig.transparency < 0.5 then
                    if part.Material ~= Enum.Material.Neon then part.Material = Enum.Material.Neon end
                    if part.Color ~= Color3.fromRGB(195,90,55) then part.Color = Color3.fromRGB(195,90,55) end
                    if part.Transparency ~= 0.65 then part.Transparency = 0.65 end
                end
            end
        end
        if data.hrp then
            local hrpFactorXZ = math.min(factor, 2.5)
            local newHrpSize = Vector3.new(
                data.hrp.size.X * hrpFactorXZ,
                data.hrp.size.Y * factor,
                data.hrp.size.Z * hrpFactorXZ)
            if (hrp.Size - newHrpSize).Magnitude > 0.02 then hrp.Size = newHrpSize end
            if not HB_KeepCanCollide and hrp.CanCollide then hrp.CanCollide = false end
        end
    end)
    hitboxConns[char] = {conn = conn, char = char, hrp = hrp}
end

refreshAllHitboxes = function()
    for _, pl in ipairs(P:GetPlayers()) do
        if pl ~= LP and pl.Character then
            if CFG.HitboxApplyToAll or isEnemy(pl) then applyHitboxToChar(pl.Character) end
        end
    end
    if HB_IncludeNPCs then
        for _, m in ipairs(WS:GetDescendants()) do
            if m:IsA("Model") and not P:GetPlayerFromCharacter(m)
                and m:FindFirstChildOfClass("Humanoid") and m:FindFirstChild("HumanoidRootPart") then
                applyHitboxToChar(m)
            end
        end
    end
end

function restoreAllHitboxes()
    for char in pairs(hitboxOriginal) do restaurarHitbox(char) end
    for char, d in pairs(hitboxConns) do
        if d.conn then pcall(function() d.conn:Disconnect() end) end
    end
    hitboxConns = {}; hitboxOriginal = {}
end

local function hookPlayerHitbox(pl)
    if pl == LP then return end
    if pl.Character and HB then
        if CFG.HitboxApplyToAll or isEnemy(pl) then applyHitboxToChar(pl.Character) end
    end
    pl.CharacterAdded:Connect(function(c)
        task.wait(0.5)
        if HB and (CFG.HitboxApplyToAll or isEnemy(pl)) then applyHitboxToChar(c) end
    end)
    pl.CharacterRemoving:Connect(function(c)
        if hitboxConns[c] and hitboxConns[c].conn then
            hitboxConns[c].conn:Disconnect(); hitboxConns[c] = nil
        end
        restaurarHitbox(c)
    end)
end
for _, pl in ipairs(P:GetPlayers()) do hookPlayerHitbox(pl) end
P.PlayerAdded:Connect(hookPlayerHitbox)
P.PlayerRemoving:Connect(function(pl)
    if pl.Character then
        if hitboxConns[pl.Character] and hitboxConns[pl.Character].conn then
            hitboxConns[pl.Character].conn:Disconnect(); hitboxConns[pl.Character] = nil
        end
        restaurarHitbox(pl.Character)
    end
end)

_G.HitboxDebug = function()
    local lines = {"── HITBOX V13 ──"}
    lines[#lines+1] = string.format("HB:%s Size:%d Visual:%s NPCs:%s CanCollide:%s",
        tostring(HB), Sz, tostring(HB_ShowVisual), tostring(HB_IncludeNPCs), tostring(HB_KeepCanCollide))
    local conns = 0; for _ in pairs(hitboxConns) do conns = conns + 1 end
    lines[#lines+1] = string.format("Chars:%d", conns)
    local myHRP = LP.Character and LP.Character:FindFirstChild("HumanoidRootPart")
    for char, d in pairs(hitboxConns) do
        if char.Parent and d.hrp then
            local pl = P:GetPlayerFromCharacter(char)
            local name = pl and pl.Name or (char.Name.."[NPC]")
            local dist = myHRP and math.floor((myHRP.Position - d.hrp.Position).Magnitude) or -1
            local data = hitboxOriginal[char]
            local count = 0
            if data then for _ in pairs(data.parts) do count = count + 1 end end
            lines[#lines+1] = string.format("%s %dm parts:%d HRP:%.1f",
                string.sub(name,1,14), dist, count, d.hrp.Size.X)
        end
    end
    return table.concat(lines, "\n")
end

-- [20] TRIGGERBOT
local trigConn
function ToggleTriggerBot(on)
    if trigConn then pcall(function() trigConn:Disconnect() end); trigConn = nil end
    if not on then return end
    local lastClick = 0
    trigConn = RS.RenderStepped:Connect(function()
        if not CFG.TriggerBot then return end
        local now = os.clock()
        if now - lastClick < CFG.TriggerDelay then return end
        local cam = WS.CurrentCamera
        if not cam then return end
        local vp = cam.ViewportSize
        local center = Vector2.new(vp.X/2, vp.Y/2)
        for _, pl in ipairs(P:GetPlayers()) do
            if pl ~= LP and pl.Character and isEnemy(pl) then
                local head = pl.Character:FindFirstChild("Head") or pl.Character:FindFirstChild("HumanoidRootPart")
                local hum = pl.Character:FindFirstChildOfClass("Humanoid")
                if head and hum and hum.Health > 0 then
                    local sp, os_ = cam:WorldToViewportPoint(head.Position)
                    if os_ and sp.Z > 0 and (Vector2.new(sp.X, sp.Y) - center).Magnitude < 40 then
                        if fireWeapon then task.spawn(fireWeapon) end
                        lastClick = now; break
                    end
                end
            end
        end
    end)
end

-- [21] AUTOFIRE
task.spawn(function()
    while task.wait(0.03) do
        if CFG.AutoFire then
            pcall(function()
                local tool = LP.Character and LP.Character:FindFirstChildWhichIsA("Tool")
                if tool then
                    local hum = LP.Character:FindFirstChildOfClass("Humanoid")
                    local busy = false
                    if hum then
                        for _, t in ipairs(hum:GetPlayingAnimationTracks()) do
                            local a = t.Animation
                            if a then
                                local n = string.lower(a.Name)
                                if string.find(n,"fire") or string.find(n,"shoot") then busy = true; break end
                            end
                        end
                    end
                    if not busy and fireWeapon then fireWeapon() end
                end
            end)
        else
            task.wait(0.15)
        end
    end
end)

-- [21.5] AUTO-SHOOT
task.spawn(function()
    local lastShot = 0
    while task.wait(0.02) do
        if CFG.AutoShootWithAim and CFG.AimActive and CFG.AimHasTarget then
            local now = os.clock()
            if now - lastShot >= CFG.AutoShootDelay then
                local char = LP.Character
                local tool = char and char:FindFirstChildWhichIsA("Tool")
                if tool then
                    if fireWeapon then
                        local ok = fireWeapon()
                        if ok then
                            CFG.AutoShootCount = CFG.AutoShootCount + 1
                            lastShot = now
                        end
                    end
                end
            end
        end
    end
end)

-- [22] AUTORELOAD
task.spawn(function()
    while task.wait(0.5) do
        if CFG.AutoReload then
            pcall(function()
                local tool = LP.Character and LP.Character:FindFirstChildWhichIsA("Tool")
                if tool then
                    for _, v in ipairs(tool:GetDescendants()) do
                        if v:IsA("ValueBase") and typeof(v.Value) == "number" then
                            local n = string.lower(v.Name)
                            if (string.find(n,"ammo") or string.find(n,"clip")) and v.Value == 0 then
                                if fireWeapon then fireWeapon() end
                                break
                            end
                        end
                    end
                end
            end)
        end
    end
end)

-- [23] NORECOIL
local prevCamCF = nil
local mouseMoved = false
UIS.InputChanged:Connect(function(i)
    if i.UserInputType == Enum.UserInputType.MouseMovement and i.Delta.Magnitude > 0.1 then
        mouseMoved = true
    end
end)
RS.RenderStepped:Connect(function()
    local cam = WS.CurrentCamera
    if not cam then return end
    local recoilActive = CFG.NoRecoil and prevCamCF and not mouseMoved
        and not CFG.Aimbot and not CFG.AimHasTarget
    if recoilActive then
        local curPitch = math.asin(math.clamp(cam.CFrame.LookVector.Y, -1, 1))
        local prevPitch = math.asin(math.clamp(prevCamCF.LookVector.Y, -1, 1))
        local dPitch = curPitch - prevPitch
        if dPitch > 0.001 and dPitch < 0.15 then
            cam.CFrame = CFrame.new(cam.CFrame.Position) *
                CFrame.Angles(prevPitch, math.atan2(-cam.CFrame.LookVector.X, -cam.CFrame.LookVector.Z), 0)
        end
    end
    prevCamCF = cam.CFrame
    mouseMoved = false
end)

-- [24] FASTRELOAD
function setupFastReload()
    if fastReloadConn then pcall(function() fastReloadConn:Disconnect() end); fastReloadConn = nil end
    local char = LP.Character
    if not char then return end
    local hum = char:FindFirstChildOfClass("Humanoid")
    if not hum then return end
    local animator = hum:FindFirstChildOfClass("Animator")
    if not animator then return end

    fastReloadConn = animator.AnimationPlayed:Connect(function(track)
        if not CFG.FastReload then return end
        local anim = track.Animation
        if not anim then return end
        local n = string.lower(anim.Name)
        if n:find("reload") or n:find("mag") or n:find("insert")
            or n:find("clip") or n:find("rearm") or n:find("load") then
            pcall(function() track:AdjustSpeed(CFG.FastReloadMult) end)
            pcall(function() track.Speed = CFG.FastReloadMult end)
        end
    end)
end

task.spawn(function()
    while task.wait(0.3) do
        if CFG.FastReload then
            local char = LP.Character
            if char then
                local hum = char:FindFirstChildOfClass("Humanoid")
                if hum then
                    local animator = hum:FindFirstChildOfClass("Animator")
                    if animator and not fastReloadConn then setupFastReload() end
                    for _, track in ipairs(hum:GetPlayingAnimationTracks()) do
                        local a = track.Animation
                        if a then
                            local n = string.lower(a.Name)
                            if n:find("reload") or n:find("mag") or n:find("insert") then
                                pcall(function() track:AdjustSpeed(CFG.FastReloadMult) end)
                            end
                        end
                    end
                end
            end
        else
            if fastReloadConn then pcall(function() fastReloadConn:Disconnect() end); fastReloadConn = nil end
        end
    end
end)

-- [25] ANTIAFK WEAPON
task.spawn(function()
    while task.wait(1) do
        if CFG.AntiAFKWeapon then
            pcall(function()
                local c = LP.Character
                if c and not c:FindFirstChildWhichIsA("Tool") then
                    local backpack = LP:FindFirstChild("Backpack")
                    if backpack then
                        local t = backpack:FindFirstChildWhichIsA("Tool")
                        if t then t.Parent = c end
                    end
                end
            end)
        end
    end
end)

-- [26] FLY V5
local flyVel, flyGyro
local function flySetStatus(txt, color)
    if flyStatus then flyStatus.Text = txt; flyStatus.TextColor3 = color or T.Sub end
end

function ToggleFly(on)
    if flyVel then pcall(function() flyVel:Destroy() end); flyVel = nil end
    if flyGyro then pcall(function() flyGyro:Destroy() end); flyGyro = nil end
    if not on then
        flySetStatus("Modo: standby", T.Sub)
        local hum = LP.Character and LP.Character:FindFirstChildOfClass("Humanoid")
        if hum then pcall(function() hum.PlatformStand = false end) end
        return
    end
    local char = LP.Character
    if not char then return end
    local hrp = char:FindFirstChild("HumanoidRootPart")
    local hum = char:FindFirstChildOfClass("Humanoid")
    if not hrp or not hum then return end
    pcall(function() hrp:SetNetworkOwner(LP) end)
    pcall(function() hum.PlatformStand = true end)
    hrp.Anchored = false
    if flyMode == "physics" then
        flyVel = Instance.new("BodyVelocity")
        flyVel.MaxForce = Vector3.new(1e5, 1e5, 1e5)
        flyVel.Velocity = Vector3.zero; flyVel.P = 2000
        flyVel.Parent = hrp
        flyGyro = Instance.new("BodyGyro")
        flyGyro.MaxTorque = Vector3.new(1e5, 1e5, 1e5)
        flyGyro.P = 5000; flyGyro.D = 200
        flyGyro.CFrame = hrp.CFrame
        flyGyro.Parent = hrp
        flySetStatus("Modo: Physics", T.Acc)
    else
        if CFG.FlyStealth then flySetStatus("Modo: CFrame Stealth ✓", T.Green)
        else flySetStatus("Modo: CFrame (puede rubber-band)", T.Gold) end
    end
end

-- [26.5] SPEED V3
local speedBV = nil
local speedMode = "walkspeed"
local speedResets = 0
local speedResetWindow = 0
local speedLastPos = nil
local speedStuckCounter = 0

local function speedSetStatus(txt, color)
    if speedStatus then speedStatus.Text = txt; speedStatus.TextColor3 = color or T.Sub end
end

local function getMoveDir(hum)
    local md = hum.MoveDirection
    if md.Magnitude > 0.1 then return Vector3.new(md.X, 0, md.Z).Unit end
    local cam = WS.CurrentCamera
    if not cam then return Vector3.zero end
    local v = Vector3.zero
    if UIS:IsKeyDown(Enum.KeyCode.W) then v += cam.CFrame.LookVector end
    if UIS:IsKeyDown(Enum.KeyCode.S) then v -= cam.CFrame.LookVector end
    if UIS:IsKeyDown(Enum.KeyCode.A) then v -= cam.CFrame.RightVector end
    if UIS:IsKeyDown(Enum.KeyCode.D) then v += cam.CFrame.RightVector end
    return Vector3.new(v.X, 0, v.Z)
end

local function ensureSpeedBV(hrp)
    if speedBV and speedBV.Parent == hrp then return speedBV end
    if speedBV then pcall(function() speedBV:Destroy() end) end
    speedBV = Instance.new("BodyVelocity")
    speedBV.MaxForce = Vector3.new(1e6, 0, 1e6)
    speedBV.P = 1250; speedBV.Velocity = Vector3.zero
    speedBV.Parent = hrp
    return speedBV
end

function ToggleSpeed(on)
    speedResets = 0; speedStuckCounter = 0; speedMode = "walkspeed"
    if not on then
        if speedBV then pcall(function() speedBV:Destroy() end); speedBV = nil end
        local hum = LP.Character and LP.Character:FindFirstChildOfClass("Humanoid")
        if hum then pcall(function() hum.WalkSpeed = 16 end) end
        speedSetStatus("Modo: standby", T.Sub)
        return
    end
    speedSetStatus("Modo: WalkSpeed", T.Gold)
end

function UpdateSpeed()
    if not CFG.Speed then return end
    local hum = LP.Character and LP.Character:FindFirstChildOfClass("Humanoid")
    if hum and not CFG.Fly and speedMode == "walkspeed" then
        hum.WalkSpeed = CFG.SpeedValue
    end
end

RS.RenderStepped:Connect(function(dt)
    if not CFG.Speed or CFG.Fly then
        if speedBV then pcall(function() speedBV:Destroy() end); speedBV = nil end
        return
    end
    local char = LP.Character
    if not char then return end
    local hum = char:FindFirstChildOfClass("Humanoid")
    local hrp = char:FindFirstChild("HumanoidRootPart")
    if not hum or not hrp then return end
    local now = os.clock()

    if speedMode == "walkspeed" then
        local ws = CFG.SpeedValue
        if math.abs(hum.WalkSpeed - ws) > 1 then
            speedResets = speedResets + 1
            hum.WalkSpeed = ws
            if now - speedResetWindow > 1.5 then speedResets = 0; speedResetWindow = now end
            if speedResets > 12 then
                speedMode = "velocity"; speedResets = 0
                ensureSpeedBV(hrp)
                speedSetStatus("Modo: BodyVelocity", T.Blue)
                Notify("Speed", "WalkSpeed reset → BodyVelocity", T.Gold)
            end
        end
    elseif speedMode == "velocity" then
        if hum.WalkSpeed ~= 16 then hum.WalkSpeed = 16 end
        ensureSpeedBV(hrp)
        local md = getMoveDir(hum)
        speedBV.Velocity = md.Magnitude > 0.1 and md.Unit * CFG.SpeedValue or Vector3.zero
        if speedLastPos then
            local actualMove = (hrp.Position - speedLastPos).Magnitude
            if md.Magnitude > 0.1 and actualMove < 0.5 then
                speedStuckCounter = speedStuckCounter + 1
                if speedStuckCounter > 30 then
                    speedMode = "cframe"; speedStuckCounter = 0
                    if speedBV then pcall(function() speedBV:Destroy() end); speedBV = nil end
                    speedSetStatus("Modo: CFrame (bypass)", T.Red)
                    Notify("Speed", "BV no funciona → CFrame", T.Red)
                end
            else
                speedStuckCounter = math.max(0, speedStuckCounter - 1)
            end
        end
        speedLastPos = hrp.Position
    elseif speedMode == "cframe" then
        if hum.WalkSpeed ~= 16 then hum.WalkSpeed = 16 end
        local md = getMoveDir(hum)
        if md.Magnitude > 0.1 then
            local delta = md.Unit * CFG.SpeedValue * dt
            local maxStep = math.min(2.5, CFG.SpeedValue * dt * 1.5)
            if delta.Magnitude > maxStep then delta = delta.Unit * maxStep end
            hrp.CFrame = hrp.CFrame + delta
        end
        if speedBV then pcall(function() speedBV:Destroy() end); speedBV = nil end
    end
end)

-- [27] PLAYER MGMT
local function setupPlayer(pl)
    if pl == LP then return end
    applyESP(pl)
    pl.CharacterAdded:Connect(function()
        task.wait(0.6); clearESP(pl); applyESP(pl)
    end)
    pl.CharacterRemoving:Connect(function() clearESP(pl) end)
end
for _, pl in ipairs(P:GetPlayers()) do setupPlayer(pl) end
P.PlayerAdded:Connect(setupPlayer)
P.PlayerRemoving:Connect(function(pl) clearESP(pl) end)

LP.CharacterAdded:Connect(function(char)
    task.wait(1.0)
    if CFG.Fly then ToggleFly(true); joyFrame.Visible = true end
    if CFG.FlyCar then task.wait(1.0); ToggleFlyCar(true) end
    if CFG.Speed then task.wait(0.2); ToggleSpeed(true) end
    if CFG.FastReload then task.wait(0.5); pcall(setupFastReload) end
    if CFG.Invisible then
        for _, p in ipairs(char:GetDescendants()) do
            if p:IsA("BasePart") then pcall(function() p.LocalTransparencyModifier = 1 end) end
        end
    end
end)

-- [28] ESP LOOP
RS.Heartbeat:Connect(function()
    for pl, data in pairs(espData) do
        if data.lbl and pl.Character then
            local myH = LP.Character and LP.Character:FindFirstChild("HumanoidRootPart")
            local th = pl.Character:FindFirstChild("HumanoidRootPart")
            local hum = pl.Character:FindFirstChildOfClass("Humanoid")
            if myH and th and hum then
                local txt = {}
                if CFG.ESPName then table.insert(txt, pl.Name) end
                if CFG.ESPHealth then table.insert(txt, "❤ "..math.floor(hum.Health)) end
                if CFG.ESPDist then
                    table.insert(txt, "📏 "..math.floor((myH.Position - th.Position).Magnitude).."m")
                end
                data.lbl.Text = table.concat(txt, " | ")
                if data.hpFill then
                    local frac = math.clamp(hum.Health / math.max(hum.MaxHealth, 1), 0, 1)
                    data.hpFill.Size = UDim2.new(1, 0, frac, 0)
                    data.hpFill.BackgroundColor3 = frac > 0.5 and T.Green or (frac > 0.25 and T.Gold or T.Red)
                end
            end
        end
    end
end)

-- [29] FLY MOVEMENT + PROTECCIONES
RS.RenderStepped:Connect(function(dt)
    if CFG.Fly then
        local char = LP.Character
        local hrp = char and char:FindFirstChild("HumanoidRootPart")
        local hum = char and char:FindFirstChildOfClass("Humanoid")

        if not hrp or not hum then
            if flyVel then pcall(function() flyVel:Destroy() end); flyVel = nil end
            if flyGyro then pcall(function() flyGyro:Destroy() end); flyGyro = nil end
            CFG.Fly = false; joyFrame.Visible = false
            flySetStatus("Modo: standby", T.Sub)
            return
        end

        if not hum.PlatformStand then pcall(function() hum.PlatformStand = true end) end
        if hrp.Anchored then hrp.Anchored = false end

        local cam = WS.CurrentCamera
        local v = Vector3.zero
        if cam then
            if UIS:IsKeyDown(Enum.KeyCode.W) then v += cam.CFrame.LookVector end
            if UIS:IsKeyDown(Enum.KeyCode.S) then v -= cam.CFrame.LookVector end
            if UIS:IsKeyDown(Enum.KeyCode.A) then v -= cam.CFrame.RightVector end
            if UIS:IsKeyDown(Enum.KeyCode.D) then v += cam.CFrame.RightVector end
            if joyVec.Magnitude > 0.05 then
                v += cam.CFrame.LookVector * (-joyVec.Y)
                v += cam.CFrame.RightVector * joyVec.X
            end
            if UIS:IsKeyDown(Enum.KeyCode.Space) then v += Vector3.yAxis end
            if UIS:IsKeyDown(Enum.KeyCode.LeftControl) then v -= Vector3.yAxis end
        end

        if flyMode == "cframe" then
            if v.Magnitude > 0 then
                local moveDelta = v.Unit * CFG.FlySpeed * dt
                if CFG.FlyStealth then
                    local maxStep = CFG.FlyStealthStep or 0.6
                    if moveDelta.Magnitude > maxStep then moveDelta = moveDelta.Unit * maxStep end
                elseif moveDelta.Magnitude > 3 then moveDelta = moveDelta.Unit * 3 end
                hrp.CFrame = hrp.CFrame + moveDelta
            end
            hrp.AssemblyLinearVelocity = Vector3.zero
            hrp.AssemblyAngularVelocity = Vector3.zero
        elseif flyMode == "physics" and flyVel and flyGyro then
            if flyVel.Parent ~= hrp then
                pcall(function() flyVel:Destroy() end); flyVel = nil
                pcall(function() flyGyro:Destroy() end); flyGyro = nil
                flyVel = Instance.new("BodyVelocity")
                flyVel.MaxForce = Vector3.new(1e5, 1e5, 1e5)
                flyVel.Velocity = Vector3.zero; flyVel.P = 2000
                flyVel.Parent = hrp
                flyGyro = Instance.new("BodyGyro")
                flyGyro.MaxTorque = Vector3.new(1e5, 1e5, 1e5)
                flyGyro.P = 5000; flyGyro.D = 200
                flyGyro.CFrame = hrp.CFrame
                flyGyro.Parent = hrp
            end
            flyVel.Velocity = v.Magnitude > 0 and v.Unit * CFG.FlySpeed or Vector3.zero
            flyGyro.CFrame = cam and cam.CFrame or hrp.CFrame
        end
    end

    if CFG.AntiRagdoll and not CFG.Fly then
        local c = LP.Character
        if c then
            local h = c:FindFirstChildOfClass("Humanoid")
            if h and (h.PlatformStand or h:GetState() == Enum.HumanoidStateType.Physics) then
                pcall(function() h.PlatformStand = false; h:ChangeState(Enum.HumanoidStateType.GettingUp) end)
            end
        end
    end
    if CFG.AntiFling and not CFG.Fly then
        local h = LP.Character and LP.Character:FindFirstChild("HumanoidRootPart")
        if h and h.Velocity.Magnitude > 150 then h.Velocity = Vector3.zero end
    end
    if CFG.Noclip then
        local c = LP.Character
        if c then
            for _, p in ipairs(c:GetDescendants()) do
                if p:IsA("BasePart") and p.CanCollide then
                    pcall(function() p.CanCollide = false end)
                end
            end
        end
    end
end)

-- [30] BACKGROUND
task.spawn(function()
    while task.wait(0.4) do
        if CFG.AntiVoid then
            local h = LP.Character and LP.Character:FindFirstChild("HumanoidRootPart")
            if h and h.Position.Y < -50 then
                h.CFrame = CFrame.new(h.Position.X, 50, h.Position.Z)
            end
        end
    end
end)

task.spawn(function()
    while task.wait(0.5) do
        if CFG.AutoSteal then
            local myH = LP.Character and LP.Character:FindFirstChild("HumanoidRootPart")
            if myH then
                for _, o in ipairs(WS:GetDescendants()) do
                    if o:IsA("ProximityPrompt") and o.Enabled then
                        local par = o.Parent
                        if par and par:IsA("BasePart") and (par.Position - myH.Position).Magnitude < 15 then
                            pcall(function() fireproximityprompt(o) end)
                        end
                    end
                end
            end
        end
    end
end)

UIS.JumpRequest:Connect(function()
    if CFG.InfJump then
        local h = LP.Character and LP.Character:FindFirstChildOfClass("Humanoid")
        if h then pcall(function() h:ChangeState(Enum.HumanoidStateType.Jumping) end) end
    end
end)

LP.Idled:Connect(function()
    if CFG.AntiAFK then
        pcall(function() VU:CaptureController(); VU:ClickButton2(Vector2.new()) end)
    end
end)

-- [31] HUD
local hudGui = Instance.new("ScreenGui", PG)
hudGui.ResetOnSpawn = false; hudGui.DisplayOrder = 998; hudGui.IgnoreGuiInset = true
local hud = Instance.new("Frame", hudGui)
hud.Size = UDim2.new(0, 230, 0, 24); hud.Position = UDim2.new(1, -240, 0, 10)
hud.BackgroundColor3 = T.Card; hud.BackgroundTransparency = 0.15; hud.BorderSizePixel = 0
Instance.new("UICorner", hud).CornerRadius = UDim.new(0, 8)
local hudStroke = Instance.new("UIStroke", hud)
hudStroke.Color = T.Acc; hudStroke.Thickness = 1; hudStroke.Transparency = 0.5
local hudLbl = Instance.new("TextLabel", hud)
hudLbl.Size = UDim2.fromScale(1,1); hudLbl.BackgroundTransparency = 1
hudLbl.Text = "⚡ -- FPS | --ms | -- p | · · | 🔫 0"
hudLbl.TextColor3 = T.Text; hudLbl.Font = Enum.Font.GothamBold; hudLbl.TextSize = 8

local hdrag, hds, hps = false, nil, nil
hud.InputBegan:Connect(function(i)
    if i.UserInputType == Enum.UserInputType.MouseButton1 or i.UserInputType == Enum.UserInputType.Touch then
        hdrag = true; hds = i.Position; hps = hud.Position
    end
end)
UIS.InputChanged:Connect(function(i)
    if hdrag and (i.UserInputType == Enum.UserInputType.MouseMovement or i.UserInputType == Enum.UserInputType.Touch) then
        local d = i.Position - hds
        hud.Position = UDim2.new(hps.X.Scale, hps.X.Offset + d.X, hps.Y.Scale, hps.Y.Offset + d.Y)
    end
end)
UIS.InputEnded:Connect(function(i)
    if i.UserInputType == Enum.UserInputType.MouseButton1 or i.UserInputType == Enum.UserInputType.Touch then hdrag = false end
end)

local fpsFrameCount = 0
local fpsWindowTime = 0
local fpsValue = 60
RS.RenderStepped:Connect(function(dt)
    fpsFrameCount = fpsFrameCount + 1
    fpsWindowTime = fpsWindowTime + dt
    if fpsWindowTime >= 0.5 then
        if fpsWindowTime > 0 then
            fpsValue = math.clamp(math.floor(fpsFrameCount / fpsWindowTime + 0.5), 1, 300)
        end
        fpsFrameCount = 0
        fpsWindowTime = 0
    end
end)

task.spawn(function()
    while task.wait(0.5) do
        local ping = 0
        pcall(function()
            local stat = ST.Network.ServerStatsItem["Data Ping"]
            if stat then ping = math.floor(stat:GetValue()) end
        end)
        local hbCount = 0
        for _ in pairs(hitboxConns) do hbCount = hbCount + 1 end
        local aimState
        if CFG.AimActive and CFG.AimHasTarget then aimState = "🎯"
        elseif CFG.AimActive then aimState = "◎"
        else aimState = "·" end
        local flyState
        if CFG.Fly then flyState = "✈"
        elseif CFG.FlyCar then flyState = "🚗"
        else flyState = "·" end
        hudLbl.Text = string.format("⚡ %d FPS | %dms | %d p | %s %s | 🔫 %d",
            fpsValue, ping, #P:GetPlayers(), aimState, flyState, CFG.AutoShootCount)
        if hbCount > 0 then
            hudLbl.TextColor3 = T.Red; hudStroke.Color = T.Red
        else
            hudLbl.TextColor3 = T.Text; hudStroke.Color = T.Acc
        end
    end
end)

-- [32] FLOATING BUTTON
local floatBtn = Instance.new("TextButton", GUI)
floatBtn.Size = UDim2.new(0, 34, 0, 34); floatBtn.Position = UDim2.new(0, 14, 0.5, -17)
floatBtn.BackgroundColor3 = T.Card; floatBtn.Text = "V37"; floatBtn.TextColor3 = T.Acc
floatBtn.Font = Enum.Font.GothamBold; floatBtn.TextSize = 9
floatBtn.Visible = false; floatBtn.ZIndex = 10000
Instance.new("UICorner", floatBtn).CornerRadius = UDim.new(0, 17)
Instance.new("UIStroke", floatBtn).Color = T.Acc

close.MouseButton1Click:Connect(function() main.Visible = false; floatBtn.Visible = true end)
floatBtn.MouseButton1Click:Connect(function() main.Visible = true; floatBtn.Visible = false end)

UIS.InputBegan:Connect(function(i, gp)
    if gp then return end
    if i.KeyCode == Enum.KeyCode.RightShift then
        main.Visible = not main.Visible
        floatBtn.Visible = not main.Visible
    end
end)

-- [CLEANUP]
_G.ADHubCleanup = function()
    pcall(StopAim)
    pcall(function() ToggleFly(false) end)
    pcall(function() ToggleFlyCar(false) end)
    pcall(function() ToggleSpeed(false) end)
    pcall(function() ToggleTriggerBot(false) end)
    pcall(restoreAllHitboxes)
    pcall(function() applyFullbright(false) end)
    pcall(function() applyFPSBoost(false) end)
    for pl in pairs(espData) do clearESP(pl) end
    for _, g in ipairs(PG:GetChildren()) do
        if g:IsA("ScreenGui") then pcall(function() g:Destroy() end) end
    end
end

-- [33] INIT
Notify("V.37", "Fly Car V4 + Hitbox V13 ✓", T.Green)
task.delay(0.8, function() Notify("FLY CAR V4", "🚗 Check consola F9: Parts/N Anchored", T.Green) end)
task.delay(1.6, function() Notify("HITBOX V13", "⬛ Usa DIAGNÓSTICO POR JUGADOR si no aplica", T.Blue) end)
task.delay(2.4, function() Notify("TIP", "RightShift oculta · MANTENER CANCOLLIDE si Touched falla", T.Acc) end)
