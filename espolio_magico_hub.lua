
local Players           = game:GetService("Players")
local RunService        = game:GetService("RunService")
local TweenService      = game:GetService("TweenService")
local UserInputService   = game:GetService("UserInputService")
local VirtualUser       = game:GetService("VirtualUser")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Workspace         = game:GetService("Workspace")
local CoreGui           = game:GetService("CoreGui")

local LocalPlayer = Players.LocalPlayer
local Camera      = Workspace.CurrentCamera


local S = {
    GodMode       = false,
    Speed         = false,
    SpeedValue    = 60,
    Fly           = false,
    FlySpeed      = 70,
    AutoFarm      = false,
    AntiAFK       = true,
    AutoRebirth   = false,
    AirWalk       = false,
    AirHeight     = 20,
    NoClip        = false,
    ESP           = false,
    InstaKill     = false,
    InfJump       = false,
    UITransparency= 0.15,
    FarmRange     = 2000,
    AttackDelay   = 0.05,
    TPOffset      = Vector3.new(0, 6, 0),
}

local Char, Hum, HRP

local function hookChar(c)
    Char = c
    Hum  = c:WaitForChild("Humanoid", 9e9)
    HRP  = c:WaitForChild("HumanoidRootPart", 9e9)
end
if LocalPlayer.Character then hookChar(LocalPlayer.Character) end
LocalPlayer.CharacterAdded:Connect(function(c)
    task.wait(0.4)
    hookChar(c)
end)

local function alive()
    return Char and Hum and HRP and Hum.Health > 0 and HRP.Parent ~= nil
end

local function notify(title, text, dur)
    pcall(function()
        game:GetService("StarterGui"):SetCore("SendNotification", {
            Title = title, Text = text, Duration = dur or 3
        })
    end)
end


local parentGui = (gethui and gethui()) or (syn and syn.protect_gui and CoreGui) or CoreGui
pcall(function()
    for _, v in ipairs(parentGui:GetChildren()) do
        if v.Name == "EspolioMagicoHub" then v:Destroy() end
    end
end)

local ScreenGui = Instance.new("ScreenGui")
ScreenGui.Name = "EspolioMagicoHub"
ScreenGui.ResetOnSpawn = false
ScreenGui.IgnoreGuiInset = true
ScreenGui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
ScreenGui.DisplayOrder = 9999
if syn and syn.protect_gui then pcall(syn.protect_gui, ScreenGui) end
ScreenGui.Parent = parentGui

local isMobile = UserInputService.TouchEnabled and not UserInputService.KeyboardEnabled

local THEME = {
    BG      = Color3.fromRGB(18, 18, 26),
    BG2     = Color3.fromRGB(26, 26, 38),
    Accent  = Color3.fromRGB(150, 80, 255),
    Accent2 = Color3.fromRGB(90, 160, 255),
    Text    = Color3.fromRGB(240, 240, 250),
    Sub     = Color3.fromRGB(160, 160, 180),
    On      = Color3.fromRGB(90, 220, 140),
    Off     = Color3.fromRGB(70, 70, 88),
}

local function corner(p, r)
    local c = Instance.new("UICorner")
    c.CornerRadius = UDim.new(0, r or 10)
    c.Parent = p
    return c
end
local function stroke(p, col, t)
    local s = Instance.new("UIStroke")
    s.Color = col or THEME.Accent
    s.Thickness = t or 1
    s.Transparency = 0.4
    s.Parent = p
    return s
end
local function gradient(p, a, b, rot)
    local g = Instance.new("UIGradient")
    g.Color = ColorSequence.new(a, b)
    g.Rotation = rot or 45
    g.Parent = p
    return g
end

-- Lista de objetos que respondem ao slider de transparência
local transparentObjects = {}   -- { {obj=, base=} }
local function reg(obj, base)
    table.insert(transparentObjects, { obj = obj, base = base })
end
local function applyTransparency()
    for _, d in ipairs(transparentObjects) do
        if d.obj and d.obj.Parent then
            local v = math.clamp(d.base + S.UITransparency, 0, 1)
            pcall(function() d.obj.BackgroundTransparency = v end)
        end
    end
end

-- Janela principal
local Main = Instance.new("Frame")
Main.Name = "Main"
Main.AnchorPoint = Vector2.new(0.5, 0.5)
Main.Position = UDim2.fromScale(0.5, 0.5)
Main.Size = isMobile and UDim2.fromOffset(360, 400) or UDim2.fromOffset(470, 470)
Main.BackgroundColor3 = THEME.BG
Main.BorderSizePixel = 0
Main.Active = true
Main.Parent = ScreenGui
corner(Main, 16)
stroke(Main, THEME.Accent, 1.5)
reg(Main, 0.05)

local Shadow = Instance.new("ImageLabel")
Shadow.BackgroundTransparency = 1
Shadow.Image = "rbxassetid://5554236805"
Shadow.ImageColor3 = Color3.new(0, 0, 0)
Shadow.ImageTransparency = 0.5
Shadow.ScaleType = Enum.ScaleType.Slice
Shadow.SliceCenter = Rect.new(23, 23, 277, 277)
Shadow.Size = UDim2.new(1, 40, 1, 40)
Shadow.Position = UDim2.new(0, -20, 0, -20)
Shadow.ZIndex = 0
Shadow.Parent = Main

-- Barra de título
local Top = Instance.new("Frame")
Top.Size = UDim2.new(1, 0, 0, 44)
Top.BackgroundColor3 = THEME.BG2
Top.BorderSizePixel = 0
Top.Parent = Main
corner(Top, 16)
gradient(Top, THEME.Accent, THEME.Accent2, 0)
reg(Top, 0.15)

