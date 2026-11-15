--[[
    AUTO WALLHOP
    by nubprotegido01
    (sin flick / sin giro)
]]

-- Services
local Players          = game:GetService("Players")
local RunService       = game:GetService("RunService")
local Workspace        = game:GetService("Workspace")
local UserInputService = game:GetService("UserInputService")

-- Config global (se puede editar sin re-ejecutar)
getgenv().Wallhop_Config = {
    wallCheckDistance = 2.5,   -- longitud del ray (studs)
    jumpCooldown      = 0.3,   -- segundos entre hops
    autoWallHop       = true,
    requireVertical   = true,

    -- detección de seam / intersección
    sampleBand        = 1.2,
    sampleCount       = 9,
    seamTolerance     = 0.6,
    directions        = 8,
}

local player = Players.LocalPlayer
local character, humanoid, hrp
local lastJumpTime = 0

-- Valores modificados y originales (para restaurar al cerrar)
local currentJump, currentSpeed = nil, nil
local originalJump, originalSpeed = nil, nil
local savedOriginals = false
local connections = {}

-- Raycast
local rayParams = RaycastParams.new()
do
    local ok, ft = pcall(function() return Enum.RaycastFilterType.Exclude end)
    rayParams.FilterType = ok and ft or Enum.RaycastFilterType.Blacklist
    rayParams.IgnoreWater = true
end

-- Direcciones horizontales precomputadas (círculo completo)
local RAY_DIRS = {}
for i = 0, getgenv().Wallhop_Config.directions - 1 do
    local a = (i / getgenv().Wallhop_Config.directions) * math.pi * 2
    RAY_DIRS[i + 1] = Vector3.new(math.cos(a), 0, math.sin(a))
end

local function getFeetY()
    return hrp.Position.Y - hrp.Size.Y * 0.5 - (humanoid.HipHeight or 0)
end

local function isWallHit(result)
    if not result or not result.Instance or not result.Instance.CanCollide then
        return false
    end
    if getgenv().Wallhop_Config.requireVertical and math.abs(result.Normal.Y) >= 0.35 then
        return false
    end
    return true
end

local function findSeam()
    local origin   = hrp.Position
    local feetY    = getFeetY()
    local halfBand = getgenv().Wallhop_Config.sampleBand
    local n        = getgenv().Wallhop_Config.sampleCount
    local step     = (halfBand * 2) / (n - 1)

    for _, dir in ipairs(RAY_DIRS) do
        local prevPart, prevY = nil, nil

        for k = 1, n do
            local y = feetY - halfBand + step * (k - 1)
            local o = Vector3.new(origin.X, y, origin.Z)
            local r = Workspace:Raycast(o, dir * getgenv().Wallhop_Config.wallCheckDistance, rayParams)

            if isWallHit(r) then
                local part = r.Instance

                if prevPart and part ~= prevPart then
                    local seamY = (prevY + y) * 0.5
                    if math.abs(seamY - feetY) <= getgenv().Wallhop_Config.seamTolerance then
                        return true
                    end
                end

                prevPart = part
                prevY    = y
            else
                prevPart, prevY = nil, nil
            end
        end
    end

    return false
end

-- Aplicar salto / velocidad al humanoid actual
local function applyStats()
    if not humanoid then return end
    pcall(function() humanoid.UseJumpPower = true end)
    if currentJump  ~= nil then pcall(function() humanoid.JumpPower = currentJump end) end
    if currentSpeed ~= nil then pcall(function() humanoid.WalkSpeed = currentSpeed end) end
end

local function onCharacter(char)
    character = char
    humanoid  = char:WaitForChild("Humanoid")
    hrp       = char:WaitForChild("HumanoidRootPart")

    rayParams.FilterDescendantsInstances = { char }
    lastJumpTime = 0

    -- Guardar valores originales una sola vez
    if not savedOriginals and humanoid then
        originalJump  = humanoid.JumpPower
        originalSpeed = humanoid.WalkSpeed
        savedOriginals = true
    end

    applyStats()
end

