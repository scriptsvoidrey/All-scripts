local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local Workspace = game:GetService("Workspace")
local UserInputService = game:GetService("UserInputService")
local CoreGui = game:GetService("CoreGui")
local TweenService = game:GetService("TweenService")

local LocalPlayer = Players.LocalPlayer

local UI_Parent = (gethui and gethui()) or CoreGui or LocalPlayer:WaitForChild("PlayerGui")
if UI_Parent:FindFirstChild("NubProtegidoGUI") then
	UI_Parent.NubProtegidoGUI:Destroy()
end
if UI_Parent:FindFirstChild("NubBienvenida") then
	UI_Parent.NubBienvenida:Destroy()
end

-- VALORES ORIGINALES DE ROBLOX: Salto 50 / Velocidad 16
getgenv().NubConfig = {
	Enabled = false,
	WallCheckDistance = 2.4,
	Cooldown = 0.30,
	SampleBand = 1.1,
	SampleCount = 9,
	SeamTolerance = 0.70,
	Directions = 8,
	Salto = 50,
	VelocidadImpulso = 16,
}

local Connections = {}
local Character, Humanoid, RootPart
local LastJump = 0

local RayParams = RaycastParams.new()
RayParams.FilterType = Enum.RaycastFilterType.Exclude
RayParams.IgnoreWater = true

local RayDirs = {}
for i = 0, getgenv().NubConfig.Directions - 1 do
	local angle = (i / getgenv().NubConfig.Directions) * math.pi * 2
	RayDirs[i + 1] = Vector3.new(math.cos(angle), 0, math.sin(angle))
end

local ScreenGui = Instance.new("ScreenGui")
ScreenGui.Name = "NubProtegidoGUI"
ScreenGui.ResetOnSpawn = false
ScreenGui.Parent = UI_Parent

-- ================= PANEL PRINCIPAL =================
local MainFrame = Instance.new("Frame")
MainFrame.Size = UDim2.new(0, 190, 0, 108)
MainFrame.Position = UDim2.new(0.5, -95, 0.15, 0)
MainFrame.BackgroundColor3 = Color3.fromRGB(24, 24, 28)
MainFrame.BorderSizePixel = 0
MainFrame.Active = true
MainFrame.Visible = false -- SE OCULTA HASTA DARLE A ENTRAR
MainFrame.Parent = ScreenGui

local Corner = Instance.new("UICorner")
Corner.CornerRadius = UDim.new(0, 8)
Corner.Parent = MainFrame

local Stroke = Instance.new("UIStroke")
Stroke.Color = Color3.fromRGB(55, 55, 65)
Stroke.Thickness = 1
Stroke.Parent = MainFrame

local TopBar = Instance.new("Frame")
TopBar.Size = UDim2.new(1, 0, 0, 28)
TopBar.BackgroundColor3 = Color3.fromRGB(32, 32, 38)
TopBar.BorderSizePixel = 0
TopBar.Parent = MainFrame

local TopCorner = Instance.new("UICorner")
TopCorner.CornerRadius = UDim.new(0, 8)
TopCorner.Parent = TopBar

local TopCover = Instance.new("Frame")
TopCover.Size = UDim2.new(1, 0, 0, 8)
TopCover.Position = UDim2.new(0, 0, 1, -8)
TopCover.BackgroundColor3 = Color3.fromRGB(32, 32, 38)
TopCover.BorderSizePixel = 0
TopCover.Parent = TopBar

local Title = Instance.new("TextLabel")
Title.Size = UDim2.new(1, -80, 1, 0)
Title.Position = UDim2.new(0, 10, 0, 0)
Title.BackgroundTransparency = 1
Title.Text = "wallhop"
Title.TextColor3 = Color3.fromRGB(235, 235, 240)
Title.Font = Enum.Font.GothamBold
Title.TextSize = 12
Title.TextXAlignment = Enum.TextXAlignment.Left
Title.Parent = TopBar