local TopFix = Instance.new("Frame")
TopFix.Size = UDim2.new(1, 0, 0, 16)
TopFix.Position = UDim2.new(0, 0, 1, -16)
TopFix.BackgroundColor3 = THEME.BG
TopFix.BorderSizePixel = 0
TopFix.Parent = Top
reg(TopFix, 0.05)

local Title = Instance.new("TextLabel")
Title.BackgroundTransparency = 1
Title.Position = UDim2.new(0, 14, 0, 0)
Title.Size = UDim2.new(1, -110, 0, 44)
Title.Font = Enum.Font.GothamBold
Title.Text = "ESPÓLIO MÁGICO HUB"
Title.TextColor3 = THEME.Text
Title.TextSize = isMobile and 15 or 17
Title.TextXAlignment = Enum.TextXAlignment.Left
Title.Parent = Top

local function topBtn(txt, xOff, col)
    local b = Instance.new("TextButton")
    b.Size = UDim2.fromOffset(28, 28)
    b.Position = UDim2.new(1, xOff, 0, 8)
    b.BackgroundColor3 = col
    b.Text = txt
    b.Font = Enum.Font.GothamBold
    b.TextSize = 16
    b.TextColor3 = Color3.new(1, 1, 1)
    b.AutoButtonColor = true
    b.Parent = Top
    corner(b, 8)
    return b
end
local BtnMin   = topBtn("—", -70, Color3.fromRGB(255, 180, 60))
local BtnClose = topBtn("X", -36, Color3.fromRGB(235, 70, 90))

-- Arrastar (mouse + touch)
do
    local dragging, dragStart, startPos = false, nil, nil
    local function begin(input)
        dragging = true
        dragStart = input.Position
        startPos = Main.Position
    end
    Top.InputBegan:Connect(function(i)
        if i.UserInputType == Enum.UserInputType.MouseButton1 or i.UserInputType == Enum.UserInputType.Touch then
            begin(i)
            i.Changed:Connect(function()
                if i.UserInputState == Enum.UserInputState.End then dragging = false end
            end)
        end
    end)
    UserInputService.InputChanged:Connect(function(i)
        if dragging and (i.UserInputType == Enum.UserInputType.MouseMovement or i.UserInputType == Enum.UserInputType.Touch) then
            local d = i.Position - dragStart
            Main.Position = UDim2.new(startPos.X.Scale, startPos.X.Offset + d.X, startPos.Y.Scale, startPos.Y.Offset + d.Y)
        end
    end)
end

-- Abas
local TabBar = Instance.new("Frame")
TabBar.Position = UDim2.new(0, 10, 0, 52)
TabBar.Size = UDim2.new(1, -20, 0, 34)
TabBar.BackgroundColor3 = THEME.BG2
TabBar.BorderSizePixel = 0
TabBar.Parent = Main
corner(TabBar, 10)
reg(TabBar, 0.15)

local TabLayout = Instance.new("UIListLayout")
TabLayout.FillDirection = Enum.FillDirection.Horizontal
TabLayout.Padding = UDim.new(0, 4)
TabLayout.SortOrder = Enum.SortOrder.LayoutOrder
TabLayout.VerticalAlignment = Enum.VerticalAlignment.Center
TabLayout.Parent = TabBar
local TabPad = Instance.new("UIPadding")
TabPad.PaddingLeft = UDim.new(0, 4)
TabPad.Parent = TabBar

local Pages = Instance.new("Frame")
Pages.Position = UDim2.new(0, 10, 0, 94)
Pages.Size = UDim2.new(1, -20, 1, -104)
Pages.BackgroundTransparency = 1
Pages.Parent = Main

local tabs, currentPage = {}, nil

local function makeTab(name)
    local btn = Instance.new("TextButton")
    btn.Size = UDim2.new(0, isMobile and 82 or 108, 1, -8)
    btn.BackgroundColor3 = THEME.Off
    btn.Text = name
    btn.Font = Enum.Font.GothamSemibold
    btn.TextSize = isMobile and 12 or 13
    btn.TextColor3 = THEME.Sub
    btn.Parent = TabBar
    corner(btn, 8)

    local page = Instance.new("ScrollingFrame")
    page.Size = UDim2.fromScale(1, 1)
    page.BackgroundTransparency = 1
    page.BorderSizePixel = 0
    page.ScrollBarThickness = 4
    page.ScrollBarImageColor3 = THEME.Accent
    page.CanvasSize = UDim2.new()
    page.AutomaticCanvasSize = Enum.AutomaticSize.Y
    page.ScrollingDirection = Enum.ScrollingDirection.Y
    page.Visible = false
    page.Parent = Pages

    local l = Instance.new("UIListLayout")
    l.Padding = UDim.new(0, 8)
    l.SortOrder = Enum.SortOrder.LayoutOrder
    l.Parent = page
    local p = Instance.new("UIPadding")
    p.PaddingTop = UDim.new(0, 2)
    p.PaddingBottom = UDim.new(0, 10)
    p.PaddingRight = UDim.new(0, 6)
    p.Parent = page

    local function select()
        for _, t in ipairs(tabs) do
            t.page.Visible = false
            t.btn.BackgroundColor3 = THEME.Off
            t.btn.TextColor3 = THEME.Sub
        end
        page.Visible = true
        btn.BackgroundColor3 = THEME.Accent
        btn.TextColor3 = Color3.new(1, 1, 1)
        currentPage = page
    end
    btn.MouseButton1Click:Connect(select)
    table.insert(tabs, { btn = btn, page = page, select = select })
    return page, select
end