table.insert(connections, player.CharacterAdded:Connect(onCharacter))
if player.Character then onCharacter(player.Character) end

-- Loop principal (SIN flick / sin giro, solo salta)
table.insert(connections, RunService.RenderStepped:Connect(function()
    if not hrp or not humanoid or humanoid.Health <= 0 then return end
    if not getgenv().Wallhop_Config.autoWallHop then return end
    if os.clock() - lastJumpTime < getgenv().Wallhop_Config.jumpCooldown then return end
    if humanoid.FloorMaterial ~= Enum.Material.Air then return end

    local state = humanoid:GetState()
    if state == Enum.HumanoidStateType.Climbing
        or state == Enum.HumanoidStateType.Swimming then
        return
    end

    if not findSeam() then return end

    lastJumpTime = os.clock()
    humanoid:ChangeState(Enum.HumanoidStateType.Jumping)
end))

-- =========================================================
-- GUI (arrastrable, minimalista, con iconos)
-- =========================================================
local gui = Instance.new("ScreenGui")
gui.Name = "WallhopGUI"
gui.ResetOnSpawn = false
gui.IgnoreGuiInset = true
gui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
pcall(function() gui.Parent = game:GetService("CoreGui") end)
if not gui.Parent then gui.Parent = player:WaitForChild("PlayerGui") end

local accent = Color3.fromRGB(0, 200, 255)
local bg     = Color3.fromRGB(22, 22, 30)
local bg2    = Color3.fromRGB(32, 32, 44)
local textC  = Color3.fromRGB(235, 235, 240)
local subC   = Color3.fromRGB(140, 140, 155)
local onC    = Color3.fromRGB(60, 180, 120)
local offC   = Color3.fromRGB(80, 80, 95)

local main = Instance.new("Frame")
main.Name = "Main"
main.Size = UDim2.new(0, 250, 0, 162)
main.Position = UDim2.new(0.5, -125, 0.5, -81)
main.BackgroundColor3 = bg
main.BorderSizePixel = 0
main.ClipsDescendants = true
main.Parent = gui
local mainCorner = Instance.new("UICorner", main)
mainCorner.CornerRadius = UDim.new(0, 10)
local mainStroke = Instance.new("UIStroke", main)
mainStroke.Color = accent
mainStroke.Thickness = 1
mainStroke.Transparency = 0.5

-- Barra de título (arrastrable)
local title = Instance.new("Frame")
title.Name = "TitleBar"
title.Size = UDim2.new(1, 0, 0, 34)
title.BackgroundColor3 = bg2
title.BorderSizePixel = 0
title.Active = true
title.Parent = main

local titleIcon = Instance.new("TextLabel")
titleIcon.Size = UDim2.new(0, 28, 1, 0)
titleIcon.Position = UDim2.new(0, 8, 0, 0)
titleIcon.BackgroundTransparency = 1
titleIcon.Text = "⚡"
titleIcon.TextSize = 16
titleIcon.Font = Enum.Font.GothamBold
titleIcon.TextColor3 = accent
titleIcon.Parent = title

local titleText = Instance.new("TextLabel")
titleText.Size = UDim2.new(1, -100, 0, 16)
titleText.Position = UDim2.new(0, 36, 0, 4)
titleText.BackgroundTransparency = 1
titleText.Text = "AUTO WALLHOP"
titleText.TextSize = 14
titleText.Font = Enum.Font.GothamBold
titleText.TextColor3 = textC
titleText.TextXAlignment = Enum.TextXAlignment.Left
titleText.Parent = title

local byText = Instance.new("TextLabel")
byText.Size = UDim2.new(1, -100, 0, 12)
byText.Position = UDim2.new(0, 36, 0, 19)
byText.BackgroundTransparency = 1
byText.Text = "by nubprotegido01"
byText.TextSize = 9
byText.Font = Enum.Font.Gotham
byText.TextColor3 = subC
byText.TextXAlignment = Enum.TextXAlignment.Left
byText.Parent = title