local SettingsBtn = Instance.new("TextButton")
SettingsBtn.Size = UDim2.new(0, 24, 0, 24)
SettingsBtn.Position = UDim2.new(1, -74, 0, 2)
SettingsBtn.BackgroundTransparency = 1
SettingsBtn.Text = "⚙"
SettingsBtn.TextColor3 = Color3.fromRGB(200, 200, 210)
SettingsBtn.Font = Enum.Font.GothamBold
SettingsBtn.TextSize = 15
SettingsBtn.Parent = TopBar

local MinBtn = Instance.new("TextButton")
MinBtn.Size = UDim2.new(0, 24, 0, 24)
MinBtn.Position = UDim2.new(1, -50, 0, 2)
MinBtn.BackgroundTransparency = 1
MinBtn.Text = "-"
MinBtn.TextColor3 = Color3.fromRGB(200, 200, 210)
MinBtn.Font = Enum.Font.GothamBold
MinBtn.TextSize = 15
MinBtn.Parent = TopBar

local CloseBtn = Instance.new("TextButton")
CloseBtn.Size = UDim2.new(0, 24, 0, 24)
CloseBtn.Position = UDim2.new(1, -26, 0, 2)
CloseBtn.BackgroundTransparency = 1
CloseBtn.Text = "X"
CloseBtn.TextColor3 = Color3.fromRGB(235, 85, 85)
CloseBtn.Font = Enum.Font.GothamBold
CloseBtn.TextSize = 13
CloseBtn.Parent = TopBar

local Content = Instance.new("Frame")
Content.Size = UDim2.new(1, 0, 1, -28)
Content.Position = UDim2.new(0, 0, 0, 28)
Content.BackgroundTransparency = 1
Content.Parent = MainFrame

local ToggleBtn = Instance.new("TextButton")
ToggleBtn.Size = UDim2.new(1, -20, 0, 32)
ToggleBtn.Position = UDim2.new(0, 10, 0, 8)
ToggleBtn.BackgroundColor3 = Color3.fromRGB(185, 60, 60)
ToggleBtn.Text = "Desactivado: OFF"
ToggleBtn.TextColor3 = Color3.fromRGB(255, 255, 255)
ToggleBtn.Font = Enum.Font.GothamBold
ToggleBtn.TextSize = 12
ToggleBtn.Parent = Content

local BtnCorner = Instance.new("UICorner")
BtnCorner.CornerRadius = UDim.new(0, 6)
BtnCorner.Parent = ToggleBtn

local TikTokLabel = Instance.new("TextLabel")
TikTokLabel.Size = UDim2.new(1, -20, 0, 20)
TikTokLabel.Position = UDim2.new(0, 10, 1, -24)
TikTokLabel.BackgroundTransparency = 1
TikTokLabel.Text = "TikTok: @nubprotegido01"
TikTokLabel.TextColor3 = Color3.fromRGB(160, 160, 175)
TikTokLabel.Font = Enum.Font.GothamMedium
TikTokLabel.TextSize = 11
TikTokLabel.TextXAlignment = Enum.TextXAlignment.Center
TikTokLabel.Parent = Content

-- ================= PANEL LATERAL =================
local ConfigFrame = Instance.new("Frame")
ConfigFrame.Size = UDim2.new(0, 200, 0, 138)
ConfigFrame.Position = UDim2.new(0.5, 105, 0.15, 0)
ConfigFrame.BackgroundColor3 = Color3.fromRGB(22, 22, 27)
ConfigFrame.BorderSizePixel = 0
ConfigFrame.Active = true
ConfigFrame.Visible = false
ConfigFrame.Parent = ScreenGui

local ConfigCorner = Instance.new("UICorner")
ConfigCorner.CornerRadius = UDim.new(0, 10)
ConfigCorner.Parent = ConfigFrame

local ConfigStroke = Instance.new("UIStroke")
ConfigStroke.Color = Color3.fromRGB(55, 55, 65)
ConfigStroke.Thickness = 1
ConfigStroke.Parent = ConfigFrame