-- Componentes
local function Toggle(page, text, default, callback)
    local f = Instance.new("Frame")
    f.Size = UDim2.new(1, 0, 0, 42)
    f.BackgroundColor3 = THEME.BG2
    f.BorderSizePixel = 0
    f.Parent = page
    corner(f, 10)
    reg(f, 0.15)

    local lbl = Instance.new("TextLabel")
    lbl.BackgroundTransparency = 1
    lbl.Position = UDim2.new(0, 12, 0, 0)
    lbl.Size = UDim2.new(1, -80, 1, 0)
    lbl.Font = Enum.Font.GothamSemibold
    lbl.Text = text
    lbl.TextColor3 = THEME.Text
    lbl.TextSize = isMobile and 13 or 14
    lbl.TextXAlignment = Enum.TextXAlignment.Left
    lbl.Parent = f

    local track = Instance.new("TextButton")
    track.Size = UDim2.fromOffset(50, 26)
    track.Position = UDim2.new(1, -62, 0.5, -13)
    track.BackgroundColor3 = default and THEME.On or THEME.Off
    track.Text = ""
    track.AutoButtonColor = false
    track.Parent = f
    corner(track, 13)

    local knob = Instance.new("Frame")
    knob.Size = UDim2.fromOffset(20, 20)
    knob.Position = default and UDim2.new(1, -23, 0.5, -10) or UDim2.new(0, 3, 0.5, -10)
    knob.BackgroundColor3 = Color3.new(1, 1, 1)
    knob.BorderSizePixel = 0
    knob.Parent = track
    corner(knob, 10)

    local state = default
    local function set(v)
        state = v
        TweenService:Create(track, TweenInfo.new(0.16), {
            BackgroundColor3 = v and THEME.On or THEME.Off
        }):Play()
        TweenService:Create(knob, TweenInfo.new(0.16), {
            Position = v and UDim2.new(1, -23, 0.5, -10) or UDim2.new(0, 3, 0.5, -10)
        }):Play()
        task.spawn(function() pcall(callback, v) end)
    end
    track.MouseButton1Click:Connect(function() set(not state) end)
    return set
end

local function Slider(page, text, min, max, default, suffix, callback)
    local f = Instance.new("Frame")
    f.Size = UDim2.new(1, 0, 0, 56)
    f.BackgroundColor3 = THEME.BG2
    f.BorderSizePixel = 0
    f.Parent = page
    corner(f, 10)
    reg(f, 0.15)

    local lbl = Instance.new("TextLabel")
    lbl.BackgroundTransparency = 1
    lbl.Position = UDim2.new(0, 12, 0, 6)
    lbl.Size = UDim2.new(1, -24, 0, 18)
    lbl.Font = Enum.Font.GothamSemibold
    lbl.Text = text
    lbl.TextColor3 = THEME.Text
    lbl.TextSize = isMobile and 13 or 14
    lbl.TextXAlignment = Enum.TextXAlignment.Left
    lbl.Parent = f

    local val = Instance.new("TextLabel")
    val.BackgroundTransparency = 1
    val.Position = UDim2.new(1, -84, 0, 6)
    val.Size = UDim2.fromOffset(72, 18)
    val.Font = Enum.Font.GothamBold
    val.Text = tostring(default) .. (suffix or "")
    val.TextColor3 = THEME.Accent2
    val.TextSize = isMobile and 12 or 13
    val.TextXAlignment = Enum.TextXAlignment.Right
    val.Parent = f

    local bar = Instance.new("TextButton")
    bar.Position = UDim2.new(0, 12, 0, 34)
    bar.Size = UDim2.new(1, -24, 0, 12)
    bar.BackgroundColor3 = THEME.Off
    bar.Text = ""
    bar.AutoButtonColor = false
    bar.Parent = f
    corner(bar, 6)

    local fill = Instance.new("Frame")
    fill.Size = UDim2.fromScale((default - min) / (max - min), 1)
    fill.BackgroundColor3 = THEME.Accent
    fill.BorderSizePixel = 0
    fill.Parent = bar
    corner(fill, 6)
    gradient(fill, THEME.Accent, THEME.Accent2, 0)

    local knob = Instance.new("Frame")
    knob.AnchorPoint = Vector2.new(0.5, 0.5)
    knob.Position = UDim2.new((default - min) / (max - min), 0, 0.5, 0)
    knob.Size = UDim2.fromOffset(18, 18)
    knob.BackgroundColor3 = Color3.new(1, 1, 1)
    knob.BorderSizePixel = 0
    knob.ZIndex = 3
    knob.Parent = bar
    corner(knob, 9)

    local decimals = (max - min) <= 2
    local function setFromScale(a)
        a = math.clamp(a, 0, 1)
        local v = min + (max - min) * a
        if decimals then v = math.floor(v * 100 + 0.5) / 100 else v = math.floor(v + 0.5) end
        fill.Size = UDim2.fromScale(a, 1)
        knob.Position = UDim2.new(a, 0, 0.5, 0)
        val.Text = tostring(v) .. (suffix or "")
        pcall(callback, v)
    end

    local dragging = false
    local function update(input)
        local a = (input.Position.X - bar.AbsolutePosition.X) / bar.AbsoluteSize.X
        setFromScale(a)
    end
    bar.InputBegan:Connect(function(i)
        if i.UserInputType == Enum.UserInputType.MouseButton1 or i.UserInputType == Enum.UserInputType.Touch then
            dragging = true
            update(i)
        end
    end)
    UserInputService.InputChanged:Connect(function(i)
        if dragging and (i.UserInputType == Enum.UserInputType.MouseMovement or i.UserInputType == Enum.UserInputType.Touch) then
            update(i)
        end
    end)
    UserInputService.InputEnded:Connect(function(i)
        if i.UserInputType == Enum.UserInputType.MouseButton1 or i.UserInputType == Enum.UserInputType.Touch then
            dragging = false
        end
    end)
    return setFromScale