-- Botones de arriba: [+] minimizar  [✕] borrar todo
local function makeTopBtn(name, txt, xoff, color)
    local b = Instance.new("TextButton")
    b.Name = name
    b.Size = UDim2.new(0, 26, 0, 22)
    b.Position = UDim2.new(1, xoff, 0.5, -11)
    b.BackgroundColor3 = color
    b.Text = txt
    b.TextSize = 14
    b.Font = Enum.Font.GothamBold
    b.TextColor3 = Color3.fromRGB(255, 255, 255)
    b.AutoButtonColor = false
    b.Parent = title
    local c = Instance.new("UICorner", b)
    c.CornerRadius = UDim.new(0, 6)
    return b
end

local closeBtn = makeTopBtn("Close", "✕", -32, Color3.fromRGB(220, 60, 70))
local minBtn   = makeTopBtn("Min",   "+", -64, onC)

-- Cuerpo (colapsable)
local body = Instance.new("Frame")
body.Name = "Body"
body.Size = UDim2.new(1, 0, 1, -34)
body.Position = UDim2.new(0, 0, 0, 34)
body.BackgroundTransparency = 1
body.Parent = main

local layout = Instance.new("UIListLayout", body)
layout.Padding = UDim.new(0, 8)
layout.SortOrder = Enum.SortOrder.LayoutOrder
layout.HorizontalAlignment = Enum.HorizontalAlignment.Center

local pad = Instance.new("UIPadding", body)
pad.PaddingTop = UDim.new(0, 10)
pad.PaddingBottom = UDim.new(0, 10)
pad.PaddingLeft = UDim.new(0, 12)
pad.PaddingRight = UDim.new(0, 12)

-- Fila genérica con icono + etiqueta
local function makeRow(icon, label, order)
    local row = Instance.new("Frame")
    row.Name = label
    row.LayoutOrder = order
    row.Size = UDim2.new(1, 0, 0, 30)
    row.BackgroundColor3 = bg2
    row.BorderSizePixel = 0
    row.Parent = body
    local rc = Instance.new("UICorner", row)
    rc.CornerRadius = UDim.new(0, 8)

    local ic = Instance.new("TextLabel")
    ic.Size = UDim2.new(0, 26, 1, 0)
    ic.Position = UDim2.new(0, 6, 0, 0)
    ic.BackgroundTransparency = 1
    ic.Text = icon
    ic.TextSize = 14
    ic.Font = Enum.Font.GothamBold
    ic.TextColor3 = accent
    ic.Parent = row

    local lb = Instance.new("TextLabel")
    lb.Size = UDim2.new(0, 70, 1, 0)
    lb.Position = UDim2.new(0, 32, 0, 0)
    lb.BackgroundTransparency = 1
    lb.Text = label
    lb.TextSize = 12
    lb.Font = Enum.Font.GothamSemibold
    lb.TextColor3 = textC
    lb.TextXAlignment = Enum.TextXAlignment.Left
    lb.Parent = row

    return row
end

-- Toggle ON/OFF del wallhop
local toggleRow = makeRow("🧗", "Wallhop", 1)
local toggleBtn = Instance.new("TextButton")
toggleBtn.Size = UDim2.new(0, 60, 0, 22)
toggleBtn.Position = UDim2.new(1, -70, 0.5, -11)
toggleBtn.BackgroundColor3 = getgenv().Wallhop_Config.autoWallHop and onC or offC
toggleBtn.Text = getgenv().Wallhop_Config.autoWallHop and "ON" or "OFF"
toggleBtn.TextSize = 12
toggleBtn.Font = Enum.Font.GothamBold
toggleBtn.TextColor3 = Color3.fromRGB(255, 255, 255)
toggleBtn.AutoButtonColor = false
toggleBtn.Parent = toggleRow
local tbc = Instance.new("UICorner", toggleBtn)
tbc.CornerRadius = UDim.new(0, 6)

toggleBtn.MouseButton1Click:Connect(function()
    getgenv().Wallhop_Config.autoWallHop = not getgenv().Wallhop_Config.autoWallHop
    local on = getgenv().Wallhop_Config.autoWallHop
    toggleBtn.Text = on and "ON" or "OFF"
    toggleBtn.BackgroundColor3 = on and onC or offC
end)