local ConfigTopBar = Instance.new("Frame")
ConfigTopBar.Size = UDim2.new(1, 0, 0, 30)
ConfigTopBar.BackgroundColor3 = Color3.fromRGB(32, 32, 38)
ConfigTopBar.BorderSizePixel = 0
ConfigTopBar.Parent = ConfigFrame

local ConfigTopCorner = Instance.new("UICorner")
ConfigTopCorner.CornerRadius = UDim.new(0, 10)
ConfigTopCorner.Parent = ConfigTopBar

local ConfigTopCover = Instance.new("Frame")
ConfigTopCover.Size = UDim2.new(1, 0, 0, 10)
ConfigTopCover.Position = UDim2.new(0, 0, 1, -10)
ConfigTopCover.BackgroundColor3 = Color3.fromRGB(32, 32, 38)
ConfigTopCover.BorderSizePixel = 0
ConfigTopCover.Parent = ConfigTopBar

local ConfigTitle = Instance.new("TextLabel")
ConfigTitle.Size = UDim2.new(1, -40, 1, 0)
ConfigTitle.Position = UDim2.new(0, 12, 0, 0)
ConfigTitle.BackgroundTransparency = 1
ConfigTitle.Text = "Configuración"
ConfigTitle.TextColor3 = Color3.fromRGB(235, 235, 240)
ConfigTitle.Font = Enum.Font.GothamBold
ConfigTitle.TextSize = 12
ConfigTitle.TextXAlignment = Enum.TextXAlignment.Left
ConfigTitle.Parent = ConfigTopBar

local ConfigCloseBtn = Instance.new("TextButton")
ConfigCloseBtn.Size = UDim2.new(0, 24, 0, 24)
ConfigCloseBtn.Position = UDim2.new(1, -28, 0, 3)
ConfigCloseBtn.BackgroundTransparency = 1
ConfigCloseBtn.Text = "X"
ConfigCloseBtn.TextColor3 = Color3.fromRGB(235, 85, 85)
ConfigCloseBtn.Font = Enum.Font.GothamBold
ConfigCloseBtn.TextSize = 13
ConfigCloseBtn.Parent = ConfigTopBar

local function CreateField(parent, yPos, labelText, defaultValue)
	local label = Instance.new("TextLabel")
	label.Size = UDim2.new(1, -20, 0, 16)
	label.Position = UDim2.new(0, 10, 0, yPos)
	label.BackgroundTransparency = 1
	label.Text = labelText
	label.TextColor3 = Color3.fromRGB(200, 200, 210)
	label.Font = Enum.Font.GothamMedium
	label.TextSize = 12
	label.TextXAlignment = Enum.TextXAlignment.Left
	label.Parent = parent
	local box = Instance.new("TextBox")
	box.Size = UDim2.new(1, -20, 0, 28)
	box.Position = UDim2.new(0, 10, 0, yPos + 18)
	box.BackgroundColor3 = Color3.fromRGB(38, 38, 46)
	box.TextColor3 = Color3.fromRGB(255, 255, 255)
	box.PlaceholderColor3 = Color3.fromRGB(120, 120, 135)
	box.Font = Enum.Font.Gotham
	box.TextSize = 13
	box.Text = tostring(defaultValue)
	box.ClearTextOnFocus = false
	box.Parent = parent
	local boxCorner = Instance.new("UICorner")
	boxCorner.CornerRadius = UDim.new(0, 6)
	boxCorner.Parent = box
	local boxStroke = Instance.new("UIStroke")
	boxStroke.Color = Color3.fromRGB(60, 60, 75)
	boxStroke.Thickness = 1
	boxStroke.Parent = box
	return box
end

local SaltoBox = CreateField(ConfigFrame, 38, "Salto", getgenv().NubConfig.Salto)
local ImpulsoBox = CreateField(ConfigFrame, 88, "Velocidad del impulso", getgenv().NubConfig.VelocidadImpulso)