end

local function Button(page, text, callback)
    local b = Instance.new("TextButton")
    b.Size = UDim2.new(1, 0, 0, 40)
    b.BackgroundColor3 = THEME.Accent
    b.Text = text
    b.Font = Enum.Font.GothamBold
    b.TextSize = isMobile and 13 or 14
    b.TextColor3 = Color3.new(1, 1, 1)
    b.Parent = page
    corner(b, 10)
    gradient(b, THEME.Accent, THEME.Accent2, 25)
    b.MouseButton1Click:Connect(function() task.spawn(function() pcall(callback) end) end)
    return b
end

local function Label(page, text)
    local l = Instance.new("TextLabel")
    l.Size = UDim2.new(1, 0, 0, 22)
    l.BackgroundTransparency = 1
    l.Font = Enum.Font.Gotham
    l.Text = text
    l.TextColor3 = THEME.Sub
    l.TextSize = isMobile and 11 or 12
    l.TextWrapped = true
    l.TextXAlignment = Enum.TextXAlignment.Left
    l.Parent = page
    return l
end

--==================================================================================
-- BOTÃO FLUTUANTE (abrir/fechar) + minimizar
--==================================================================================
local OpenBtn = Instance.new("TextButton")
OpenBtn.Size = UDim2.fromOffset(56, 56)
OpenBtn.Position = UDim2.new(0, 14, 0.35, 0)
OpenBtn.BackgroundColor3 = THEME.Accent
OpenBtn.Text = "EM"
OpenBtn.Font = Enum.Font.GothamBlack
OpenBtn.TextSize = 18
OpenBtn.TextColor3 = Color3.new(1, 1, 1)
OpenBtn.Active = true
OpenBtn.Draggable = true
OpenBtn.Visible = false
OpenBtn.Parent = ScreenGui
corner(OpenBtn, 28)
stroke(OpenBtn, Color3.new(1, 1, 1), 2)
gradient(OpenBtn, THEME.Accent, THEME.Accent2, 45)

OpenBtn.MouseButton1Click:Connect(function()
    Main.Visible = true
    OpenBtn.Visible = false
end)
BtnMin.MouseButton1Click:Connect(function()
    Main.Visible = false
    OpenBtn.Visible = true
end)

--==================================================================================
-- ABAS
--==================================================================================
local pageMain,  selMain  = makeTab("PRINCIPAL")
local pageFarm            = makeTab("FARM")
local pageMove            = makeTab("MOVIMENTO")
local pageVisual          = makeTab("VISUAL")

--==================================================================================
-- GOD MODE
--==================================================================================
local godLoop
local function setGodMode(on)
    S.GodMode = on
    if godLoop then godLoop:Disconnect() godLoop = nil end
    if not on then
        if Char then
            local ff = Char:FindFirstChildOfClass("ForceField")
            if ff then ff:Destroy() end
        end
        if Hum then
            pcall(function()
                Hum.MaxHealth = 100
                Hum.Health = 100
                Hum:SetStateEnabled(Enum.HumanoidStateType.Dead, true)
            end)
        end
        return
    end
    -- Método 1: força vida máxima constante + bloqueia estados de morte
    godLoop = RunService.Heartbeat:Connect(function()
        if not S.GodMode or not alive() then return end
        pcall(function()
            Hum.MaxHealth   = math.huge
            Hum.Health      = math.huge
            Hum.BreakJointsOnDeath = false
            Hum:SetStateEnabled(Enum.HumanoidStateType.Dead, false)
            Hum:SetStateEnabled(Enum.HumanoidStateType.Ragdoll, false)
            Hum:SetStateEnabled(Enum.HumanoidStateType.FallingDown, false)
            local ff = Char:FindFirstChildOfClass("ForceField")
            if not ff then
                ff = Instance.new("ForceField")
                ff.Visible = false
                ff.Parent = Char
            end
        end)
    end)
    -- Método 2 (backup): restaura a vida sempre que o jogo aplicar dano
    task.spawn(function()
        pcall(function()
            local hum = Hum
            hum.HealthChanged:Connect(function()
                if S.GodMode and hum.Health < hum.MaxHealth then
                    hum.Health = hum.MaxHealth
                end
            end)
        end)
    end)
    notify("God Mode", "Ativado", 2)
end

--==================================================================================
-- SPEED (slide de velocidade)
--==================================================================================
local speedLoop
local function setSpeed(on)
    S.Speed = on
    if speedLoop then speedLoop:Disconnect() speedLoop = nil end
    if not on then
        if Hum then pcall(function() Hum.WalkSpeed = 16 end) end
        return
    end
    speedLoop = RunService.Heartbeat:Connect(function()
        if alive() then
            pcall(function() Hum.WalkSpeed = S.SpeedValue end)
        end
    end)
end

--==================================================================================
-- INFINITE JUMP
--==================================================================================
UserInputService.JumpRequest:Connect(function()
    if S.InfJump and alive() then
        pcall(function() Hum:ChangeState(Enum.HumanoidStateType.Jumping) end)
    end
end)

--==================================================================================
-- NOCLIP
--==================================================================================
local noclipLoop
local function setNoClip(on)
    S.NoClip = on
    if noclipLoop then noclipLoop:Disconnect() noclipLoop = nil end
    if on then
        noclipLoop = RunService.Stepped:Connect(function()
            if alive() then
                for _, v in ipairs(Char:GetDescendants()) do
                    if v:IsA("BasePart") and v.CanCollide then
                        v.CanCollide = false
                    end
                end
            end
        end)
    else
        if alive() then
            for _, v in ipairs(Char:GetDescendants()) do
                if v:IsA("BasePart") and v.Name ~= "HumanoidRootPart" then
                    pcall(function() v.CanCollide = true end)
                end
            end
        end
    end