-- Caja de texto que SOLO acepta números (sin límite)
local function makeNumberBox(row, default, onSet)
    local tb = Instance.new("TextBox")
    tb.Size = UDim2.new(0, 80, 0, 22)
    tb.Position = UDim2.new(1, -90, 0.5, -11)
    tb.BackgroundColor3 = Color3.fromRGB(18, 18, 26)
    tb.Text = tostring(default)
    tb.TextSize = 13
    tb.Font = Enum.Font.GothamSemibold
    tb.TextColor3 = accent
    tb.ClearTextOnFocus = false
    tb.Parent = row
    local tbc2 = Instance.new("UICorner", tb)
    tbc2.CornerRadius = UDim.new(0, 6)
    local st = Instance.new("UIStroke", tb)
    st.Color = accent
    st.Thickness = 0.8
    st.Transparency = 0.6

    tb:GetPropertyChangedSignal("Text"):Connect(function()
        -- filtrar: solo dígitos, signo menos y punto decimal
        local raw = tb.Text:gsub("[^%-%d%.]", "")
        if raw ~= tb.Text then tb.Text = raw end
        local n = tonumber(raw)
        if n then onSet(n) end
    end)

    return tb
end

-- Salto (cualquier número, sin límite)
local jumpRow = makeRow("🚀", "Salto", 2)
makeNumberBox(jumpRow, (humanoid and humanoid.JumpPower) or 50, function(n)
    currentJump = n
    applyStats()
end)

-- Velocidad (solo números, sin límite)
local speedRow = makeRow("💨", "Velocidad", 3)
makeNumberBox(speedRow, (humanoid and humanoid.WalkSpeed) or 16, function(n)
    currentSpeed = n
    applyStats()
end)

-- Minimizar / expandir con el botón [+]
local minimized = false
local expandedSize = main.Size

minBtn.MouseButton1Click:Connect(function()
    minimized = not minimized
    if minimized then
        body.Visible = false
        main.Size = UDim2.new(0, 250, 0, 34)
        minBtn.Text = "▢"
    else
        body.Visible = true
        main.Size = expandedSize
        minBtn.Text = "+"
    end
end)

-- Arrastrar desde la barra de título
local dragging, dragStart, startPos = false, nil, nil

table.insert(connections, title.InputBegan:Connect(function(input)
    if input.UserInputType == Enum.UserInputType.MouseButton1
        or input.UserInputType == Enum.UserInputType.Touch then
        dragging = true
        dragStart = input.Position
        startPos = main.Position
    end
end))

table.insert(connections, UserInputService.InputChanged:Connect(function(input)
    if dragging and (input.UserInputType == Enum.UserInputType.MouseMovement
        or input.UserInputType == Enum.UserInputType.Touch) then
        local delta = input.Position - dragStart
        main.Position = UDim2.new(
            startPos.X.Scale, startPos.X.Offset + delta.X,
            startPos.Y.Scale, startPos.Y.Offset + delta.Y
        )
    end
end))

table.insert(connections, UserInputService.InputEnded:Connect(function(input)
    if input.UserInputType == Enum.UserInputType.MouseButton1
        or input.UserInputType == Enum.UserInputType.Touch then
        dragging = false
    end
end))

-- Botón [✕]: borrar TODO como si nunca se hubiera ejecutado
closeBtn.MouseButton1Click:Connect(function()
    -- Desconectar todos los eventos
    for _, c in ipairs(connections) do
        pcall(function() c:Disconnect() end)
    end

    -- Restaurar salto y velocidad originales
    if humanoid then
        pcall(function()
            if originalJump  ~= nil then humanoid.JumpPower = originalJump end
            if originalSpeed ~= nil then humanoid.WalkSpeed = originalSpeed end
        end)
    end

    -- Quitar la config global y destruir la GUI
    getgenv().Wallhop_Config = nil
    pcall(function() gui:Destroy() end)
end)
