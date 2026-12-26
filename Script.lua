local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local UserInputService = game:GetService("UserInputService")
local TweenService = game:GetService("TweenService")
local Debris = game:GetService("Debris")

local lp = Players.LocalPlayer
local Camera = workspace.CurrentCamera
local playerGui = lp:WaitForChild("PlayerGui")

local old = playerGui:FindFirstChild("ZeroXGui")
if old then old:Destroy() end

local function playClickSound()
	local sound = Instance.new("Sound")
	sound.SoundId = "rbxassetid://1673280232"
	sound.Volume = 0.8
	sound.Parent = workspace
	sound:Play()
	Debris:AddItem(sound, 1)
end

local function playOofSound()
	local sound = Instance.new("Sound")
	sound.SoundId = "rbxassetid://1237557124"
	sound.Volume = 1
	sound.Parent = workspace
	sound:Play()
	Debris:AddItem(sound, 1.5)
end

playClickSound()

local connections = {}
local function connect(sig, fn)
	local c = sig:Connect(fn)
	table.insert(connections, c)
	return c
end

local GREEN = Color3.fromRGB(0, 255, 120)
local CYAN = Color3.fromRGB(0, 230, 255)
local RED = Color3.fromRGB(255, 45, 75)
local BG, CARD = Color3.fromRGB(3, 10, 7), Color3.fromRGB(9, 26, 17)
local RED_BG, RED_CARD = Color3.fromRGB(16, 4, 6), Color3.fromRGB(34, 8, 12)
local WHITE = Color3.fromRGB(225, 255, 238)

local gradients = {}
local toggleVisuals = {}

local function new(class, props, parent)
	local o = Instance.new(class)
	for k, v in pairs(props) do o[k] = v end
	o.Parent = parent
	return o
end

local function round(o, r)
	new("UICorner", { CornerRadius = UDim.new(0, r) }, o)
end

local function neon(o, th, primary, secondary)
	primary = primary or GREEN
	secondary = secondary or CYAN
	local s = new("UIStroke", {
		Color = Color3.new(1, 1, 1),
		Thickness = th,
		ApplyStrokeMode = Enum.ApplyStrokeMode.Border
	}, o)
	local g = new("UIGradient", {
		Color = ColorSequence.new({
			ColorSequenceKeypoint.new(0, primary),
			ColorSequenceKeypoint.new(0.5, Color3.fromRGB(10, 20, 16)),
			ColorSequenceKeypoint.new(1, secondary)
		})
	}, s)
	table.insert(gradients, g)
	return s, g
end

local function frame(x, y, w, h, parent, color)
	local f = new("Frame", {
		Position = UDim2.fromOffset(x, y),
		Size = UDim2.fromOffset(w, h),
		BackgroundColor3 = color or CARD,
		BorderSizePixel = 0
	}, parent)
	round(f, 8)
	return f
end

local function label(str, x, y, w, h, size, parent)
	return new("TextLabel", {
		Text = str,
		Position = UDim2.fromOffset(x, y),
		Size = UDim2.fromOffset(w, h),
		BackgroundTransparency = 1,
		TextColor3 = WHITE,
		TextSize = size,
		Font = Enum.Font.Code
	}, parent)
end

local function button(str, x, y, w, h, parent, theme)
	local isRed = theme == "red"
	local b = new("TextButton", {
		Text = str,
		Position = UDim2.fromOffset(x, y),
		Size = UDim2.fromOffset(w, h),
		BackgroundColor3 = isRed and RED_CARD or CARD,
		TextColor3 = WHITE,
		TextSize = 11,
		Font = Enum.Font.Code,
		AutoButtonColor = false
	}, parent)
	round(b, 8)
	if isRed then
		neon(b, 1.2, RED, Color3.fromRGB(255, 130, 40))
	else
		neon(b, 1.1, GREEN, CYAN)
	end
	return b
end

local function input(str, x, y, w, h, parent, theme)
	local isRed = theme == "red"
	local t = new("TextBox", {
		Text = str,
		Position = UDim2.fromOffset(x, y),
		Size = UDim2.fromOffset(w, h),
		BackgroundColor3 = isRed and RED_BG or BG,
		TextColor3 = isRed and Color3.fromRGB(255, 120, 135) or GREEN,
		PlaceholderColor3 = isRed and Color3.fromRGB(160, 50, 65) or Color3.fromRGB(0, 135, 75),
		TextSize = 12,
		Font = Enum.Font.Code,
		ClearTextOnFocus = false
	}, parent)
	round(t, 8)
	return t