end

--==================================================================================
-- FLY (CFrame — funciona em celular, com botões na tela)
--==================================================================================
local flyLoop, flyGyro, flyVel
local mobileUp, mobileDown = false, false
local FlyPad

local function destroyFlyParts()
    if flyGyro then flyGyro:Destroy() flyGyro = nil end
    if flyVel then flyVel:Destroy() flyVel = nil end
end

local function setFly(on)
    S.Fly = on
    if flyLoop then flyLoop:Disconnect() flyLoop = nil end
    destroyFlyParts()
    if FlyPad then FlyPad.Visible = on end

    if not on then
        if alive() then
            pcall(function()
                Hum.PlatformStand = false
                Hum:ChangeState(Enum.HumanoidStateType.GettingUp)
            end)
        end
        return
    end

    if not alive() then return end
    Hum.PlatformStand = true

    flyLoop = RunService.RenderStepped:Connect(function(dt)
        if not S.Fly or not alive() then return end
        local dir = Vector3.new()
        local cf = Camera.CFrame

        if isMobile then
            -- Direção do joystick / MoveDirection do humanoide
            local md = Hum.MoveDirection
            if md.Magnitude > 0 then
                dir = dir + Vector3.new(md.X, 0, md.Z)
            end
        else
            if UserInputService:IsKeyDown(Enum.KeyCode.W) then dir = dir + cf.LookVector end
            if UserInputService:IsKeyDown(Enum.KeyCode.S) then dir = dir - cf.LookVector end
            if UserInputService:IsKeyDown(Enum.KeyCode.A) then dir = dir - cf.RightVector end
            if UserInputService:IsKeyDown(Enum.KeyCode.D) then dir = dir + cf.RightVector end
            if UserInputService:IsKeyDown(Enum.KeyCode.Space) then dir = dir + Vector3.yAxis end
            if UserInputService:IsKeyDown(Enum.KeyCode.LeftShift) then dir = dir - Vector3.yAxis end
        end

        if mobileUp then dir = dir + Vector3.yAxis end
        if mobileDown then dir = dir - Vector3.yAxis end

        if isMobile and dir.Magnitude > 0 then
            -- reorienta pela câmera para andar "pra onde olha"
            local flat = Vector3.new(dir.X, 0, dir.Z)
            local look = Vector3.new(cf.LookVector.X, 0, cf.LookVector.Z).Unit
            local right = Vector3.new(cf.RightVector.X, 0, cf.RightVector.Z).Unit
            dir = (look * flat.Z * -1 + right * flat.X) + Vector3.new(0, dir.Y, 0)
        end

        local move = (dir.Magnitude > 0 and dir.Unit or Vector3.new()) * S.FlySpeed * dt * 6
        HRP.Velocity = Vector3.new()
        HRP.CFrame = HRP.CFrame + move
        HRP.RotVelocity = Vector3.new()
    end)
end

-- Painel de voo mobile (Subir / Descer)
FlyPad = Instance.new("Frame")
FlyPad.Size = UDim2.fromOffset(76, 160)
FlyPad.Position = UDim2.new(1, -92, 0.42, 0)
FlyPad.BackgroundTransparency = 1
FlyPad.Visible = false
FlyPad.Parent = ScreenGui

local function padBtn(txt, y, onDown)
    local b = Instance.new("TextButton")
    b.Size = UDim2.fromOffset(70, 70)
    b.Position = UDim2.new(0, 0, 0, y)
    b.BackgroundColor3 = THEME.Accent
    b.Text = txt
    b.Font = Enum.Font.GothamBold
    b.TextSize = 22
    b.TextColor3 = Color3.new(1, 1, 1)
    b.Parent = FlyPad
    corner(b, 35)
    stroke(b, Color3.new(1, 1, 1), 1.5)
    b.MouseButton1Down:Connect(function() onDown(true) end)
    b.MouseButton1Up:Connect(function() onDown(false) end)
    b.MouseLeave:Connect(function() onDown(false) end)
    b.TouchLongPress:Connect(function(_, state)
        onDown(state == Enum.UserInputState.Begin)
    end)
    return b
end
padBtn("▲", 0,  function(v) mobileUp = v end)
padBtn("▼", 88, function(v) mobileDown = v end)

--==================================================================================
-- ANDAR NO AR / CHÃO INVISÍVEL (com slider de altura)
--==================================================================================
local airPart, airLoop
local function setAirWalk(on)
    S.AirWalk = on
    if airLoop then airLoop:Disconnect() airLoop = nil end
    if airPart then airPart:Destroy() airPart = nil end
    if not on then return end
    if not alive() then return end

    airPart = Instance.new("Part")
    airPart.Name = "EM_AirFloor"
    airPart.Size = Vector3.new(90, 1, 90)
    airPart.Anchored = true
    airPart.CanCollide = true
    airPart.Transparency = 1     -- chão invisível
    airPart.Material = Enum.Material.SmoothPlastic
    airPart.Parent = Workspace

    -- Sobe o player para a altura escolhida uma vez
    local base = HRP.Position
    HRP.CFrame = CFrame.new(base.X, base.Y + S.AirHeight, base.Z)
    airPart.Position = Vector3.new(base.X, base.Y + S.AirHeight - 3.5, base.Z)

    local lastHeight = S.AirHeight
    airLoop = RunService.Heartbeat:Connect(function()
        if not S.AirWalk or not alive() or not airPart then return end
        local p = HRP.Position
        -- mantém o chão sempre embaixo do jogador
        airPart.Position = Vector3.new(p.X, p.Y - 3.5, p.Z)
        -- se mudou o slider de altura, reposiciona o jogador
        if math.abs(lastHeight - S.AirHeight) > 0.01 then
            local diff = S.AirHeight - lastHeight
            lastHeight = S.AirHeight
            HRP.CFrame = HRP.CFrame + Vector3.new(0, diff, 0)
        end
    end)