SaltoBox.FocusLost:Connect(function()
	local val = tonumber(SaltoBox.Text)
	if val then getgenv().NubConfig.Salto = val SaltoBox.Text = tostring(val)
	else SaltoBox.Text = tostring(getgenv().NubConfig.Salto) end
end)
ImpulsoBox.FocusLost:Connect(function()
	local val = tonumber(ImpulsoBox.Text)
	if val then getgenv().NubConfig.VelocidadImpulso = val ImpulsoBox.Text = tostring(val)
	else ImpulsoBox.Text = tostring(getgenv().NubConfig.VelocidadImpulso) end
end)
SaltoBox:GetPropertyChangedSignal("Text"):Connect(function()
	local val = tonumber(SaltoBox.Text)
	if val then getgenv().NubConfig.Salto = val end
end)
ImpulsoBox:GetPropertyChangedSignal("Text"):Connect(function()
	local val = tonumber(ImpulsoBox.Text)
	if val then getgenv().NubConfig.VelocidadImpulso = val end
end)

-- ================= LOGICA PANEL CONFIG =================
local ConfigOpen = false
local ConfigTweenInfo = TweenInfo.new(0.25, Enum.EasingStyle.Quad, Enum.EasingDirection.Out)
local function OpenConfig()
	ConfigOpen = true
	ConfigFrame.Visible = true
	local targetPos = UDim2.new(0, MainFrame.Position.X.Offset + MainFrame.Size.X.Offset + 10, 0, MainFrame.Position.Y.Offset)
	ConfigFrame.Position = UDim2.new(0, targetPos.X.Offset - 15, 0, targetPos.Y.Offset)
	ConfigFrame.BackgroundTransparency = 0.4
	local tweenPos = TweenService:Create(ConfigFrame, ConfigTweenInfo, {Position = targetPos, BackgroundTransparency = 0})
	tweenPos:Play()
end
local function CloseConfig()
	ConfigOpen = false
	local tweenPos = TweenService:Create(ConfigFrame, ConfigTweenInfo, {Position = UDim2.new(0, ConfigFrame.Position.X.Offset - 15, 0, ConfigFrame.Position.Y.Offset), BackgroundTransparency = 0.4})
	tweenPos:Play()
	tweenPos.Completed:Connect(function()
		if not ConfigOpen then ConfigFrame.Visible = false ConfigFrame.BackgroundTransparency = 0 end
	end)
end
SettingsBtn.MouseButton1Click:Connect(function()
	if ConfigOpen then CloseConfig() else OpenConfig() end
end)
ConfigCloseBtn.MouseButton1Click:Connect(function() CloseConfig() end)

-- ================= ARRASTRE =================
local Dragging, DragInput, DragStart, StartPos
TopBar.InputBegan:Connect(function(input)
	if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
		Dragging = true DragStart = input.Position StartPos = MainFrame.Position
		input.Changed:Connect(function() if input.UserInputState == Enum.UserInputState.End then Dragging = false end end)
	end
end)
TopBar.InputChanged:Connect(function(input)
	if input.UserInputType == Enum.UserInputType.MouseMovement or input.UserInputType == Enum.UserInputType.Touch then DragInput = input end
end)
table.insert(Connections, UserInputService.InputChanged:Connect(function(input)
	if input == DragInput and Dragging then
		local delta = input.Position - DragStart
		MainFrame.Position = UDim2.new(StartPos.X.Scale, StartPos.X.Offset + delta.X, StartPos.Y.Scale, StartPos.Y.Offset + delta.Y)
		if ConfigOpen then ConfigFrame.Position = UDim2.new(0, MainFrame.Position.X.Offset + MainFrame.Size.X.Offset + 10, 0, MainFrame.Position.Y.Offset) end
	end
end))