end

local function gplr(String)
	local Found = {}
	local strl = String:lower()
	if strl == "all" then
		for _, v in pairs(Players:GetPlayers()) do table.insert(Found, v) end
	elseif strl == "others" then
		for _, v in pairs(Players:GetPlayers()) do if v.Name ~= lp.Name then table.insert(Found, v) end end
	elseif strl == "me" then
		for _, v in pairs(Players:GetPlayers()) do if v.Name == lp.Name then table.insert(Found, v) end end
	else
		for _, v in pairs(Players:GetPlayers()) do
			if v.Name:lower():sub(1, #String) == strl or v.DisplayName:lower():sub(1, #String) == strl then
				table.insert(Found, v)
			end
		end
	end
	return Found
end

local ScreenGui = new("ScreenGui", {
	Name = "ZeroXGui",
	ResetOnSpawn = false,
	ZIndexBehavior = Enum.ZIndexBehavior.Sibling
}, playerGui)

local function createWindow(w, h, pos, theme)
	local isRed = theme == "red"
	local f = new("Frame", {
		AnchorPoint = Vector2.new(0.5, 0),
		Position = pos or UDim2.new(0.5, 0, 0.12, 0),
		Size = UDim2.fromOffset(w, h),
		BackgroundColor3 = isRed and RED_BG or BG,
		BackgroundTransparency = 0.08,
		Active = true,
		Draggable = true,
		ClipsDescendants = true
	}, ScreenGui)
	round(f, 16)
	if isRed then
		neon(f, 2.5, RED, Color3.fromRGB(255, 110, 40))
	else
		neon(f, 2.5, GREEN, CYAN)
	end
	local cam = workspace.CurrentCamera
	if cam then
		new("UIScale", { Scale = math.min(1, cam.ViewportSize.Y * 0.85 / math.max(h, 1)) }, f)
	end
	return f
end

local function attachRain(parent, color, count)
	local drops = {}
	for i = 1, (count or 16) do
		local d = frame(0, 0, 1, 14, parent, color)
		d.BackgroundTransparency = 0.78
		d.ZIndex = 0
		drops[i] = { f = d, x = math.random(), y = math.random(), v = 0.12 + math.random() * 0.25 }
	end
	return drops
end

local function humanoid()
	return lp.Character and lp.Character:FindFirstChildOfClass("Humanoid")
end

---------------------------------------------------------
-- 1. PANTALLA DE KEY PRINCIPAL (ZEROXHUBONTOP)
---------------------------------------------------------
local KeyFrame = createWindow(250, 170, UDim2.new(0.5, 0, 0.22, 0), "green")
local keyDrops = attachRain(KeyFrame, GREEN, 10)
label("ZEROX // ACCESO", 0, 10, 250, 24, 14, KeyFrame).TextColor3 = GREEN
local KeyTextBox = input("", 20, 50, 210, 34, KeyFrame, "green")
KeyTextBox.PlaceholderText = "put the key"
local SubmitBtn = button("VERIFY KEY", 20, 96, 210, 34, KeyFrame, "green")
local keyStatus = label("Sistema bloqueado", 0, 140, 250, 18, 10, KeyFrame)

---------------------------------------------------------
-- 2. MENÚ PRINCIPAL (ESTILO ZEROX NEÓN + FUNCIONES)
---------------------------------------------------------
local W, H = 270, 392
local MainFrame = createWindow(W, H, UDim2.new(0.68, 0, 0.14, 0), "green")
MainFrame.Visible = false
local mainDrops = attachRain(MainFrame, GREEN, 18)

local header = label("ZEROX MENU", 12, 8, 145, 22, 15, MainFrame)
header.TextXAlignment = Enum.TextXAlignment.Left

local NgtButton = button("NGT", W - 92, 8, 30, 22, MainFrame, "red")
NgtButton.TextSize = 10
local MinButton = button("-", W - 58, 8, 22, 22, MainFrame, "green")
local CloseButton = button("X", W - 32, 8, 22, 22, MainFrame, "green")

local MainElementsContainer = new("ScrollingFrame", {
	Position = UDim2.fromOffset(0, 38),
	Size = UDim2.new(1, 0, 1, -44),
	BackgroundTransparency = 1,
	BorderSizePixel = 0,
	CanvasSize = UDim2.new(0, 0, 0, 355),
	ScrollBarThickness = 3,
	ScrollBarImageColor3 = GREEN,
	ZIndex = 2
}, MainFrame)

local NoclipBtn = button("Noclip: OFF", 12, 2, 246, 34, MainElementsContainer, "green")
local InfJumpBtn = button("InfJump: OFF", 12, 42, 246, 34, MainElementsContainer, "green")

local FlyBtn = button("Fly: OFF", 12, 82, 126, 34, MainElementsContainer, "green")
local SpeedMinus = button("-", 144, 82, 32, 34, MainElementsContainer, "green")
local SpeedBox = input("1", 180, 82, 42, 34, MainElementsContainer, "green")
local SpeedPlus = button("+", 226, 82, 32, 34, MainElementsContainer, "green")

local UpBtn = button("▲ UP", 12, 122, 119, 34, MainElementsContainer, "green")
local DownBtn = button("▼ DOWN", 139, 122, 119, 34, MainElementsContainer, "green")

local wsRow = frame(12, 164, 246, 38, MainElementsContainer, CARD)
local WSLabel = label("WalkSpeed", 10, 0, 120, 38, 12, wsRow)
WSLabel.TextXAlignment = Enum.TextXAlignment.Left
local WSBox = input("16", 136, 4, 102, 30, wsRow, "green")

local jpRow = frame(12, 208, 246, 38, MainElementsContainer, CARD)
local JPLabel = label("JumpPower", 10, 0, 120, 38, 12, jpRow)
JPLabel.TextXAlignment = Enum.TextXAlignment.Left
local JPBox = input("50", 136, 4, 102, 30, jpRow, "green")

local TPToolBtn = button("OBTENER TP TOOL", 12, 254, 246, 38, MainElementsContainer, "green")

---------------------------------------------------------
-- 3. MENÚ DE KEY SECRETO PARA NGT (ZEROXSECRET)
---------------------------------------------------------
local SecretKeyFrame = createWindow(250, 170, UDim2.new(0.5, 0, 0.28, 0), "red")
SecretKeyFrame.Visible = false
local secretDrops = attachRain(SecretKeyFrame, RED, 8)
local st = label("ZEROX // SECRET FLING", 0, 10, 250, 24, 13, SecretKeyFrame)
st.TextColor3 = RED
local SecretTextBox = input("", 20, 50, 210, 34, SecretKeyFrame, "red")
SecretTextBox.PlaceholderText = "put the key"
local SecretSubmit = button("UNLOCK FLING", 20, 96, 210, 34, SecretKeyFrame, "red")
local secretStatus = label("Bloqueo rojo activo", 0, 140, 250, 18, 10, SecretKeyFrame)

---------------------------------------------------------
-- 4. MENÚ ROJO SANGRE DE FLING (ESTILO ZEROX + LÓGICA INTACTA)
---------------------------------------------------------
local FlingFrame = createWindow(264, 368, UDim2.new(0.68, 0, 0.44, 0), "red")
FlingFrame.Visible = false
local flingDrops = attachRain(FlingFrame, RED, 14)

local fTitle = label("ZEROX FLING", 12, 8, 165, 22, 14, FlingFrame)
fTitle.TextXAlignment = Enum.TextXAlignment.Left
fTitle.TextColor3 = Color3.fromRGB(255, 110, 125)

local FlingMinButton = button("-", 206, 8, 22, 22, FlingFrame, "red")
local FlingClose = button("X", 232, 8, 22, 22, FlingFrame, "red")

local flingElements = {}

local FlingTextBox = input("", 12, 38, 240, 30, FlingFrame, "red")
FlingTextBox.PlaceholderText = "Target name..."
table.insert(flingElements, FlingTextBox)

local FlingScrolling = new("ScrollingFrame", {
	Position = UDim2.fromOffset(12, 74),
	Size = UDim2.fromOffset(240, 68),
	BackgroundColor3 = RED_BG,
	BorderSizePixel = 0,
	ScrollBarThickness = 2,
	ScrollBarImageColor3 = RED,
	ZIndex = 2
}, FlingFrame)
round(FlingScrolling, 8)
table.insert(flingElements, FlingScrolling)

local FlingLayout = new("UIListLayout", {
	SortOrder = Enum.SortOrder.LayoutOrder,
	Padding = UDim.new(0, 3)
}, FlingScrolling)

local AntiFlingBtn = button("Anti-Fling: OFF", 12, 150, 240, 32, FlingFrame, "red")
local FlingBtn = button("FLING", 12, 188, 240, 34, FlingFrame, "red")
local LoopFlingBtn = button("Loop Fling: OFF", 12, 228, 240, 32, FlingFrame, "red")
local ToolFlingBtn = button("GET FLING TOOL", 12, 266, 240, 32, FlingFrame, "red")
local FlingV1Btn = button("FLING V1", 12, 304, 240, 32, FlingFrame, "red")

for _, b in ipairs({ AntiFlingBtn, FlingBtn, LoopFlingBtn, ToolFlingBtn, FlingV1Btn }) do
	table.insert(flingElements, b)
end

local viewingPlayer = nil
local function updateFlingList()
	for _, child in ipairs(FlingScrolling:GetChildren()) do
		if child:IsA("Frame") then child:Destroy() end
	end

	local count = 0
	for _, v in ipairs(Players:GetPlayers()) do
		if v ~= lp then
			count += 1
			local ItemFrame = frame(0, 0, 234, 22, FlingScrolling, RED_CARD)
			ItemFrame.ZIndex = 3

			local NameBtn = new("TextButton", {
				Size = UDim2.new(0.7, 0, 1, 0),
				BackgroundTransparency = 1,
				Text = " " .. v.Name,
				TextColor3 = Color3.fromRGB(255, 160, 170),
				TextSize = 10,
				Font = Enum.Font.Code,
				TextXAlignment = Enum.TextXAlignment.Left,
				ZIndex = 4
			}, ItemFrame)

			connect(NameBtn.MouseButton1Down, function()
				playClickSound()
				FlingTextBox.Text = v.Name
			end)

			local ViewBtn = new("TextButton", {
				Size = UDim2.fromOffset(48, 16),
				Position = UDim2.new(1, -52, 0.5, -8),
				BackgroundColor3 = (viewingPlayer == v) and Color3.fromRGB(210, 35, 65) or Color3.fromRGB(65, 12, 20),
				Text = (viewingPlayer == v) and "Unview" or "View",
				TextColor3 = WHITE,
				TextSize = 9,
				Font = Enum.Font.Code,
				ZIndex = 4
			}, ItemFrame)
			round(ViewBtn, 4)

			connect(ViewBtn.MouseButton1Down, function()
				playClickSound()
				if viewingPlayer == v then
					viewingPlayer = nil
					Camera.CameraSubject = humanoid() or lp.Character
				else
					viewingPlayer = v
					if v.Character and v.Character:FindFirstChildOfClass("Humanoid") then
						Camera.CameraSubject = v.Character:FindFirstChildOfClass("Humanoid")
					end
				end
				updateFlingList()
			end)
		end
	end
	FlingScrolling.CanvasSize = UDim2.fromOffset(0, count * 25)
end

connect(Players.PlayerAdded, updateFlingList)
connect(Players.PlayerRemoving, updateFlingList)
updateFlingList()

---------------------------------------------------------
-- LÓGICA PRINCIPAL
---------------------------------------------------------
connect(SubmitBtn.MouseButton1Down, function()
	playClickSound()
	if KeyTextBox.Text == "ZEROXHUBONTOP" then
		KeyFrame:Destroy()
		MainFrame.Size = UDim2.fromOffset(W, 0)
		MainFrame.Visible = true
		TweenService:Create(MainFrame, TweenInfo.new(0.55, Enum.EasingStyle.Quint), {
			Size = UDim2.fromOffset(W, H)
		}):Play()
	else
		KeyTextBox.Text = ""
		KeyTextBox.PlaceholderText = "WRONG KEY!"
		keyStatus.Text = "KEY INCORRECTA"
	end
end)

connect(NgtButton.MouseButton1Down, function()
	playClickSound()
	MainFrame.Visible = false
	SecretKeyFrame.Visible = true
end)

connect(SecretSubmit.MouseButton1Down, function()
	playClickSound()
	if SecretTextBox.Text == "ZEROXSECRET" then
		SecretKeyFrame.Visible = false
		FlingFrame.Visible = true
	else
		SecretTextBox.Text = ""
		SecretTextBox.PlaceholderText = "WRONG KEY!"
		secretStatus.Text = "KEY INCORRECTA"
	end
end)

local flingMinimized = false
connect(FlingMinButton.MouseButton1Down, function()
	playClickSound()
	flingMinimized = not flingMinimized
	for _, elem in ipairs(flingElements) do
		elem.Visible = not flingMinimized
	end
	for _, d in ipairs(flingDrops) do
		d.f.Visible = not flingMinimized
	end
	FlingMinButton.Text = flingMinimized and "+" or "-"
	TweenService:Create(FlingFrame, TweenInfo.new(0.25), {
		Size = UDim2.fromOffset(264, flingMinimized and 38 or 368)
	}):Play()
end)

connect(FlingClose.MouseButton1Down, function()
	playClickSound()
	FlingFrame.Visible = false
end)

local noclipActive = false
local noclipConn = nil
connect(NoclipBtn.MouseButton1Down, function()
	playClickSound()
	noclipActive = not noclipActive
	toggleVisuals[NoclipBtn] = noclipActive
	NoclipBtn.Text = noclipActive and "Noclip: ON" or "Noclip: OFF"
	if noclipActive then
		noclipConn = RunService.Stepped:Connect(function()
			if lp.Character then
				for _, v in ipairs(lp.Character:GetDescendants()) do
					if v:IsA("BasePart") then v.CanCollide = false end
				end
			end
		end)
	elseif noclipConn then
		noclipConn:Disconnect()
		noclipConn = nil
	end
end)

local infJumpActive = false
connect(InfJumpBtn.MouseButton1Down, function()
	playClickSound()
	infJumpActive = not infJumpActive
	toggleVisuals[InfJumpBtn] = infJumpActive
	InfJumpBtn.Text = infJumpActive and "InfJump: ON" or "InfJump: OFF"
end)

connect(UserInputService.JumpRequest, function()
	local h = humanoid()
	if infJumpActive and h then
		h:ChangeState(Enum.HumanoidStateType.Jumping)
	end
end)

connect(WSBox.FocusLost, function()
	local val = tonumber(WSBox.Text)
	local h = humanoid()
	if val and h then h.WalkSpeed = val end
end)

connect(JPBox.FocusLost, function()
	local val = tonumber(JPBox.Text)
	local h = humanoid()
	if val and h then
		h.UseJumpPower = true
		h.JumpPower = val
	end
end)

connect(TPToolBtn.MouseButton1Down, function()
	playClickSound()
	local tool = new("Tool", { Name = "ZeroX TP Tool", RequiresHandle = false }, lp:WaitForChild("Backpack"))
	tool.Activated:Connect(function()
		local mouse = lp:GetMouse()
		local h = humanoid()
		if mouse.Target and h and h.RootPart then
			h.RootPart.CFrame = CFrame.new(mouse.Hit.Position + Vector3.new(0, 3, 0))
		end
	end)
end)

local flyingV3 = false
local speedMultiplier = 1
local baseSpeed = 200
local movingUp = false
local movingDown = false
local bodyGyro = nil
local bodyVelocity = nil

local function setSpeed(v)
	speedMultiplier = math.clamp(math.floor(v), 1, 99)
	SpeedBox.Text = tostring(speedMultiplier)
end

connect(SpeedBox.FocusLost, function()
	setSpeed(tonumber(SpeedBox.Text) or speedMultiplier)
end)
connect(SpeedPlus.MouseButton1Click, function() playClickSound(); setSpeed(speedMultiplier + 1) end)
connect(SpeedMinus.MouseButton1Click, function() playClickSound(); setSpeed(speedMultiplier - 1) end)

connect(UpBtn.MouseButton1Down, function() movingUp = true end)
connect(UpBtn.MouseButton1Up, function() movingUp = false end)
connect(UpBtn.MouseLeave, function() movingUp = false end)
connect(DownBtn.MouseButton1Down, function() movingDown = true end)
connect(DownBtn.MouseButton1Up, function() movingDown = false end)
connect(DownBtn.MouseLeave, function() movingDown = false end)

local function startFly()
	local char = lp.Character or lp.CharacterAdded:Wait()
	local hrp = char:FindFirstChild("HumanoidRootPart")
	local hum = char:FindFirstChildOfClass("Humanoid")
	if not hrp or not hum then return end
	hum.PlatformStand = true
	bodyGyro = new("BodyGyro", { P = 9e4, MaxTorque = Vector3.one * 9e9, CFrame = hrp.CFrame }, hrp)
	bodyVelocity = new("BodyVelocity", { Velocity = Vector3.zero, MaxForce = Vector3.one * 9e9 }, hrp)
	flyingV3 = true
	toggleVisuals[FlyBtn] = true
	FlyBtn.Text = "Fly: ON"
end

local function stopFly()
	flyingV3 = false
	if bodyGyro then bodyGyro:Destroy(); bodyGyro = nil end
	if bodyVelocity then bodyVelocity:Destroy(); bodyVelocity = nil end
	local hum = humanoid()
	if hum then hum.PlatformStand = false end
	toggleVisuals[FlyBtn] = false
	FlyBtn.Text = "Fly: OFF"
end

connect(FlyBtn.MouseButton1Down, function()
	playClickSound()
	if flyingV3 then stopFly() else startFly() end
end)

local antiFlingActive = false
local antiFlingConn = nil
connect(AntiFlingBtn.MouseButton1Down, function()
	playClickSound()
	antiFlingActive = not antiFlingActive
	toggleVisuals[AntiFlingBtn] = antiFlingActive
	AntiFlingBtn.Text = antiFlingActive and "Anti-Fling: ON" or "Anti-Fling: OFF"
	if antiFlingActive then
		antiFlingConn = RunService.Stepped:Connect(function()
			if lp.Character then
				for _, myPart in ipairs(lp.Character:GetDescendants()) do
					if myPart:IsA("BasePart") then
						myPart.CanCollide = false
						myPart.AssemblyAngularVelocity = Vector3.zero
						myPart.AssemblyLinearVelocity = Vector3.zero
					end
				end
			end
		end)
	elseif antiFlingConn then
		antiFlingConn:Disconnect()
		antiFlingConn = nil
	end
end)

local function executeFlingTarget(TargetPlayer)
	local Targets = { TargetPlayer.Name }
	local Player = Players.LocalPlayer
	local AllBool = false

	local GetPlayer = function(Name)
		Name = Name:lower()
		if Name == "all" or Name == "others" then
			AllBool = true
			return
		elseif Name == "random" then
			local GetPlayers = Players:GetPlayers()
			if table.find(GetPlayers, Player) then
				table.remove(GetPlayers, table.find(GetPlayers, Player))
			end
			return GetPlayers[math.random(#GetPlayers)]
		else
			for _, x in next, Players:GetPlayers() do
				if x ~= Player then
					if x.Name:lower():match("^" .. Name) or x.DisplayName:lower():match("^" .. Name) then
						return x
					end
				end
			end
		end
	end

	local Message = function(_Title, _Text, Time)
		game:GetService("StarterGui"):SetCore("SendNotification", { Title = _Title, Text = _Text, Duration = Time })
	end

	local SkidFling = function(TargetPlayer)
		local Character = Player.Character
		local Humanoid = Character and Character:FindFirstChildOfClass("Humanoid")
		local RootPart = Humanoid and Humanoid.RootPart
		local TCharacter = TargetPlayer.Character
		local THumanoid = TCharacter and TCharacter:FindFirstChildOfClass("Humanoid")
		local TRootPart = THumanoid and THumanoid.RootPart
		local THead = TCharacter and TCharacter:FindFirstChild("Head")
		local Accessory = TCharacter and TCharacter:FindFirstChildOfClass("Accessory")
		local Handle = Accessory and Accessory:FindFirstChild("Handle")

		if Character and Humanoid and RootPart and TCharacter then
			if RootPart.Velocity.Magnitude < 50 then
				getgenv().OldPos = RootPart.CFrame
			end
			if THumanoid and THumanoid.Sit and not AllBool then
				return Message("Error Occurred", "Targeting is sitting", 5)
			end
			if THead then
				workspace.CurrentCamera.CameraSubject = THead
			elseif Handle then
				workspace.CurrentCamera.CameraSubject = Handle
			elseif THumanoid and TRootPart then
				workspace.CurrentCamera.CameraSubject = THumanoid
			end
			if not TCharacter:FindFirstChildWhichIsA("BasePart") then return end

			local FPos = function(BasePart, Pos, Ang)
				RootPart.CFrame = CFrame.new(BasePart.Position) * Pos * Ang
				Character:SetPrimaryPartCFrame(CFrame.new(BasePart.Position) * Pos * Ang)
				RootPart.Velocity = Vector3.new(90000000, 90000000 * 10, 90000000)
				RootPart.RotVelocity = Vector3.new(900000000, 900000000, 900000000)
			end

			local SFBasePart = function(BasePart)
				local Time = tick()
				local Angle = 0
				repeat
					if RootPart and THumanoid then
						if BasePart.Velocity.Magnitude < 50 then
							Angle += 100
							FPos(BasePart, CFrame.new(0, 1.5, 0) + ((THumanoid.MoveDirection * BasePart.Velocity.Magnitude) / 1.25), CFrame.Angles(math.rad(Angle), 0, 0))
							task.wait()
							FPos(BasePart, CFrame.new(0, -1.5, 0) + ((THumanoid.MoveDirection * BasePart.Velocity.Magnitude) / 1.25), CFrame.Angles(math.rad(Angle), 0, 0))
							task.wait()
							FPos(BasePart, CFrame.new(2.25, 1.5, -2.25) + ((THumanoid.MoveDirection * BasePart.Velocity.Magnitude) / 1.25), CFrame.Angles(math.rad(Angle), 0, 0))
							task.wait()
							FPos(BasePart, CFrame.new(-2.25, -1.5, 2.25) + ((THumanoid.MoveDirection * BasePart.Velocity.Magnitude) / 1.25), CFrame.Angles(math.rad(Angle), 0, 0))
							task.wait()
						else
							FPos(BasePart, CFrame.new(0, 1.5, THumanoid.WalkSpeed), CFrame.Angles(math.rad(90), 0, 0))
							task.wait()
							FPos(BasePart, CFrame.new(0, -1.5, -THumanoid.WalkSpeed), CFrame.Angles(0, 0, 0))
							task.wait()
						end
					else
						break
					end
				until (BasePart.Velocity.Magnitude > 500) or (BasePart.Parent ~= TargetPlayer.Character) or (TargetPlayer.Parent ~= Players) or THumanoid.Sit or (Humanoid.Health <= 0) or (tick() > (Time + 2))
			end

			workspace.FallenPartsDestroyHeight = 0 / 0
			local BV = Instance.new("BodyVelocity")
			BV.Name = "EpixVel"
			BV.Parent = RootPart
			BV.Velocity = Vector3.new(900000000, 900000000, 900000000)
			BV.MaxForce = Vector3.new(1 / 0, 1 / 0, 1 / 0)
			Humanoid:SetStateEnabled(Enum.HumanoidStateType.Seated, false)

			if TRootPart and THead then
				SFBasePart((TRootPart.CFrame.p - THead.CFrame.p).Magnitude > 5 and THead or TRootPart)
			elseif TRootPart then
				SFBasePart(TRootPart)
			elseif THead then
				SFBasePart(THead)
			elseif Handle then
				SFBasePart(Handle)
			end

			BV:Destroy()
			Humanoid:SetStateEnabled(Enum.HumanoidStateType.Seated, true)
			workspace.CurrentCamera.CameraSubject = Humanoid

			if getgenv().OldPos then
				repeat
					RootPart.CFrame = getgenv().OldPos * CFrame.new(0, 0.5, 0)
					Character:SetPrimaryPartCFrame(getgenv().OldPos * CFrame.new(0, 0.5, 0))
					Humanoid:ChangeState("GettingUp")
					task.wait()
				until (RootPart.Position - getgenv().OldPos.p).Magnitude < 25
			end
			workspace.FallenPartsDestroyHeight = getgenv().FPDH or -500
		end
	end

	if Targets[1] and TargetPlayer then
		GetPlayer(Targets[1])
		SkidFling(TargetPlayer)
	end
end

connect(FlingBtn.MouseButton1Down, function()
	playOofSound()
	local name = FlingTextBox.Text
	if name == "" then return end
	local found = gplr(name)
	for _, p in ipairs(found) do
		if p ~= lp then
			if p.UserId == 1414978355 then
				game:GetService("StarterGui"):SetCore("SendNotification", {
					Title = "Error Occurred",
					Text = "This user is whitelisted! (Owner)",
					Duration = 5
				})
			else
				executeFlingTarget(p)
			end
		end
	end
end)

local loopFlingActive = false
local loopFlingConn = nil
connect(LoopFlingBtn.MouseButton1Down, function()
	playClickSound()
	loopFlingActive = not loopFlingActive
	toggleVisuals[LoopFlingBtn] = loopFlingActive
	LoopFlingBtn.Text = loopFlingActive and "Loop Fling: ON" or "Loop Fling: OFF"
	if loopFlingActive then
		loopFlingConn = RunService.Stepped:Connect(function()
			local targetName = FlingTextBox.Text:lower()
			if targetName ~= "" then
				for _, p in ipairs(Players:GetPlayers()) do
					if p ~= lp and (p.Name:lower():sub(1, #targetName) == targetName or p.DisplayName:lower():sub(1, #targetName) == targetName) then
						executeFlingTarget(p)
					end
				end
			end
		end)
	elseif loopFlingConn then
		loopFlingConn:Disconnect()
		loopFlingConn = nil
	end
end)

connect(ToolFlingBtn.MouseButton1Down, function()
	playClickSound()
	local tool = new("Tool", { Name = "ZeroX Fling Tool", RequiresHandle = false }, lp.Backpack)
	tool.Activated:Connect(function()
		playOofSound()
		local mouse = lp:GetMouse()
		local target = mouse.Target
		if target and target.Parent then
			local targetPlayer = Players:GetPlayerFromCharacter(target.Parent)
			if targetPlayer and targetPlayer ~= lp then
				executeFlingTarget(targetPlayer)
			end
		end
	end)
end)

connect(FlingV1Btn.MouseButton1Down, function()
	playOofSound()
	local Target = gplr(FlingTextBox.Text)
	if Target[1] and lp.Character and lp.Character:FindFirstChild("HumanoidRootPart") then
		Target = Target[1]
		local Thrust = new("BodyThrust", {
			Force = Vector3.new(20000, 20000, 20000),
			Name = "YeetForce"
		}, lp.Character.HumanoidRootPart)
		repeat
			if Target.Character and Target.Character:FindFirstChild("HumanoidRootPart") then
				lp.Character.HumanoidRootPart.CFrame = Target.Character.HumanoidRootPart.CFrame
				Thrust.Location = Target.Character.HumanoidRootPart.Position
			end
			RunService.Heartbeat:Wait()
		until not Target.Character or not Target.Character:FindFirstChild("Head")
		Thrust:Destroy()
	end
end)

local minimized = false
connect(MinButton.MouseButton1Down, function()
	playClickSound()
	minimized = not minimized
	MainElementsContainer.Visible = not minimized
	for _, d in ipairs(mainDrops) do d.f.Visible = not minimized end
	MinButton.Text = minimized and "+" or "-"
	TweenService:Create(MainFrame, TweenInfo.new(0.3), {
		Size = UDim2.fromOffset(W, minimized and 38 or H)
	}):Play()
end)

connect(CloseButton.MouseButton1Down, function()
	playClickSound()
	stopFly()
	if noclipConn then noclipConn:Disconnect() end
	if antiFlingConn then antiFlingConn:Disconnect() end
	if loopFlingConn then loopFlingConn:Disconnect() end
	for _, c in ipairs(connections) do c:Disconnect() end
	Camera.CameraSubject = humanoid() or lp.Character
	ScreenGui:Destroy()
end)

connect(lp.CharacterAdded, function()
	stopFly()
end)

local allDrops = {}
for _, list in ipairs({ keyDrops, mainDrops, secretDrops, flingDrops }) do
	for _, d in ipairs(list) do table.insert(allDrops, d) end
end

connect(RunService.RenderStepped, function(dt)
	local t = os.clock()
	for _, g in ipairs(gradients) do
		g.Rotation = (t * 90) % 360
	end
	for _, d in ipairs(allDrops) do
		d.y = (d.y + d.v * dt) % 1
		d.f.Position = UDim2.fromScale(d.x, d.y)
	end
	for b, on in pairs(toggleVisuals) do
		if b == AntiFlingBtn or b == LoopFlingBtn then
			b.BackgroundColor3 = on and Color3.fromRGB(165 + 25 * math.sin(t * 4), 20, 40) or RED_CARD
		else
			b.BackgroundColor3 = on and Color3.fromRGB(0, 120 + 25 * math.sin(t * 4), 60) or CARD
		end
	end

	if not flyingV3 or not bodyGyro or not bodyVelocity then return end
	local char = lp.Character
	local hrp = char and char:FindFirstChild("HumanoidRootPart")
	local hum = humanoid()
	if not hrp or not hum then return end

	local camCF = Camera.CFrame
	bodyGyro.CFrame = camCF
	local moveDir = hum.MoveDirection
	local finalSpeed = speedMultiplier * baseSpeed
	local velocity = Vector3.zero

	if moveDir.Magnitude > 0.05 then
		local lookFlat = Vector3.new(camCF.LookVector.X, 0, camCF.LookVector.Z)
		if lookFlat.Magnitude > 0.001 then
			lookFlat = lookFlat.Unit
			local rightFlat = Vector3.new(camCF.RightVector.X, 0, camCF.RightVector.Z).Unit
			local computedMove = camCF.LookVector * moveDir:Dot(lookFlat) + camCF.RightVector * moveDir:Dot(rightFlat)
			velocity = (computedMove.Magnitude > 0.01 and computedMove.Unit or moveDir) * finalSpeed
		else
			velocity = camCF.LookVector * finalSpeed
		end
	end

	if movingUp then
		velocity += camCF.UpVector * finalSpeed
	elseif movingDown then
		velocity -= camCF.UpVector * finalSpeed
	end
	bodyVelocity.Velocity = velocity
end)