end

--==================================================================================
-- ANTI AFK
--==================================================================================
task.spawn(function()
    local ok = pcall(function()
        LocalPlayer.Idled:Connect(function()
            if not S.AntiAFK then return end
            VirtualUser:CaptureController()
            VirtualUser:ClickButton2(Vector2.new())
            task.wait(1)
            VirtualUser:Button2Down(Vector2.new(0, 0), Camera.CFrame)
            task.wait(1)
            VirtualUser:Button2Up(Vector2.new(0, 0), Camera.CFrame)
        end)
    end)
    if not ok then warn("[EM] AntiAFK não pôde ser registrado") end
end)

--==================================================================================
-- DETECÇÃO DE INIMIGOS / NPCs
--==================================================================================
local ENEMY_FOLDER_NAMES = {
    "Enemies", "Mobs", "NPCs", "Npcs", "Monsters", "Inimigos", "Bosses",
    "Enemy", "Mob", "Zombies", "Live", "Entities"
}

local function getEnemyFolders()
    local folders = {}
    for _, n in ipairs(ENEMY_FOLDER_NAMES) do
        local f = Workspace:FindFirstChild(n)
        if f then table.insert(folders, f) end
        for _, child in ipairs(Workspace:GetChildren()) do
            if child:IsA("Folder") and child.Name == n then
                table.insert(folders, child)
            end
        end
    end
    if #folders == 0 then table.insert(folders, Workspace) end
    return folders
end

local function isEnemy(model)
    if not model or not model:IsA("Model") then return false end
    if model == Char then return false end
    if Players:GetPlayerFromCharacter(model) then return false end
    local hum = model:FindFirstChildOfClass("Humanoid")
    local root = model:FindFirstChild("HumanoidRootPart") or model.PrimaryPart or model:FindFirstChild("Head")
    if not hum or not root then return false end
    if hum.Health <= 0 then return false end
    return true
end

local function getEnemies()
    local list = {}
    for _, folder in ipairs(getEnemyFolders()) do
        for _, m in ipairs(folder:GetDescendants()) do
            if m:IsA("Model") and isEnemy(m) then
                table.insert(list, m)
            end
        end
    end
    return list
end

local function getRoot(model)
    return model:FindFirstChild("HumanoidRootPart") or model.PrimaryPart or model:FindFirstChild("Head")
end

local function nearestEnemy()
    if not alive() then return nil end
    local best, bestDist = nil, S.FarmRange
    for _, m in ipairs(getEnemies()) do
        local r = getRoot(m)
        if r then
            local d = (r.Position - HRP.Position).Magnitude
            if d < bestDist then
                best, bestDist = m, d
            end
        end
    end
    return best
end

--==================================================================================
-- ATAQUE / INSTAKILL
--==================================================================================
-- Tenta descobrir remotes de combate do jogo (nomes comuns)
local ATTACK_REMOTE_NAMES = {
    "Attack", "Hit", "DealDamage", "Damage", "PunchRemote", "Punch",
    "Combat", "HitEnemy", "AttackEnemy", "DamageEnemy", "Atacar", "Golpe"
}

local function findRemotes()
    local found = {}
    for _, v in ipairs(ReplicatedStorage:GetDescendants()) do
        if v:IsA("RemoteEvent") or v:IsA("RemoteFunction") then
            for _, n in ipairs(ATTACK_REMOTE_NAMES) do
                if v.Name:lower():find(n:lower()) then
                    table.insert(found, v)
                    break
                end
            end
        end
    end
    return found
end

local ATTACK_REMOTES = findRemotes()

local function fireRemote(rem, target)
    pcall(function()
        if rem:IsA("RemoteEvent") then
            rem:FireServer(target)
        else
            rem:InvokeServer(target)
        end
    end)
    pcall(function()
        if rem:IsA("RemoteEvent") then rem:FireServer(target, "Attack") end
    end)
end

local function equipWeapon()
    local bp = LocalPlayer:FindFirstChild("Backpack")
    if not bp or not Char then return end
    if Char:FindFirstChildOfClass("Tool") then return end
    for _, t in ipairs(bp:GetChildren()) do
        if t:IsA("Tool") then
            pcall(function() Hum:EquipTool(t) end)
            return
        end
    end
end

local function activateTools(target)
    local tool = Char and Char:FindFirstChildOfClass("Tool")
    if tool then
        pcall(function() tool:Activate() end)
        local rem = tool:FindFirstChildOfClass("RemoteEvent")
        if rem then pcall(function() rem:FireServer(target) end) end
    end
end

local function damageEnemy(model)
    if not model then return end
    local hum = model:FindFirstChildOfClass("Humanoid")
    if not hum then return end

    -- 1) Toque físico (muitos jogos usam Touched no personagem)
    local root = getRoot(model)
    if root and alive() then
        pcall(function() firetouchinterest(HRP, root, 0) end)
        pcall(function() firetouchinterest(HRP, root, 1) end)
    end

    -- 2) Ferramentas equipadas
    activateTools(model)

    -- 3) Remotes de combate
    for _, rem in ipairs(ATTACK_REMOTES) do
        fireRemote(rem, model)
    end

    -- 4) InstaKill (dano local direto — funciona onde o humanoide não é protegido)
    if S.InstaKill then
        pcall(function()
            hum.Health = 0
            hum:TakeDamage(hum.MaxHealth)
        end)
    end
