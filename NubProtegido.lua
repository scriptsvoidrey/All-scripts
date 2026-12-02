local P=game:GetService("Players") local RS=game:GetService("RunService") local W=game:GetService("Workspace") local UIS=game:GetService("UserInputService") local CG=game:GetService("CoreGui") local TS=game:GetService("TweenService")
local LP=P.LocalPlayer
local UP=(gethui and gethui()) or CG or LP:WaitForChild("PlayerGui")
if UP:FindFirstChild("NubProtegidoGUI") then UP.NubProtegidoGUI:Destroy() end
if UP:FindFirstChild("NubBienvenida") then UP.NubBienvenida:Destroy() end
getgenv().NubConfig={Enabled=false,WallCheckDistance=2.4,Cooldown=0.30,SampleBand=1.1,SampleCount=9,SeamTolerance=0.70,Directions=8,Salto=50,VelocidadImpulso=16}
local C={} local Char,Hum,Root local Last=0
local RP=RaycastParams.new() RP.FilterType=Enum.RaycastFilterType.Exclude RP.IgnoreWater=true
local Dirs={} for i=0,7 do local a=(i/8)*math.pi*2 Dirs[i+1]=Vector3.new(math.cos(a),0,math.sin(a)) end
local SG=Instance.new("ScreenGui") SG.Name="NubProtegidoGUI" SG.ResetOnSpawn=false SG.Parent=UP
local function New(cls,props,par) local o=Instance.new(cls) for k,v in pairs(props) do o[k]=v end o.Parent=par return o end
local Main=New("Frame",{Size=UDim2.new(0,190,0,108),Position=UDim2.new(0.5,-95,0.15,0),BackgroundColor3=Color3.fromRGB(24,24,28),BorderSizePixel=0,Active=true,Visible=false},SG)
New("UICorner",{CornerRadius=UDim.new(0,8)},Main) New("UIStroke",{Color=Color3.fromRGB(55,55,65),Thickness=1},Main)
local Top=New("Frame",{Size=UDim2.new(1,0,0,28),BackgroundColor3=Color3.fromRGB(32,32,38),BorderSizePixel=0},Main)
New("UICorner",{CornerRadius=UDim.new(0,8)},Top)
local Cover=New("Frame",{Size=UDim2.new(1,0,0,8),Position=UDim2.new(0,0,1,-8),BackgroundColor3=Color3.fromRGB(32,32,38),BorderSizePixel=0},Top)
New("TextLabel",{Size=UDim2.new(1,-80,1,0),Position=UDim2.new(0,10,0,0),BackgroundTransparency=1,Text="wallhop",TextColor3=Color3.fromRGB(235,235,240),Font=Enum.Font.GothamBold,TextSize=12,TextXAlignment=Enum.TextXAlignment.Left},Top)
local function Btn(txt,x,col,sz) return New("TextButton",{Size=UDim2.new(0,24,0,24),Position=UDim2.new(1,x,0,2),BackgroundTransparency=1,Text=txt,TextColor3=col or Color3.fromRGB(200,200,210),Font=Enum.Font.GothamBold,TextSize=sz or 15},Top) end
local SetBtn=Btn("⚙",-74) local MinBtn=Btn("-",-50) local CloseBtn=Btn("X",-26,Color3.fromRGB(235,85,85),13)
local Content=New("Frame",{Size=UDim2.new(1,0,1,-28),Position=UDim2.new(0,0,0,28),BackgroundTransparency=1},Main)
local Tog=New("TextButton",{Size=UDim2.new(1,-20,0,32),Position=UDim2.new(0,10,0,8),BackgroundColor3=Color3.fromRGB(185,60,60),Text="Desactivado: OFF",TextColor3=Color3.fromRGB(255,255,255),Font=Enum.Font.GothamBold,TextSize=12},Content)
New("UICorner",{CornerRadius=UDim.new(0,6)},Tog)
New("TextLabel",{Size=UDim2.new(1,-20,0,20),Position=UDim2.new(0,10,1,-24),BackgroundTransparency=1,Text="TikTok: @nubprotegido01",TextColor3=Color3.fromRGB(160,160,175),Font=Enum.Font.GothamMedium,TextSize=11,TextXAlignment=Enum.TextXAlignment.Center},Content)
local CFG=New("Frame",{Size=UDim2.new(0,200,0,138),Position=UDim2.new(0.5,105,0.15,0),BackgroundColor3=Color3.fromRGB(22,22,27),BorderSizePixel=0,Active=true,Visible=false},SG)
New("UICorner",{CornerRadius=UDim.new(0,10)},CFG) New("UIStroke",{Color=Color3.fromRGB(55,55,65),Thickness=1},CFG)
local CTop=New("Frame",{Size=UDim2.new(1,0,0,30),BackgroundColor3=Color3.fromRGB(32,32,38),BorderSizePixel=0},CFG)
New("UICorner",{CornerRadius=UDim.new(0,10)},CTop)
New("Frame",{Size=UDim2.new(1,0,0,10),Position=UDim2.new(0,0,1,-10),BackgroundColor3=Color3.fromRGB(32,32,38),BorderSizePixel=0},CTop)
New("TextLabel",{Size=UDim2.new(1,-40,1,0),Position=UDim2.new(0,12,0,0),BackgroundTransparency=1,Text="Configuración",TextColor3=Color3.fromRGB(235,235,240),Font=Enum.Font.GothamBold,TextSize=12,TextXAlignment=Enum.TextXAlignment.Left},CTop)
local CClose=New("TextButton",{Size=UDim2.new(0,24,0,24),Position=UDim2.new(1,-28,0,3),BackgroundTransparency=1,Text="X",TextColor3=Color3.fromRGB(235,85,85),Font=Enum.Font.GothamBold,TextSize=13},CTop)
local function Field(y,txt,def) New("TextLabel",{Size=UDim2.new(1,-20,0,16),Position=UDim2.new(0,10,0,y),BackgroundTransparency=1,Text=txt,TextColor3=Color3.fromRGB(200,200,210),Font=Enum.Font.GothamMedium,TextSize=12,TextXAlignment=Enum.TextXAlignment.Left},CFG) local b=New("TextBox",{Size=UDim2.new(1,-20,0,28),Position=UDim2.new(0,10,0,y+18),BackgroundColor3=Color3.fromRGB(38,38,46),TextColor3=Color3.fromRGB(255,255,255),Font=Enum.Font.Gotham,TextSize=13,Text=tostring(def),ClearTextOnFocus=false},CFG) New("UICorner",{CornerRadius=UDim.new(0,6)},b) New("UIStroke",{Color=Color3.fromRGB(60,60,75),Thickness=1},b) return b end
local SaltoBox=Field(38,"Salto",50) local ImpBox=Field(88,"Velocidad del impulso",16)
local function Bind(box,key) box.FocusLost:Connect(function() local v=tonumber(box.Text) if v then getgenv().NubConfig[key]=v box.Text=tostring(v) else box.Text=tostring(getgenv().NubConfig[key]) end end) box:GetPropertyChangedSignal("Text"):Connect(function() local v=tonumber(box.Text) if v then getgenv().NubConfig[key]=v end end) end
Bind(SaltoBox,"Salto") Bind(ImpBox,"VelocidadImpulso")
local COpen=false local TI=TweenInfo.new(0.25,Enum.EasingStyle.Quad,Enum.EasingDirection.Out)
local function OpenC() COpen=true CFG.Visible=true local t=UDim2.new(0,Main.Position.X.Offset+200,0,Main.Position.Y.Offset) CFG.Position=UDim2.new(0,t.X.Offset-15,0,t.Y.Offset) CFG.BackgroundTransparency=0.4 TS:Create(CFG,TI,{Position=t,BackgroundTransparency=0}):Play() end
local function CloseC() COpen=false local tw=TS:Create(CFG,TI,{Position=UDim2.new(0,CFG.Position.X.Offset-15,0,CFG.Position.Y.Offset),BackgroundTransparency=0.4}) tw:Play() tw.Completed:Connect(function() if not COpen then CFG.Visible=false CFG.BackgroundTransparency=0 end end) end
SetBtn.MouseButton1Click:Connect(function() if COpen then CloseC() else OpenC() end end) CClose.MouseButton1Click:Connect(CloseC)
local function Drag(bar,frame,link) local dr,di,ds,sp=false,nil,nil,nil bar.InputBegan:Connect(function(i) if i.UserInputType==Enum.UserInputType.MouseButton1 or i.UserInputType==Enum.UserInputType.Touch then dr=true ds=i.Position sp=frame.Position i.Changed:Connect(function() if i.UserInputState==Enum.UserInputState.End then dr=false end end) end end) bar.InputChanged:Connect(function(i) if i.UserInputType==Enum.UserInputType.MouseMovement or i.UserInputType==Enum.UserInputType.Touch then di=i end end) table.insert(C,UIS.InputChanged:Connect(function(i) if i==di and dr then local d=i.Position-ds frame.Position=UDim2.new(sp.X.Scale,sp.X.Offset+d.X,sp.Y.Scale,sp.Y.Offset+d.Y) if link and COpen then CFG.Position=UDim2.new(0,Main.Position.X.Offset+200,0,Main.Position.Y.Offset) end end end)) end
Drag(Top,Main,true) Drag(CTop,CFG,false)
Tog.MouseButton1Click:Connect(function() local c=getgenv().NubConfig c.Enabled=not c.Enabled if c.Enabled then Tog.Text="Activado: ON" Tog.BackgroundColor3=Color3.fromRGB(46,175,95) else Tog.Text="Desactivado: OFF" Tog.BackgroundColor3=Color3.fromRGB(185,60,60) end end)
local Min=false MinBtn.MouseButton1Click:Connect(function() Min=not Min if Min then Content.Visible=false Cover.Visible=false Main.Size=UDim2.new(0,190,0,28) MinBtn.Text="+" else Main.Size=UDim2.new(0,190,0,108) Content.Visible=true Cover.Visible=true MinBtn.Text="-" end end)
CloseBtn.MouseButton1Click:Connect(function() for _,v in ipairs(C) do if v.Connected then v:Disconnect() end end table.clear(C) getgenv().NubConfig=nil SG:Destroy() end)
local function Upd() local t={} for _,p in ipairs(P:GetPlayers()) do if p.Character then table.insert(t,p.Character) end end RP.FilterDescendantsInstances=t end
local function Valid(r) if not r or not r.Instance or not r.Instance.CanCollide then return false end if math.abs(r.Normal.Y)>0.3 then return false end if r.Instance.Transparency>=0.9 or r.Instance.Name=="HumanoidRootPart" then return false end local m=r.Instance:FindFirstAncestorOfClass("Model") if m and m:FindFirstChildOfClass("Humanoid") then return false end return true end
local function Feet() return Root.Position.Y-(Root.Size.Y*0.5)-(Hum.HipHeight or 2) end
local function Seam() local cfg=getgenv().NubConfig if not cfg then return false end Upd() local o=Root.Position local fy=Feet() local hb=cfg.SampleBand local n=cfg.SampleCount local st=(hb*2)/(n-1) local ord={} local md=Hum.MoveDirection if md.Magnitude>0.1 then table.insert(ord,Vector3.new(md.X,0,md.Z).Unit) end for _,d in ipairs(Dirs) do table.insert(ord,d) end local touch=false for _,d in ipairs(ord) do if Valid(W:Raycast(Vector3.new(o.X,fy,o.Z),d*cfg.WallCheckDistance,RP)) then touch=true break end end if not touch then return false end for _,d in ipairs(ord) do local pp,py=nil,nil for k=1,n do local y=fy-hb+st*(k-1) local rr=W:Raycast(Vector3.new(o.X,y,o.Z),d*cfg.WallCheckDistance,RP) if Valid(rr) then if pp and rr.Instance~=pp then if math.abs((py+y)*0.5-fy)<=cfg.SeamTolerance then return true end end pp=rr.Instance py=y else pp,py=nil,nil end end end return false end
local function Jump() local cfg=getgenv().NubConfig if cfg and cfg.Salto then Hum.UseJumpPower=true Hum.JumpPower=cfg.Salto end Hum:ChangeState(Enum.HumanoidStateType.Jumping) Hum.Jump=true end
local function OnChar(ch) Char=ch Hum=ch:WaitForChild("Humanoid") Root=ch:WaitForChild("HumanoidRootPart") Upd() Last=0 end
table.insert(C,LP.CharacterAdded:Connect(OnChar)) if LP.Character then OnChar(LP.Character) end
table.insert(C,RS.RenderStepped:Connect(function() local cfg=getgenv().NubConfig if not cfg or not Root or not Hum or Hum.Health<=0 then return end if not cfg.Enabled then return end if os.clock()-Last<cfg.Cooldown then return end if Hum.FloorMaterial~=Enum.Material.Air then return end local s=Hum:GetState() if s==Enum.HumanoidStateType.Climbing or s==Enum.HumanoidStateType.Swimming then return end if Seam() then Last=os.clock() Jump() end end))
-- BIENVENIDA ANIME - ID YA PUESTO
local WG=Instance.new("ScreenGui") WG.Name="NubBienvenida" WG.ResetOnSpawn=false WG.IgnoreGuiInset=true WG.DisplayOrder=100 WG.Parent=UP
local WF=New("Frame",{Size=UDim2.new(1,0,1,0),BackgroundColor3=Color3.fromRGB(10,10,14),BorderSizePixel=0},WG)
local Img=New("ImageLabel",{Size=UDim2.new(1,0,1,0),BackgroundTransparency=1,Image="rbxassetid://10149736922",ScaleType=Enum.ScaleType.Crop,ImageTransparency=0.15},WF)
New("TextLabel",{Size=UDim2.new(1,-40,0,55),Position=UDim2.new(0,20,0.5,-110),BackgroundTransparency=1,Text="NUB PROTEGIDO",TextColor3=Color3.fromRGB(255,255,255),Font=Enum.Font.GothamBlack,TextSize=36,TextXAlignment=Enum.TextXAlignment.Center,TextStrokeTransparency=0.5},WF)
local ST=New("TextLabel",{Size=UDim2.new(1,-40,0,30),Position=UDim2.new(0,20,0.5,-55),BackgroundTransparency=1,Text="Bienvenido al wallhop",TextColor3=Color3.fromRGB(210,210,230),Font=Enum.Font.GothamMedium,TextSize=17,TextXAlignment=Enum.TextXAlignment.Center},WF)
local TT=New("TextLabel",{Size=UDim2.new(1,-40,0,20),Position=UDim2.new(0,20,0.5,-25),BackgroundTransparency=1,Text="TikTok: @nubprotegido01",TextColor3=Color3.fromRGB(170,170,190),Font=Enum.Font.Gotham,TextSize=13,TextXAlignment=Enum.TextXAlignment.Center},WF)
local Enter=New("TextButton",{Size=UDim2.new(0,200,0,48),Position=UDim2.new(0.5,-100,0.5,15),BackgroundColor3=Color3.fromRGB(46,175,95),Text="ENTRAR ▶",TextColor3=Color3.fromRGB(255,255,255),Font=Enum.Font.GothamBold,TextSize=18},WF)
New("UICorner",{CornerRadius=UDim.new(0,12)},Enter) New("UIStroke",{Color=Color3.fromRGB(255,255,255),Thickness=1,Transparency=0.6},Enter)
Enter.MouseButton1Click:Connect(function() Enter.Text="Cargando..." Enter.BackgroundColor3=Color3.fromRGB(30,130,70) task.wait(0.25) local f1=TS:Create(WF,TweenInfo.new(0.5),{BackgroundTransparency=1}) local f2=TS:Create(Img,TweenInfo.new(0.5),{ImageTransparency=1}) TS:Create(ST,TweenInfo.new(0.5),{TextTransparency=1}):Play() TS:Create(TT,TweenInfo.new(0.5),{TextTransparency=1}):Play() TS:Create(Enter,TweenInfo.new(0.5),{BackgroundTransparency=1,TextTransparency=1}):Play() f1:Play() f2:Play() f1.Completed:Wait() WG:Destroy() Main.Visible=true Main.Size=UDim2.new(0,170,0,95) TS:Create(Main,TweenInfo.new(0.35,Enum.EasingStyle.Back,Enum.EasingDirection.Out),{Size=UDim2.new(0,190,0,108)}):Play() end)