local CDragging, CDragInput, CDragStart, CStartPos
ConfigTopBar.InputBegan:Connect(function(input)
	if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
		CDragging = true CDragStart = input.Position CStartPos = ConfigFrame.Position
		input.Changed:Connect(function() if input.UserInputState == Enum.UserInputState.End then CDragging = false end end)
	end
end)
ConfigTopBar.InputChanged:Connect(function(input)
	if input.UserInputType == Enum.UserInputType.MouseMovement or input.UserInputType == Enum.UserInputType.Touch then CDragInput = input end
end)
table.insert(Connections, UserInputService.InputChanged:Connect(function(input)
	if input == CDragInput and CDragging then
		local delta = input.Position - CDragStart
		ConfigFrame.Position = UDim2.new(CStartPos.X.Scale, CStartPos.X.Offset + delta.X, CStartPos.Y.Scale, CStartPos.Y.Offset + delta.Y)
	end
end))

ToggleBtn.MouseButton1Click:Connect(function()
	if not getgenv().NubConfig then return end
	getgenv().NubConfig.Enabled = not getgenv().NubConfig.Enabled
	if getgenv().NubConfig.Enabled then ToggleBtn.Text = "Activado: ON" ToggleBtn.BackgroundColor3 = Color3.fromRGB(46, 175, 95)
	else ToggleBtn.Text = "Desactivado: OFF" ToggleBtn.BackgroundColor3 = Color3.fromRGB(185, 60, 60) end
end)

local Minimized = false
MinBtn.MouseButton1Click:Connect(function()
	Minimized = not Minimized
	if Minimized then Content.Visible = false TopCover.Visible = false MainFrame.Size = UDim2.new(0, 190, 0, 28) MinBtn.Text = "+"
	else MainFrame.Size = UDim2.new(0, 190, 0, 108) Content.Visible = true TopCover.Visible = true MinBtn.Text = "-" end
end)

CloseBtn.MouseButton1Click:Connect(function()
	for _, conn in ipairs(Connections) do if conn and conn.Connected then conn:Disconnect() end end
	table.clear(Connections)
	if getgenv then getgenv().NubConfig = nil end
	if ScreenGui then ScreenGui:Destroy() end
end)

-- ================= AUTO WALLHOP =================
local function UpdateFilter()
	local ignoreList = {}
	for _, plr in ipairs(Players:GetPlayers()) do if plr.Character then table.insert(ignoreList, plr.Character) end end
	RayParams.FilterDescendantsInstances = ignoreList
end

local function IsValidWall(result)
	local cfg = getgenv().NubConfig
	if not cfg or not result or not result.Instance or not result.Instance.CanCollide then return false end
	if math.abs(result.Normal.Y) > 0.3 then return false end
	if result.Instance.Transparency >= 0.9 or result.Instance.Name == "HumanoidRootPart" then return false end
	if result.Instance:FindFirstAncestorOfClass("Model") then
		local model = result.Instance:FindFirstAncestorOfClass("Model")
		if model:FindFirstChildOfClass("Humanoid") then return false end
	end
	return true
end

local function GetFeetY()
	return RootPart.Position.Y - (RootPart.Size.Y * 0.5) - (Humanoid.HipHeight or 2)
end

local function CheckSeam()
	local cfg = getgenv().NubConfig
	if not cfg then return false end
	UpdateFilter()
	local origin = RootPart.Position
	local feetY = GetFeetY()
	local halfBand = cfg.SampleBand
	local count = cfg.SampleCount
	local step = (halfBand * 2) / (count - 1)

	local orderedDirs = {}
	local moveDir = Humanoid.MoveDirection
	if moveDir.Magnitude > 0.1 then
		table.insert(orderedDirs, Vector3.new(moveDir.X, 0, moveDir.Z).Unit)
	end
	for _, dir in ipairs(RayDirs) do
		table.insert(orderedDirs, dir)
	end

	local touchingWall = false
	for _, dir in ipairs(orderedDirs) do
		local check = Workspace:Raycast(Vector3.new(origin.X, feetY, origin.Z), dir * cfg.WallCheckDistance, RayParams)
		if IsValidWall(check) then touchingWall = true break end
	end
	if not touchingWall then return false end

	for _, dir in ipairs(orderedDirs) do
		local prevPart, prevY = nil, nil
		for k = 1, count do
			local y = feetY - halfBand + step * (k - 1)
			local rayOrigin = Vector3.new(origin.X, y, origin.Z)
			local rayResult = Workspace:Raycast(rayOrigin, dir * cfg.WallCheckDistance, RayParams)
			if IsValidWall(rayResult) then
				local part = rayResult.Instance
				if prevPart and part ~= prevPart then
					local seamY = (prevY + y) * 0.5
					if math.abs(seamY - feetY) <= cfg.SeamTolerance then
						return true
					end
				end
				prevPart = part prevY = y
			else
				prevPart, prevY = nil, nil
			end
		end
	end
	return false