end

--==================================================================================
-- AUTO FARM (teleporta, voa e ataca, passando de estágio)
--==================================================================================
local farmThread
local function autoFarmLoop()
    while S.AutoFarm do
        task.wait(S.AttackDelay)
        if not alive() then
            task.wait(1)
            continue
        end
        local target = nearestEnemy()
        if not target then
            task.wait(0.5)
            continue
        end
        equipWeapon()

        -- Mantém o char "voando" acima do inimigo enquanto ataca
        local root = getRoot(target)
        while S.AutoFarm and alive() and target.Parent and root and root.Parent do
            local hum = target:FindFirstChildOfClass("Humanoid")
            if not hum or hum.Health <= 0 then break end

            -- congela queda + posiciona
            HRP.Velocity = Vector3.new(0, 0, 0)
            HRP.CFrame = CFrame.new(root.Position + S.TPOffset, root.Position)
            pcall(function()
                Hum:ChangeState(Enum.HumanoidStateType.Physics)
                Hum.PlatformStand = true
            end)

            damageEnemy(target)
            task.wait(S.AttackDelay)
        end

        if not S.Fly and alive() then
            pcall(function()
                Hum.PlatformStand = false
                Hum:ChangeState(Enum.HumanoidStateType.GettingUp)
            end)
        end
    end
end

local function setAutoFarm(on)
    S.AutoFarm = on
    if on then
        farmThread = task.spawn(autoFarmLoop)
        notify("Auto Farm", "Ligado — teleportando para inimigos", 3)
    else
        if alive() then
            pcall(function()
                Hum.PlatformStand = false
                Hum:ChangeState(Enum.HumanoidStateType.GettingUp)
            end)
        end
    end
end

--==================================================================================
-- AUTO REBIRTH
--==================================================================================
local REBIRTH_NAMES = { "Rebirth", "Renascer", "Reborn", "Rebirths", "DoRebirth", "BuyRebirth" }

local function findRebirthRemote()
    for _, v in ipairs(ReplicatedStorage:GetDescendants()) do
        if (v:IsA("RemoteEvent") or v:IsA("RemoteFunction")) then
            for _, n in ipairs(REBIRTH_NAMES) do
                if v.Name:lower():find(n:lower()) then return v end
            end
        end
    end
    return nil
end

local rebirthThread
local function setAutoRebirth(on)
    S.AutoRebirth = on
    if not on then return end
    rebirthThread = task.spawn(function()
        local rem = findRebirthRemote()
        if not rem then
            notify("Auto Rebirth", "Remote de rebirth não encontrado", 4)
        end
        while S.AutoRebirth do
            task.wait(1)
            if rem then
                pcall(function()
                    if rem:IsA("RemoteEvent") then rem:FireServer() else rem:InvokeServer() end
                end)
            end
            -- fallback: procura ProximityPrompt / botão de rebirth no mapa
            for _, v in ipairs(Workspace:GetDescendants()) do
                if v:IsA("ProximityPrompt") then
                    local nm = (v.ActionText or "") .. (v.ObjectText or "") .. v.Parent.Name
                    if nm:lower():find("rebirth") or nm:lower():find("renasc") then
                        pcall(function() fireproximityprompt(v) end)
                    end
                end
            end
        end
    end)
end

--==================================================================================
-- ESP
--==================================================================================
local espObjects = {}
local espLoop

local function createESP(model)
    if espObjects[model] then return end
    local root = getRoot(model)
    if not root then return end

    local hl = Instance.new("Highlight")
    hl.Name = "EM_ESP"
    hl.FillColor = Color3.fromRGB(255, 60, 90)
    hl.OutlineColor = Color3.fromRGB(255, 255, 255)
    hl.FillTransparency = 0.55
    hl.OutlineTransparency = 0
    hl.Adornee = model
    hl.Parent = model

    local bb = Instance.new("BillboardGui")
    bb.Name = "EM_ESP_TAG"
    bb.Adornee = root
    bb.Size = UDim2.fromOffset(190, 34)
    bb.StudsOffset = Vector3.new(0, 3, 0)
    bb.AlwaysOnTop = true
    bb.Parent = model

    local txt = Instance.new("TextLabel")
    txt.BackgroundTransparency = 1
    txt.Size = UDim2.fromScale(1, 1)
    txt.Font = Enum.Font.GothamBold
    txt.TextColor3 = Color3.new(1, 1, 1)
    txt.TextStrokeTransparency = 0.2
    txt.TextSize = 13
    txt.Text = model.Name
    txt.Parent = bb

    espObjects[model] = { hl = hl, bb = bb, txt = txt }
end

local function clearESP()
    for model, d in pairs(espObjects) do
        pcall(function() d.hl:Destroy() end)
        pcall(function() d.bb:Destroy() end)
        espObjects[model] = nil
    end
end

local function setESP(on)
    S.ESP = on
    if espLoop then task.cancel(espLoop) espLoop = nil end
    if not on then clearESP() return end
    espLoop = task.spawn(function()
        while S.ESP do
            local list = getEnemies()
            local seen = {}
            for _, m in ipairs(list) do
                seen[m] = true
                createESP(m)
            end
            for m, d in pairs(espObjects) do
                local hum = m:FindFirstChildOfClass("Humanoid")
                if not seen[m] or not m.Parent or not hum or hum.Health <= 0 then
                    pcall(function() d.hl:Destroy() end)
                    pcall(function() d.bb:Destroy() end)
                    espObjects[m] = nil
                elseif alive() then
                    local r = getRoot(m)
                    local dist = r and math.floor((r.Position - HRP.Position).Magnitude) or 0
                    d.txt.Text = string.format("%s | %d HP | %dm", m.Name, math.floor(hum.Health), dist)
                end
            end
            task.wait(0.6)
        end
    end)
end

--==================================================================================
-- INSTAKILL (loop contínuo opcional em todos os inimigos próximos)
--==================================================================================
local instaLoop
local function setInstaKill(on)
    S.InstaKill = on
    if instaLoop then task.cancel(instaLoop) instaLoop = nil end
    if not on then return end
    instaLoop = task.spawn(function()
        while S.InstaKill do
            task.wait(0.15)
            if alive() then
                for _, m in ipairs(getEnemies()) do
                    local r = getRoot(m)
                    if r and (r.Position - HRP.Position).Magnitude <= 120 then
                        local hum = m:FindFirstChildOfClass("Humanoid")
                        if hum and hum.Health > 0 then
                            pcall(function() firetouchinterest(HRP, r, 0) firetouchinterest(HRP, r, 1) end)
                            activateTools(m)
                            for _, rem in ipairs(ATTACK_REMOTES) do fireRemote(rem, m) end
                            pcall(function() hum:TakeDamage(hum.MaxHealth) hum.Health = 0 end)
                        end
                    end
                end
            end
        end
    end)
end

--==================================================================================
-- MONTAGEM DAS ABAS
--==================================================================================
-- PRINCIPAL
Label(pageMain, "Recursos principais — funcionam em PC e celular.")
Toggle(pageMain, "God Mode", false, setGodMode)
Toggle(pageMain, "Anti AFK", true, function(v) S.AntiAFK = v end)
Toggle(pageMain, "Auto Rebirth", false, setAutoRebirth)
Toggle(pageMain, "Infinite Jump", false, function(v) S.InfJump = v end)
Toggle(pageMain, "InstaKill (NPCs)", false, setInstaKill)
Button(pageMain, "Recarregar Remotes de Ataque", function()
    ATTACK_REMOTES = findRemotes()
    notify("Remotes", #ATTACK_REMOTES .. " remotes de combate encontrados", 3)
end)
Button(pageMain, "Resetar Personagem", function()
    pcall(function() LocalPlayer.Character:BreakJoints() end)
end)

-- FARM
Label(pageFarm, "Auto Farm: teleporta até o inimigo, voa em cima dele, ataca e passa de estágio automaticamente.")
Toggle(pageFarm, "Auto Farm", false, setAutoFarm)
Slider(pageFarm, "Distância de busca", 100, 5000, S.FarmRange, "m", function(v) S.FarmRange = v end)
Slider(pageFarm, "Velocidade de ataque", 0.01, 1, S.AttackDelay, "s", function(v) S.AttackDelay = v end)
Slider(pageFarm, "Altura acima do inimigo", 0, 40, 6, "", function(v)
    S.TPOffset = Vector3.new(0, v, 0)
end)

-- MOVIMENTO
Label(pageMove, "Voo em CFrame (mobile: use o joystick + botões ▲▼ na lateral).")
Toggle(pageMove, "Fly", false, setFly)
Slider(pageMove, "Velocidade do Voo", 10, 400, S.FlySpeed, "", function(v) S.FlySpeed = v end)
Toggle(pageMove, "Speed (velocidade)", false, setSpeed)
Slider(pageMove, "Valor da Speed", 16, 500, S.SpeedValue, "", function(v) S.SpeedValue = v end)
Toggle(pageMove, "NoClip (atravessar paredes)", false, setNoClip)
Toggle(pageMove, "Andar no Ar (chão invisível)", false, setAirWalk)
Slider(pageMove, "Altura do chão invisível", 0, 500, S.AirHeight, " studs", function(v) S.AirHeight = v end)

-- VISUAL
Label(pageVisual, "ESP e aparência da interface.")
Toggle(pageVisual, "ESP de Inimigos", false, setESP)
Slider(pageVisual, "Transparência da Interface", 0, 1, S.UITransparency, "", function(v)
    S.UITransparency = v
    applyTransparency()
end)
Slider(pageVisual, "Escala da Interface", 0.6, 1.6, 1, "x", function(v)
    local sc = Main:FindFirstChildOfClass("UIScale") or Instance.new("UIScale", Main)
    sc.Scale = v
end)
Toggle(pageVisual, "Mostrar Botão de Voo", isMobile, function(v)
    if FlyPad then FlyPad.Visible = v and S.Fly end
end)
Button(pageVisual, "Fechar HUB", function()
    ScreenGui:Destroy()
end)

selMain()
applyTransparency()

--==================================================================================
-- FECHAR / LIMPEZA
--==================================================================================
BtnClose.MouseButton1Click:Connect(function()
    S.GodMode, S.AutoFarm, S.Fly, S.NoClip, S.ESP, S.InstaKill, S.AirWalk = false, false, false, false, false, false, false
    pcall(clearESP)
    if airPart then airPart:Destroy() end
    if alive() then
        pcall(function()
            Hum.WalkSpeed = 16
            Hum.PlatformStand = false
        end)
    end
    ScreenGui:Destroy()
end)

-- Reaplica funções após morrer/respawnar
LocalPlayer.CharacterAdded:Connect(function()
    task.wait(1.2)
    if S.GodMode then setGodMode(true) end
    if S.Speed then setSpeed(true) end
    if S.NoClip then setNoClip(true) end
    if S.Fly then setFly(true) end
    if S.AirWalk then setAirWalk(true) end
end)

notify("ESPÓLIO MÁGICO HUB", "Carregado com sucesso!", 4)