end

local function TriggerAutoWallhop()
	local cfg = getgenv().NubConfig
	if cfg and cfg.Salto then
		Humanoid.UseJumpPower = true
		Humanoid.JumpPower = cfg.Salto
	end
	Humanoid:ChangeState(Enum.HumanoidStateType.Jumping)
	Humanoid.Jump = true
end

local function OnCharacter(char)
	Character = char
	Humanoid = char:WaitForChild("Humanoid")
	RootPart = char:WaitForChild("HumanoidRootPart")
	UpdateFilter()
	LastJump = 0
end

table.insert(Connections, LocalPlayer.CharacterAdded:Connect(OnCharacter))
if LocalPlayer.Character then OnCharacter(LocalPlayer.Character) end

table.insert(Connections, RunService.RenderStepped:Connect(function()
	local cfg = getgenv().NubConfig
	if not cfg or not RootPart or not Humanoid or Humanoid.Health <= 0 then return end
	if not cfg.Enabled then return end
	if os.clock() - LastJump < cfg.Cooldown then return end
	if Humanoid.FloorMaterial ~= Enum.Material.Air then return end
	local state = Humanoid:GetState()
	if state == Enum.HumanoidStateType.Climbing or state == Enum.HumanoidStateType.Swimming then return end

	if CheckSeam() then
		LastJump = os.clock()
		TriggerAutoWallhop()
	end
end))

-- ================= PANTALLA DE BIENVENIDA ANIME =================
local WELCOME_IMAGE_ID = "rbxassetid://10149736922" -- YA PUESTO, ANIME GIRL

local WelcomeGui = Instance.new("ScreenGui")
WelcomeGui.Name = "NubBienvenida"
WelcomeGui.ResetOnSpawn = false
WelcomeGui.IgnoreGuiInset = true
WelcomeGui.DisplayOrder = 100
WelcomeGui.Parent = UI_Parent

local WelcomeFrame = Instance.new("Frame")
WelcomeFrame.Size = UDim2.new(1, 0, 1, 0)
WelcomeFrame.BackgroundColor3 = Color3.fromRGB(10, 10, 14)
WelcomeFrame.BorderSizePixel = 0
WelcomeFrame.Parent = WelcomeGui

local AnimeImage = Instance.new("ImageLabel")
AnimeImage.Size = UDim2.new(1, 0, 1, 0)
AnimeImage.BackgroundTransparency = 1
AnimeImage.Image = WELCOME_IMAGE_ID
AnimeImage.ScaleType = Enum.ScaleType.Crop
AnimeImage.ImageTransparency = 0.15
AnimeImage.Parent = WelcomeFrame

local WelcomeTitle = Instance.new("TextLabel")
WelcomeTitle.Size = UDim2.new(1, -40, 0, 55)
WelcomeTitle.Position = UDim2.new(0, 20, 0.5, -110)
WelcomeTitle.BackgroundTransparency = 1
WelcomeTitle.Text = "NUB PROTEGIDO"
WelcomeTitle.TextColor3 = Color3.fromRGB(255, 255, 255)
WelcomeTitle.Font = Enum.Font.GothamBlack
WelcomeTitle.TextSize = 36
WelcomeTitle.TextXAlignment = Enum.TextXAlignment.Center
WelcomeTitle.TextStrokeTransparency = 0.5
WelcomeTitle.Parent = WelcomeFrame

local WelcomeSub = Instance.new("TextLabel")
WelcomeSub.Size = UDim2.new(1, -40, 0, 30)
WelcomeSub.Position = UDim2.new(0, 20, 0.5, -55)
WelcomeSub.BackgroundTransparency = 1
WelcomeSub.Text = "Bienvenido al wallhop"
WelcomeSub.TextColor3 = Color3.fromRGB(210, 210, 230)
WelcomeSub.Font = Enum.Font.GothamMedium
WelcomeSub.TextSize = 17
WelcomeSub.TextXAlignment = Enum.TextXAlignment.Center
WelcomeSub.Parent = WelcomeFrame

local WelcomeTikTok = Instance.new("TextLabel")
WelcomeTikTok.Size = UDim2.new(1, -40, 0, 20)
WelcomeTikTok.Position = UDim2.new(0, 20, 0.5, -25)
WelcomeTikTok.BackgroundTransparency = 1
WelcomeTikTok.Text = "TikTok: @nubprotegido01"
WelcomeTikTok.TextColor3 = Color3.fromRGB(170, 170, 190)
WelcomeTikTok.Font = Enum.Font.Gotham
WelcomeTikTok.TextSize = 13
WelcomeTikTok.TextXAlignment = Enum.TextXAlignment.Center
WelcomeTikTok.Parent = WelcomeFrame

local EnterBtn = Instance.new("TextButton")
EnterBtn.Size = UDim2.new(0, 200, 0, 48)
EnterBtn.Position = UDim2.new(0.5, -100, 0.5, 15)
EnterBtn.BackgroundColor3 = Color3.fromRGB(46, 175, 95)
EnterBtn.Text = "ENTRAR"
EnterBtn.TextColor3 = Color3.fromRGB(255, 255, 255)
EnterBtn.Font = Enum.Font.GothamBold
EnterBtn.TextSize = 18
EnterBtn.AutoButtonColor = true
EnterBtn.Parent = WelcomeFrame

local EnterCorner = Instance.new("UICorner")
EnterCorner.CornerRadius = UDim.new(0, 12)
EnterCorner.Parent = EnterBtn

local EnterStroke = Instance.new("UIStroke")
EnterStroke.Color = Color3.fromRGB(255, 255, 255)
EnterStroke.Thickness = 1
EnterStroke.Transparency = 0.6
EnterStroke.Parent = EnterBtn

EnterBtn.MouseButton1Click:Connect(function()
	EnterBtn.Text = "Cargando..."
	EnterBtn.BackgroundColor3 = Color3.fromRGB(30, 130, 70)
	task.wait(0.25)
	local fade = TweenService:Create(WelcomeFrame, TweenInfo.new(0.5), {BackgroundTransparency = 1})
	local fade2 = TweenService:Create(AnimeImage, TweenInfo.new(0.5), {ImageTransparency = 1})
	local fade3 = TweenService:Create(WelcomeTitle, TweenInfo.new(0.5), {TextTransparency = 1})
	local fade4 = TweenService:Create(WelcomeSub, TweenInfo.new(0.5), {TextTransparency = 1})
	local fade5 = TweenService:Create(WelcomeTikTok, TweenInfo.new(0.5), {TextTransparency = 1})
	local fade6 = TweenService:Create(EnterBtn, TweenInfo.new(0.5), {BackgroundTransparency = 1, TextTransparency = 1})
	fade:Play() fade2:Play() fade3:Play() fade4:Play() fade5:Play() fade6:Play()
	fade.Completed:Wait()
	if WelcomeGui then WelcomeGui:Destroy() end
	MainFrame.Visible = true
	MainFrame.Size = UDim2.new(0, 170, 0, 95)
	TweenService:Create(MainFrame, TweenInfo.new(0.35, Enum.EasingStyle.Back, Enum.EasingDirection.Out), {Size = UDim2.new(0, 190, 0, 108)}):Play()
end)